# encoding: UTF-8
# Keep the two snow-rescue narration windows inside their CG condition.
eval(File.read(File.join(__dir__, 'rvdata2_audit.rb'), encoding: 'UTF-8').split(/^module RVData2Audit/).first, TOPLEVEL_BINDING)

root = File.expand_path('..', __dir__)
path = File.join(root, 'Data/Map038.rvdata2')
map = Marshal.load(File.binread(path))
event = map.instance_variable_get(:@events).fetch(1)
list = event.instance_variable_get(:@pages).fetch(2).instance_variable_get(:@list)

raise 'Unexpected conditional layout' unless
  list[24].instance_variable_get(:@code) == 111 &&
  list[24].instance_variable_get(:@parameters) == [1, 50, 0, 1, 0] &&
  list[31].instance_variable_get(:@code) == 411 &&
  list[38].instance_variable_get(:@code) == 412

{26 => 'Bully', 33 => 'Hải'}.each do |start, name|
  commands = list[start, 4]
  raise 'Unexpected message commands' unless
    commands.map { |command| command.instance_variable_get(:@code) } == [101, 401, 401, 401] &&
    commands[1].instance_variable_get(:@parameters).first.include?(name) &&
    commands.all? { |command| command.instance_variable_get(:@indent) == 0 }
  commands.each { |command| command.instance_variable_set(:@indent, 1) }
end

File.binwrite(path, Marshal.dump(map))
puts 'Map038 E001 page 3: scoped both snow-rescue narration windows to variable 50.'
