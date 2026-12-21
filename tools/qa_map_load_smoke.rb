# frozen_string_literal: true
# Native RGSS map-load smoke test for the event maps touched by a release.
# Builds a disposable copy under Save; never alters production Data or saves.
require "fileutils"
require "zlib"

root = File.expand_path("..", __dir__)
run = File.expand_path(ARGV.fetch(0), root)
save = File.join(root, "Save") + File::SEPARATOR
raise "QA case must stay under Save" unless run.start_with?(save)
raise "QA case already exists" if File.exist?(run)

FileUtils.mkdir_p(File.join(run, "Data"))
Dir[File.join(root, "Data/*.rvdata2")].each do |path|
  FileUtils.cp(path, File.join(run, "Data", File.basename(path)))
end
%w[Game.exe Khas\ Graphics\ Library.dll Graphics\ Settings.cfg].each do |name|
  path = File.join(root, name.gsub("\\ ", " "))
  FileUtils.cp(path, File.join(run, File.basename(path))) if File.file?(path)
end

native = <<'RGSS'
class << SceneManager
  alias wcf_map_load_smoke_first_scene_class first_scene_class
  def first_scene_class
    begin
      DataManager.setup_new_game
      ids = [69, 38, 37, 23, 36, 57, 58, 59, 64, 66]
      ids.each { |id| $game_map.setup(id) }
      File.open("map-load-success.txt", "wb") { |f| f.write(ids.join(",")) }
    rescue Exception => error
      File.open("map-load-failure.txt", "wb") do |f|
        f.write("#{error.class}: #{error.message}\n#{error.backtrace.join("\n")}")
      end
    ensure
      Kernel.exit(0)
    end
  end
end
RGSS

scripts = File.join(run, "Data/Scripts.rvdata2")
pack = Marshal.load(File.binread(scripts))
before = Marshal.dump(pack)
index = pack.index { |entry| entry[1] == "Main" }
raise "Main script slot missing" unless index
pack.insert(index, [999_993, "LOCAL Map Load Smoke", Zlib::Deflate.deflate(native)])
File.binwrite(scripts, Marshal.dump(pack))
raise "Original script slots changed" unless
  Marshal.dump(pack.reject { |entry| entry[1] == "LOCAL Map Load Smoke" }) == before
File.open(File.join(run, "Game.ini"), "wb") do |file|
  file.write("[Game]\r\nRTP=RPGVXAce\r\nLibrary=System\\RGSS301.dll\r\nScripts=Data\\Scripts.rvdata2\r\nTitle=WCF Map Load Smoke\r\n")
end
puts run
