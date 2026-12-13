# frozen_string_literal: true

# Convert only Map020's rendered tile layers to the transparent 250/251
# collision tiles used by the project's other parallax maps. Preserve events,
# regions, and the original walkable cells.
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
  class Tileset; end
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

path = "Data/Map020.rvdata2"
map = Marshal.load(File.binread(path))
tilesets = Marshal.load(File.binread("Data/Tilesets.rvdata2"))
raise "Unexpected map size" unless [map.instance_variable_get(:@width), map.instance_variable_get(:@height)] == [35, 30]
raise "Unexpected source tileset/parallax" unless map.instance_variable_get(:@tileset_id) == 14 && map.instance_variable_get(:@parallax_name).to_s.empty?

png = File.binread("Graphics/Parallaxes/micay.png", 24)
raise "Parallax does not match map dimensions" unless png.byteslice(16, 8).unpack("N2") == [1120, 960]

table = map.instance_variable_get(:@data)
raw = table.instance_variable_get(:@raw)
dimension, width, height, depth, length = raw.unpack("L<5")
raise "Unexpected map table" unless [dimension, width, height, depth, length] == [3, 35, 30, 4, 4200]
values = raw.byteslice(20..).unpack("S<*")
raise "Unexpected tile data length" unless values.length == length
original_regions = values.slice(3 * width * height, width * height)
original_events = Digest::SHA256.hexdigest(Marshal.dump(map.instance_variable_get(:@events)))

old_flags_raw = tilesets.fetch(14).instance_variable_get(:@flags).instance_variable_get(:@raw)
old_flags = old_flags_raw.byteslice(20..).unpack("S<*")
new_flags_raw = tilesets.fetch(5).instance_variable_get(:@flags).instance_variable_get(:@raw)
new_flags = new_flags_raw.byteslice(20..).unpack("S<*")
raise "Tileset 5's collision tiles changed" unless new_flags[250] & 15 == 0 && new_flags[251] & 15 == 15

walkable = Array.new(width * height) do |index|
  tiles = (0..2).map { |z| values[index + z * width * height] }.reverse
  [1, 2, 4, 8].any? do |bit|
    result = false
    tiles.each do |tile|
      flag = old_flags.fetch(tile)
      next unless flag & 0x10 == 0
      result = flag & bit == 0
      break
    end
    result
  end
end
raise "Incoming player cell would be blocked" unless walkable[15 + 12 * width]

(0...(width * height)).each do |index|
  values[index] = 0
  values[index + width * height] = 0
  values[index + 2 * width * height] = walkable[index] ? 250 : 251
end
raise "Region layer changed" unless original_regions == values.slice(3 * width * height, width * height)

table.instance_variable_set(:@raw, [dimension, width, height, depth, length].pack("L<5") + values.pack("S<*"))
map.instance_variable_set(:@tileset_id, 5)
map.instance_variable_set(:@parallax_name, "micay")
map.instance_variable_set(:@parallax_loop_x, false)
map.instance_variable_set(:@parallax_loop_y, false)
map.instance_variable_set(:@parallax_sx, 0)
map.instance_variable_set(:@parallax_sy, 0)
note = map.instance_variable_get(:@note).to_s
note += "\r\n<full lock parallax>\r\n<tile lock parallax>" unless note.include?("<tile lock parallax>")
map.instance_variable_set(:@note, note)

raise "Map events changed" unless original_events == Digest::SHA256.hexdigest(Marshal.dump(map.instance_variable_get(:@events)))
File.binwrite(path, Marshal.dump(map))
puts "NOODLE_PARALLAX|map=20|tileset=5|parallax=micay|walkable=#{walkable.count(true)}|events_unchanged=true|regions_unchanged=true"
