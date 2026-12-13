# encoding: UTF-8
# Render the three sleeping frames directly from the original P3t.png.
# The artist's canvas is not a VX Ace 12x8 character grid, so use exact source
# rectangles instead of making or loading a second sprite sheet.
class Sprite_Character
  alias wcf_p3t_original_bitmap_position set_bitmap_position
  def set_bitmap_position
    if @character_name == "P3t" && (@character_index == 0 || @character_index == 1)
      @cw = 42
      @ch = 43
      self.ox = @cw / 2
      self.oy = @ch
    else
      wcf_p3t_original_bitmap_position
    end
  end

  alias wcf_p3t_original_src_rect update_src_rect
  def update_src_rect
    if @tile_id == 0 && @character_name == "P3t" &&
        (@character_index == 0 || @character_index == 1)
      pattern = @character.pattern < 3 ? @character.pattern : 1
      sy = @character_index == 0 ? 14 : 77
      self.src_rect.set(pattern * 42, sy, 42, 43)
    else
      wcf_p3t_original_src_rect
    end
  end
end
