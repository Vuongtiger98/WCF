# encoding: UTF-8
# Remove an accidental Open Save Screen from the Map034 cutscene only.
require 'digest'
require_relative 'build_transform_animation'
root=File.expand_path('..',__dir__)
path=File.join(root,'Data','Map034.rvdata2')
map=Marshal.load(File.binread(path))
events=map.instance_variable_get(:@events)
event=events.fetch(1)
raise 'Unexpected event name' unless event.instance_variable_get(:@name)==
  'SCN-ATL-CLONE-ENCIRCLEMENT [E001]'
pages=event.instance_variable_get(:@pages)
list=pages.fetch(0).instance_variable_get(:@list)
target=list.fetch(11)
raise 'Expected Open Save Screen at command 11' unless
  target.instance_variable_get(:@code)==352 &&
  target.instance_variable_get(:@indent)==0 &&
  target.instance_variable_get(:@parameters)==[]
raise 'Unexpected adjacent cutscene commands' unless
  list.fetch(10).instance_variable_get(:@code)==213 &&
  list.fetch(12).instance_variable_get(:@code)==117
before=Digest::SHA256.file(path).hexdigest
list.delete_at(11)
File.binwrite(path,Marshal.dump(map))
raise 'No file change' if Digest::SHA256.file(path).hexdigest==before
puts 'Removed Map034 E001 page 1 command 11 (Open Save Screen).'
