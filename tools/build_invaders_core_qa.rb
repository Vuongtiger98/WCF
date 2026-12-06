# encoding: UTF-8
# Disposable native RGSS runner. Production Data, saves and assets stay read-only.
require_relative 'build_transform_animation'
root=File.expand_path('..',__dir__)
run=File.expand_path(ARGV.fetch(0),root)
raise 'Runner must stay inside Save' unless run.start_with?(File.join(root,'Save')+'/')
raise 'Runner already exists' if File.exist?(run)
FileUtils.mkdir_p(run+'/Data');FileUtils.mkdir_p(run+'/captures')
pack=Marshal.load(File.binread(root+'/Data/Scripts.rvdata2'))
['BulletHell','Random Event Patch'].each do |name|
  row=pack.find{|entry|entry[1]==name};raise 'Missing '+name unless row
  row[2]=Zlib::Deflate.deflate(File.binread(root+'/Scripts/'+name+'.rb'))
end
main=pack.find{|entry|entry[1]=='Main'}
pack.insert(pack.index(main),[999990,'LOCAL Invaders Core QA',Zlib::Deflate.deflate(File.binread(__dir__+'/qa_invaders_core_native.rb'))])
main[2]=Zlib::Deflate.deflate(<<~RUBY)
  INVADERS_QA_ROOT=#{root.dump}
  module Kernel
    alias invaders_qa_load_data load_data
    def load_data(path)
      invaders_qa_load_data(path.start_with?('Data/') ? INVADERS_QA_ROOT+'/'+path : path)
    end
  end
  rgss_main { InvadersCoreQA.run }
RUBY
File.binwrite(run+'/Data/Scripts.rvdata2',Marshal.dump(pack))
['Game.exe','Khas Graphics Library.dll','Graphics Settings.cfg','HaiQuy.txt'].each do |name|
  FileUtils.cp(root+'/'+name,run+'/'+name) if File.file?(root+'/'+name)
end
File.write(run+'/Game.ini',"[Game]\nRTP=RPGVXAce\nLibrary=System\\RGSS301.dll\nScripts=Data\\Scripts.rvdata2\nTitle=WCF Invaders Core QA\n")
puts run
