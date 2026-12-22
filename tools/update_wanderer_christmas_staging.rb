# frozen_string_literal: true
# One-time, position-preserving update of Map038's Christmas cutscene staging.
require_relative 'apply_approved_script_deviations'
require 'zlib'

module RPG
  class CommonEvent; end
end

def event_command(kind, value)
  c = RPG::EventCommand.allocate
  c.instance_variable_set(:@code, kind)
  c.instance_variable_set(:@indent, 0)
  c.instance_variable_set(:@parameters, [value])
  c
end

def script_call(value)
  event_command(355, value + ' # WCF_CHRISTMAS_STAGING')
end

def command_code(c)
  c.instance_variable_get(:@code)
end

def command_text(c)
  c.instance_variable_get(:@parameters)[0].to_s
end

def list_for(map, page_id)
  map.instance_variable_get(:@events).fetch(1)
     .instance_variable_get(:@pages).fetch(page_id)
     .instance_variable_get(:@list)
end

def before_message(list, snippet, *commands)
  hits = list.each_index.select do |i|
    command_code(list[i]) == 401 && command_text(list[i]).include?(snippet)
  end
  raise "Expected one message #{snippet.inspect}; found #{hits.size}" unless hits.size == 1
  index = hits.first
  index -= 1 while index > 0 && command_code(list[index - 1]) == 401
  index -= 1 if index > 0 && command_code(list[index - 1]) == 101
  list.insert(index, *commands)
end

def before_common_event(list, event_id, *commands)
  hits = list.each_index.select do |i|
    command_code(list[i]) == 117 && list[i].instance_variable_get(:@parameters)[0] == event_id
  end
  raise "Expected one Common Event #{event_id}; found #{hits.size}" unless hits.size == 1
  list.insert(hits.first, *commands)
end

def before_layer(list, kind, *commands)
  hits = list.each_index.select do |i|
    command_code(list[i]) == 355 && command_text(list[i]).include?("wcf_wanderer_layer_scene(:#{kind})")
  end
  raise "Expected one layer scene #{kind}; found #{hits.size}" unless hits.size == 1
  list.insert(hits.first, *commands)
end

def replace_staging_positions(list, x, y)
  command = list.find do |c|
    command_code(c) == 355 && command_text(c).include?('WCF_SNOW_RESCUE_LIVE_STAGE')
  end
  raise 'Snow rescue staging command missing' unless command
  text = command_text(command)
  if [x, y] == [30, 16]
    pairs = { 'shy.moveto(29,17)' => 'shy.moveto(27,19)',
              'kohi.moveto(31,17)' => 'kohi.moveto(33,19)' }
  else
    pairs = { 'shy.moveto(20,35)' => 'shy.moveto(18,37)',
              'kohi.moveto(22,35)' => 'kohi.moveto(24,37)' }
  end
  pairs.each do |old, new_value|
    raise "Missing position #{old}" unless text.include?(old)
    text = text.sub(old, new_value)
  end
  command.instance_variable_set(:@parameters, [text])
  index = list.index { |c| command_code(c) == 355 && command_text(c).include?('wcf_snowman_buried_animate') }
  raise 'Snowman animation missing' unless index
  list.insert(index + 1, script_call("wcf_party_witnesses(#{x}, #{y})"))
end

def remove_old_cg_hide(list, kind)
  scene_index = list.index do |c|
    command_code(c) == 355 && command_text(c).include?("wcf_wanderer_layer_scene(:#{kind})")
  end
  raise "Layer scene #{kind} missing" unless scene_index
  index = (0...scene_index).reverse_each.find do |i|
    command_code(list[i]) == 355 && command_text(list[i]).include?('WCFFramedCG.hide')
  end
  raise 'Old CG hide missing' unless index
  list.delete_at(index)
end

root = File.expand_path('..', __dir__)
map_path = File.join(root, 'Data/Map038.rvdata2')
common_path = File.join(root, 'Data/CommonEvents.rvdata2')
scripts_path = File.join(root, 'Data/Scripts.rvdata2')
map = Marshal.load(File.binread(map_path))
commons = Marshal.load(File.binread(common_path))
scripts = Marshal.load(File.binread(scripts_path))
original_positions = map.instance_variable_get(:@events).transform_values do |e|
  [e.instance_variable_get(:@x), e.instance_variable_get(:@y)]
end

# Common Event 22 prepares the existing office; only its visible entry changes.
entry = commons.fetch(22).instance_variable_get(:@list)
spawn = entry.find { |c| command_code(c) == 355 && command_text(c).include?('$game_player.moveto(22,34)') }
raise 'CE22 spawn missing' unless spawn
spawn.instance_variable_set(:@parameters, [command_text(spawn).sub('moveto(22,34)', 'moveto(9,37)')])
camera = entry.find { |c| command_code(c) == 355 && command_text(c).include?('ms_pro_cam_center_at(22,31,1)') }
raise 'CE22 camera missing' unless camera
camera.instance_variable_set(:@parameters, [command_text(camera).sub('center_at(22,31,1)', 'center_at(9,37,1)')])
entry.insert(-2, script_call('ms_pro_cam_ignore_player(false); ms_pro_cam_focus_on(-1); wcf_party_walk(-1, [[20,37],[20,33]], 4)'))

# Pages 0 and 14 share the quiet office, Sierra transformation and snow rescue.
[0, 14].each do |page_id|
  list = list_for(map, page_id)
  before_common_event(list, 23, script_call('wcf_party_meeting_run'))
  before_message(list, 'Tôi bước ra ngoài kiểm tra', script_call('wcf_party_snow_exit(21,34)'))
  replace_staging_positions(list, 21, 34)
  before_message(list, 'mà lại lấy điện thoại ra',
                 script_call('WCFFramedCG.hide; wcf_party_photo_start'))
  before_message(list, 'Có chuyện gì vậy?', script_call('wcf_party_guests_enter(21,34)'))
  before_message(list, 'Hakase ôm bụng cười',
                 script_call('wcf_party_guest_laugh(6,1); wcf_party_guest_laugh(5,1); 18.times { Fiber.yield }; wcf_party_guest_laugh(6,2)'))
  before_message(list, 'Leo quay mặt',
                 script_call('16.times { Fiber.yield }; wcf_party_guest_laugh(5,2)'))
  before_message(list, 'Cả bọn cùng hợp sức', script_call('wcf_party_photo_finish'))
  remove_old_cg_hide(list, :snowmeet)
end

# Route asking Leo: Shylvie carries fruit before Sierra; the guests arrive
# after the photo and rescue, as the authored narration says.
leo = list_for(map, 11)
fruit = leo.find { |c| command_code(c) == 355 && command_text(c).include?("shy.moveto(21,33)") }
raise 'Leo-route fruit staging missing' unless fruit
fruit.instance_variable_set(:@parameters, ['wcf_party_fruit_greeting # WCF_CHRISTMAS_STAGING'])
before_common_event(leo, 23, script_call('wcf_party_fruit_exit; wcf_party_meeting_run'))
before_message(leo, 'Kohi, Shylvie! Mọi người-', script_call('wcf_party_snow_exit(21,34)'))
replace_staging_positions(leo, 21, 34)
before_message(leo, 'mà lại lấy điện thoại ra',
               script_call('WCFFramedCG.hide; wcf_party_photo_start'))
before_message(leo, 'Kohi hợp sức cùng Shylvie', script_call('wcf_party_photo_finish'))
remove_old_cg_hide(leo, :snowmeet)
before_message(leo, 'Ngay khi họ vừa cứu tôi',
               script_call('wcf_party_post_rescue_reveal(21,34); wcf_party_guests_enter(21,34)'))
before_message(leo, 'Hakase ôm bụng cười',
               script_call('wcf_party_guest_laugh(6,1); wcf_party_guest_laugh(5,1); 18.times { Fiber.yield }; wcf_party_guest_laugh(6,2)'))
before_message(leo, 'Leo cố nhịn cười',
               script_call('16.times { Fiber.yield }; wcf_party_guest_laugh(5,2)'))
before_message(leo, 'Mọi người cùng nhau dọn dẹp', script_call('wcf_party_guests_reset'))

# Noodle route has no meeting-room transformation. Its kitchen snow accident
# is kept intact; only witnesses and post-rescue guests become visible action.
noodle = list_for(map, 2)
replace_staging_positions(noodle, 30, 16)
before_message(noodle, 'Kohi và Shylvie kéo tôi ra',
               script_call('wcf_party_post_rescue_reveal(30,16); wcf_party_guests_enter(30,16); wcf_party_guest_laugh(6,1); wcf_party_guest_laugh(5,1); 18.times { Fiber.yield }; wcf_party_guest_laugh(6,2); 12.times { Fiber.yield }; wcf_party_guest_laugh(5,2)'))
before_layer(noodle, :snowkitchen, script_call('wcf_party_guests_reset'))

current_positions = map.instance_variable_get(:@events).transform_values do |e|
  [e.instance_variable_get(:@x), e.instance_variable_get(:@y)]
end
raise 'Map038 event coordinates changed' unless original_positions == current_positions

script_source = File.binread(File.join(root, 'Scripts/WCF Snowball Rhythm.rb'))
script_index = scripts.index { |entry| entry[1] == 'WCF Snowball Rhythm' }
raise 'Runtime script slot missing' unless script_index
scripts[script_index][2] = Zlib::Deflate.deflate(script_source)

# Marshal objects are prepared in memory before the three project files are
# touched, so a missing dialogue anchor cannot leave a half-edited map.
File.binwrite(map_path, Marshal.dump(map))
File.binwrite(common_path, Marshal.dump(commons))
File.binwrite(scripts_path, Marshal.dump(scripts))
puts "Updated Map038 E001 pages 0,2,11,14; Common Event 22; script slot #{script_index}."
