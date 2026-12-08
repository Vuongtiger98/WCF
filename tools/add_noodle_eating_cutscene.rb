# encoding: UTF-8
# Replace only the self-cooking eating montage in Map 37 E1 P2.
require_relative 'build_transform_animation'

path = File.expand_path('../Data/Map037.rvdata2', __dir__)
map = Marshal.load(File.binread(path))
event = map.instance_variable_get(:@events).fetch(1)
page = event.instance_variable_get(:@pages).fetch(1)
list = page.instance_variable_get(:@list)

def code(command)
  command.instance_variable_get(:@code)
end

def value(command)
  command.instance_variable_get(:@parameters)[0].to_s
end

def entry(type, indent, parameters)
  command = RPG::EventCommand.allocate
  command.instance_variable_set(:@code, type)
  command.instance_variable_set(:@indent, indent)
  command.instance_variable_set(:@parameters, parameters)
  command
end

def script(text)
  entry(355, 1, [text])
end

def speech(*lines)
  [entry(101, 1, ['', 0, 0, 2])] +
    lines.map { |line| entry(401, 1, [line]) }
end

if list.any? { |command| code(command) == 355 && value(command).include?('WCF_NOODLE_EATING_START') }
  puts 'NOODLE_EATING_CUTSCENE|already-installed'
  exit
end

first_line = list.index do |command|
  code(command) == 401 && value(command).include?('Bên cạnh tôi là ba chiếc mâm')
end
montage_end = list.index do |command|
  code(command) == 401 && value(command).include?('từng công thức.')
end
old_summary = list.index do |command|
  code(command) == 401 && value(command).include?('Tô thứ chín… rồi tô thứ mười.')
end
raise 'Eating scene not found on Map37 E1 P2' unless first_line && montage_end && old_summary
raise 'Wrong branch' unless list[first_line - 2] && code(list[first_line - 2]) == 411
raise 'Expected Show Text before first line' unless code(list[first_line - 1]) == 101
raise 'Expected Show Text before old summary' unless code(list[old_summary - 1]) == 101
branch_end = ((old_summary + 1)...list.size).find do |index|
  code(list[index]) == 412 && list[index].instance_variable_get(:@indent) == 0
end
raise 'Eating branch end missing' unless branch_end
raise 'Unexpected old eating scene length' unless branch_end - old_summary == 6
raise 'Unexpected existing pictures' if list[(first_line - 1)...branch_end].any? do |command|
  [231, 235].include?(code(command))
end

replacement = []
replacement << script('wcf_noodle_frame(37) # WCF_NOODLE_YAWN')
replacement.concat(speech('\\cbm Oáp… sao buồn ngủ thế nhỉ?'))
replacement << script('wcf_noodle_frame(39); wcf_noodle_wait(12) # WCF_NOODLE_NINTH_APPROACH')
replacement << script('wcf_noodle_frame(38) # WCF_NOODLE_NINTH_BOWL')
replacement.concat(speech('\\cbm Xong tô mì thứ chín rồi…', 'Hải sản ngon ghê…'))
replacement << script('wcf_noodle_frame(41) # WCF_NOODLE_TENTH_BOWL')
replacement.concat(speech('\\cbm Tô mì thứ mười…', 'Bò Wagyu hả…'))
replacement << script('wcf_noodle_frame(42) # WCF_NOODLE_REST')
replacement.concat(speech('\\cbm Mắt tôi díp lại. Aira ơi,',
  'có gì gọi tớ dậy nhé…', 'tớ chợp mắt một lát.'))
list[(old_summary - 1)...branch_end] = replacement

montage_end = list.index do |command|
  code(command) == 401 && value(command).include?('từng công thức.')
end
list.insert(montage_end + 1, script('wcf_noodle_montage # WCF_NOODLE_EATING_MONTAGE'))

first_line = list.index do |command|
  code(command) == 401 && value(command).include?('Bên cạnh tôi là ba chiếc mâm')
end
list.insert(first_line - 1, script('wcf_noodle_start # WCF_NOODLE_EATING_START'))

rest = list.index do |command|
  code(command) == 355 && value(command).include?('WCF_NOODLE_REST')
end
fade = ((rest + 1)...list.size).find { |index| code(list[index]) == 221 }
raise 'Sleep fadeout missing' unless fade
list.insert(fade + 1, entry(355, 0, ['wcf_noodle_hide # WCF_NOODLE_EATING_HIDE']))

File.binwrite(path, Marshal.dump(map))
puts 'NOODLE_EATING_CUTSCENE|map=37|event=1|page=2|frames=1-14,16-42|loop=8-9,24-25'
