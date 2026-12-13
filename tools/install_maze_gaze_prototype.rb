# frozen_string_literal: true

# Place an early two-tile sensor before the Map028 fork. Keep all authored
# coordinates, the collision mask and other events.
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
end

class Table
  def self._load(data)
    result = allocate
    result.instance_variable_set(:@data, data)
    result
  end

  def _dump(_depth = -1)
    @data
  end
end

path = File.expand_path("../Data/Map028.rvdata2", __dir__)
map = Marshal.load(File.binread(path))
events = map.instance_variable_get(:@events)
raise "Unexpected map geometry" unless
  [map.instance_variable_get(:@width), map.instance_variable_get(:@height),
   map.instance_variable_get(:@parallax_name)] == [37, 68, "Dungeon"]

positions = events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
raise "Fork sensors moved" unless positions.values_at(27, 43) ==
  [[14, 37], [14, 36]]
raise "Unexpected event 71 position" if positions[71] && positions[71] != [9, 36]
raise "Unexpected event 72 position" if positions[72] && positions[72] != [9, 37]
collision_hash = Digest::SHA256.hexdigest(Marshal.dump(
  map.instance_variable_get(:@data)))
tiles = map.instance_variable_get(:@data).instance_variable_get(:@data).
  byteslice(20..-1).unpack("S*")
[36, 37].each do |y|
  tile = tiles[9 + 37 * y + 2 * 37 * 68]
  raise "Early sensor is not on the walkable mask" unless tile == 250
end

[27, 43].each do |id|
  command = events.fetch(id).instance_variable_get(:@pages).first.
    instance_variable_get(:@list).first
  raise "Unexpected sensor command E#{id}" unless
    command.instance_variable_get(:@code) == 355
  parameters = command.instance_variable_get(:@parameters)
  expected = "atlantis_mirror_spawn(13,23,:watcher,43) # WCF_MAZE_CLONE_SPAWN"
  replacement = "atlantis_mirror_spawn(13,23,:gaze,43) # WCF_MAZE_CLONE_SPAWN"
  raise "Unexpected sensor source E#{id}" unless
    [expected, replacement].include?(parameters[0])
  parameters[0] = replacement
end

[71, 72].each do |id|
  unless events[id]
    event = Marshal.load(Marshal.dump(events.fetch(43)))
    event.instance_variable_set(:@id, id)
    event.instance_variable_set(:@x, 9)
    event.instance_variable_set(:@y, id == 71 ? 36 : 37)
    event.instance_variable_set(:@name,
      "WCF-MAZE-CLONE-SPAWN-SENSOR [E%03d]" % id)
    events[id] = event
  end
  command = events[id].instance_variable_get(:@pages).first.
    instance_variable_get(:@list).first
  command.instance_variable_get(:@parameters)[0] =
    "atlantis_mirror_spawn(13,23,:gaze,#{id}) # WCF_MAZE_CLONE_SPAWN"
end

File.binwrite(path, Marshal.dump(map))
updated = Marshal.load(File.binread(path))
updated_events = updated.instance_variable_get(:@events)
raise "Collision mask changed" unless collision_hash ==
  Digest::SHA256.hexdigest(Marshal.dump(updated.instance_variable_get(:@data)))
updated_positions = updated_events.transform_values do |event|
  [event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
end
expected_positions = positions.merge(71 => [9, 36], 72 => [9, 37])
raise "Event coordinates changed" unless expected_positions == updated_positions
puts "MAP028_GAZE|early_sensors=71,72|fallback_sensors=27,43|clone=23|authored_positions_unchanged=true|collision_unchanged=true"
