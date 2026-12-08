# encoding: UTF-8
# Restore the mutually exclusive three-way choice in Map056 E001.
eval(File.read(File.join(__dir__, 'rvdata2_audit.rb'), encoding: 'UTF-8').split(/^module RVData2Audit/).first, TOPLEVEL_BINDING)

root = File.expand_path('..', __dir__)
path = File.join(root, 'Data/Map056.rvdata2')
map = Marshal.load(File.binread(path))
event = map.instance_variable_get(:@events).fetch(1)
list = event.instance_variable_get(:@pages).fetch(0).instance_variable_get(:@list)
codes = list[17, 19].map { |command| command.instance_variable_get(:@code) }
raise 'Unexpected Leo choice layout' unless
  codes == [111, 355, 201, 111, 355, 355, 230, 201, 111,
            355, 355, 230, 201, 411, 119, 412, 412, 412, 0] &&
  [17, 20, 25].map { |i| list[i].instance_variable_get(:@parameters)[1] } == [55, 55, 55] &&
  [17, 20, 25].map { |i| list[i].instance_variable_get(:@parameters)[3] } == [1, 2, 3]

old = list[17, 19]
else1 = Marshal.load(Marshal.dump(old[13]))
else2 = Marshal.load(Marshal.dump(old[13]))
branch = [old[0], old[1], old[2], else1,
          old[3], old[4], old[5], old[6], old[7], else2,
          old[8], old[9], old[10], old[11], old[12], old[13],
          old[14], old[15], old[16], old[17], old[18]]
indents = [0, 1, 1, 0, 1, 2, 2, 2, 2, 1,
           2, 3, 3, 3, 3, 2, 3, 2, 1, 0, 0]
branch.zip(indents).each do |command, indent|
  command.instance_variable_set(:@indent, indent)
end
list[17, 19] = branch

File.binwrite(path, Marshal.dump(map))
puts 'Map056 E001: cafe / weapon / magic now use an if-else-if chain.'
