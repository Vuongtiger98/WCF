# frozen_string_literal: true
# Build a disposable copy of the real game with an RGSS Christmas staging QA.
require 'fileutils'
require 'zlib'

root = File.expand_path('..', __dir__)
run = File.expand_path(ARGV.fetch(0), root)
hub_event = Integer(ARGV.fetch(1))
raise 'Unexpected hub event' unless [20, 23, 37, 39].include?(hub_event)
raise 'Run already exists' if File.exist?(run)
raise 'Run must be inside Save' unless run.start_with?(File.join(root, 'Save') + File::SEPARATOR)

FileUtils.mkdir_p(File.join(run, 'Data'))
FileUtils.mkdir_p(File.join(run, 'captures'))
Dir[File.join(root, 'Data/*.rvdata2')].each do |path|
  FileUtils.cp(path, File.join(run, 'Data', File.basename(path)))
end
['Game.exe', 'Khas Graphics Library.dll', 'Graphics Settings.cfg', 'HaiQuy.txt'].each do |name|
  source = File.join(root, name)
  FileUtils.cp(source, File.join(run, name)) if File.file?(source)
end
scripts_path = File.join(run, 'Data/Scripts.rvdata2')
scripts = Marshal.load(File.binread(scripts_path))
harness = %w[qa_prologue_native.rb qa_party_staging_native.rb].map do |name|
  File.binread(File.join(__dir__, name))
end.join("\n")
scripts.insert(scripts.index { |entry| entry[1] == 'Main' },
  [999988, 'LOCAL Christmas Staging QA', Zlib::Deflate.deflate(harness)])
File.binwrite(scripts_path, Marshal.dump(scripts))
File.write(File.join(run, 'Game.ini'),
  "[Game]\nRTP=RPGVXAce\nLibrary=System\\RGSS301.dll\nScripts=Data\\Scripts.rvdata2\nTitle=WCF Christmas Staging QA\n")
File.binwrite(File.join(run, 'party-case.marshal'), Marshal.dump({:hub_event => hub_event}))
File.write(File.join(run, 'case.txt'), '3')
puts run
