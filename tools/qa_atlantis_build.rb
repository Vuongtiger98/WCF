# encoding: UTF-8
# Build a disposable RGSS copy for one Atlantis bookshop route.
require 'fileutils'
require 'digest'
require 'json'
require 'zlib'

root = File.expand_path('..', __dir__)
run = File.expand_path(ARGV.fetch(0), root)
branch = ARGV.fetch(1)
raise 'Use teleport, demon, or owner' unless
  %w[teleport demon owner].include?(branch)
raise 'Run already exists' if File.exist?(run)
raise 'Run must be inside Save' unless run.start_with?(File.join(root, 'Save') + File::SEPARATOR)
FileUtils.mkdir_p(File.join(run, 'Data'))
FileUtils.mkdir_p(File.join(run, 'captures'))
Dir[File.join(root, 'Data/*.rvdata2')].each do |path|
  FileUtils.cp(path, File.join(run, 'Data', File.basename(path)))
end
['Game.exe', 'Khas Graphics Library.dll', 'Graphics Settings.cfg', 'HaiQuy.txt'].each do |name|
  path = File.join(root, name)
  FileUtils.cp(path, File.join(run, name)) if File.file?(path)
end
pack = Marshal.load(File.binread(File.join(run, 'Data/Scripts.rvdata2')))
original = Marshal.dump(pack)
harness = %w[qa_prologue_native.rb qa_atlantis_native.rb].map do |name|
  File.binread(File.join(__dir__, name))
end.join("\n")
pack.insert(pack.index { |entry| entry[1] == 'Main' },
  [999986, 'LOCAL Atlantis Route QA', Zlib::Deflate.deflate(harness)])
File.binwrite(File.join(run, 'Data/Scripts.rvdata2'), Marshal.dump(pack))
raise 'Original script slots changed' unless
  Marshal.dump(pack.reject { |entry| entry[1] == 'LOCAL Atlantis Route QA' }) == original
File.write(File.join(run, 'Game.ini'),
  "[Game]\nRTP=RPGVXAce\nLibrary=System\\RGSS301.dll\nScripts=Data\\Scripts.rvdata2\nTitle=WCF Atlantis Route QA\n")
File.binwrite(File.join(run, 'atlantis-case.marshal'), Marshal.dump({:branch => branch}))
File.write(File.join(run, 'case.txt'), '2')
paths = Dir[File.join(root, 'Data/*.rvdata2')] +
  Dir[File.join(root, 'Scripts/*')].select { |path| File.file?(path) }
File.write(File.join(run, 'production-before.json'), JSON.pretty_generate(
  paths.to_h { |path| [path.sub(root + '/', ''), Digest::SHA256.file(path).hexdigest] }))
puts run
