# frozen_string_literal: true

# Event-only update for Sierra's office door face and the four Map038 routes
# that show Sierra turning Wanderer Office into its snowy Christmas version.
# It preserves every authored map tile and event coordinate.
require "fileutils"
require "digest"

module RPG
  class Map; end
  class Event; end
  class Event::Page; end
  class Event::Page::Condition; end
  class Event::Page::Graphic; end
  class EventCommand; end
  class MoveRoute; end
  class MoveCommand; end
  class AudioFile; end
  class BGM; end
  class BGS; end
  class ME; end
  class SE; end
  class CommonEvent; end
end

class Table
  def self._load(data)
    obj = allocate
    obj.instance_variable_set(:@raw, data)
    obj
  end

  def _dump(_depth = -1)
    @raw
  end
end

def command(code, parameters = [], indent = 0)
  obj = RPG::EventCommand.allocate
  obj.instance_variable_set(:@code, code)
  obj.instance_variable_set(:@indent, indent)
  obj.instance_variable_set(:@parameters, parameters)
  obj
end

def code_of(obj)
  obj.instance_variable_get(:@code)
end

def params_of(obj)
  obj.instance_variable_get(:@parameters)
end

def script(text)
  command(355, [text])
end

def move_command(code)
  movement = RPG::MoveCommand.allocate
  movement.instance_variable_set(:@code, code)
  movement.instance_variable_set(:@parameters, [])
  movement
end

def move_route(codes)
  route = RPG::MoveRoute.allocate
  route.instance_variable_set(:@repeat, false)
  route.instance_variable_set(:@skippable, false)
  route.instance_variable_set(:@wait, true)
  route.instance_variable_set(:@list, codes.map { |code| move_command(code) } + [move_command(0)])
  route
end

def common_event(id, name, commands)
  obj = RPG::CommonEvent.allocate
  obj.instance_variable_set(:@id, id)
  obj.instance_variable_set(:@name, name)
  obj.instance_variable_set(:@trigger, 0)
  obj.instance_variable_set(:@switch_id, 1)
  obj.instance_variable_set(:@list, commands + [command(0)])
  obj
end

def insert_call_before_first_text(list, ce_id)
  index = list.index { |entry| code_of(entry) == 101 }
  raise "No opening dialogue" unless index
  list.insert(index, command(117, [ce_id]))
end

def after_text_block(list, text)
  index = list.index do |entry|
    code_of(entry) == 401 && params_of(entry)[0].to_s.include?(text)
  end
  raise "Missing dialogue anchor: #{text}" unless index
  index += 1 while index < list.length && code_of(list[index]) == 401
  index
end

def insert_call_before_dialogue(list, text, ce_id)
  index = list.index do |entry|
    code_of(entry) == 401 && params_of(entry)[0].to_s.include?(text)
  end
  raise "Missing dialogue anchor: #{text}" unless index
  index -= 1 until index.zero? || code_of(list[index]) == 101
  raise "Missing Show Text header: #{text}" unless code_of(list[index]) == 101
  list.insert(index, command(117, [ce_id]))
end

def remove_early_christmas_layer(list)
  index = list.each_index.find do |i|
    i < 7 && code_of(list[i]) == 355 &&
      params_of(list[i])[0].to_s.include?("Map_Wanderer_Office_GiangSinh_Top")
  end
  raise "Missing early Christmas top layer" unless index
  raise "Unexpected layer continuation" unless code_of(list[index + 1]) == 655 &&
    params_of(list[index + 1])[0].to_s.include?("refresh_layers")
  list.slice!(index, 2)
end

common_path = "Data/CommonEvents.rvdata2"
office_path = "Data/Map013.rvdata2"
party_path = "Data/Map038.rvdata2"
common_events = Marshal.load(File.binread(common_path))
office = Marshal.load(File.binread(office_path))
party = Marshal.load(File.binread(party_path))
raise "Common Event IDs are occupied" unless common_events.length == 22 &&
  [22, 23, 24].all? { |id| common_events[id].nil? }

office_events = office.instance_variable_get(:@events)
party_events = party.instance_variable_get(:@events)
office_positions = office_events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
party_positions = party_events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
office_tiles = Digest::SHA256.hexdigest(Marshal.dump(office.instance_variable_get(:@data)))
party_tiles = Digest::SHA256.hexdigest(Marshal.dump(party.instance_variable_get(:@data)))
original_common = common_events.each_with_index.filter_map do |event, id|
  [id, Digest::SHA256.hexdigest(Marshal.dump(event))] if event
end.to_h

# Sierra is the automated office voice in the door authentication events.
face_changes = 0
[67, 68, 69, 70, 71, 80].each do |id|
  event = office_events.fetch(id)
  event.instance_variable_get(:@pages).each do |page|
    page.instance_variable_get(:@list).each do |entry|
      next unless code_of(entry) == 101 && params_of(entry)[0] == "Face1" &&
        params_of(entry)[1] == 2
      params_of(entry)[0] = "Wanderer_Normal"
      params_of(entry)[1] = 0
      face_changes += 1
    end
  end
end
raise "Unexpected number of Sierra face commands: #{face_changes}" unless face_changes == 11

# CE22: show the ordinary office before Sierra changes it. The Christmas map
# shares its 45x43 layout with Map013, so the ordinary parallax/top layer can
# be shown here without touching the player's authored map geometry.
common_events[22] = common_event(22, "SCN — Office before Sierra snow", [
  script("$game_map.screen.clear_fade; $game_map.change_parallax('Map_Wanderer_Office_base',false,false,0,0)"),
  script("layer(38,0,['Map_Wanderer_Office_top',0,0,255,200,0,0,0]); refresh_layers"),
  script("$game_player.moveto(22,34); $game_player.set_graphic('!$HaiQuy_GiangSinh',0); $game_player.set_direction(8); $game_player.transparent=false"),
  script("old={}; $game_map.events.each{|id,e| old[id]=e.transparent; e.transparent=true}; $game_temp.instance_variable_set(:@wcf_snow_hidden,old)"),
  script("map_effects.clear; map_effects.active=true; map_effects.set_zoom(110,0,false); ms_pro_cam_ignore_player(true); ms_pro_cam_center_at(22,31,1)"),
  script("$game_map.shadows.set_color(0,0,0); $game_map.shadows.show; $game_map.shadows.set_opacity(0,30)"),
  command(230, [30])
])

# CE23: leave the ordinary office and show Hải Quỳ at Sierra's console in the
# meeting room. The blackout is limited to this brief location change.
common_events[23] = common_event(23, "SCN — Hải Quỳ at Sierra console", [
  script("ms_pro_cam_center_at(17,20,28); ms_pro_cam_wait_for_scrolling"),
  script("$game_map.shadows.set_opacity(255,14)"),
  command(230, [14]),
  script("$game_map.change_parallax('Meeting_Room_Base',false,false,0,0); del_layer(38,0); layer(38,0,['Meeting_Room_Top',0,0,255,200,0,0,0]); refresh_layers"),
  script("unless $game_temp.instance_variable_get(:@wcf_snow_hidden); old={}; $game_map.events.each{|id,e| old[id]=e.transparent; e.transparent=true}; $game_temp.instance_variable_set(:@wcf_snow_hidden,old); end"),
  script("(2..6).each{|id| e=$game_map.events[id]; e.transparent=true if e}"),
  script("$game_player.moveto(17,5); $game_player.set_graphic('!$HaiQuy_GiangSinh',0); $game_player.set_direction(2); $game_player.transparent=false; $game_temp.instance_variable_set(:@wcf_snow_walk_state,[$game_player.instance_variable_get(:@through),$game_player.instance_variable_get(:@move_speed)]); $game_player.instance_variable_set(:@through,true); $game_player.instance_variable_set(:@move_speed,4)"),
  script("map_effects.set_zoom(115,0,false); ms_pro_cam_center_at(17,10,1)"),
  script("$game_map.shadows.set_opacity(0,24)"),
  command(230, [24]),
  command(205, [-1, move_route([1,1,2,2,2,1,1,1,1,1,1,1,3,3,3,19])]),
  script("state=$game_temp.instance_variable_get(:@wcf_snow_walk_state); $game_player.instance_variable_set(:@through,state[0]); $game_player.instance_variable_set(:@move_speed,state[1]); $game_temp.instance_variable_set(:@wcf_snow_walk_state,nil); map_effects.set_zoom(125,20,false); ms_pro_cam_center_at(17,14,20); ms_pro_cam_wait_for_scrolling"),
  script("$game_map.screen.start_flash(Color.new(120,190,255,85),20)")
])

# CE24: Sierra's magic takes effect, then the camera tours the snowy office.
# Hide the player only after the white flash while moving the backdrop; the
# later authored rescue staging remains responsible for its own sprites.
common_events[24] = common_event(24, "SCN — Sierra transforms Wanderer Office", [
  script("$game_map.screen.start_shake(5,7,40); $game_map.screen.start_flash(Color.new(160,220,255,175),28)"),
  command(230, [12]),
  script("$game_map.screen.start_flash(Color.new(255,255,255,255),24)"),
  script("$game_map.change_parallax('Map_Wanderer_Office_GiangSinh_Base',false,false,0,0)"),
  script("del_layer(38,0); layer(38,0,['Map_Wanderer_Office_GiangSinh_Top',0,0,255,200,0,0,0]); refresh_layers; $game_player.transparent=true"),
  script("old=$game_temp.instance_variable_get(:@wcf_snow_hidden)||{}; old.each{|id,was| e=$game_map.events[id]; e.transparent=was if e && !(2..6).include?(id)}; $game_temp.instance_variable_set(:@wcf_snow_hidden,nil)"),
  script("map_effects.set_zoom(108,24,false); ms_pro_cam_center_at(14,21,1)"),
  command(230, [24]),
  script("ms_pro_cam_center_at(31,18,72); ms_pro_cam_wait_for_scrolling"),
  script("ms_pro_cam_center_at(28,31,65); ms_pro_cam_wait_for_scrolling"),
  script("ms_pro_cam_center_at(14,21,62); ms_pro_cam_wait_for_scrolling"),
  script("map_effects.set_zoom(100,20,false); $game_map.screen.start_shake(0,0,1)"),
  command(230, [20])
])

pages = party_events.fetch(1).instance_variable_get(:@pages)
raise "Unexpected party page count" unless pages.length >= 15

# Four routes actually describe Sierra creating snow. Book routes arrive
# after that transformation in the authored story and remain untouched.
[0, 2, 11, 14].each { |page_id| remove_early_christmas_layer(pages[page_id].instance_variable_get(:@list)) }

base = pages[0].instance_variable_get(:@list)
insert_call_before_first_text(base, 22)
base.insert(after_text_block(base, "Tôi đạp cửa bước vào"), command(117, [23]))
insert_call_before_dialogue(base, "Ồ, không gian thực sự bị méo", 24)

noodle = pages[2].instance_variable_get(:@list)
insert_call_before_first_text(noodle, 23)
noodle.insert(after_text_block(noodle, "Sierra phủ tuyết lên cả văn"), command(117, [24]))

leo = pages[11].instance_variable_get(:@list)
insert_call_before_first_text(leo, 22)
leo_intro = leo.index { |entry| code_of(entry) == 117 && params_of(entry) == [22] }
leo.insert(leo_intro + 1, script("shy=$game_map.events[3]; shy.moveto(21,33); shy.set_graphic('$Shylvie_giangsinh',0); shy.set_direction(6); shy.transparent=false"))
leo.insert(after_text_block(leo, "Tôi lao nhanh vào phòng họp"), command(117, [23]))
leo.insert(after_text_block(leo, "AI của Atlantis xịn đến mức nào!"), command(117, [24]))

shylvie = pages[14].instance_variable_get(:@list)
insert_call_before_first_text(shylvie, 22)
shylvie.insert(after_text_block(shylvie, "Tôi đạp cửa bước vào"), command(117, [23]))
insert_call_before_dialogue(shylvie, "Ồ, không gian thực sự bị méo", 24)

# Preserve the two authored maps and all pre-existing common events.
raise "Map013 tiles changed" unless office_tiles ==
  Digest::SHA256.hexdigest(Marshal.dump(office.instance_variable_get(:@data)))
raise "Map038 tiles changed" unless party_tiles ==
  Digest::SHA256.hexdigest(Marshal.dump(party.instance_variable_get(:@data)))
current_office_positions = office_events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
current_party_positions = party_events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
raise "Map013 coordinates changed" unless office_positions == current_office_positions
raise "Map038 coordinates changed" unless party_positions == current_party_positions
original_common.each do |id, hash|
  raise "Existing CE#{id} changed" unless hash ==
    Digest::SHA256.hexdigest(Marshal.dump(common_events[id]))
end

backup_dir = "tools/recovery/sierra_snow_20261214"
FileUtils.mkdir_p(backup_dir)
[common_path, office_path, party_path].each do |path|
  FileUtils.cp(path, File.join(backup_dir, File.basename(path)))
end
File.binwrite(common_path, Marshal.dump(common_events))
File.binwrite(office_path, Marshal.dump(office))
File.binwrite(party_path, Marshal.dump(party))
puts "SIERRA_SNOW|faces=#{face_changes}|common_events=22,23,24|party_pages=0,2,11,14|map_positions_unchanged=true|tiles_unchanged=true"
