# encoding: UTF-8
# Apply only unambiguous Show Text proposals to the current RPG Maker maps.
# Run without --write first. This never rewrites event positions or page data.
require 'json'
require 'fileutils'
require_relative 'build_transform_animation'

ROOT = File.expand_path('..', __dir__)
REPORT = File.expand_path(ARGV.find { |a| a.end_with?('.json') } || 'D:/Downloads/result.json')
WRITE = ARGV.include?('--write')
BACKUP = File.join(ROOT, 'Save', 'WriterSuggestionsBackup_20261208')
DELETE_IDS = %w[SUG-116 SUG-178 SUG-210 SUG-212 SUG-297].freeze
SPLIT_IDS = %w[SUG-024 SUG-025 SUG-052 SUG-053 SUG-056].freeze
FACE_REASON_IDS = %w[SUG-077 SUG-092].freeze

def iv(object, name)
  object.instance_variable_get("@#{name}")
end

def comparable(text)
  text.to_s.gsub("\r\n", "\n").sub(/\A\\bm\[-?\d+\]\s*/i, '')
    .lines.map(&:rstrip).join("\n").strip
end

def compact(text)
  comparable(text).sub(/\A\\cbm\s*/i, '').gsub(/\s+/, '')
end

def frames(list)
  list.each_with_index.filter_map do |command, index|
    next unless iv(command, :code) == 101
    finish = index + 1
    lines = []
    while finish < list.size && iv(list[finish], :code) == 401
      lines << iv(list[finish], :parameters)[0].to_s
      finish += 1
    end
    {index: index, finish: finish, raw: lines.join("\n"),
      show: command, face: iv(command, :parameters)[0].to_s,
      face_index: iv(command, :parameters)[1].to_i}
  end
end

def new_command(code, indent, parameters)
  command = RPG::EventCommand.allocate
  command.instance_variable_set(:@code, code)
  command.instance_variable_set(:@indent, indent)
  command.instance_variable_set(:@parameters, parameters)
  command
end

def visible_length(line)
  line.gsub(/\\(?:[A-Za-z]+\[-?\d+\]|cbm)/i, '').scan(/\X/).size
end

def reflow_overflow(text, limit)
  lines = text.gsub("\r\n", "\n").split("\n", -1).map(&:rstrip)
  lines.pop while lines.last == ''
  index = 0
  while index < lines.size
    while visible_length(lines[index]) > limit
      control = lines[index][/\A\\(?:bm\[-?\d+\]|cbm)\s*/i].to_s
      body = lines[index][control.size..-1]
      words = body.rstrip.split(/\s+/)
      return nil if words.size < 2
      moved = words.pop
      lines[index] = control + words.join(' ')
      if index + 1 < lines.size
        lines[index + 1] = moved + ' ' + lines[index + 1].lstrip
      else
        return nil if lines.size >= 4
        lines << moved
      end
    end
    index += 1
  end
  return nil if lines.size > 4
  lines.join("\n")
end

report = JSON.parse(File.binread(REPORT))
raise 'Unexpected content version' unless report['contentVersion'] == 4
groups = report.fetch('proposals').group_by { |proposal| proposal.fetch('frameId') }
maps = {}
operations = []
pending = []

groups.each do |frame_id, proposals|
  match = /\Am(\d+)-e(\d+)-p(\d+)-c(\d+)\z/.match(frame_id)
  unless match
    pending << [proposals.map { |p| p['id'] }, 'unrecognized frame ID']
    next
  end
  map_id, event_id, page_id, command_id = match.captures.map(&:to_i)
  map = maps[map_id] ||= Marshal.load(File.binread(File.join(ROOT, 'Data',
    'Map%03d.rvdata2' % map_id)))
  event = iv(map, :events)[event_id]
  page = event && iv(event, :pages)[page_id - 1]
  unless page
    pending << [proposals.map { |p| p['id'] }, 'missing event/page']
    next
  end
  list = iv(page, :list)
  all = frames(list)
  baseline = proposals.first.fetch('original')
  expected = baseline.fetch('text')
  direct = all.find do |f|
    f[:index] == command_id - 1 && comparable(f[:raw]) == comparable(expected)
  end
  exact = all.select { |f| comparable(f[:raw]) == comparable(expected) }
  content = all.select { |f| compact(f[:raw]) == compact(expected) }
  frame = direct || (exact.one? ? exact.first : nil) ||
    (content.one? ? content.first : nil)
  unless frame
    pending << [proposals.map { |p| p['id'] }, 'text spans or differs from current Show Text frames']
    next
  end
  current_pop = !!(frame[:raw] =~ /\A\\bm\[-?\d+\]/i)
  expected_face = baseline['face'].to_s.sub(/\.png\z/i, '')
  unless frame[:face] == expected_face &&
      frame[:face_index] == (expected_face.empty? ? 0 : baseline['faceIndex'].to_i)
    pending << [proposals.map { |p| p['id'] }, 'face baseline differs from game']
    next
  end
  ids = proposals.map { |p| p['id'] }
  if (ids & SPLIT_IDS).any?
    pending << [ids, 'requires additional message frames']
    next
  end
  delete = (ids & DELETE_IDS).any?
  texts = proposals.filter_map do |p|
    t = p.fetch('proposed').fetch('text')
    t if t != p.fetch('original').fetch('text')
  end.uniq
  if texts.size > 1
    pending << [ids, 'conflicting text proposals on one frame']
  end
  text = texts.one? ? texts.first : frame[:raw]
  # A reason-only face request is still a real request, even when the
  # web-app's proposed face field accidentally stayed unchanged.
  faces = proposals.filter_map do |p|
    if FACE_REASON_IDS.include?(p['id'])
      ['Wanderer_Normal', 0]
    else
      target = p.fetch('proposed')
      before = p.fetch('original')
      face = target['face'].to_s.sub(/\.png\z/i, '')
      old = before['face'].to_s.sub(/\.png\z/i, '')
      value = [face, face.empty? ? 0 : target['faceIndex'].to_i]
      value if value != [old, old.empty? ? 0 : before['faceIndex'].to_i]
    end
  end.uniq
  if faces.size > 1
    pending << [ids, 'conflicting face proposals on one frame']
    next
  end
  face, face_index = faces.one? ? faces.first : [frame[:face], frame[:face_index]]
  pops = proposals.filter_map do |p|
    before = p.fetch('original')['pop']
    after = p.fetch('proposed')['pop']
    after if after != before
  end.uniq
  if pops.size > 1
    pending << [ids, 'conflicting pop proposals on one frame']
    next
  end
  pop = pops.one? ? pops.first : current_pop
  if ids.include?('SUG-497')
    pop = true
  end
  if !delete && text == frame[:raw] &&
      [face, face_index] == [frame[:face], frame[:face_index]] &&
      pop == current_pop
    pending << [ids, 'no structured game change'] if ids.any? { |id| id == 'SUG-366' }
    next
  end
  unless delete
    control = frame[:raw][/\A\\(?:bm\[-?\d+\]|cbm)\s*/i].to_s
    body = text.sub(/\A\\(?:bm\[-?\d+\]|cbm)\s*/i, '')
    if pop
      anchor = control[/\\bm\[(-?\d+)\]/i, 1]
      anchor = '0' if ids.include?('SUG-385')
      anchor = '5' if ids.include?('SUG-497')
      unless anchor
        pending << [ids, 'new pop needs an event anchor']
        next
      end
      text = "\\bm[#{anchor}] #{body}"
    elsif text =~ /\A\\cbm/i
      # The proposal already clears pop state explicitly.
    elsif !control.empty?
      text = "\\cbm #{body}"
    end
    text = reflow_overflow(text, face.empty? ? 40 : 33)
    unless text
      pending << [ids, 'cannot fit proposed text into four valid lines']
      next
    end
  end
  operations << {ids: ids, map_id: map_id, event_id: event_id,
    page_id: page_id, index: frame[:index], finish: frame[:finish],
    before: frame[:raw], text: text, face: face, face_index: face_index, delete: delete,
    relocated: frame[:index] != command_id - 1}
end

# Several older checklist frames span two current Show Text commands. Apply
# their intent to the current pair, including the supporting frame when a
# proposed second message draws words from the preceding one.
manual_specs = [
  [3, 3, 1, 50, %w[SUG-014],
    "Sau khi kiểm tra lại các tệp hồ sơ tôi\nđã hoàn thành thêm lần nữa,",
    ["tôi quyết định khóa tủ và bàn giao chiếc\nchìa khóa tủ hồ sơ cho đồng chí\nBeta M-34, người đang tập trung\nhết sức gõ phím"]],
  [3, 3, 1, 55, %w[SUG-015],
    "để giải quyết hậu sự lười biếng\ncủa đồng chí Alpha C-61"],
  [3, 15, 1, 5, %w[SUG-021],
    "Mình nhớ vị Matcha Latta\ncủa cô ấy pha quá."],
  [3, 60, 1, 1, %w[SUG-032],
    "Tủ vũ khí của văn phòng. Delta P-97\nkhông những là người bảo dưỡng chúng"],
  [3, 60, 1, 5, %w[SUG-033],
    "mà còn là người cung cấp cho\nvăn phòng nhiều vũ khí độc lạ\nmà anh ấy tự sáng chế."],
  [3, 61, 1, 1, %w[SUG-030],
    "Tủ vũ khí của văn phòng. Delta P-97\nkhông những là người bảo dưỡng chúng"],
  [3, 61, 1, 5, %w[SUG-031],
    "mà còn là người cung cấp cho\nvăn phòng nhiều vũ khí độc lạ\nmà anh ấy tự sáng chế."],
  [3, 25, 2, 1, %w[SUG-024], "Có tin nhắn thoại mới.",
    ["“Iota F-40 đây.\nOmega D-13 đang nghe đúng không?”",
     "“Hãy nhắn lại với cô ấy rằng tôi sẽ đến phụ,\nđừng có mà hủy hẹn với tôi!”"]],
  [3, 25, 2, 6, %w[SUG-025],
    "Khả năng nhìn trước tương lai của Iota\nF-40 đáng sợ thật đấy…",
    ["Sao cô ấy biết tôi đang nghe máy vậy?\nĐành phải báo lại cho Beta M-34 thôi."]],
  [10, 2, 1, 8, %w[SUG-042],
    "Chuyến xe buýt này đang vắng nên\ncòn trống nhiều chỗ."],
  [10, 2, 1, 12, %w[SUG-043],
    "Vì muốn ngắm nhìn phong cảnh\nbên ngoài nên tôi quyết định ngồi\nở hàng ghế cuối, ngay chiếc ghế\ngần cửa sổ."],
  [10, 2, 1, 27, %w[SUG-045],
    "Muốn có tuyết rơi thì phải lên\ncác tỉnh vùng cao, khi ấy sẽ thấy\ntuyết rơi trắng xóa ngợp\ncả bầu trời"],
  [10, 2, 1, 31, %w[SUG-046],
    "phủ một tấm mền trắng lên\ncỏ cây khắp bốn phương trời."],
  [10, 2, 1, 45, %w[SUG-049], "A đúng rồi! Tôi có Sierra mà!!"],
  [10, 2, 1, 49, %w[SUG-050],
    "Tôi có thể đưa ra yêu cầu cho\nSierra điều chỉnh không gian của\ncả văn phòng ngập trong\ntuyết là được!"],
  [10, 2, 1, 52, [],
    "Sau đó là trang trí theo kiểu\ngiáng sinh nhất có thể!"],
  [10, 2, 1, 62, %w[SUG-052],
    '" The choosen one "',
    ['….', "\" The choosen one \"\nAi sẽ là người được chọn đây?"]],
  [10, 2, 1, 66, %w[SUG-053],
    "Leo là người đầu tiên\nmà tôi nghĩ tới.",
    ["Leo Murasami, một ma cà\nrồng 2000 tuổi đến từ chiều không\ngian Luminous."]],
  [10, 2, 1, 81, %w[SUG-056],
    "Tặng cho ông ấy một chiếc khăn\nlen cũng là ý hay.",
    ["Ý định ban đầu của tôi là tặng cho ông ấy một\nthanh Katana mới"]],
  [10, 2, 1, 90, [], "Tiếp đến là Shylvie."],
  [10, 2, 1, 94, %w[SUG-058],
    "Shirogane Shylvie, một pháp sư\ncận chiến dùng khiên sở hữu một\nmái tóc màu xanh dương đậm nhất\nmà tôi từng thấy."],
  [10, 2, 1, 97, %w[SUG-059],
    "Suốt từ lúc thành lập văn phòng\nWanderer đến giờ, Shylvie luôn\nnói về niềm đam mê"],
  [10, 2, 1, 101, %w[SUG-060],
    "và yêu thích của mình dành\ncho những chiếc khiên."],
  [10, 2, 1, 106, %w[SUG-061],
    "Tôi cũng nghĩ rằng mình nên tặng\nkhiên cho Shylvie. Cơ mà, đợt\nsinh nhật vừa rồi tôi cũng đã\ntặng khiên cho Shylvie rồi..."],
  [10, 2, 1, 110, %w[SUG-062],
    "không biết có nên\ntặng thêm không nhỉ?"],
  [10, 2, 1, 142, %w[SUG-066],
    "Hay là mua cho ông ấy một cuốn\nsách pháp thuật nhỉ?"],
  [10, 2, 1, 146, %w[SUG-067],
    "Sách pháp thuật cũng là lựa chọn\nkhông tồi! Vì tôi biết\nchính xác tôi nên mua\ncho Hakase quyển nào rồi!"],
  [38, 1, 1, 230, %w[SUG-385],
    "\\bm[0] Năm nay Kohi và Shylvie cùng\nnhau đứng bếp."],
  [38, 1, 15, 218, %w[SUG-496],
    "\\cbm Trời, muốn nghỉ mà có\nnghỉ được đâu.",
    ["\\cbm Lần nào nghỉ là i xì đúc hôm đấy"]]
]
resolved_no_change = %w[SUG-020 SUG-148 SUG-225 SUG-270 SUG-468]
manual_specs.each do |map_id, event_id, page_id, command_id, ids, text, after|
  map = maps[map_id] ||= Marshal.load(File.binread(File.join(ROOT, 'Data',
    'Map%03d.rvdata2' % map_id)))
  event = iv(map, :events).fetch(event_id)
  page = iv(event, :pages).fetch(page_id - 1)
  frame = frames(iv(page, :list)).find { |f| f[:index] == command_id - 1 }
  raise "Missing manual frame #{[map_id, event_id, page_id, command_id]}" unless frame
  op = operations.find do |candidate|
    [candidate[:map_id], candidate[:event_id], candidate[:page_id], candidate[:index]] ==
      [map_id, event_id, page_id, frame[:index]]
  end
  unless op
    op = {ids: ids, map_id: map_id, event_id: event_id, page_id: page_id,
      index: frame[:index], finish: frame[:finish], before: frame[:raw],
      face: frame[:face], face_index: frame[:face_index], delete: false,
      relocated: false}
    operations << op
  end
  op[:ids] = (op[:ids] + ids).uniq
  op[:text] = reflow_overflow(text, op[:face].empty? ? 40 : 33)
  raise "Manual text overflow #{ids}" unless op[:text]
  op[:after_texts] = Array(after).map do |extra|
    valid = reflow_overflow(extra, op[:face].empty? ? 40 : 33)
    raise "Manual extra text overflow #{ids}" unless valid
    valid
  end
  pending.reject! { |entry| (entry.first & ids).any? && !entry.first.include?('SUG-385') }
end
pending.reject! { |entry| (entry.first & resolved_no_change).any? }

manifest = {
  source: REPORT, content_version: report['contentVersion'],
  total_proposals: report.fetch('proposals').size,
  operations: operations,
  pending: pending, resolved_no_change: resolved_no_change, write: WRITE
}
puts JSON.generate({operations: operations.size,
  proposal_ids_in_operations: operations.sum { |op| op[:ids].size },
  maps: operations.map { |op| op[:map_id] }.uniq.sort,
  pending: pending.size,
  pending_ids: pending.flat_map(&:first).uniq.size})
unless WRITE
  File.binwrite(File.join(ROOT, 'Save', 'writer_suggestions_dry_run.json'),
    JSON.pretty_generate(manifest))
  exit
end

FileUtils.mkdir_p(BACKUP)
operations.group_by { |op| op[:map_id] }.each do |map_id, map_ops|
  source_path = File.join(ROOT, 'Data', 'Map%03d.rvdata2' % map_id)
  backup_path = File.join(BACKUP, File.basename(source_path))
  raise "Backup already exists: #{backup_path}" if File.exist?(backup_path)
  FileUtils.cp(source_path, backup_path)
  map = maps.fetch(map_id)
  map_ops.group_by { |op| [op[:event_id], op[:page_id]] }.each do |(event_id, page_id), page_ops|
    page = iv(iv(map, :events).fetch(event_id), :pages).fetch(page_id - 1)
    list = iv(page, :list)
    page_ops.sort_by { |op| -op[:index] }.each do |op|
      current = frames(list).find { |f| f[:index] == op[:index] }
      raise "Message block shifted unexpectedly #{op[:ids]}" unless current && current[:finish] == op[:finish]
      if op[:delete]
        list.slice!(op[:index]...op[:finish])
        next
      end
      show = list[op[:index]]
      params = iv(show, :parameters).dup
      params[0] = op[:face]
      params[1] = op[:face_index]
      show.instance_variable_set(:@parameters, params)
      indent = iv(show, :indent)
      lines = op[:text].split("\n", -1)
      replacement = [show] + lines.map do |line|
        new_command(401, indent, [line])
      end
      op.fetch(:after_texts, []).each do |extra|
        copy = new_command(101, indent, params.dup)
        replacement << copy
        extra.split("\n", -1).each do |line|
          replacement << new_command(401, indent, [line])
        end
      end
      list[op[:index]...op[:finish]] = replacement
    end
  end
  File.binwrite(source_path, Marshal.dump(map))
end
manifest[:write] = true
File.binwrite(File.join(ROOT, 'Save', 'writer_suggestions_applied.json'),
  JSON.pretty_generate(manifest))
puts 'Applied writer message edits; see Save/writer_suggestions_applied.json'
