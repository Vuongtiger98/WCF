# encoding: UTF-8
require_relative 'build_invaders_core_qa'
path=File.expand_path(ARGV.fetch(0),File.expand_path('..',__dir__))+'/Data/Scripts.rvdata2'
pack=Marshal.load(File.binread(path));row=pack.find{|r|r[1]=='LOCAL Invaders Core QA'}
row[2]=Zlib::Deflate.deflate(Zlib::Inflate.inflate(row[2])+"\n"+File.binread(__dir__+'/qa_invaders_survival_native.rb'))
File.binwrite(path,Marshal.dump(pack))
