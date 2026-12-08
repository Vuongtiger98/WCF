# encoding: UTF-8
require 'fileutils'
require 'digest'
require 'json'
require 'zlib'
root=File.expand_path('..',__dir__)
run=File.expand_path(ARGV.fetch(0),root)
raise 'Run already exists' if File.exist?(run)
raise 'Run must be inside Save' unless run.start_with?(File.join(root,'Save')+File::SEPARATOR)
FileUtils.mkdir_p(File.join(run,'Data'))
FileUtils.mkdir_p(File.join(run,'captures'))
Dir[File.join(root,'Data/*.rvdata2')].each{|p|FileUtils.cp(p,File.join(run,'Data',File.basename(p)))}
['Game.exe','Khas Graphics Library.dll','Graphics Settings.cfg','HaiQuy.txt'].each do |name|
  p=File.join(root,name)
  FileUtils.cp(p,File.join(run,name)) if File.file?(p)
end
pack=Marshal.load(File.binread(File.join(run,'Data/Scripts.rvdata2')))
original=Marshal.dump(pack)
harness=%w[qa_prologue_native.rb qa_postchase_native.rb].map{|n|File.binread(File.join(__dir__,n))}.join("\n")
pack.insert(pack.index{|entry|entry[1]=='Main'},[999985,'LOCAL Post-Chase Route QA',Zlib::Deflate.deflate(harness)])
File.binwrite(File.join(run,'Data/Scripts.rvdata2'),Marshal.dump(pack))
raise 'Original script slots changed' unless Marshal.dump(pack.reject{|x|x[1]=='LOCAL Post-Chase Route QA'})==original
File.write(File.join(run,'Game.ini'),"[Game]\nRTP=RPGVXAce\nLibrary=System\\RGSS301.dll\nScripts=Data\\Scripts.rvdata2\nTitle=WCF Post-Chase Route QA\n")
File.write(File.join(run,'case.txt'),'2')
paths=Dir[File.join(root,'Data/*.rvdata2')]+Dir[File.join(root,'Scripts/*')].select{|p|File.file?(p)}
File.write(File.join(run,'production-before.json'),JSON.pretty_generate(paths.to_h{|p|[p.sub(root+'/',''),Digest::SHA256.file(p).hexdigest]}))
puts run
