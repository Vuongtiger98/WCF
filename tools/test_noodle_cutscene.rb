# encoding: UTF-8
# Run with Ruby outside the game: exercise the exact Map37 cutscene script
# calls against RGSS-shaped doubles, including a Viewport without #disposed?.

eval(File.read(File.join(__dir__, 'rvdata2_audit.rb'), encoding: 'UTF-8')
  .split(/^module RVData2Audit/).first, TOPLEVEL_BINDING)

module Graphics
  def self.width; 640; end
  def self.height; 480; end
end

class Color
  def initialize(*); end
end

class Viewport
  attr_accessor :z
  attr_reader :dispose_count

  def initialize(*)
    @dispose_count = 0
    $noodle_test_viewports << self
  end

  def dispose
    @dispose_count += 1
  end
end

class Bitmap
  attr_reader :width, :height, :source

  def initialize(path_or_width, height = nil)
    @source = path_or_width unless height
    if height
      @width, @height = path_or_width, height
    else
      path = File.expand_path('../' + path_or_width, __dir__)
      raise "Missing image #{path}" unless File.file?(path)
      header = File.binread(path, 24)
      raise "Invalid PNG #{path}" unless header.start_with?("\x89PNG".b)
      @width, @height = header[16, 8].unpack('NN')
    end
    @disposed = false
    $noodle_test_bitmaps << self
  end

  def rect; [0, 0, @width, @height]; end
  def fill_rect(*); end
  def disposed?; @disposed; end
  def dispose; @disposed = true; end
end

class Sprite
  attr_accessor :bitmap, :x, :y, :z, :zoom_x, :zoom_y, :opacity

  def initialize(viewport)
    @viewport = viewport
    @disposed = false
    $noodle_test_sprites << self
  end

  def disposed?; @disposed; end
  def dispose; @disposed = true; end
end

class Scene_Base
  def update; end
  def terminate; end
end

module SceneManager
  class << self
    attr_accessor :scene
  end
end

class Game_Interpreter; end

$noodle_test_bitmaps = []
$noodle_test_sprites = []
$noodle_test_viewports = []
$noodle_test_frames = []
load File.expand_path('../Scripts/WCF Noodle Cutscene.rb', __dir__)

class WCFNoodleCutscene
  alias noodle_test_show_frame show_frame
  def show_frame(number)
    $noodle_test_frames << number
    noodle_test_show_frame(number)
  end
end

map = Marshal.load(File.binread(File.expand_path('../Data/Map037.rvdata2', __dir__)))
commands = map.instance_variable_get(:@events).fetch(1)
  .instance_variable_get(:@pages).fetch(1).instance_variable_get(:@list)
markers = %w[WCF_NOODLE_EATING_START WCF_NOODLE_INTRO_HOLD
  WCF_NOODLE_TV_STILL WCF_NOODLE_TV_REACH WCF_NOODLE_BED_RETURN
  WCF_NOODLE_TV_LOOP WCF_NOODLE_EATING_MONTAGE
  WCF_NOODLE_YAWN WCF_NOODLE_NINTH_APPROACH WCF_NOODLE_NINTH_BOWL
  WCF_NOODLE_TENTH_BOWL WCF_NOODLE_REST WCF_NOODLE_EATING_HIDE]
calls = markers.map do |marker|
  found = commands.each_with_index.select do |command, _|
    command.instance_variable_get(:@code) == 355 &&
      command.instance_variable_get(:@parameters)[0].to_s.include?(marker)
  end
  raise "Expected one #{marker}" unless found.size == 1
  found.first
end
indices = calls.map(&:last)
raise 'Wrong event order' unless indices == indices.sort
raise 'Noodle image hidden before fadeout' unless
  commands[indices.last - 1].instance_variable_get(:@code) == 221

scene = Scene_Map.new
SceneManager.scene = scene
interpreter = Game_Interpreter.new
fiber = Fiber.new do
  calls.each do |command, _|
    interpreter.instance_eval(command.instance_variable_get(:@parameters)[0])
    if command.instance_variable_get(:@parameters)[0].include?('WCF_NOODLE_TV_STILL')
      tv = scene.instance_variable_get(:@wcf_noodle_cutscene).instance_variable_get(:@tv)
      raise 'Wrong still TV frame' unless tv.bitmap.source.end_with?('/46.png')
    elsif command.instance_variable_get(:@parameters)[0].include?('WCF_NOODLE_TV_LOOP')
      tv = scene.instance_variable_get(:@wcf_noodle_cutscene).instance_variable_get(:@tv)
      raise 'TV loop did not start at 44' unless tv.bitmap.source.end_with?('/44.png')
      8.times { scene.update }
      raise 'TV loop did not reach 45' unless tv.bitmap.source.end_with?('/45.png')
    end
  end
end
frames_waited = 0
while fiber.alive?
  fiber.resume
  frames_waited += 1 if fiber.alive?
end

expected = [1, 43, 1] + (2..7).to_a + [8, 9] * 8 + (10..14).to_a +
  (16..23).to_a + [24, 25] * 8 + (26..36).to_a +
  [40, 37, 39, 38, 41, 42]
raise "Wrong frame sequence: #{$noodle_test_frames.inspect}" unless
  $noodle_test_frames == expected
raise "Wrong timing #{frames_waited}" unless frames_waited == 560
raise 'Viewports leaked' unless $noodle_test_viewports.all? { |vp| vp.dispose_count == 1 }
raise 'Sprites leaked' unless $noodle_test_sprites.all?(&:disposed?)
raise 'Bitmaps leaked' unless $noodle_test_bitmaps.all?(&:disposed?)
scene.terminate # Hiding during the event and then terminating must be safe.
raise 'Viewport disposed twice' unless $noodle_test_viewports.all? { |vp| vp.dispose_count == 1 }
puts "NOODLE_CUTSCENE_OK|frames=#{expected.size}|wait=#{frames_waited}|" \
  "loop8_9=8|loop24_25=8|tv=46,44,45|viewport_dispose=1|assets=present"
