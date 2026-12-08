# encoding: UTF-8
# Center the hidden HQ speaker while the screen is black, before each Pop run.
require_relative 'build_transform_animation'

path = File.expand_path('../Data/Map038.rvdata2', __dir__)
map = Marshal.load(File.binread(path))
event = map.instance_variable_get(:@events).fetch(1)
script = 'ms_pro_cam_focus_on(-1); $game_map.ms_ecam_center($game_player.real_x,$game_player.real_y,true) # WCF_PARTY_POP_CENTER_HQ'
markers = {
  0 => ['Năm nay Kohi và Shylvie', 'Bàn tiệc giáng sinh'],
  11 => ['Bàn tiệc giáng sinh'],
  14 => ['Năm nay Kohi và Shylvie', 'Bàn tiệc giáng sinh']
}
changes = 0
markers.each do |page_index, phrases|
  page = event.instance_variable_get(:@pages).fetch(page_index)
  list = page.instance_variable_get(:@list)
  indices = phrases.map do |phrase|
    matches = list.each_with_index.select do |command, index|
      next false unless command.instance_variable_get(:@code) == 101
      next_command = list[index + 1]
      next false unless next_command && next_command.instance_variable_get(:@code) == 401
      next_command.instance_variable_get(:@parameters)[0].to_s.include?(phrase)
    end
    raise "Expected one #{phrase} in page #{page_index + 1}" unless matches.size == 1
    matches.first[1]
  end
  indices.sort.reverse_each do |index|
    previous = list[index - 1]
    next if previous && previous.instance_variable_get(:@code) == 355 &&
      previous.instance_variable_get(:@parameters)[0].to_s.include?('WCF_PARTY_POP_CENTER_HQ')
    entry = RPG::EventCommand.allocate
    entry.instance_variable_set(:@code, 355)
    entry.instance_variable_set(:@indent, list[index].instance_variable_get(:@indent))
    entry.instance_variable_set(:@parameters, [script])
    list.insert(index, entry)
    changes += 1
  end
end
File.binwrite(path, Marshal.dump(map)) if changes > 0
puts "PARTY_HQ_CAMERA_CENTER|inserted=#{changes}|pages=1,12,15"
