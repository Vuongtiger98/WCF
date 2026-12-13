# frozen_string_literal: true

# Surgical follow-up: update CE23/24 only. Map038 event pages and all
# user-authored event positions remain untouched.
require "fileutils"

module RPG
  class CommonEvent; end
  class EventCommand; end
  class MoveRoute; end
  class MoveCommand; end
  class AudioFile; end
  class BGM; end
  class BGS; end
  class ME; end
  class SE; end
end

def code_of(entry)
  entry.instance_variable_get(:@code)
end

def params_of(entry)
  entry.instance_variable_get(:@parameters)
end

def script(text)
  command = RPG::EventCommand.allocate
  command.instance_variable_set(:@code, 355)
  command.instance_variable_set(:@indent, 0)
  command.instance_variable_set(:@parameters, [text])
  command
end

def move_command(code)
  movement = RPG::MoveCommand.allocate
  movement.instance_variable_set(:@code, code)
  movement.instance_variable_set(:@parameters, [])
  movement
end

def player_route
  route = RPG::MoveRoute.allocate
  route.instance_variable_set(:@repeat, false)
  route.instance_variable_set(:@skippable, false)
  route.instance_variable_set(:@wait, true)
  # Door (17,5) -> left of the central machine -> console (17,14).
  steps = [1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 1, 3, 3, 3, 19]
  route.instance_variable_set(:@list, steps.map { |code| move_command(code) } + [move_command(0)])
  route
end

def replace_script(list, marker, replacement)
  matches = list.each_index.select do |index|
    code_of(list[index]) == 355 && params_of(list[index])[0].include?(marker)
  end
  raise "Expected one script with #{marker.inspect}, got #{matches.length}" unless matches.length == 1
  list[matches[0]] = script(replacement)
  matches[0]
end

path = "Data/CommonEvents.rvdata2"
events = Marshal.load(File.binread(path))
room = events.fetch(23).instance_variable_get(:@list)
transform = events.fetch(24).instance_variable_get(:@list)
raise "CE23 already changed" if room.any? { |entry| code_of(entry) == 205 }

replace_script(room, "change_parallax('Meeting_Room_Base'", "$game_map.change_parallax('Meeting_Room_Base',false,false,0,0); del_layer(38,0); layer(38,0,['Meeting_Room_Top',0,0,255,200,0,0,0]); refresh_layers")
replace_script(room, "$game_player.moveto(17,14)", "$game_player.moveto(17,5); $game_player.set_graphic('!$HaiQuy_GiangSinh',0); $game_player.set_direction(2); $game_player.transparent=false; $game_temp.instance_variable_set(:@wcf_snow_walk_state,[$game_player.instance_variable_get(:@through),$game_player.instance_variable_get(:@move_speed)]); $game_player.instance_variable_set(:@through,true); $game_player.instance_variable_set(:@move_speed,4)")
replace_script(room, "map_effects.set_zoom(125,0,false)", "map_effects.set_zoom(115,0,false); ms_pro_cam_center_at(17,10,1)")
wait_index = room.each_index.find { |index| code_of(room[index]) == 230 && params_of(room[index]) == [24] }
raise "Missing room reveal wait" unless wait_index
route_command = RPG::EventCommand.allocate
route_command.instance_variable_set(:@code, 205)
route_command.instance_variable_set(:@indent, 0)
route_command.instance_variable_set(:@parameters, [-1, player_route])
room.insert(wait_index + 1, route_command,
  script("state=$game_temp.instance_variable_get(:@wcf_snow_walk_state); $game_player.instance_variable_set(:@through,state[0]); $game_player.instance_variable_set(:@move_speed,state[1]); $game_temp.instance_variable_set(:@wcf_snow_walk_state,nil); map_effects.set_zoom(125,20,false); ms_pro_cam_center_at(17,14,20); ms_pro_cam_wait_for_scrolling"))
replace_script(transform, "layer(38,0,['Map_Wanderer_Office_GiangSinh_Top'", "del_layer(38,0); layer(38,0,['Map_Wanderer_Office_GiangSinh_Top',0,0,255,200,0,0,0]); refresh_layers; $game_player.transparent=true")

raise "Missing meeting room top art" unless File.file?("Graphics/Layers/Meeting_Room_Top.png")
backup = "tools/recovery/sierra_meeting_room_entry_20261214/CommonEvents.rvdata2"
FileUtils.mkdir_p(File.dirname(backup))
FileUtils.cp(path, backup)
File.binwrite(path, Marshal.dump(events))
puts "SIERRA_MEETING_ROOM|top=Meeting_Room_Top|walk=(17,5)->(17,14)|ce=23,24"
