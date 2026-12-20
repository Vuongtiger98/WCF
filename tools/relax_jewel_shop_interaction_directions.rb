# frozen_string_literal: true

# Removes standing-position checks from Map064 interactions with one result.
# The multi-response display cases keep their approach-specific branches.
# Event coordinates, graphics, map tiles, and all other maps stay untouched.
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
end

class Table
  def self._load(data)
    object = allocate
    object.instance_variable_set(:@raw, data)
    object
  end

  def _dump(_depth = -1)
    @raw
  end
end

def code(command)
  command.instance_variable_get(:@code)
end

def params(command)
  command.instance_variable_get(:@parameters)
end

def indent(command)
  command.instance_variable_get(:@indent)
end

def unwrap(list)
  raise "Expected one standing-position branch" unless
    code(list[0]) == 111 && params(list[0])[0] == 12 &&
    code(list[-2]) == 412 && indent(list[-2]).zero? &&
    code(list[-1]) == 0
  body = list[1...-2]
  raise "Empty interaction" if body.empty?
  body.each { |command| command.instance_variable_set(:@indent, indent(command) - 1) }
  body + [list[-1]]
end

path = "Data/Map064.rvdata2"
original = File.binread(path)
map = Marshal.load(original)
events = map.instance_variable_get(:@events)
raise "Unexpected Map064 event set" unless events.keys.sort == (1..19).to_a
positions = events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
tiles = Marshal.dump(map.instance_variable_get(:@data))

# Garnet, Damien, the staff, Beryl, both shopkeeper hitboxes, and the jewelry
# cabinet hitboxes each have one result regardless of the player's approach.
single = [4, 6, 11, 12, 15, 16, 17, 18, 19]
single.each do |id|
  page = events.fetch(id).instance_variable_get(:@pages).first
  page.instance_variable_set(:@list, unwrap(page.instance_variable_get(:@list)))
end

# Both Quartz sides have the exact same text, so one unconditional dialogue
# covers all accessible sides of the case.
quartz_page = events.fetch(9).instance_variable_get(:@pages).first
quartz = quartz_page.instance_variable_get(:@list)
raise "Quartz branch shape changed" unless
  [code(quartz[0]), code(quartz[4]), code(quartz[5]), code(quartz[9]), code(quartz[10])] ==
  [111, 412, 111, 412, 0]
first = quartz[1...4]
second = quartz[6...9]
same_text = first.zip(second).all? do |left, right|
  code(left) == code(right) && params(left) == params(right) && indent(left) == indent(right)
end
raise "Quartz has different dialogue by approach" unless same_text
first.each { |command| command.instance_variable_set(:@indent, indent(command) - 1) }
quartz_page.instance_variable_set(:@list, first + [quartz[-1]])

raise "Event positions changed" unless positions == events.transform_values { |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
}
raise "Map tile data changed" unless tiles == Marshal.dump(map.instance_variable_get(:@data))

backup = "tools/recovery/jewel_shop_direction/Map064.rvdata2"
FileUtils.mkdir_p(File.dirname(backup))
File.binwrite(backup, original) unless File.exist?(backup)
File.binwrite(path, Marshal.dump(map))

verified = Marshal.load(File.binread(path))
verified_events = verified.instance_variable_get(:@events)
raise "Event coordinates changed on disk" unless positions == verified_events.transform_values { |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
}
raise "Map tile data changed on disk" unless tiles == Marshal.dump(verified.instance_variable_get(:@data))
single.push(9).each do |id|
  commands = verified_events.fetch(id).instance_variable_get(:@pages).first.instance_variable_get(:@list)
  raise "Standing check remains in event #{id}" if commands.any? { |entry| code(entry) == 111 }
end
([2, 3, 5, 7, 8, 10, 13, 14] - single).each do |id|
  commands = verified_events.fetch(id).instance_variable_get(:@pages).first.instance_variable_get(:@list)
  raise "Multi-response branch missing from event #{id}" unless commands.any? { |entry| code(entry) == 111 }
end
puts "JEWEL_DIRECTION|unrestricted=#{single.sort.join(',')}|multi_response=2,3,5,7,8,10,13,14|positions_preserved=true"
