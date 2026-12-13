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
end
class Table
  def self._load(data)
    obj = allocate
    obj.instance_variable_set(:@raw, data)
    obj
  end
end

intro_mode = ARGV.delete("--intro")
maps = ARGV.empty? ? [13, 37, 38, 62] : ARGV.map(&:to_i)
maps.each do |id|
  map = Marshal.load(File.binread("Data/Map%03d.rvdata2" % id))
  events = map.instance_variable_get(:@events)
  puts "MAP #{id} #{map.instance_variable_get(:@width)}x#{map.instance_variable_get(:@height)} parallax=#{map.instance_variable_get(:@parallax_name).inspect}"
  events.each do |event_id, event|
    pages = event.instance_variable_get(:@pages)
    next unless [61, 62].include?(id) || id == 37 && event_id == 1 ||
      id == 38 && [1, 2, 7].include?(event_id) ||
      id == 13 && event.instance_variable_get(:@name).to_s.match?(/Sierra|meeting|họp|cửa/i)
    puts " EVENT #{event_id} @#{event.instance_variable_get(:@x)},#{event.instance_variable_get(:@y)} #{event.instance_variable_get(:@name).inspect} pages=#{pages.length}"
    pages.each_with_index do |page, index|
      cond = page.instance_variable_get(:@condition)
      condition = cond.instance_variables.map { |var| "#{var}=#{cond.instance_variable_get(var).inspect}" }.join(" ")
      list = page.instance_variable_get(:@list)
      puts "  PAGE #{index} trigger=#{page.instance_variable_get(:@trigger)} #{condition} commands=#{list.length}"
      list.each_with_index do |command, command_index|
        code = command.instance_variable_get(:@code)
        params = command.instance_variable_get(:@parameters)
        if intro_mode
          next unless id == 37 && command_index >= list.length - 26 ||
            id == 38 && event_id == 1 && command_index <= 95 ||
            id == 38 && event_id == 1 &&
              params.inspect.match?(/Sierra|SNOW_RESCUE_BLACK|OFFICE_BLACK|WCF_SHY_JEWEL_SHARED_KUL_OFFICE_BLACK/)
          puts "   #{command_index}: #{code} #{params.inspect[0, 250]}"
          next
        end
        next unless [101, 102, 106, 117, 201, 203, 205, 221, 222, 225, 230, 231, 232, 233,
          235, 249, 250, 355, 655].include?(code) ||
          [401, 405].include?(code) && params[0].to_s.match?(/Sierra|tuyết|phòng họp|văn phòng/i)
        puts "   #{command_index}: #{code} #{params.inspect[0, 230]}"
      end
    end
  end
end
