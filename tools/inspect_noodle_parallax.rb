# frozen_string_literal: true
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
end

tilesets = Marshal.load(File.binread("Data/Tilesets.rvdata2"))
[20, 23, 26, 28, 38, 57, 58, 64].each do |id|
  path = "Data/Map%03d.rvdata2" % id
  next unless File.file?(path)
  map = Marshal.load(File.binread(path))
  tileset_id = map.instance_variable_get(:@tileset_id)
  tileset = tilesets[tileset_id]
  raw = map.instance_variable_get(:@data).instance_variable_get(:@raw)
  dimension, width, height, depth, length = raw.unpack("L<5")
  values = raw.byteslice(20..).unpack("S<*")
  layers = (0...depth).map do |z|
    slice = values.slice(z * width * height, width * height)
    slice.tally.sort_by { |tile, count| -count }.first(12)
  end
  puts "MAP#{id} #{width}x#{height} tileset=#{tileset_id} #{tileset.instance_variable_get(:@name).inspect} parallax=#{map.instance_variable_get(:@parallax_name).inspect} note=#{map.instance_variable_get(:@note).inspect}"
  puts " tileset images=#{tileset.instance_variable_get(:@tileset_names).inspect}"
  flags_raw = tileset.instance_variable_get(:@flags).instance_variable_get(:@raw)
  flags = flags_raw.byteslice(20..).unpack("S<*")
  puts " flags250=#{flags[250]} flags251=#{flags[251]}"
  layers.each_with_index { |layer, z| puts " layer#{z}: #{layer.inspect}" }
  if id == 20
    flags_raw = tileset.instance_variable_get(:@flags).instance_variable_get(:@raw)
    flags = flags_raw.byteslice(20..).unpack("S<*")
    puts " flags 0=#{flags[0]} 250=#{flags[250]} 251=#{flags[251]}"
    passable = Array.new(height) do |y|
      Array.new(width) do |x|
        tiles = (0..2).map { |z| values[x + y * width + z * width * height] }.reverse
        bits = [1, 2, 4, 8]
        bits.any? do |bit|
          result = nil
          tiles.each do |tile|
            flag = flags[tile]
            next if flag & 0x10 != 0
            result = flag & bit == 0
            break
          end
          result == true
        end
      end
    end
    puts " passable mask (P = any cardinal passable):"
    passable.each { |row| puts "  " + row.map { |cell| cell ? "P" : "#" }.join }
    map.instance_variable_get(:@events).sort.each do |event_id, event|
      puts " EVENT#{event_id} #{event.instance_variable_get(:@name).inspect} @#{event.instance_variable_get(:@x)},#{event.instance_variable_get(:@y)}"
      event.instance_variable_get(:@pages).each_with_index do |page, page_id|
        page.instance_variable_get(:@list).each do |entry|
          code = entry.instance_variable_get(:@code)
          next unless [201, 203, 355].include?(code)
          puts "  PAGE#{page_id} #{code} #{entry.instance_variable_get(:@parameters).inspect[0, 170]}"
        end
      end
    end
  end
end

Dir["Data/Map[0-9][0-9][0-9].rvdata2"].each do |path|
  next if path.end_with?("Map020.rvdata2")
  map = Marshal.load(File.binread(path))
  map.instance_variable_get(:@events).each do |event_id, event|
    event.instance_variable_get(:@pages).each_with_index do |page, page_id|
      page.instance_variable_get(:@list).each do |entry|
        next unless entry.instance_variable_get(:@code) == 201
        params = entry.instance_variable_get(:@parameters)
        next unless params[0] == 0 && params[1] == 20
        puts "INCOMING #{File.basename(path)} E#{event_id} P#{page_id} -> Map20 (#{params[2]},#{params[3]})"
      end
    end
  end
end
