# frozen_string_literal: true
# Read only: inspect the current kitchen and snow rescue event staging.
require_relative 'apply_approved_script_deviations'

def dump_event(map_id, event_id, page_id)
  map = Marshal.load(File.binread(format('Data/Map%03d.rvdata2', map_id)))
  event = map.instance_variable_get(:@events).fetch(event_id)
  page = event.instance_variable_get(:@pages).fetch(page_id)
  graphic = page.instance_variable_get(:@graphic)
  puts "MAP #{map_id} EVENT #{event_id} PAGE #{page_id} POS #{[event.instance_variable_get(:@x), event.instance_variable_get(:@y)].inspect} GRAPHIC #{graphic.instance_variable_get(:@character_name).inspect}"
  page.instance_variable_get(:@list).each_with_index do |cmd, i|
    code = cmd.instance_variable_get(:@code)
    next unless [101, 401, 201, 355, 655].include?(code)
    value = cmd.instance_variable_get(:@parameters)
    puts format('%03d %03d %s', i, code, value.inspect)
  end
end

dump_event(14, 25, 0)
dump_event(38, 1, 2)
[2, 3, 4, 5, 6].each { |id| dump_event(38, id, 0) }
