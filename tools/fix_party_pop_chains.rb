# encoding: UTF-8
# Keep each narration/speech run on one Pop Message anchor across all frames.
require_relative 'build_transform_animation'

path = File.expand_path('../Data/Map038.rvdata2', __dir__)
map = Marshal.load(File.binread(path))
event = map.instance_variable_get(:@events).fetch(1)

def frames(page)
  list = page.instance_variable_get(:@list)
  list.each_with_index.filter_map do |entry, index|
    next unless entry.instance_variable_get(:@code) == 101
    cursor = index + 1
    lines = []
    while cursor < list.size && list[cursor].instance_variable_get(:@code) == 401
      lines << list[cursor].instance_variable_get(:@parameters)[0].to_s
      cursor += 1
    end
    {index: index, lines: lines, face: entry.instance_variable_get(:@parameters)[0]}
  end
end

def set_pop_run(page, first_phrase, last_phrase, expected_frames, anchor, face_check)
  found = frames(page)
  start = found.index { |frame| frame[:lines].join(' ').include?(first_phrase) }
  finish = found.index { |frame| frame[:lines].join(' ').include?(last_phrase) }
  raise "Missing or reversed Pop run: #{first_phrase}" unless start && finish && finish >= start
  run = found[start..finish]
  raise "Unexpected frame count: #{first_phrase}, #{run.size}" unless run.size == expected_frames
  run.each do |frame|
    raise "Wrong speaker in #{first_phrase}" unless face_check.call(frame[:face])
    first_line = frame[:lines].first
    raise "No control prefix in #{first_phrase}" unless first_line =~ /\A\\(?:cbm|bm\[\d+\])/i
    replacement = first_line.sub(/\A\\(?:cbm|bm\[\d+\])/i, "\\bm[#{anchor}]")
    page.instance_variable_get(:@list)[frame[:index] + 1]
      .instance_variable_get(:@parameters)[0] = replacement
  end
  run.size
end

pages = event.instance_variable_get(:@pages)
count = 0
count += set_pop_run(pages.fetch(0), 'Năm nay Kohi và Shylvie',
  'Bàn tiệc giáng sinh', 5, 0, ->(face) { face.to_s.empty? })
count += set_pop_run(pages.fetch(11), 'Bàn tiệc giáng sinh',
  'cùng bánh khúc gỗ', 4, 0, ->(face) { face.to_s.empty? })
count += set_pop_run(pages.fetch(14), 'Năm nay Kohi và Shylvie',
  'Bàn tiệc giáng sinh', 5, 0, ->(face) {
    face.to_s.empty? || face == 'HaiQuy_Giangsinh_Emote'
  })
count += set_pop_run(pages.fetch(14), 'Trời, muốn nghỉ',
  'Đi khắc phục mệt', 4, 5, ->(face) { face == 'Leo_Giangsinh_Emote' })

File.binwrite(path, Marshal.dump(map))
puts "POP_CHAINS_UPDATED|frames=#{count}|map=38|event=1|pages=1,12,15"
