# frozen_string_literal: true
# Read-only command index view for the approved script-deviation changes.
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
  def self._load(raw)
    obj = allocate
    obj.instance_variable_set(:@raw, raw)
    obj
  end
end

map_id = Integer(ARGV.fetch(0))
event_id = Integer(ARGV.fetch(1))
page_ids = ARGV[2]&.split(",")&.map(&:to_i)
lo = ARGV[3]&.to_i || 0
hi = ARGV[4]&.to_i || 999_999
map = Marshal.load(File.binread(format("Data/Map%03d.rvdata2", map_id)))
event = map.instance_variable_get(:@events).fetch(event_id)
pages = event.instance_variable_get(:@pages)
puts "MAP #{map_id} EVENT #{event_id} #{event.instance_variable_get(:@name)} pages=#{pages.length}"
pages.each_with_index do |page, page_id|
  next if page_ids && !page_ids.include?(page_id)
  list = page.instance_variable_get(:@list)
  puts "PAGE #{page_id} commands=#{list.length}"
  list.each_with_index do |c, index|
    next unless (lo..hi).cover?(index)
    code = c.instance_variable_get(:@code)
    indent = c.instance_variable_get(:@indent)
    params = c.instance_variable_get(:@parameters)
    puts "%5d %3d %d %s" % [index, code, indent, params.inspect]
  end
end
