# frozen_string_literal: true
# Preserve authored event positions and map tiles. Only the noodle kitchen
# page graphic and the rescue staging/command order are changed.
require_relative 'apply_approved_script_deviations'
require 'zlib'

def rescue_command(code, *parameters)
  value = RPG::EventCommand.allocate
  value.instance_variable_set(:@code, code)
  value.instance_variable_set(:@indent, 0)
  value.instance_variable_set(:@parameters, parameters)
  value
end

def rescue_script(text)
  rescue_command(355, text)
end

def rescue_text(command)
  command.instance_variable_get(:@parameters)[0].to_s
end

root = File.expand_path('..', __dir__)
paths = [14, 38].to_h do |id|
  [id, File.join(root, 'Data', format('Map%03d.rvdata2', id))]
end
maps = paths.transform_values { |path| Marshal.load(File.binread(path)) }
before = maps.transform_values do |map|
  events = map.instance_variable_get(:@events)
  [Marshal.dump(map.instance_variable_get(:@data)),
   events.transform_values { |event| [event.instance_variable_get(:@x), event.instance_variable_get(:@y)] },
   events.transform_values { |event| event.instance_variable_get(:@pages).length }]
end

kitchen_page = maps[14].instance_variable_get(:@events).fetch(25)
                    .instance_variable_get(:@pages).fetch(0)
kitchen_graphic = kitchen_page.instance_variable_get(:@graphic)
raise 'Unexpected noodle cook sprite' unless
  kitchen_graphic.instance_variable_get(:@character_name) == '!$HaiQuy_GiangSinh'
kitchen_graphic.instance_variable_set(:@character_name, '')

office = maps[38].instance_variable_get(:@events).fetch(1)
office.instance_variable_get(:@pages).each_with_index do |page, page_id|
  next unless [0, 2, 11, 14].include?(page_id)
  list = page.instance_variable_get(:@list)
  stage = list.find { |command| command.instance_variable_get(:@code) == 355 &&
    rescue_text(command).include?('# WCF_SNOW_RESCUE_LIVE_STAGE') }
  raise "Missing Map038 rescue stage page #{page_id}" unless stage
  text = rescue_text(stage)
  pairs = if page_id == 2
    { 'shy.moveto(27,19)' => 'shy.moveto(25,24)',
      'kohi.moveto(33,19)' => 'kohi.moveto(35,24)' }
  else
    { 'shy.moveto(18,37)' => 'shy.moveto(9,37)',
      'kohi.moveto(24,37)' => 'kohi.moveto(32,37)' }
  end
  pairs.each do |old, replacement|
    raise "Unexpected Map038 page #{page_id} stage #{old}" unless text.include?(old)
    text = text.sub(old, replacement)
  end
  stage.instance_variable_set(:@parameters, [text])
end

noodle = office.instance_variable_get(:@pages).fetch(2).instance_variable_get(:@list)
scene = noodle.find { |command| command.instance_variable_get(:@code) == 355 &&
  rescue_text(command).include?('wcf_party_post_rescue_reveal(30,16)') }
raise 'Noodle guest sequence missing' unless scene
scene_text = rescue_text(scene)
raise 'Unexpected guest sequence' unless scene_text.start_with?(
  'wcf_party_post_rescue_reveal(30,16); wcf_party_guests_enter(30,16);')
scene.instance_variable_set(:@parameters, [scene_text.sub(
  'wcf_party_post_rescue_reveal(30,16); ', '')])
arrival = noodle.index(scene)
message = noodle[arrival + 1, 4]
raise 'Unexpected noodle narration' unless message.map { |command|
  command.instance_variable_get(:@code) } == [101, 401, 401, 401] &&
  rescue_text(message[1]).include?('Kohi và Shylvie kéo tôi ra.') &&
  rescue_text(message[2]).include?('Leo và Hakase vừa về tới nơi')
message[1].instance_variable_set(:@parameters,
  ['\\cbm Leo và Hakase vừa về tới nơi,'])
message[2].instance_variable_set(:@parameters,
  ['thấy tôi mắc kẹt trong tuyết'])
message[3].instance_variable_set(:@parameters,
  ['cũng không nhịn được cười.'])
noodle.insert(arrival + 5,
  rescue_script('wcf_party_post_rescue_reveal(30,16) # WCF_NOODLE_RESCUE_AFTER_GUEST_ARRIVAL'),
  rescue_command(101, '', 0, 0, 2),
  rescue_command(401, '\\cbm Kohi và Shylvie kéo tôi ra.'))

maps.each do |id, map|
  events = map.instance_variable_get(:@events)
  after = [Marshal.dump(map.instance_variable_get(:@data)),
    events.transform_values { |event| [event.instance_variable_get(:@x), event.instance_variable_get(:@y)] },
    events.transform_values { |event| event.instance_variable_get(:@pages).length }]
  raise "Map#{id} authored geometry changed" unless after == before[id]
end

script_path = File.join(root, 'Scripts/WCF Snowball Rhythm.rb')
scripts_path = File.join(root, 'Data/Scripts.rvdata2')
scripts = Marshal.load(File.binread(scripts_path))
slot = scripts.find { |entry| entry[1] == 'WCF Snowball Rhythm' }
raise 'Snowball Rhythm slot missing' unless slot
slot[2] = Zlib::Deflate.deflate(File.binread(script_path))
maps.each { |id, map| File.binwrite(paths.fetch(id), Marshal.dump(map)) }
File.binwrite(scripts_path, Marshal.dump(scripts))
puts 'Updated Map014 kitchen sprite, Map038 witness staging and noodle rescue order, runtime script slot.'
