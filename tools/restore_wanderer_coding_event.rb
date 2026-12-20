# frozen_string_literal: true

# Restore CE25 when Map038 still calls it but the Common Events database does
# not contain it, or focus its camera on the console. The map and images stay
# untouched.
require "fileutils"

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
end

def command(code, parameters = [])
  entry = RPG::EventCommand.allocate
  entry.instance_variable_set(:@code, code)
  entry.instance_variable_set(:@indent, 0)
  entry.instance_variable_set(:@parameters, parameters)
  entry
end

def script(text)
  RubyVM::InstructionSequence.compile(text)
  command(355, [text])
end

map = Marshal.load(File.binread("Data/Map038.rvdata2"))
pages = map.instance_variable_get(:@events).fetch(1).instance_variable_get(:@pages)
expected_pages = [0, 11, 14]
actual_pages = pages.each_index.select do |index|
  pages[index].instance_variable_get(:@list).any? do |entry|
    entry.instance_variable_get(:@code) == 117 &&
      entry.instance_variable_get(:@parameters) == [25]
  end
end
raise "Unexpected Map038 CE25 callers: #{actual_pages.inspect}" unless actual_pages == expected_pages

(1..7).each do |frame|
  original = "Graphics/Pictures/Coding/#{frame}.png"
  layer = "Graphics/Layers/Wanderer_Coding_#{frame}.png"
  raise "Missing or mismatched coding frame #{frame}" unless
    File.file?(original) && File.file?(layer) && File.binread(original) == File.binread(layer)
end

path = "Data/CommonEvents.rvdata2"
events = Marshal.load(File.binread(path))
existing = events[25]
focus = "map_effects.set_zoom(240,24,false); ms_pro_cam_center_at(17,13,24); ms_pro_cam_wait_for_scrolling"

sequence = [
  script(focus),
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

if existing
  list = existing.instance_variable_get(:@list)
  valid = existing.instance_variable_get(:@name) == "SCN — Hải Quỳ edits Sierra code" &&
    list.length == sequence.length &&
    list.drop(1).zip(sequence.drop(1)).all? do |current, wanted|
      current.instance_variable_get(:@code) == wanted.instance_variable_get(:@code) &&
        current.instance_variable_get(:@parameters) == wanted.instance_variable_get(:@parameters)
    end
  raise "CE25 differs from the expected coding sequence" unless valid
  old_focus = list[0].instance_variable_get(:@parameters)[0]
  raise "CE25 camera was changed elsewhere" unless [
    "map_effects.set_zoom(170,18,false); ms_pro_cam_center_at(17,12,18); ms_pro_cam_wait_for_scrolling",
    focus
  ].include?(old_focus)
  list[0] = script(focus)
else
  animation = RPG::CommonEvent.allocate
  animation.instance_variable_set(:@id, 25)
  animation.instance_variable_set(:@name, "SCN — Hải Quỳ edits Sierra code")
  animation.instance_variable_set(:@trigger, 0)
  animation.instance_variable_set(:@switch_id, 1)
  animation.instance_variable_set(:@list, sequence)
  events[25] = animation
end

backup = "tools/recovery/wanderer_coding_focus/CommonEvents.rvdata2"
FileUtils.mkdir_p(File.dirname(backup))
FileUtils.cp(path, backup) unless File.exist?(backup)
File.binwrite(path, Marshal.dump(events))
puts "FOCUSED_CODING_CE25|map_call_pages=#{actual_pages.join(',')}|zoom=240|focus=(17,13)|frames=1..7|map_unchanged=true"
