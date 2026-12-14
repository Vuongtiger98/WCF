# encoding: UTF-8
# Noodle eating cutscene in HQ's room (Map 37, event 1, page 2).
# Keep only the current frame in memory; each source PNG is a full-screen image.

class WCFNoodleCutscene
  ROOT = 'Graphics/Pictures/Noodle/'

  def initialize
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 90
    @backdrop = Sprite.new(@viewport)
    @base = Sprite.new(@viewport)
    @frame = Sprite.new(@viewport)
    @shade = Sprite.new(@viewport)
    @tv = Sprite.new(@viewport)
    @tv_bitmaps = []
    @tv_tick = 0
    @tv_playing = false
    @backdrop.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    @backdrop.bitmap.fill_rect(@backdrop.bitmap.rect, Color.new(0, 0, 0))
    @base.bitmap = Bitmap.new(ROOT + 'base.png')
    @shade.bitmap = Bitmap.new(ROOT + 'Shade.png')
    left = (Graphics.width - @base.bitmap.width) / 2
    top = (Graphics.height - @base.bitmap.height) / 2
    [@base, @frame, @shade, @tv].each do |sprite|
      sprite.x = left
      sprite.y = top
    end
    @backdrop.z = 0
    @base.z = 1
    @frame.z = 2
    @shade.z = 3
    @tv.z = 4
    @shade.zoom_x = @base.bitmap.width.to_f / @shade.bitmap.width
    @shade.zoom_y = @base.bitmap.height.to_f / @shade.bitmap.height
    # The shading PNG has opaque purple areas; use it as a translucent tint
    # so the room and the character remain visible beneath it.
    @shade.opacity = 100
    show_frame(1)
  end

  def show_frame(number)
    bitmap = Bitmap.new(ROOT + number.to_s + '.png')
    previous = @frame.bitmap
    @frame.bitmap = bitmap
    previous.dispose if previous && !previous.disposed?
  end

  def show_tv_still
    clear_tv_bitmaps
    @tv_bitmaps = [Bitmap.new(ROOT + '46.png')]
    @tv.bitmap = @tv_bitmaps.first
  end

  def start_tv_loop
    clear_tv_bitmaps
    @tv_bitmaps = [Bitmap.new(ROOT + '44.png'), Bitmap.new(ROOT + '45.png')]
    @tv.bitmap = @tv_bitmaps.first
    @tv_tick = 0
    @tv_playing = true
  end

  def update
    return unless @tv_playing
    @tv_tick += 1
    @tv.bitmap = @tv_bitmaps[(@tv_tick / 8) % 2]
  end

  def clear_tv_bitmaps
    @tv_playing = false
    @tv.bitmap = nil
    @tv_bitmaps.each { |bitmap| bitmap.dispose unless bitmap.disposed? }
    @tv_bitmaps.clear
  end

  def dispose
    return if @disposed
    @disposed = true
    clear_tv_bitmaps
    [@tv, @shade, @frame, @base, @backdrop].each do |sprite|
      next unless sprite && !sprite.disposed?
      sprite.bitmap.dispose if sprite.bitmap && !sprite.bitmap.disposed?
      sprite.dispose
    end
    # RGSS3's Viewport has #dispose but no #disposed?.
    @viewport.dispose if @viewport
    @viewport = nil
  end
end

class Scene_Map < Scene_Base
  alias wcf_noodle_cutscene_terminate terminate
  alias wcf_noodle_cutscene_update update

  def update
    wcf_noodle_cutscene_update
    @wcf_noodle_cutscene.update if @wcf_noodle_cutscene
  end

  def wcf_noodle_cutscene_start
    wcf_noodle_cutscene_hide
    @wcf_noodle_cutscene = WCFNoodleCutscene.new
  end

  def wcf_noodle_cutscene_frame(number)
    @wcf_noodle_cutscene.show_frame(number) if @wcf_noodle_cutscene
  end

  def wcf_noodle_cutscene_tv_still
    @wcf_noodle_cutscene.show_tv_still if @wcf_noodle_cutscene
  end

  def wcf_noodle_cutscene_tv_loop
    @wcf_noodle_cutscene.start_tv_loop if @wcf_noodle_cutscene
  end

  def wcf_noodle_cutscene_hide
    return unless @wcf_noodle_cutscene
    @wcf_noodle_cutscene.dispose
    @wcf_noodle_cutscene = nil
  end

  def terminate
    wcf_noodle_cutscene_hide
    wcf_noodle_cutscene_terminate
  end
end

class Game_Interpreter
  def wcf_noodle_start
    SceneManager.scene.wcf_noodle_cutscene_start
  end

  def wcf_noodle_frame(number)
    SceneManager.scene.wcf_noodle_cutscene_frame(number)
  end

  def wcf_noodle_tv_still
    SceneManager.scene.wcf_noodle_cutscene_tv_still
  end

  def wcf_noodle_tv_loop
    SceneManager.scene.wcf_noodle_cutscene_tv_loop
  end

  def wcf_noodle_wait(frames)
    frames.times { Fiber.yield }
  end

  def wcf_noodle_montage
    (2..7).each { |number| wcf_noodle_frame(number); wcf_noodle_wait(6) }
    8.times do
      [8, 9].each { |number| wcf_noodle_frame(number); wcf_noodle_wait(10) }
    end
    (10..14).each { |number| wcf_noodle_frame(number); wcf_noodle_wait(6) }
    (16..23).each { |number| wcf_noodle_frame(number); wcf_noodle_wait(6) }
    8.times do
      [24, 25].each { |number| wcf_noodle_frame(number); wcf_noodle_wait(10) }
    end
    (26..36).each { |number| wcf_noodle_frame(number); wcf_noodle_wait(6) }
    wcf_noodle_frame(40)
    wcf_noodle_wait(18)
  end

  def wcf_noodle_hide
    SceneManager.scene.wcf_noodle_cutscene_hide
  end
end
