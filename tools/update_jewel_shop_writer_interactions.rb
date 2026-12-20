# frozen_string_literal: true

# Apply the writer's standing coordinates to Map064. The original four
# purchase sequences are copied intact into the appropriate display events.
# Only Map064 events and the three explicitly approved walkable tiles change.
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
    obj = allocate
    obj.instance_variable_set(:@raw, data)
    obj
  end

  def _dump(_depth = -1)
    @raw
  end
end

def command(code, params = [], indent = 0)
  result = RPG::EventCommand.allocate
  result.instance_variable_set(:@code, code)
  result.instance_variable_set(:@parameters, params)
  result.instance_variable_set(:@indent, indent)
  result
end

def code(entry)
  entry.instance_variable_get(:@code)
end

def params(entry)
  entry.instance_variable_get(:@parameters)
end

def clone_commands(list, indent)
  list.reject { |entry| code(entry) == 0 }.map do |entry|
    copy = Marshal.load(Marshal.dump(entry))
    copy.instance_variable_set(:@indent, entry.instance_variable_get(:@indent) + indent)
    copy
  end
end

def wrap_line(line, width = 38)
  words = line.strip.split(/\s+/)
  rows = []
  current = ""
  words.each do |word|
    proposal = current.empty? ? word : "#{current} #{word}"
    if proposal.scan(/\X/).length > width && !current.empty?
      rows << current
      current = word
    else
      current = proposal
    end
  end
  rows << current unless current.empty?
  rows
end

def message_commands(lines, indent)
  wrapped = lines.flat_map { |line| wrap_line(line) }
  raise "Empty writer dialogue" if wrapped.empty?
  wrapped.each_slice(4).flat_map do |group|
    [command(101, ["", 0, 0, 2], indent)] +
      group.each_with_index.map do |line, index|
        command(401, [index.zero? ? "\\cbm #{line}" : line], indent)
      end
  end
end

def branch(positions, dialogue, purchase = nil)
  expression = positions.map do |x, y|
    "($game_player.x == #{x} && $game_player.y == #{y})"
  end.join(" || ")
  list = [command(111, [12, expression])]
  list.concat(message_commands(dialogue, 1))
  list.concat(clone_commands(purchase, 1)) if purchase
  list << command(412)
  list
end

def build_event(template, id, name, x, y, branches)
  event = Marshal.load(Marshal.dump(template))
  event.instance_variable_set(:@id, id)
  event.instance_variable_set(:@name, name)
  event.instance_variable_set(:@x, x)
  event.instance_variable_set(:@y, y)
  page = event.instance_variable_get(:@pages).first
  page.instance_variable_set(:@priority_type, 1)
  page.instance_variable_set(:@trigger, 0)
  page.instance_variable_set(:@list, branches.flatten(1) + [command(0)])
  event.instance_variable_set(:@pages, [page])
  event
end

source = Dir.glob("docs/kich ban/*.txt").find do |path|
  File.basename(path).start_with?("TƯƠNG TÁC CỬA HÀNG ĐÁ QUÝ")
end
raise "Writer's jewel shop document is missing" unless source

blocks = {}
positions = nil
dialogue = []
save_block = lambda do
  if positions
    raise "Duplicate writer positions #{positions.inspect}" if blocks.key?(positions)
    blocks[positions] = dialogue.dup
  end
end
File.readlines(source, encoding: "UTF-8").each do |raw_line|
  line = raw_line.delete_prefix("\uFEFF").strip
  next if line.empty? || line.start_with?("TƯƠNG TÁC CỬA HÀNG")
  next if line.start_with?("( Theo Script")
  prefix = line[/\A(?:\(\s*\d{3}\s*,\s*\d{3}\s*\)\s*,?\s*)+/]
  if prefix
    save_block.call
    positions = prefix.scan(/\(\s*(\d{3})\s*,\s*(\d{3})\s*\)/).map do |x, y|
      [x.to_i, y.to_i]
    end
    dialogue = []
    remainder = line.delete_prefix(prefix).strip
    dialogue << remainder unless remainder.empty?
  else
    raise "Dialogue before coordinates: #{line}" unless positions
    dialogue << line
  end
end
save_block.call
raise "Expected 26 writer interaction blocks, got #{blocks.length}" unless blocks.length == 26

used_blocks = []
at = lambda do |*coords|
  value = blocks.fetch(coords)
  raise "Empty writer block #{coords.inspect}" if value.empty?
  used_blocks << coords
  value
end

path = "Data/Map064.rvdata2"
map = Marshal.load(File.binread(path))
raise "Map064 dimensions changed" unless
  [map.instance_variable_get(:@width), map.instance_variable_get(:@height)] == [18, 28]
events = map.instance_variable_get(:@events)
raise "Map064 event set changed: #{events.keys.inspect}" unless events.keys.sort == [1, 2, 3, 4, 5]
expected = {
  2 => ["RainbowFluorite", 13, 8],
  3 => ["CongoTourmaline", 4, 20],
  4 => ["PurpleGarnet", 4, 16],
  5 => ["DiamondCoffee", 4, 12]
}
expected.each do |id, (name, x, y)|
  event = events.fetch(id)
  actual = [event.instance_variable_get(:@name), event.instance_variable_get(:@x), event.instance_variable_get(:@y)]
  raise "Map064 event #{id} changed: #{actual.inspect}" unless actual == [name, x, y]
end

original = expected.keys.to_h do |id|
  [id, Marshal.load(Marshal.dump(events.fetch(id).instance_variable_get(:@pages).first.instance_variable_get(:@list)))]
end
original.each do |id, list|
  raise "Purchase flow missing from event #{id}" unless
    list.any? { |entry| code(entry) == 102 } &&
      list.any? { |entry| code(entry) == 201 }
end

# Diamond's purchase sequence used to focus on event 5. It now runs from the
# shared right-hand display event 3, so keep its camera on that display.
diamond = original.fetch(5)
focus = diamond.find do |entry|
  code(entry) == 355 && params(entry)[0].to_s.include?("WCF_JEWEL_STONE_FOCUS_DiamondCoffee")
end
raise "Diamond camera command missing" unless focus
focus.instance_variable_set(:@parameters, [params(focus)[0].sub("center_at_char(5,", "center_at_char(3,")])

template = events.fetch(4)
specs = {
  2 => ["RainbowFluorite_Emerald", 13, 15, [
    branch([[13, 14]], at.call([13, 14]), original.fetch(2)),
    branch([[13, 16]], at.call([13, 16]))
  ]],
  3 => ["CongoTourmaline_DiamondCoffee", 13, 12, [
    branch([[13, 11]], at.call([13, 11]), original.fetch(3)),
    branch([[13, 13]], at.call([13, 13]), diamond)
  ]],
  4 => ["PurpleGarnet", 4, 16, [
    branch([[5, 16], [4, 15], [3, 16], [4, 17]],
      at.call([5, 16], [4, 15], [3, 16], [4, 17]), original.fetch(4))
  ]],
  5 => ["FireOpal", 4, 12, [
    branch([[4, 11]], at.call([4, 11])),
    branch([[5, 12]], at.call([5, 12])),
    branch([[4, 13]], at.call([4, 13]))
  ]],
  6 => ["Damien", 13, 7, [branch([[14, 7]], at.call([14, 7]))]],
  7 => ["LapisLazuli", 13, 8, [
    branch([[12, 8]], at.call([12, 8])),
    branch([[14, 8]], at.call([14, 8])),
    branch([[13, 9]], at.call([13, 9]))
  ]],
  8 => ["Sapphire_Padparadscha", 12, 12, [
    branch([[12, 11]], at.call([12, 11])),
    branch([[12, 13]], at.call([12, 13]))
  ]],
  9 => ["Quartz", 14, 12, [
    branch([[14, 11]], at.call([14, 11])),
    branch([[14, 13]], at.call([14, 13]))
  ]],
  10 => ["MysticTopaz_Spinel", 14, 15, [
    branch([[14, 14]], at.call([14, 14])),
    branch([[14, 16]], at.call([14, 16]))
  ]],
  11 => ["TwinStaffs", 13, 20, [branch([[13, 21]], at.call([13, 21]))]],
  12 => ["Beryl", 13, 18, [branch([[12, 18]], at.call([12, 18]))]],
  13 => ["Alexandrite", 4, 20, [
    branch([[4, 19]], at.call([4, 19])),
    branch([[5, 20]], at.call([5, 20])),
    branch([[4, 21]], at.call([4, 21]))
  ]],
  14 => ["Alexandrite_West", 3, 20, [branch([[3, 21]], at.call([3, 21]))]],
  15 => ["Shopkeeper_Left", 4, 8, [
    branch([[4, 9]], at.call([4, 9], [5, 9]))
  ]],
  16 => ["Shopkeeper_Right", 5, 8, [
    branch([[5, 9]], at.call([4, 9], [5, 9]))
  ]],
  17 => ["JewelryCabinet_Left", 8, 4, [
    branch([[8, 5]], at.call([8, 5], [9, 5], [10, 5]))
  ]],
  18 => ["JewelryCabinet_Center", 9, 4, [
    branch([[9, 5]], at.call([8, 5], [9, 5], [10, 5]))
  ]],
  19 => ["JewelryCabinet_Right", 10, 4, [
    branch([[10, 5]], at.call([8, 5], [9, 5], [10, 5]))
  ]]
}

specs.each do |id, (name, x, y, branches)|
  events[id] = build_event(template, id, name, x, y, branches)
end
raise "Some writer dialogue blocks were not mapped" unless used_blocks.uniq.sort == blocks.keys.sort

# Tile 251 blocks all directions; tile 250 is the matching transparent,
# passable marker in this map's tileset. These are the three positions the
# writer explicitly wants Hải Quỳ to stand on to inspect the center display.
table = map.instance_variable_get(:@data)
raw = table.instance_variable_get(:@raw).dup
width = 18
height = 28
[[12, 13], [13, 13], [14, 13]].each do |x, y|
  offset = 20 + 2 * (2 * width * height + y * width + x)
  raise "Expected blocked tile 251 at #{x},#{y}" unless raw.byteslice(offset, 2).unpack1("S<") == 251
  raw[offset, 2] = [250].pack("S<")
end
table.instance_variable_set(:@raw, raw)

backup = "tools/recovery/jewel_shop_writer/Map064.rvdata2"
FileUtils.mkdir_p(File.dirname(backup))
FileUtils.cp(path, backup) unless File.exist?(backup)
File.binwrite(path, Marshal.dump(map))

check = Marshal.load(File.binread(path))
check_events = check.instance_variable_get(:@events)
raise "Missing jewel shop events after save" unless check_events.keys.sort == (1..19).to_a
raise "Intro event changed" unless Marshal.dump(check_events.fetch(1)) == Marshal.dump(Marshal.load(File.binread(backup)).instance_variable_get(:@events).fetch(1))
puts "JEWEL_WRITER|blocks=#{blocks.length}|events=#{check_events.length}|purchases=4|walkable=12,13;13,13;14,13|map64_only=true"
