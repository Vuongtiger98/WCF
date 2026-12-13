# frozen_string_literal: true

# Adds the seven artist-provided coding frames to the Sierra console scene.
# Only CE25 and Map038 E001's three coding branches are modified.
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

def command(code, parameters = [])
  obj = RPG::EventCommand.allocate
  obj.instance_variable_set(:@code, code)
  obj.instance_variable_set(:@indent, 0)
  obj.instance_variable_set(:@parameters, parameters)
  obj
end

def script(text)
  RubyVM::InstructionSequence.compile(text)
  command(355, [text])
end

def code_of(entry)
  entry.instance_variable_get(:@code)
end

def params_of(entry)
  entry.instance_variable_get(:@parameters)
end

def after_text_block(list, text)
  indices = list.each_index.select do |index|
    code_of(list[index]) == 401 && params_of(list[index])[0].to_s.include?(text)
  end
  raise "Expected one dialogue anchor #{text.inspect}: #{indices.inspect}" unless indices.length == 1
  index = indices[0] + 1
  index += 1 while index < list.length && code_of(list[index]) == 401
  index
end

def add_coding_call(page, anchor)
  list = page.instance_variable_get(:@list)
  index = after_text_block(list, anchor)
  raise "CE25 already present" if list.any? { |entry| code_of(entry) == 117 && params_of(entry) == [25] }
  list.insert(index, command(117, [25]))
end

(1..7).each do |frame|
  raise "Missing coding frame #{frame}" unless File.file?("Graphics/Layers/Wanderer_Coding_#{frame}.png")
end

common_path = "Data/CommonEvents.rvdata2"
map_path = "Data/Map038.rvdata2"
events = Marshal.load(File.binread(common_path))
map = Marshal.load(File.binread(map_path))
raise "CE25 already occupied" unless events.length == 25 && events[25].nil?

positions = map.instance_variable_get(:@events).transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
tiles = Digest::SHA256.hexdigest(Marshal.dump(map.instance_variable_get(:@data)))

sequence = [
  script("map_effects.set_zoom(170,18,false); ms_pro_cam_center_at(17,12,18); ms_pro_cam_wait_for_scrolling"),
  script("layer(38,2,['Wanderer_Coding_1',0,0,255,201,0,0,0]); refresh_layers"),
  command(230, [14])
]
[14, 14, 16, 22, 16, 20].each_with_index do |duration, index|
  frame = index + 2
  sequence << script("layer(38,2,['Wanderer_Coding_#{frame}',0,0,255,201,0,0,0])")
  sequence << command(230, [duration])
end
sequence << script("del_layer(38,2); map_effects.set_zoom(125,20,false); ms_pro_cam_center_at(17,14,20); ms_pro_cam_wait_for_scrolling")
sequence << command(0)

animation = RPG::CommonEvent.allocate
animation.instance_variable_set(:@id, 25)
animation.instance_variable_set(:@name, "SCN — Hải Quỳ edits Sierra code")
animation.instance_variable_set(:@trigger, 0)
animation.instance_variable_set(:@switch_id, 1)
animation.instance_variable_set(:@list, sequence)
events[25] = animation

pages = map.instance_variable_get(:@events).fetch(1).instance_variable_get(:@pages)
add_coding_call(pages[0], "Xem nào…Sao chép")
add_coding_call(pages[11], "Được rồi Siera")
add_coding_call(pages[14], "Xem nào…Sao chép")

raise "Map038 tile data changed" unless tiles == Digest::SHA256.hexdigest(Marshal.dump(map.instance_variable_get(:@data)))
now = map.instance_variable_get(:@events).transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
raise "Map038 event positions changed" unless positions == now

backup_dir = "tools/recovery/wanderer_coding_20261214"
FileUtils.mkdir_p(backup_dir)
FileUtils.cp(common_path, File.join(backup_dir, File.basename(common_path)))
FileUtils.cp(map_path, File.join(backup_dir, File.basename(map_path)))
File.binwrite(common_path, Marshal.dump(events))
File.binwrite(map_path, Marshal.dump(map))
puts "WANDERER_CODING|frames=1..7|ce=25|map=38|pages=0,11,14|positions_unchanged=true|tiles_unchanged=true"
