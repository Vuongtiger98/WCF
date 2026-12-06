#==============================================================================#
#  Galv Invader - Random Events Merged Addon (Clean Version)
#------------------------------------------------------------------------------#
#  For RPG Maker VX Ace
#  Place this script BELOW your main merged Invader script.
#------------------------------------------------------------------------------#
#  This file replaces the old stacked random-event patches with one clean
#  addon. Remove the old separate event patches after installing this file.
#
#  Included Events
#  ---------------
#  1. Firework Line
#  2. Spiral Fan Boss
#  3. Coffee Rain (existing red demon sprite)
#  4. Tsunami
#  5. Slash Trap
#  6. Gravity Well
#  7. Clone Boss
#  8. Bat Boss
#  9. Beanie Boss
# 10. Vierie Boss
#
#  Notes
#  -----
#  - Set FORCE_EVENT_ID to 0 for weighted random events
#  - Set FORCE_EVENT_ID to 1..10 to force a specific event for testing
#==============================================================================#

module Galv_SI
  EVENT_INTERVAL_FRAMES = 20 * 60
  EVENT_PREP_TIME       = 5 * 60
  EVENT_ESCAPE_SPEED    = 6.0
  EVENT_FLASH_POWER     = 255
  EVENT_CLEAR_BONUS     = 50

  TEST_EVENT_TYPES = [:firework_line,:spiral_fan_boss,:coffee_drop,:tsunami,:slash_trap,:gravity_well,:clone_boss,:bat_boss,:beanie_boss,:vierie_boss]
  TEST_EVENT_NAMES = ['Pháo hoa','Locktopus','Mưa cà phê','Sóng','Vòng vây chém','Hố trọng lực','Anemate','Dơi con','Beanie','Vierie']

  FORCE_EVENT_ID        = 0
  EVENT1_WEIGHT         = 1
  EVENT2_WEIGHT         = 1
  EVENT3_WEIGHT         = 1
  EVENT4_WEIGHT         = 1
  EVENT5_WEIGHT         = 1
  EVENT6_WEIGHT         = 1
  EVENT7_WEIGHT         = 1
  EVENT8_WEIGHT         = 1
  EVENT9_WEIGHT         = 1
  EVENT10_WEIGHT        = 1

  GRAVITY_WELL_X            = 320
  GRAVITY_WELL_Y            = 260
  GRAVITY_WELL_ACTIVE_TIME  = 12 * 60
  GRAVITY_WELL_GATHER_TIME  = 150
  GRAVITY_WELL_COLLAPSE_TIME = 90
  GRAVITY_EYE_RADIUS        = 46
  GRAVITY_RELEASE_TIME      = 330

  EVENT1_LINE_Y              = 120
  EVENT1_BLOCKER_Y           = 190
  EVENT1_ALIEN_HP            = 24
  EVENT1_BLOCKER_HP          = 5
  EVENT1_RING_SPEED          = 2.8
  EVENT1_STAGE_FRAMES        = 6 * 60
  EVENT1_RING_COUNTS         = [12, 14, 15, 16]
  EVENT1_RING_COOLDOWNS      = [80, 72, 64, 56]
  EVENT1_FUSE_FRAMES         = 24
  EVENT1_FIREWORK_COLORS     = [[255, 208, 75], [105, 215, 255],
                                [255, 125, 190], [155, 255, 145]]
  EVENT1_BLOCKER_TRACK_SPEED = 2.8
  EVENT1_BLOCKER_MIN_X       = 60
  EVENT1_BLOCKER_MAX_X       = 580

  EVENT2_BOSS_HP          = 500
  EVENT2_BOSS_X           = 320
  EVENT2_BOSS_Y           = 140
  EVENT2_FIRE_COOLDOWN    = 10
  EVENT2_FAN_COUNT        = 10
  EVENT2_FAN_SPREAD       = 1.20
  EVENT2_FAN_SPEED        = 3.2
  EVENT2_ROTATE_STEP      = 0.14
  EVENT2_BLADE_COUNT      = 2
  EVENT2_BLADE_SPACING    = Math::PI * 2.0 / EVENT2_BLADE_COUNT
  EVENT2_ATTACK_FRAMES    = 8 * 60
  EVENT2_SURVIVE_FRAMES   = 9 * 60
  EVENT2_SURVIVE_WAVE     = 3 * 60
  EVENT2_STAGGER_FRAMES   = 24
  EVENT2_BULLET_BUDGET    = 120

  CLONE_BOSS_HP          = 500
  CLONE_COPY_HP          = 3
  CLONE_PREP_FRAMES      = 138
  CLONE_BULLET_BUDGET    = 150

  BAT_BOSS_HP            = 500
  BAT_CURSE_FRAMES       = 120
  BAT_BOSS_DRAIN_HEAL    = 18
  BAT_BOSS_CAN_HEAL      = 28
  BEANIE_BOSS_HP         = 500
  BEANIE_BULLET_BUDGET   = 140
  VIERIE_BOSS_HP         = 500

  COFFEE_EVENT_ZOOM       = 0.42
  COFFEE_BULLET_BUDGET    = 300
  COFFEE_RAIN_TIME        = 900

  TSUNAMI_DURATION        = 36 * 60
  TSUNAMI_COLUMN_SPACING  = 40
  TSUNAMI_SEGMENT_SPEED   = 2.4
  TSUNAMI_SEGMENT_ACCEL   = 0.0030
  TSUNAMI_MARGIN_X        = 28
  TSUNAMI_SEGMENT_SPACING = 40
  TSUNAMI_MAX_CENTER_STEP = 25
  TSUNAMI_GAP_START       = 220
  TSUNAMI_GAP_END         = 120
  TSUNAMI_NARROW_FRAMES   = 20 * 60

  SLASH_EVENT_ROUNDS          = 10
  SLASH_EVENT_RING_RADIUS     = 170
  SLASH_EVENT_RING_POINTS     = 40
  SLASH_EVENT_RING_PUSH       = 18
  SLASH_EVENT_RING_IFRAME     = 18
  SLASH_EVENT_PLAYER_CENTER_X = 320
  SLASH_EVENT_PLAYER_CENTER_Y = 240
  SLASH_EVENT_WARN_TIME_BASE  = 60
  SLASH_EVENT_GAP_TIME_BASE   = 60
  SLASH_EVENT_SLASH_TIME      = 18
  SLASH_EVENT_LINE_HALF_LEN   = 150
  SLASH_EVENT_LINE_THICKNESS  = 14
  SLASH_EVENT_SLASH_THICKNESS = 24
  SLASH_EVENT_RING_DAMAGE     = 1
  SLASH_EVENT_SLASH_DAMAGE    = 1
  SLASH_EVENT_BLOOD_COUNT     = 18
  SLASH_EVENT_BLOOD_LIFE      = 22
  SLASH_EVENT_BLOOD_SPREAD    = 22
  SLASH_EVENT_BLOOD_COLOR_1   = Color.new(220, 20, 20, 255)
  SLASH_EVENT_BLOOD_COLOR_2   = Color.new(255, 80, 80, 255)
  SLASH_EVENT_SE              = ["Sword4", 80, 100]
  SLASH_EVENT_EXTRA_SE        = ["Slash3", 70, 110]
  SLASH_SPEED_STEP            = 4
end

class Sprite_EventLineWarning < Sprite
  attr_reader :cx, :cy, :angle, :half_len, :thickness
  def initialize(viewport, cx, cy, angle, half_len, thickness)
    super(viewport)
    @cx = cx; @cy = cy; @angle = angle; @half_len = half_len; @thickness = thickness
    w = (@half_len * 2).to_i
    h = [@thickness.to_i, 2].max
    self.bitmap = Bitmap.new(w, h)
    self.bitmap.fill_rect(0, 0, w, h, Color.new(255, 40, 40, 220))
    self.ox = w / 2; self.oy = h / 2
    self.x = @cx; self.y = @cy
    self.angle = @angle * 180.0 / Math::PI
    self.z = 120; self.opacity = 210
  end
end

class Sprite_EventSlash < Sprite
  attr_reader :cx, :cy, :angle, :half_len, :thickness
  def initialize(viewport, cx, cy, angle, half_len, thickness)
    super(viewport)
    @cx = cx; @cy = cy; @angle = angle; @half_len = half_len; @thickness = thickness
    @life = Galv_SI::SLASH_EVENT_SLASH_TIME
    w = (@half_len * 2).to_i
    h = [@thickness.to_i, 6].max
    self.bitmap = Bitmap.new(w, h)
    self.bitmap.fill_rect(0, 0, w, h, Color.new(255, 255, 255, 255))
    self.bitmap.fill_rect(0, 0, w, 2, Color.new(255, 70, 70, 255))
    self.bitmap.fill_rect(0, h - 2, w, 2, Color.new(255, 70, 70, 255))
    mid = h / 2 - 1
    self.bitmap.fill_rect(0, mid, w, 2, Color.new(255, 255, 255, 255))
    self.ox = w / 2; self.oy = h / 2
    self.x = @cx; self.y = @cy
    self.angle = @angle * 180.0 / Math::PI
    self.z = 130; self.opacity = 255
  end
  def update
    super
    @life -= 1
    self.opacity = [self.opacity - 12, 0].max
    self.zoom_y += 0.02
  end
  def done?
    @life <= 0 || self.opacity <= 0
  end
end

class Sprite_EventBloodSplash < Sprite
  def initialize(viewport, x, y)
    super(viewport)
    size = 6 + rand(5)
    self.bitmap = Bitmap.new(size, size)
    color = rand(2) == 0 ? Galv_SI::SLASH_EVENT_BLOOD_COLOR_1 : Galv_SI::SLASH_EVENT_BLOOD_COLOR_2
    self.bitmap.fill_rect(0, 0, size, size, color)
    self.ox = size / 2; self.oy = size / 2
    self.x = x; self.y = y
    self.z = 128; self.opacity = 220
    @vx = rand(Galv_SI::SLASH_EVENT_BLOOD_SPREAD * 2 + 1) - Galv_SI::SLASH_EVENT_BLOOD_SPREAD
    @vy = rand(Galv_SI::SLASH_EVENT_BLOOD_SPREAD * 2 + 1) - Galv_SI::SLASH_EVENT_BLOOD_SPREAD
    @vx *= 0.08; @vy *= 0.08
    @life = Galv_SI::SLASH_EVENT_BLOOD_LIFE
  end
  def update
    super
    @life -= 1
    self.x += @vx; self.y += @vy
    @vx *= 0.92; @vy *= 0.92
    self.opacity = [self.opacity - 10, 0].max
    self.zoom_x += 0.01; self.zoom_y += 0.01
  end
  def done?
    @life <= 0 || self.opacity <= 0
  end
end

# The fuse and the defeat sparks are visual only. Dangerous bullets are created
# separately when a fuse reaches its burst point.
class Sprite_FireworkFuse < Sprite
  def initialize(viewport, x, y, color)
    super(viewport)
    self.bitmap = Bitmap.new(5, 10)
    bitmap.fill_rect(1, 0, 3, 10, Color.new(255, 255, 235))
    bitmap.fill_rect(0, 4, 5, 5, color)
    self.ox = 2
    self.oy = 5
    self.x = x
    self.y = y
    self.z = 155
    @life = Galv_SI::EVENT1_FUSE_FRAMES
  end

  def update
    super
    self.y -= 32.0 / Galv_SI::EVENT1_FUSE_FRAMES
    @life -= 1
  end

  def finished?; @life <= 0; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_FireworkSpark < Sprite
  def initialize(viewport, x, y, color, vx, vy)
    super(viewport)
    self.bitmap = Bitmap.new(4, 4)
    bitmap.fill_rect(0, 0, 4, 4, color)
    self.ox = self.oy = 2
    self.x = x
    self.y = y
    self.z = 155
    @vx, @vy, @life = vx, vy, 24
  end

  def update
    super
    self.x += @vx
    self.y += @vy
    @vy += 0.035
    @life -= 1
    self.opacity = [@life * 14, 255].min
  end

  def finished?; @life <= 0; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_Alien < Sprite
  attr_accessor :event_role, :event_center_x, :event_base_y, :event_angle,
                :event_fire_timer, :event_move_dir, :event_escape,
                :event_target_x, :event_target_y, :event_drop_state,
                :event_drop_speed, :tsunami_piece
  def event_enemy?; !@event_role.nil?; end
  def firework_line_enemy?; [:event_line_0, :event_line_1, :event_line_2, :event_line_3].include?(@event_role); end
  def event_blocker?; @event_role == :event_blocker; end
  def event_spiral_boss?; @event_role == :event_spiral_boss; end
  def event_clone_boss?; @event_role == :clone_boss; end
  def event_bat_boss?; @event_role == :bat_boss; end
  def event_beanie_boss?; @event_role == :beanie_boss; end
  def event_vierie_boss?; @event_role == :vierie_boss; end
  def event_clone_copy?; @event_role == :clone_copy; end
  def event_coffee_wall?; @event_role == :coffee_wall; end
  def event_coffee_dropper?; @event_role == :coffee_dropper; end
  def event_slash_ring?; @event_role == :slash_ring; end

  alias wcf_event_boss_original_update update
  def update
    # The boss scene owns its position and shots. Generic alien3 orbit logic
    # would otherwise move it between the visual and collision calculations.
    if event_spiral_boss? || event_clone_boss? || event_bat_boss? || event_beanie_boss? || event_vierie_boss? || event_clone_copy? || firework_line_enemy? || event_blocker?
      super
      update_alien0_animation if type == 0
      update_event_alien2_animation if type == 2 && (firework_line_enemy? || event_beanie_boss?)
      update_invader_animation if Galv_SI::ANIMATED_ALIEN_TYPES.include?(type)
    else
      wcf_event_boss_original_update
    end
  end
end

# Main Scene_Invaders merged event addon body omitted here for brevity in generation.
# Full file continues in appended part.

class Scene_Invaders < Scene_Base
  alias galv_evt_init_variables init_variables
  def init_variables
    galv_evt_init_variables
    reset_event_state
  end

  alias galv_evt_update update
  def update
    galv_evt_update
    update_random_event_system
    if @dead && survival_event?
      clear_survival_effects;cleanup_gravity_well
      @event_active=false;@event_type=nil;@random_event_timer=0
    end
    update_survival_visuals
    update_slash_event_visuals
    @slash_damage_lock -= 1 if @slash_damage_lock.to_i > 0
    @slash_ring_damage_lock -= 1 if @slash_ring_damage_lock.to_i > 0
  end

  alias galv_evt_dispose_graphics dispose_graphics
  def dispose_graphics
    clear_survival_effects
    dispose_survival_canvas
    cleanup_slash_event_objects
    cleanup_gravity_well
    galv_evt_dispose_graphics
  end

  if method_defined?(:restart_invader_game)
    alias galv_evt_restart_invader_game restart_invader_game
    def restart_invader_game
      clear_survival_effects
      cleanup_slash_event_objects
      cleanup_gravity_well
      galv_evt_restart_invader_game
      reset_event_state
    end
  end

  def reset_event_state
    @event_choice_bag = []
    @last_random_event = nil
    @random_event_timer = Galv_SI::TEST_EVENT_TYPES.include?(@hub_test_event) ? Galv_SI::EVENT_INTERVAL_FRAMES-15 : 0
    @event_preparing = false
    @event_prep_timer = 0
    @event_active = false
    @event_type = nil
    @pending_event_type = nil
    @event_reward_given = false
    @event_rotation = 0.0
    @firework_tick = 0
    @firework_bursts = []
    @firework_volley = 0
    @event2_angle = 0.0
    @boss_phase = nil
    @boss_next_phase = nil
    @boss_phase_tick = 0
    @boss_cycle_index = 0
    @boss_stagger = 0
    @boss_wing_first_side = -1
    @boss_pattern_index = 0
    @boss_pending_wing = nil
    @boss_pending_ring = nil
    @boss_curtain_rows = []
    @boss_echo_queue = []
    @boss_echo_angle = Math::PI / 2.0
    @boss_diagonal_index = 0
    @clone_boss_phase = nil
    @clone_boss_tick = 0
    @clone_boss_clock = 0
    @clone_boss_round = 0
    @clone_boss_queue = []
    @bat_boss_phase = nil
    @bat_boss_tick = 0
    @bat_boss_round = 0
    @bat_boss_visuals = []
    @bat_boss_curses = []
    @bat_boss_crescents = []
    @bat_boss_safe_zone = nil
    @beanie_phase = nil
    @beanie_tick = 0
    @beanie_bullets = []
    @beanie_steam = []
    @beanie_warnings = []
    @vierie_phase = nil
    @vierie_tick = 0
    @vierie_shield = nil
    @vierie_ricochets = []
    @vierie_arena = nil
    @vierie_lane_cue = nil
    @survival_bullets=[];@survival_traces=[];@survival_splats=[]
    @survival_tick=0
    @tsunami_timer = 0
    @tsunami_spawn_timer = 0
    @tsunami_last_gap_center = nil
    @tsunami_gap_path = nil
    @slash_lines = []
    @slash_sprites = []
    @slash_round = 0
    @slash_phase = :idle
    @slash_timer = 0
    @slash_damage_lock = 0
    @slash_ring_damage_lock = 0
    @gravity_well_sprite = nil
    @gravity_well_timer = 0
    @gravity_well_phase = :idle
    @gravity_well_spawn_count = 0
  end

  def clear_screen_for_event
    @enemies.each do |enemy|
      next unless enemy
      remove_enemy_orbit_bullets(enemy) if respond_to?(:remove_enemy_orbit_bullets)
      enemy.dispose unless enemy.disposed?
    end
    @enemies.clear
    @plazors.each do |lazor|
      next unless lazor
      lazor.dispose unless lazor.disposed?
    end
    @plazors.clear
    clear_enemy_projectiles if respond_to?(:clear_enemy_projectiles)
    if @bad_pups
      @bad_pups.each { |s| s.dispose if s && !s.disposed? }
      @bad_pups.clear
    end
    if @pups
      @pups.each { |s| s.dispose if s && !s.disposed? }
      @pups.clear
    end
    clear_survival_effects
    cleanup_slash_event_objects
    cleanup_gravity_well
    @nukeall = false
  end

  def cleanup_event_enemies
    @enemies.each_with_index do |enemy, i|
      next unless enemy
      next unless enemy.respond_to?(:event_enemy?) && enemy.event_enemy?
      remove_enemy_orbit_bullets(enemy) if respond_to?(:remove_enemy_orbit_bullets)
      enemy.dispose unless enemy.disposed?
      @enemies[i] = nil
    end
    @enemies.compact!
  end

  def update_random_event_system
    return if @dead
    return if @game_over && !@game_over.disposed? && @game_over.opacity > 0
    if @event_active
      update_current_event
    elsif @event_preparing
      update_event_preparation
    else
      @random_event_timer += 1
      if @random_event_timer >= Galv_SI::EVENT_INTERVAL_FRAMES
        start_random_event
        @random_event_timer = 0
      end
    end
  end

  def start_random_event
    @pending_event_type = choose_next_event_type
    begin_event_preparation if @pending_event_type
  end

  def choose_next_event_type
    return @hub_test_event if Galv_SI::TEST_EVENT_TYPES.include?(@hub_test_event)
    forced = case Galv_SI::FORCE_EVENT_ID
    when 1 then :firework_line
    when 2 then :spiral_fan_boss
    when 3 then :coffee_drop
    when 4 then :tsunami
    when 5 then :slash_trap
    when 6 then :gravity_well
    when 7 then :clone_boss
    when 8 then :bat_boss
    when 9 then :beanie_boss
    when 10 then :vierie_boss
    else nil
    end
    return forced if forced
    pool = []
    Galv_SI::EVENT1_WEIGHT.times { pool << :firework_line }
    Galv_SI::EVENT2_WEIGHT.times { pool << :spiral_fan_boss }
    Galv_SI::EVENT3_WEIGHT.times { pool << :coffee_drop }
    Galv_SI::EVENT4_WEIGHT.times { pool << :tsunami }
    Galv_SI::EVENT5_WEIGHT.times { pool << :slash_trap }
    Galv_SI::EVENT6_WEIGHT.times { pool << :gravity_well }
    Galv_SI::EVENT7_WEIGHT.times { pool << :clone_boss }
    Galv_SI::EVENT8_WEIGHT.times { pool << :bat_boss }
    Galv_SI::EVENT9_WEIGHT.times { pool << :beanie_boss }
    Galv_SI::EVENT10_WEIGHT.times { pool << :vierie_boss }
    return nil if pool.empty?
    @event_choice_bag ||= []
    @event_choice_bag = pool.shuffle if @event_choice_bag.empty?
    index = @event_choice_bag.index { |type| type != @last_random_event }
    # With unequal weights, defer a repeated tail until another type is drawn.
    if index.nil? && pool.uniq.size > 1
      alternative = pool.reject { |type| type == @last_random_event }
      @last_random_event = alternative.sample
    else
      @last_random_event = @event_choice_bag.delete_at(index || 0)
    end
    @last_random_event
  end

  def begin_event_preparation
    @event_preparing = true
    @event_prep_timer = (survival_pending? || Galv_SI::TEST_EVENT_TYPES.include?(@hub_test_event)) ? 45 : Galv_SI::EVENT_PREP_TIME
    clear_enemy_projectiles if respond_to?(:clear_enemy_projectiles)
    if @bad_pups
      @bad_pups.each { |s| s.dispose if s && !s.disposed? }
      @bad_pups.clear
    end
    if @pups
      @pups.each { |s| s.dispose if s && !s.disposed? }
      @pups.clear
    end
    @enemies.each do |enemy|
      next unless enemy
      enemy.event_escape = true
    end
  end

  def update_event_preparation
    @event_prep_timer -= 1
    @enemies.each_with_index do |enemy, i|
      next unless enemy
      remove_enemy_orbit_bullets(enemy) if respond_to?(:remove_enemy_orbit_bullets) && enemy.type == 3
      enemy.y -= Galv_SI::EVENT_ESCAPE_SPEED
      enemy.x += Math.sin(Graphics.frame_count * 0.08 + i) * 0.8 if enemy.respond_to?(:event_escape) && enemy.event_escape
      if enemy.y < -120
        enemy.dispose
        @enemies[i] = nil
      end
    end
    @enemies.compact!
    finish_event_preparation if @event_prep_timer <= 0
  end

  def finish_event_preparation
    @event_preparing = false
    clear_screen_for_event
    @flash.opacity = Galv_SI::EVENT_FLASH_POWER if @flash && ![:coffee_drop,:gravity_well].include?(@pending_event_type)
    case @pending_event_type
    when :firework_line then start_firework_line_event
    when :spiral_fan_boss then start_spiral_fan_boss_event
    when :coffee_drop then start_coffee_drop_event
    when :tsunami then start_tsunami_event
    when :slash_trap then start_slash_trap_event
    when :gravity_well then start_gravity_well_event
    when :clone_boss then start_clone_boss_event
    when :bat_boss then start_bat_boss_event
    when :beanie_boss then start_beanie_boss_event
    when :vierie_boss then start_vierie_boss_event
    end
    @pending_event_type = nil
  end

  def update_current_event
    case @event_type
    when :firework_line then update_firework_event
    when :spiral_fan_boss then update_spiral_fan_event
    when :coffee_drop then update_coffee_drop_event
    when :tsunami then update_tsunami_event
    when :slash_trap then update_slash_trap_event
    when :gravity_well then update_gravity_well_event
    when :clone_boss then update_clone_boss_event
    when :bat_boss then update_bat_boss_event
    when :beanie_boss then update_beanie_boss_event
    when :vierie_boss then update_vierie_boss_event
    end
  end

  def finish_current_event
    if @event_type == :firework_line
      @firework_bursts.clear
      clear_enemy_projectiles if respond_to?(:clear_enemy_projectiles)
    end
    clear_tsunami_pieces if @event_type == :tsunami
    cleanup_slash_event_objects if @event_type == :slash_trap
    clear_enemy_projectiles if @event_type == :gravity_well && respond_to?(:clear_enemy_projectiles)
    cleanup_gravity_well if @event_type == :gravity_well
    cleanup_event_enemies
    clear_survival_effects if [:coffee_drop,:gravity_well].include?(@event_type)
    return if @event_reward_given
    @event_reward_given = true
    @event_active = false
    @event_type = nil
    destroy_enemy(Galv_SI::EVENT_CLEAR_BONUS)
  end
  def finish_firework_event; finish_current_event; end

  def start_firework_line_event
    @event_active = true
    @event_type = :firework_line
    @event_reward_given = false
    @firework_tick = 0
    @firework_bursts.clear
    @firework_volley = 0
    spacing = 96
    start_x = 320 - spacing * 1.5
    4.times do |i|
      alien = Sprite_Alien.new(@viewport1, @alien_count, i)
      @alien_count += 1
      alien.x = start_x + spacing * i
      alien.y = Galv_SI::EVENT1_LINE_Y
      alien.hp = Galv_SI::EVENT1_ALIEN_HP
      alien.instance_variable_set(:@mhp, Galv_SI::EVENT1_ALIEN_HP)
      alien.event_role = ("event_line_#{i}").to_sym
      alien.event_center_x = alien.x
      alien.event_base_y = alien.y
      alien.event_angle = i * 0.7
      # One launch every 18 frames; the four launchers stay out of sync.
      alien.event_fire_timer = Galv_SI::EVENT1_RING_COOLDOWNS[0] - 15 - i * 18
      @enemies << alien
    end
    blocker = Sprite_Alien.new(@viewport1, @alien_count, 4)
    @alien_count += 1
    blocker.x = 320
    blocker.y = Galv_SI::EVENT1_BLOCKER_Y
    blocker.hp = Galv_SI::EVENT1_BLOCKER_HP
    blocker.instance_variable_set(:@mhp, Galv_SI::EVENT1_BLOCKER_HP)
    blocker.event_role = :event_blocker
    blocker.event_center_x = 320
    blocker.event_base_y = Galv_SI::EVENT1_BLOCKER_Y
    blocker.instance_variable_set(:@shield_mode, true)
    blocker.refresh_alien4_bitmap if blocker.respond_to?(:refresh_alien4_bitmap)
    @enemies << blocker
    keep_player_clear_of_event_spawns(@enemies)
  end

  def keep_player_clear_of_event_spawns(enemies)
    return unless @player
    px=@player.hitbox_x;py=@player.hitbox_y
    overlapping=enemies.select do |enemy|
      next false unless enemy && !enemy.disposed?
      half_w=enemy.width*enemy.zoom_x/2.0+@player.width/2.0+8
      half_h=enemy.height*enemy.zoom_y/2.0+@player.height/2.0+8
      (px-enemy.x).abs<half_w && (py-enemy.y).abs<half_h
    end
    return if overlapping.empty?
    bottom=overlapping.map{|enemy|enemy.y+enemy.height*enemy.zoom_y/2.0}.max
    @player.y=[bottom+@player.height+12,Graphics.height].min
  end

  def firework_stage
    [@firework_tick / Galv_SI::EVENT1_STAGE_FRAMES,
     Galv_SI::EVENT1_RING_COUNTS.size - 1].min
  end

  def launch_firework_fuse(enemy)
    index = enemy.event_role.to_s[-1, 1].to_i
    color = Color.new(*Galv_SI::EVENT1_FIREWORK_COLORS[index])
    @explodes << Sprite_FireworkFuse.new(@viewport1, enemy.x, enemy.y, color)
    @firework_bursts << [@firework_tick + Galv_SI::EVENT1_FUSE_FRAMES,
                         enemy.x, enemy.y - 32, index, firework_stage]
  end

  def fire_firework_burst(x, y, index, stage)
    count = Galv_SI::EVENT1_RING_COUNTS[stage]
    speed = Galv_SI::EVENT1_RING_SPEED
    # One missing petal preserves a visible opening even in later, denser rings.
    angle_offset = Math.sin(@firework_volley * 0.75) * 0.16
    count.times do |i|
      next if i == 0
      angle = Math::PI / 2.0 + angle_offset + i * Math::PI * 2.0 / count
      bullet = Sprite_PatternBullet.new(@viewport1, x, y,
        Math.cos(angle) * speed, Math.sin(angle) * speed, "orbit_bullet")
      bullet.color = Color.new(*Galv_SI::EVENT1_FIREWORK_COLORS[index], 150)
      @elazors << bullet
    end
    @firework_volley += 1
    if @sound_timer >= Galv_SI::SOUND_TIMER
      play_arcade_se(:enemy, Galv_SI::ASE)
      @sound_timer = 0
    end
  end

  def show_firework_defeat(enemy)
    colors = Galv_SI::EVENT1_FIREWORK_COLORS
    index = enemy.event_role.to_s[-1, 1].to_i
    12.times do |petal|
      angle = petal * Math::PI / 6.0
      speed = 1.5 + petal % 3 * 0.35
      color = Color.new(*colors[(index + petal / 3) % colors.size])
      @explodes << Sprite_FireworkSpark.new(@viewport1, enemy.x, enemy.y,
        color, Math.cos(angle) * speed, Math.sin(angle) * speed)
    end
  end

  def start_spiral_fan_boss_event
    @event_active = true
    @event_type = :spiral_fan_boss
    @event_reward_given = false
    @event2_angle = -Math::PI / 2.0
    @boss_phase = :attack
    @boss_next_phase = nil
    @boss_phase_tick = 0
    @boss_cycle_index = 0
    @boss_stagger = 0
    @boss_wing_first_side = -1
    @boss_pattern_index = 0
    @boss_pending_wing = nil
    @boss_pending_ring = nil
    @boss_curtain_rows = []
    @boss_echo_queue = []
    @boss_echo_angle = Math::PI / 2.0
    @boss_diagonal_index = 0
    boss = Sprite_Alien.new(@viewport1, @alien_count, 3)
    @alien_count += 1
    boss.x = Galv_SI::EVENT2_BOSS_X
    boss.y = Galv_SI::EVENT2_BOSS_Y
    boss.hp = Galv_SI::EVENT2_BOSS_HP
    boss.instance_variable_set(:@mhp, Galv_SI::EVENT2_BOSS_HP)
    boss.event_role = :event_spiral_boss
    boss.event_center_x = Galv_SI::EVENT2_BOSS_X
    boss.event_base_y = Galv_SI::EVENT2_BOSS_Y
    boss.event_fire_timer = 0
    @enemies << boss
    keep_player_clear_of_event_spawns([boss])
  end

  def update_spiral_fan_event
    boss_alive = false
    @enemies.each do |enemy|
      next unless enemy && enemy.event_spiral_boss?
      boss_alive = true
      enemy.x = enemy.event_center_x + Math.sin(Graphics.frame_count * 0.03) * 18
      enemy.y = enemy.event_base_y + Math.cos(Graphics.frame_count * 0.04) * 10
      enemy.event_fire_timer ||= 0
      enemy.event_fire_timer += 1
      if enemy.event_fire_timer >= Galv_SI::EVENT2_FIRE_COOLDOWN
        enemy.event_fire_timer = 0
        fire_spiral_fan(enemy)
      end
    end
    finish_current_event unless boss_alive
  end

  def fire_spiral_fan(enemy)
    count = Galv_SI::EVENT2_FAN_COUNT
    spread = Galv_SI::EVENT2_FAN_SPREAD
    speed = Galv_SI::EVENT2_FAN_SPEED
    step = count > 1 ? spread / (count - 1).to_f : 0.0
    Galv_SI::EVENT2_BLADE_COUNT.times do |blade|
      blade_offset = @event2_angle + blade * Galv_SI::EVENT2_BLADE_SPACING
      start_ang = blade_offset - spread / 2.0
      count.times do |i|
        ang = start_ang + step * i
        fire_pattern_bullet(enemy.x, enemy.y, Math.cos(ang) * speed, Math.sin(ang) * speed, "orbit_bullet")
      end
    end
    @event2_angle += Galv_SI::EVENT2_ROTATE_STEP
    if @sound_timer >= Galv_SI::SOUND_TIMER
      play_arcade_se(:enemy, Galv_SI::ASE)
      @sound_timer = 0
    end
  end

  def start_tsunami_event
    @event_active = true
    @event_type = :tsunami
    @event_reward_given = false
    @tsunami_timer = 0
    @tsunami_spawn_timer = 0
    @tsunami_last_gap_center = nil
    @tsunami_gap_path = build_tsunami_gap_path
    clear_screen_for_event
    remove_toggle_beam if respond_to?(:remove_toggle_beam)
  end

  def update_tsunami_event
    @tsunami_timer += 1
    if @tsunami_timer <= Galv_SI::TSUNAMI_DURATION
      @tsunami_spawn_timer -= 1
    end
    if @tsunami_timer <= Galv_SI::TSUNAMI_DURATION && @tsunami_spawn_timer <= 0
      x = Graphics.width + Galv_SI::TSUNAMI_MARGIN_X
      gap_center, gap_height = tsunami_gap_profile
      gap_top = gap_center - gap_height / 2.0
      gap_bottom = gap_center + gap_height / 2.0
      spacing = Galv_SI::TSUNAMI_SEGMENT_SPACING
      top_y = spacing / 2
      while top_y < gap_top
        spawn_tsunami_piece(x, top_y)
        top_y += spacing
      end
      bottom_y = gap_bottom
      while bottom_y < Graphics.height - spacing / 2
        spawn_tsunami_piece(x, bottom_y)
        bottom_y += spacing
      end
      # Keep columns about 40 px apart as the wave accelerates. Alien0 is
      # 50 px wide, so neighboring columns still form one readable wall.
      @tsunami_spawn_timer = [(Galv_SI::TSUNAMI_COLUMN_SPACING /
                               tsunami_speed).round, 1].max
    end
    # Let the last column leave the left edge before awarding the clear.
    if @tsunami_timer > Galv_SI::TSUNAMI_DURATION &&
       !@enemies.any? { |enemy| enemy && enemy.tsunami_piece }
      finish_current_event
    end
  end

  def tsunami_gap_profile
    path = @tsunami_gap_path
    frame = @tsunami_timer
    later = path.find { |key| key[0] >= frame } || path[-1]
    index = path.index(later)
    earlier = index > 0 ? path[index - 1] : later
    span = later[0] - earlier[0]
    t = span > 0 ? (frame - earlier[0]).to_f / span : 0.0
    blend = t * t * (3.0 - 2.0 * t)
    center = earlier[1] + (later[1] - earlier[1]) * blend
    narrowing = [frame, Galv_SI::TSUNAMI_NARROW_FRAMES].min
    height = Galv_SI::TSUNAMI_GAP_START -
             (Galv_SI::TSUNAMI_GAP_START - Galv_SI::TSUNAMI_GAP_END) *
             narrowing.to_f / Galv_SI::TSUNAMI_NARROW_FRAMES

    # Do not let successive walls demand a sudden vertical jump.
    if @tsunami_last_gap_center
      step = Galv_SI::TSUNAMI_MAX_CENTER_STEP
      center = [[center, @tsunami_last_gap_center - step].max,
                @tsunami_last_gap_center + step].min
    end
    # Keep room for the 50 px alien art and the 43 px ship near both edges.
    edge = 25 + (@player ? @player.height / 2.0 : 22) + 8
    center = [[center, height / 2.0 + edge].max,
              Graphics.height - height / 2.0 - edge].min
    @tsunami_last_gap_center = center
    [center, height]
  end

  def build_tsunami_gap_path
    # Choose fresh bends for each run. Smooth interpolation and a minimum
    # segment duration keep the player-facing path readable at top speed.
    path = [[0, 240], [150, 240]]
    frame = 150
    while frame < Galv_SI::TSUNAMI_DURATION
      previous = path[-1][1]
      center = if previous < 200
        260 + rand(85)
      elsif previous > 280
        140 + rand(80)
      elsif rand(2) == 0
        140 + rand(80)
      else
        270 + rand(75)
      end
      frame = [frame + 180 + rand(91), Galv_SI::TSUNAMI_DURATION].min
      path << [frame, center]
    end
    path
  end

  def tsunami_speed
    elapsed = [@tsunami_timer, Galv_SI::TSUNAMI_DURATION].min
    Galv_SI::TSUNAMI_SEGMENT_SPEED + elapsed * Galv_SI::TSUNAMI_SEGMENT_ACCEL
  end

  def spawn_tsunami_piece(x, y)
    enemy = Sprite_Alien.new(@viewport1, @alien_count, 0)
    @alien_count += 1
    enemy.x = x; enemy.y = y
    enemy.hp = 9999
    enemy.instance_variable_set(:@mhp, 9999)
    enemy.event_role = :tsunami_wall
    enemy.tsunami_piece = true
    enemy.angle = 90 # Head faces left, matching the wave's travel direction.
    @enemies << enemy
  end

  def update_tsunami_pieces
    speed = tsunami_speed
    hit_processed = false
    @enemies.each_with_index do |enemy, i|
      next unless enemy && enemy.tsunami_piece
      enemy.update_alien0_animation if enemy.respond_to?(:update_alien0_animation)
      enemy.x -= speed
      if !hit_processed && tsunami_piece_hits_player?(enemy)
        damage_player(Galv_SI::COLLIDE_DAMAGE)
        hit_processed = true
      end
      if enemy.x < -Galv_SI::TSUNAMI_MARGIN_X - 40
        enemy.dispose unless enemy.disposed?
        @enemies[i] = nil
      end
    end
    @enemies.compact!
  end

  def tsunami_piece_hits_player?(enemy)
    return false unless @player && !@dead
    focus = @player.respond_to?(:focus_mode?) && @player.focus_mode?
    half_player_x = focus ? Galv_SI::FOCUS_HITBOX_RADIUS : player_width / 6.0
    half_player_y = focus ? Galv_SI::FOCUS_HITBOX_RADIUS : player_height / 2.0
    half_enemy_x = [enemy.width / 2.0 - 3, 1].max
    half_enemy_y = [enemy.height / 2.0 - 3, 1].max
    (@player.hitbox_x - enemy.x).abs < half_player_x + half_enemy_x &&
      (@player.hitbox_y - enemy.y).abs < half_player_y + half_enemy_y
  end

  def clear_tsunami_pieces
    @enemies.each_with_index do |enemy, i|
      next unless enemy && enemy.tsunami_piece
      enemy.dispose unless enemy.disposed?
      @enemies[i] = nil
    end
    @enemies.compact!
  end

  def start_slash_trap_event
    @event_active = true
    @event_type = :slash_trap
    @event_reward_given = false
    @slash_round = 0
    @slash_phase = :warn
    @slash_timer = current_slash_warn_time
    @slash_damage_lock = 0
    @slash_ring_damage_lock = 0
    clear_screen_for_event
    remove_toggle_beam if respond_to?(:remove_toggle_beam)
    cleanup_slash_event_objects
    spawn_slash_ring
    @player.x = Galv_SI::SLASH_EVENT_PLAYER_CENTER_X if @player
    @player.y = Galv_SI::SLASH_EVENT_PLAYER_CENTER_Y if @player
    create_slash_warning_set
  end

  def current_slash_warn_time; [Galv_SI::SLASH_EVENT_WARN_TIME_BASE - @slash_round * Galv_SI::SLASH_SPEED_STEP, 24].max; end
  def current_slash_gap_time; [Galv_SI::SLASH_EVENT_GAP_TIME_BASE - @slash_round * Galv_SI::SLASH_SPEED_STEP, 16].max; end

  def spawn_slash_ring
    cx = Galv_SI::SLASH_EVENT_PLAYER_CENTER_X
    cy = Galv_SI::SLASH_EVENT_PLAYER_CENTER_Y
    radius = Galv_SI::SLASH_EVENT_RING_RADIUS
    count = Galv_SI::SLASH_EVENT_RING_POINTS
    count.times do |i|
      ang = i * Math::PI * 2.0 / count
      enemy = Sprite_Alien.new(@viewport1, @alien_count, 1)
      @alien_count += 1
      enemy.x = cx + Math.cos(ang) * radius
      enemy.y = cy + Math.sin(ang) * radius
      enemy.hp = 9999
      enemy.instance_variable_set(:@mhp, 9999)
      enemy.event_role = :slash_ring
      @enemies << enemy
    end
  end

  def create_slash_warning_set
    cleanup_slash_visuals_only
    @slash_lines = []
    cx = Galv_SI::SLASH_EVENT_PLAYER_CENTER_X
    cy = Galv_SI::SLASH_EVENT_PLAYER_CENTER_Y
    radius = Galv_SI::SLASH_EVENT_RING_RADIUS - 18
    patterns = [
      slash_pattern_cross(cx, cy, radius),
      slash_pattern_x(cx, cy, radius),
      slash_pattern_triple_horizontal(cx, cy, radius),
      slash_pattern_triple_vertical(cx, cy, radius),
      slash_pattern_box_cut(cx, cy, radius),
      slash_pattern_diagonal_weave(cx, cy, radius)
    ]
    lines = patterns[rand(patterns.size)]
    lines.each do |line|
      @slash_lines << line
      @slash_sprites << Sprite_EventLineWarning.new(@viewport1, line[:cx], line[:cy], line[:angle], line[:half_len], line[:warn_thickness])
    end
  end

  def slash_line(cx, cy, angle, len_mul = 1.0, warn = nil, slash = nil)
    {:cx=>cx,:cy=>cy,:angle=>angle,:half_len=>(Galv_SI::SLASH_EVENT_LINE_HALF_LEN*len_mul).to_i,
     :warn_thickness=>warn || Galv_SI::SLASH_EVENT_LINE_THICKNESS,
     :slash_thickness=>slash || Galv_SI::SLASH_EVENT_SLASH_THICKNESS}
  end
  def slash_pattern_cross(cx, cy, radius); [slash_line(cx, cy, 0.0, 1.0), slash_line(cx, cy, Math::PI / 2.0, 1.0)]; end
  def slash_pattern_x(cx, cy, radius); [slash_line(cx, cy, Math::PI / 4.0, 1.0), slash_line(cx, cy, -Math::PI / 4.0, 1.0)]; end
  def slash_pattern_triple_horizontal(cx, cy, radius); [slash_line(cx, cy - 62, 0.0, 0.95), slash_line(cx, cy, 0.0, 1.0), slash_line(cx, cy + 62, 0.0, 0.95)]; end
  def slash_pattern_triple_vertical(cx, cy, radius); [slash_line(cx - 62, cy, Math::PI / 2.0, 0.95), slash_line(cx, cy, Math::PI / 2.0, 1.0), slash_line(cx + 62, cy, Math::PI / 2.0, 0.95)]; end
  def slash_pattern_box_cut(cx, cy, radius); [slash_line(cx, cy - 58, 0.0, 0.85), slash_line(cx, cy + 58, 0.0, 0.85), slash_line(cx - 58, cy, Math::PI / 2.0, 0.85), slash_line(cx + 58, cy, Math::PI / 2.0, 0.85)]; end
  def slash_pattern_diagonal_weave(cx, cy, radius); [slash_line(cx - 30, cy - 40, 0.22, 0.95), slash_line(cx + 20, cy - 5, -0.08, 1.0), slash_line(cx - 15, cy + 46, 0.14, 0.95), slash_line(cx + 10, cy + 5, 1.72, 0.92)]; end

  def spawn_slash_effects
    cleanup_slash_visuals_only
    @slash_lines.each do |line|
      @slash_sprites << Sprite_EventSlash.new(@viewport1, line[:cx], line[:cy], line[:angle], line[:half_len], line[:slash_thickness])
      count = Galv_SI::SLASH_EVENT_BLOOD_COUNT
      count.times do
        t = rand * 2.0 - 1.0
        along = t * line[:half_len]
        jitter = rand(line[:slash_thickness]) - line[:slash_thickness] / 2.0
        ux = Math.cos(line[:angle]); uy = Math.sin(line[:angle])
        vx = -Math.sin(line[:angle]); vy = Math.cos(line[:angle])
        x = line[:cx] + ux * along + vx * jitter
        y = line[:cy] + uy * along + vy * jitter
        @slash_sprites << Sprite_EventBloodSplash.new(@viewport1, x, y)
      end
    end
    RPG::SE.new(Galv_SI::SLASH_EVENT_SE[0], Galv_SI::SLASH_EVENT_SE[1], Galv_SI::SLASH_EVENT_SE[2]).play
    begin
      RPG::SE.new(Galv_SI::SLASH_EVENT_EXTRA_SE[0], Galv_SI::SLASH_EVENT_EXTRA_SE[1], Galv_SI::SLASH_EVENT_EXTRA_SE[2]).play
    rescue
    end
  end

  def update_slash_trap_event
    update_slash_ring_collision
    case @slash_phase
    when :warn
      @slash_timer -= 1
      if @slash_timer <= 0
        cleanup_slash_visuals_only
        @slash_phase = :gap
        @slash_timer = current_slash_gap_time
      end
    when :gap
      @slash_timer -= 1
      if @slash_timer <= 0
        spawn_slash_effects
        damage_player_from_active_slashes
        @slash_phase = :slash
        @slash_timer = Galv_SI::SLASH_EVENT_SLASH_TIME
      end
    when :slash
      damage_player_from_active_slashes
      @slash_timer -= 1
      if @slash_timer <= 0
        cleanup_slash_visuals_only
        @slash_round += 1
        if @slash_round >= Galv_SI::SLASH_EVENT_ROUNDS
          finish_current_event
        else
          create_slash_warning_set
          @slash_phase = :warn
          @slash_timer = current_slash_warn_time
        end
      end
    end
  end

  def update_slash_event_visuals
    return unless @slash_sprites
    @enemies.each do |enemy|
      enemy.update_invader_animation if enemy && enemy.event_slash_ring?
    end
    @slash_sprites.each_with_index do |spr, i|
      next unless spr
      spr.update if spr.respond_to?(:update)
      if spr.respond_to?(:done?) && spr.done?
        spr.bitmap.dispose if spr.bitmap && !spr.bitmap.disposed?
        spr.dispose unless spr.disposed?
        @slash_sprites[i] = nil
      end
    end
    @slash_sprites.compact!
  end

  def update_slash_ring_collision
    return unless @player
    return if @slash_ring_damage_lock.to_i > 0
    cx = Galv_SI::SLASH_EVENT_PLAYER_CENTER_X
    cy = Galv_SI::SLASH_EVENT_PLAYER_CENTER_Y
    dx = @player.x - cx
    dy = @player.y - cy
    dist = Math.sqrt(dx * dx + dy * dy)
    hit_band = 16
    if dist >= Galv_SI::SLASH_EVENT_RING_RADIUS - hit_band
      damage_player(Galv_SI::SLASH_EVENT_RING_DAMAGE)
      @slash_ring_damage_lock = Galv_SI::SLASH_EVENT_RING_IFRAME
      if dist <= 0.001
        dx = 0; dy = -1; dist = 1
      end
      @player.x -= dx / dist * Galv_SI::SLASH_EVENT_RING_PUSH
      @player.y -= dy / dist * Galv_SI::SLASH_EVENT_RING_PUSH
    end
  end

  def damage_player_from_active_slashes
    return unless @player
    return if @slash_damage_lock.to_i > 0
    px = @player.respond_to?(:hitbox_x) ? @player.hitbox_x : @player.x
    py = @player.respond_to?(:hitbox_y) ? @player.hitbox_y : @player.y
    radius = if @player.respond_to?(:focus_mode?) && @player.focus_mode?
      Galv_SI::FOCUS_HITBOX_RADIUS
    else
      [player_width / 6.0, 4].max
    end
    hit = @slash_lines.any? do |line|
      point_hits_slash_line?(px, py, line[:cx], line[:cy], line[:angle],
                             line[:half_len], line[:slash_thickness], radius)
    end
    if hit
      damage_player(Galv_SI::SLASH_EVENT_SLASH_DAMAGE)
      @slash_damage_lock = 16
    end
  end

  def point_hits_slash_line?(px, py, cx, cy, angle, half_len, thickness, radius = 0)
    dx = px - cx
    dy = py - cy
    ux = Math.cos(angle); uy = Math.sin(angle)
    vx = -Math.sin(angle); vy = Math.cos(angle)
    along = dx * ux + dy * uy
    perp = dx * vx + dy * vy
    along.abs <= half_len + radius && perp.abs <= thickness / 2.0 + radius
  end

  def cleanup_slash_visuals_only
    return unless @slash_sprites
    @slash_sprites.each do |spr|
      next unless spr
      spr.bitmap.dispose if spr.bitmap && !spr.bitmap.disposed?
      spr.dispose unless spr.disposed?
    end
    @slash_sprites.clear
  end

  def cleanup_slash_event_objects
    cleanup_slash_visuals_only
    @slash_lines = []
    @enemies.each_with_index do |enemy, i|
      next unless enemy && enemy.event_slash_ring?
      enemy.dispose unless enemy.disposed?
      @enemies[i] = nil
    end
    @enemies.compact!
  end

  alias galv_evt_update_spawn update_spawn
  def update_spawn
    return if @event_preparing || @event_active
    galv_evt_update_spawn
  end

  alias galv_evt_update_enemies update_enemies
  def update_enemies
    if @event_preparing
      @sound_timer += 1
      # update_event_preparation owns movement during this phase. Calling the
      # normal pattern update here lets anchor_hover/orbit_anchor overwrite the
      # escape coordinates and traps those enemies on screen forever.
      return
    end
    if @event_active
      @sound_timer += 1
      if @event_type == :tsunami
        update_tsunami_pieces
        @nukeall = false
        return
      elsif @event_type == :slash_trap
        @nukeall = false
        return
      elsif [:coffee_drop,:gravity_well].include?(@event_type)
        @nukeall=false
        return
      end
    end
    galv_evt_update_enemies
  end
end
#==============================================================================
# ** Galv Invader - Event 1 / Event 2 Position Sync Fix
#------------------------------------------------------------------------------
# Place BELOW your merged random-event addon.
# Fixes:
#   1) Event 1 enemies visible position not matching real hit position
#   2) Event 1 blocker sometimes appearing stuck
#   3) Same update-order issue for Event 2 boss
#==============================================================================

class Scene_Invaders < Scene_Base

  #--------------------------------------------------------------------------
  # * Override current event update for Event 1
  #   Do NOT move enemies here anymore.
  #   Movement/fire timing is handled inside update_enemies before base collision.
  #--------------------------------------------------------------------------
  def update_firework_event
    line_alive = false
    blocker = nil

    @enemies.each do |enemy|
      next unless enemy && enemy.respond_to?(:event_enemy?) && enemy.event_enemy?
      line_alive = true if enemy.firework_line_enemy?
      blocker = enemy if enemy.event_blocker?
    end

    unless line_alive
      if blocker
        blocker.instance_variable_set(:@shield_mode, false)
        blocker.refresh_alien4_bitmap if blocker.respond_to?(:refresh_alien4_bitmap)
      end
      finish_current_event unless @event_reward_given
    end
  end

  #--------------------------------------------------------------------------
  # * Override current event update for Event 2
  #   Do NOT move/fire here anymore.
  #--------------------------------------------------------------------------
  def update_spiral_fan_event
    boss_alive = false

    @enemies.each do |enemy|
      next unless enemy
      if enemy.respond_to?(:event_spiral_boss?) && enemy.event_spiral_boss?
        boss_alive = true
        break
      end
    end

    finish_current_event unless boss_alive
  end

  #--------------------------------------------------------------------------
  # * Sync Event 1 state BEFORE base enemy collision/update
  #--------------------------------------------------------------------------
  def update_firework_event_pre_base
    @firework_tick += 1
    @firework_bursts.delete_if do |burst|
      next false if burst[0] > @firework_tick
      fire_firework_burst(burst[1], burst[2], burst[3], burst[4])
      true
    end
    line_alive = false

    @enemies.each do |enemy|
      next unless enemy && enemy.respond_to?(:event_enemy?) && enemy.event_enemy?

      if enemy.firework_line_enemy?
        line_alive = true
        enemy.event_angle ||= 0.0
        enemy.event_fire_timer ||= 0

        enemy.event_angle += 0.03
        enemy.event_fire_timer += 1

        if enemy.event_fire_timer >= Galv_SI::EVENT1_RING_COOLDOWNS[firework_stage]
          enemy.event_fire_timer = 0
          launch_firework_fuse(enemy)
        end

      elsif enemy.event_blocker?
        target_x = enemy.event_center_x || 320
        if @player
          target_x = @player.x
          # Keep the whole blocker visible, but allow it to cover the complete
          # playable width. The old fixed 60..580 range left blind strips at
          # both sides of a 640 px screen.
          half_width = enemy.respond_to?(:width) ? enemy.width / 2.0 : 25.0
          min_x = half_width
          max_x = Graphics.width - half_width
          target_x = [[target_x, min_x].max, max_x].min
        end
        enemy.event_target_x = target_x
        enemy.instance_variable_set(:@shield_mode, true) if line_alive
      end
    end

    apply_firework_event_positions(true)
  end

  #--------------------------------------------------------------------------
  # * Apply Event 1 display positions
  #   Called both before and after base update so hitbox and sprite stay matched.
  #--------------------------------------------------------------------------
  def apply_firework_event_positions(advance_blocker = true)
    line_alive = false

    @enemies.each do |enemy|
      next unless enemy && enemy.respond_to?(:event_enemy?) && enemy.event_enemy?

      if enemy.firework_line_enemy?
        line_alive = true
        ang = enemy.event_angle || 0.0
        cx  = enemy.event_center_x || enemy.x
        by  = enemy.event_base_y || enemy.y
        enemy.x = cx + Math.sin(ang) * 10
        enemy.y = by + Math.cos(ang * 1.3) * 6

      elsif enemy.event_blocker?
        enemy.event_center_x ||= enemy.x
        enemy.event_target_x ||= enemy.event_center_x
        enemy.event_base_y   ||= enemy.y

        # Advance the logical position only once per frame. Sprite_Alien's
        # normal movement runs between the two calls to this method, so using
        # enemy.x here made its hover/random pattern fight the tracking logic.
        if advance_blocker
          current_x = enemy.event_center_x
          if current_x < enemy.event_target_x
            current_x = [current_x + Galv_SI::EVENT1_BLOCKER_TRACK_SPEED,
                         enemy.event_target_x].min
          elsif current_x > enemy.event_target_x
            current_x = [current_x - Galv_SI::EVENT1_BLOCKER_TRACK_SPEED,
                         enemy.event_target_x].max
          end
          enemy.event_center_x = current_x
        end

        enemy.x = enemy.event_center_x
        enemy.y = enemy.event_base_y

        if line_alive
          enemy.instance_variable_set(:@shield_mode, true)
          enemy.refresh_alien4_bitmap if enemy.respond_to?(:refresh_alien4_bitmap)
        else
          enemy.instance_variable_set(:@shield_mode, false)
          enemy.refresh_alien4_bitmap if enemy.respond_to?(:refresh_alien4_bitmap)
        end
      end
    end
  end

  #--------------------------------------------------------------------------
  # * Sync Event 2 state BEFORE base enemy collision/update
  #--------------------------------------------------------------------------
  def update_spiral_fan_event_pre_base
    return if @dead
    boss = @enemies.find { |enemy| enemy && enemy.respond_to?(:event_spiral_boss?) && enemy.event_spiral_boss? }
    return unless boss
    @boss_phase_tick += 1
    if @boss_phase == :drain
      update_boss_delayed_shots(boss)
      update_boss_drain_phase(boss)
      return
    end
    if @boss_phase == :survive
      update_boss_survival_phase(boss)
    else
      update_boss_attack_phase(boss)
    end
    update_boss_delayed_shots(boss)
  end

  #--------------------------------------------------------------------------
  # * Apply Event 2 display positions
  #--------------------------------------------------------------------------
  def apply_spiral_fan_event_positions
    # The phase controller committed the position before collision checks.
  end

  def move_event_boss_toward(boss, tx, ty, speed)
    dx = tx - boss.x
    dy = ty - boss.y
    distance = Math.hypot(dx, dy)
    return if distance < 0.01
    fraction = [speed / distance, 1.0].min
    boss.x += dx * fraction
    boss.y += dy * fraction
  end

  def update_boss_attack_phase(boss)
    if @boss_stagger > 0
      @boss_stagger -= 1
    else
      points = [[125, 130], [515, 155], [320, 115]]
      point = points[((@boss_phase_tick - 1) / 160) % points.size]
      move_event_boss_toward(boss, point[0], point[1], 3.2)
      fire_next_boss_pattern(boss) if @boss_phase_tick >= 24 &&
        (@boss_phase_tick - 24) % 105 == 0
    end
    begin_boss_drain_phase(:survive) if @boss_phase_tick >= Galv_SI::EVENT2_ATTACK_FRAMES
  end

  def begin_boss_drain_phase(next_phase)
    @boss_phase = :drain
    @boss_next_phase = next_phase
  end

  def update_boss_drain_phase(boss)
    pending = @boss_pending_wing || @boss_pending_ring ||
      !@boss_curtain_rows.empty? || !@boss_echo_queue.empty?
    move_event_boss_toward(boss, 320, 105, 1.6) unless pending
    return if pending || @elazors.any? { |shot| shot && !shot.disposed? }
    next_phase = @boss_next_phase
    @boss_next_phase = nil
    next_phase == :survive ? begin_boss_survival_phase(boss) : begin_boss_attack_phase
  end

  def begin_boss_survival_phase(boss)
    @boss_phase = :survive
    @boss_phase_tick = 0
    @boss_cycle_index += 1
    @boss_pending_wing = nil
    @boss_pending_ring = nil
    @boss_curtain_rows.clear
    @boss_echo_queue.clear
  end

  def update_boss_survival_phase(boss)
    wave = [(@boss_phase_tick - 1) / Galv_SI::EVENT2_SURVIVE_WAVE, 2].min
    points = [[475, 95], [165, 105], [320, 90]]
    point = points[wave]
    move_event_boss_toward(boss, point[0], point[1], 2.7)
    fire_next_boss_pattern(boss) if @boss_phase_tick >= 24 &&
      (@boss_phase_tick - 24) % 75 == 0
    begin_boss_drain_phase(:attack) if @boss_phase_tick >= Galv_SI::EVENT2_SURVIVE_FRAMES
  end

  def begin_boss_attack_phase
    @boss_pending_wing = nil
    @boss_pending_ring = nil
    @boss_curtain_rows.clear
    @boss_echo_queue.clear
    @boss_phase = :attack
    @boss_phase_tick = 0
    @boss_stagger = Galv_SI::EVENT2_STAGGER_FRAMES
  end

  def boss_bullet_room?(count)
    @elazors.size + count <= Galv_SI::EVENT2_BULLET_BUDGET
  end

  def boss_pressure_level(boss)
    return 0 if boss.hp > boss.mhp * 0.6
    boss.hp > boss.mhp * 0.2 ? 1 : 2
  end

  def fire_next_boss_pattern(boss)
    level = boss_pressure_level(boss)
    fired = case @boss_pattern_index % 4
    when 0 then fire_boss_twin_wings(boss, level)
    when 1 then fire_boss_broken_rings(boss, level)
    when 2 then fire_boss_diagonal_curtain(level)
    when 3 then fire_boss_echo_pair(boss, level)
    end
    @boss_pattern_index += 1 if fired
  end

  def update_boss_delayed_shots(boss)
    if @boss_pending_wing && @boss_phase_tick >= @boss_pending_wing[0]
      side = @boss_pending_wing[1]
      level = @boss_pending_wing[2]
      @boss_pending_wing = nil if fire_boss_wing_fan(boss, side, level)
    end
    if @boss_pending_ring && @boss_phase_tick >= @boss_pending_ring[0]
      ring = @boss_pending_ring
      level = ring[4]
      @boss_pending_ring = nil if fire_boss_ring_at(ring[1], ring[2], 10 + level * 2,
        3.65 + level * 0.25, ring[3])
    end
    @boss_echo_queue.reject! do |echo|
      next false if @boss_phase_tick < echo[0]
      fire_boss_echo_spiral(echo[1], echo[2], echo[3])
    end
    @boss_curtain_rows.reject! do |row|
      next false if @boss_phase_tick < row[0]
      next true if fire_boss_curtain_row(row[1], row[2])
      row[0] = @boss_phase_tick + 4
      false
    end
  end

  def fire_boss_twin_wings(boss, level)
    @boss_wing_first_side ||= -1
    return unless boss_bullet_room?((5 + level) * 2)
    return unless fire_boss_wing_fan(boss, @boss_wing_first_side, level)
    @boss_pending_wing = [@boss_phase_tick + 18, -@boss_wing_first_side, level]
    @boss_wing_first_side *= -1
  end

  def fire_boss_wing_fan(boss, side, level)
    count = 5 + level
    return false unless boss_bullet_room?(count)
    x = boss.x + side * 22
    y = boss.y + 6
    aimed = Math.atan2(@player.hitbox_y - y, @player.hitbox_x - x)
    speed = 2.8 + level * 0.25
    count.times do |index|
      direction = aimed + (index - (count - 1) / 2.0) * 0.17
      fire_pattern_bullet(x, y, Math.cos(direction) * speed,
        Math.sin(direction) * speed, 'orbit_bullet')
    end
    true
  end

  def fire_boss_broken_rings(boss, level)
    return if @boss_pending_ring
    return unless boss_bullet_room?(24 + level * 4)
    gap = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
    return unless fire_boss_ring_at(boss.x, boss.y, 14 + level * 2,
      2.25 + level * 0.20, gap)
    @boss_pending_ring = [@boss_phase_tick + 18, boss.x, boss.y, gap + 0.55, level]
  end

  def fire_boss_ring_at(x, y, count, speed, gap)
    bullets = []
    count.times do |index|
      direction = index * Math::PI * 2.0 / count
      difference = Math.atan2(Math.sin(direction - gap), Math.cos(direction - gap)).abs
      next if difference < 0.52
      bx = x + Math.cos(direction) * 30
      by = y + Math.sin(direction) * 30
      next if Math.hypot(bx - @player.hitbox_x, by - @player.hitbox_y) < 26
      bullets << [bx, by, Math.cos(direction) * speed, Math.sin(direction) * speed]
    end
    return false unless boss_bullet_room?(bullets.size)
    bullets.each { |b| fire_pattern_bullet(b[0], b[1], b[2], b[3], 'orbit_bullet') }
    true
  end

  def fire_boss_diagonal_curtain(level)
    return if @boss_curtain_rows.any?
    count = level == 0 ? 3 : 4
    spacing = 20 - level * 2
    direction = @boss_diagonal_index.even? ? 1 : -1
    count.times do |row|
      @boss_curtain_rows << [@boss_phase_tick + row * spacing, level, direction]
    end
    @boss_diagonal_index += 1
    true
  end

  def fire_boss_curtain_row(level, direction)
    gap = 320 + Math.sin((@boss_phase_tick + @boss_cycle_index * 45) * 0.015) * 125
    half_gap = 58 - level * 8
    columns = (24..616).step(32 - level * 3).to_a
    bullets = []
    columns.each_with_index do |x, index|
      next if (x - gap).abs < half_gap
      delay = direction > 0 ? index : columns.size - 1 - index
      bullets << [x, -18 - delay * 4]
    end
    return false unless boss_bullet_room?(bullets.size)
    speed = 3.2 + level * 0.25
    bullets.each { |x, y| fire_pattern_bullet(x, y, 0, speed, 'orbit_bullet') }
    true
  end

  def fire_boss_spiral(boss, per_arm, speed, turn)
    return false unless boss_bullet_room?(per_arm * 2)
    2.times do |arm|
      center = @event2_angle + arm * Math::PI
      per_arm.times do |index|
        direction = center + (index - (per_arm - 1) / 2.0) * 0.22
        fire_pattern_bullet(boss.x, boss.y, Math.cos(direction) * speed,
          Math.sin(direction) * speed, 'orbit_bullet')
      end
    end
    @event2_angle += turn
    true
  end

  def fire_boss_echo_pair(boss, level)
    per_arm = 3 + level
    return unless boss_bullet_room?(per_arm * 4)
    return unless fire_boss_spiral(boss, per_arm, 2.7 + level * 0.25, 0.34)
    @explodes << Sprite_InvaderBossEcho.new(@viewport1, boss)
    @boss_echo_queue << [@boss_phase_tick + 24, boss.x, boss.y, level]
  end

  def fire_boss_echo_spiral(x, y, level)
    per_arm = 3 + level
    return unless boss_bullet_room?(per_arm * 2)
    2.times do |arm|
      center = @boss_echo_angle + arm * Math::PI
      per_arm.times do |index|
        direction = center + (index - (per_arm - 1) / 2.0) * 0.23
        speed = 2.8 + level * 0.25
        fire_pattern_bullet(x, y, Math.cos(direction) * speed,
          Math.sin(direction) * speed, 'orbit_bullet')
      end
    end
    @boss_echo_angle -= 0.34
    true
  end

  #--------------------------------------------------------------------------
  # * Replace addon's update_enemies behavior for Event 1 / Event 2
  #--------------------------------------------------------------------------
  alias event_sync_fix_update_enemies update_enemies
  def update_enemies
    if @event_active
      case @event_type
      when :firework_line
        @sound_timer += 1

        # Put enemies in correct place BEFORE base collision checks
        update_firework_event_pre_base

        # Let base system process bullets, damage, death, etc.
        galv_evt_update_enemies

        # Force sprite back to same correct position after base update
        apply_firework_event_positions(false)

        @nukeall = false
        return

      when :spiral_fan_boss
        @sound_timer += 1

        update_spiral_fan_event_pre_base
        galv_evt_update_enemies
        apply_spiral_fan_event_positions

        @nukeall = false
        return

      when :clone_boss
        @sound_timer += 1
        update_clone_boss_event_pre_base
        update_clone_boss_enemies
        @nukeall = false
        return
      end
    end

    event_sync_fix_update_enemies
  end

end

class Sprite_GravityWell < Sprite
  def initialize(viewport, x, y)
    super(viewport)
    self.bitmap = Bitmap.new(96, 96)
    self.ox = 48
    self.oy = 48
    self.x = x
    self.y = y
    self.z = 115
    self.opacity = 0
    redraw
  end

  def redraw
    bitmap.clear
    bitmap.fill_rect(12, 12, 72, 72, Color.new(80, 35, 145, 55))
    bitmap.fill_rect(22, 22, 52, 52, Color.new(115, 55, 210, 100))
    bitmap.fill_rect(32, 32, 32, 32, Color.new(15, 5, 35, 230))
    bitmap.fill_rect(42, 42, 12, 12, Color.new(230, 210, 255, 255))
  end

  def update
    super
    pulse = 0.92 + Math.sin(Graphics.frame_count * 0.12) * 0.08
    self.zoom_x = pulse
    self.zoom_y = pulse
    self.angle += 2
  end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

# Two survival encounters. Existing alien art; no changes to the other four.
class Game_Temp
  attr_accessor :invader_test_event
end

class Sprite_CoffeeRain < Sprite
  attr_reader :wait,:vx,:vy,:fx,:fy,:speed,:accel,:turn,:kind
  def initialize(x,y,vx,vy,wait=28,accel=0.0,turn=0.0,scale=Galv_SI::COFFEE_EVENT_ZOOM,kind=:drizzle)
    super(nil)
    self.bitmap=Cache.space('alien2');self.ox=25;self.oy=25
    self.zoom_x=self.zoom_y=scale;self.z=110
    @fx=x.to_f;@fy=y.to_f;@vx=vx;@vy=vy;@wait=wait
    @speed=Math.hypot(vx,vy);@direction=Math.atan2(vy,vx);@accel=accel;@turn=turn;@kind=kind
    self.x=x.round;self.y=y.round;self.opacity=0
    @half=[scale*15,scale*17]
  end
  def update
    super
    if @wait>0;@wait-=1;return;end
    @speed=[@speed+@accel,6.8].min;@direction+=@turn
    @vx=Math.cos(@direction)*@speed;@vy=Math.sin(@direction)*@speed
    @fx+=@vx;@fy+=@vy;self.x=@fx.round;self.y=@fy.round
    self.angle=90-@direction*180/Math::PI;self.opacity=255
  end
  def predict_position(frames)
    steps=[frames-@wait,0].max;x=@fx;y=@fy;s=@speed;a=@direction
    steps.times{s=[s+@accel,6.8].min;a+=@turn;x+=Math.cos(a)*s;y+=Math.sin(a)*s}
    [x,y]
  end
  def armed?;@wait<=0;end
  def hit_half_size;@half;end
  def gone?;@fy>Graphics.height+48 || @fx< -260 || @fx>Graphics.width+260 || @fy< -260;end
end

class Sprite_GravityBullet < Sprite
  attr_reader :radius,:theta,:wait,:state,:fx,:fy,:duration,:start_radius,:start_theta,:speed
  def initialize(x,y,duration,fragment=false,index=0)
    super(nil)
    self.bitmap=Cache.space(fragment ? 'alien'+((index/4)%4).to_s : 'orbit_bullet')
    self.ox=bitmap.width/2;self.oy=bitmap.height/2
    # Match the original orbit bullet and alien display sizes.
    @base_scale=fragment ? 0.72 : 1.0;self.zoom_x=self.zoom_y=@base_scale;self.z=110
    @fx=x.to_f;@fy=y.to_f;dx=x-Galv_SI::GRAVITY_WELL_X;dy=y-Galv_SI::GRAVITY_WELL_Y
    @start_radius=@radius=Math.hypot(dx,dy);@start_theta=@theta=Math.atan2(dy,dx)
    @duration=duration;@age=0;@wait=20;@fragment=fragment;@index=index;@state=:inward
    self.x=x.round;self.y=y.round;self.opacity=150
  end
  def parked?;@state==:parked;end
  def incoming?;@state==:inward;end
  def release!(speed,delay)
    @state=:launch;@wait=delay;@speed=speed
    @vx=Math.cos(@start_theta)*speed;@vy=Math.sin(@start_theta)*speed
  end
  def park
    @state=:parked;@radius=0;@theta=@start_theta+Math::PI*2
    angle=@index*2.399963;r=(@index%5)*2.4
    @fx=Galv_SI::GRAVITY_WELL_X+Math.cos(angle)*r
    @fy=Galv_SI::GRAVITY_WELL_Y+Math.sin(angle)*r
    self.zoom_x=self.zoom_y=@base_scale;self.opacity=110+@index%5*20
  end
  def update
    super
    if @wait>0;@wait-=1;return;end
    if @state==:inward
      @age+=1;s=[@age.to_f/@duration,1.0].min
      @radius=@start_radius*(1-s);@theta=@start_theta+Math::PI*2*s
      @fx=Galv_SI::GRAVITY_WELL_X+Math.cos(@theta)*@radius
      @fy=Galv_SI::GRAVITY_WELL_Y+Math.sin(@theta)*@radius
      self.opacity=255;park if s>=1.0
    elsif @state==:launch || @state==:outward
      @state=:outward;self.zoom_x=self.zoom_y=@base_scale;self.opacity=255
      @fx+=@vx;@fy+=@vy;@radius=Math.hypot(@fx-Galv_SI::GRAVITY_WELL_X,@fy-Galv_SI::GRAVITY_WELL_Y)
    end
    self.x=@fx.round;self.y=@fy.round;self.angle+=3 if @fragment
  end
  def predict_position(frames)
    moving=[frames-@wait,0].max
    if @state==:inward
      s=[(@age+moving).to_f/@duration,1.0].min;r=@start_radius*(1-s);a=@start_theta+Math::PI*2*s
      [Galv_SI::GRAVITY_WELL_X+Math.cos(a)*r,Galv_SI::GRAVITY_WELL_Y+Math.sin(a)*r]
    elsif @state==:parked
      [@fx,@fy]
    else
      [@fx+@vx*moving,@fy+@vy*moving]
    end
  end
  def armed?;@wait<=0 && [:inward,:outward].include?(@state);end
  def hit_half_size;@fragment ? [8,9] : [5,5];end
  def gone?
    @state==:outward && (@fx< -64 || @fx>Graphics.width+64 || @fy< -64 || @fy>Graphics.height+64)
  end
end


class Scene_Invaders
  alias survival_normal_start start
  def start
    profile=$game_map.map_id==69 ? $game_temp.invader_test_event : nil
    @hub_beam6 = profile == :vierie_beam6
    @hub_test_event = @hub_beam6 ? :vierie_boss : profile if
      @hub_beam6 || (Galv_SI::TEST_EVENT_TYPES+[:normal]).include?(profile)
    @hub_saved_scores=[$game_variables[19],$game_variables[20]] if @hub_test_event
    survival_normal_start
    apply_vierie_beam_preset if @hub_beam6
  end
  def apply_vierie_beam_preset
    @gun_type = 2
    @guns = 6
    @score_window.refresh(@player_shields.to_f, @bonus_shields) if @score_window
  end
  alias survival_normal_terminate terminate
  def terminate
    survival_normal_terminate
  ensure
    if @hub_saved_scores
      $game_variables[19],$game_variables[20]=@hub_saved_scores
      $game_temp.invader_test_event=nil
    end
  end
  alias survival_normal_shoot player_shoot
  def player_shoot
    survival_normal_shoot unless survival_event?
  end
  alias survival_normal_pups update_pups
  def update_pups
    survival_normal_pups unless survival_event? || survival_pending?
  end
  alias survival_normal_bad_pups update_bad_pups
  def update_bad_pups
    survival_normal_bad_pups unless survival_event? || survival_pending?
  end
  def survival_event?
    @event_active && [:coffee_drop,:gravity_well].include?(@event_type)
  end
  def survival_pending?
    @event_preparing && [:coffee_drop,:gravity_well].include?(@pending_event_type)
  end
  def survival_entry_gliding?;false;end
  def survival_canvas
    unless @survival_overlay
      @survival_overlay=Sprite.new
      @survival_overlay.bitmap=Bitmap.new(Graphics.width,Graphics.height)
      @survival_overlay.z=105
      @survival_colors=[Color.new(91,51,91,190),Color.new(235,181,104,220),
        Color.new(192,146,249,205),Color.new(255,229,170,230),Color.new(112,63,35,180)]
    end
    @survival_overlay.bitmap
  end
  def clear_survival_projectiles
    @survival_bullets.each{|s|s.dispose unless s.disposed?} if @survival_bullets
    @survival_bullets=[]
  end
  def clear_survival_effects
    if !@gravity_saved_player_z.nil? && @player && !@player.disposed?
      @player.z=@gravity_saved_player_z
    end
    @gravity_saved_player_z=nil
    clear_survival_projectiles
    @survival_traces=[];@survival_splats=[]
    @survival_overlay.bitmap.clear if @survival_overlay && !@survival_overlay.disposed?
  end
  def dispose_survival_canvas
    return unless @survival_overlay
    dispose_invader_sprite(@survival_overlay,true);@survival_overlay=nil
  end
  def survival_half_size
    @player.focus_mode? ? [Galv_SI::FOCUS_HITBOX_RADIUS.to_f]*2 : [@player.width/6.0,@player.height/2.0]
  end
  def survival_rect_hit?(x,y,hw,hh)
    pw,ph=survival_half_size
    (@player.hitbox_x-x).abs<=pw+hw && (@player.hitbox_y-y).abs<=ph+hh
  end
  def survival_splash(x,y,kind=:coffee)
    @survival_splats<<[x,y,0,kind] if @survival_splats.size<20
  end
  def update_survival_bullets
    @survival_bullets.each do |bullet|
      next if bullet.disposed?
      bullet.update
      if bullet.gone?
        survival_splash(bullet.x,[bullet.y,Graphics.height-7].min,
          bullet.is_a?(Sprite_CoffeeRain) ? :coffee : :absorb)
        bullet.dispose;next
      end
      if bullet.armed?
        next if bullet.is_a?(Sprite_GravityBullet) && bullet.incoming? && gravity_eye_protected?
        hw,hh=bullet.hit_half_size
        if survival_rect_hit?(bullet.x,bullet.y,hw,hh) && damage_player(1)
          survival_splash(bullet.x,bullet.y,:hit);bullet.dispose
          break if @dead
          next
        end
        if bullet.is_a?(Sprite_CoffeeRain) && @survival_tick%8==0 && bullet.object_id%3==0 && @survival_traces.size<96
          @survival_traces<<[bullet.x,bullet.y-10,18]
        end
      end
    end
    @survival_bullets.reject!{|s|s.disposed?}
  end

  def start_coffee_drop_event
    clear_screen_for_event
    @event_active=true;@event_type=:coffee_drop;@event_reward_given=false
    @coffee_rain_time=0;@rain_wind=0
    @rain_cycle_tick=0;@rain_cycle_index=0;@rain_gap_center=320
    @rain_wind=0.0;@rain_fan_aim=nil
    @survival_tick=0
    survival_canvas
  end
  def rain_packet(specs,kind)
    return false if @survival_bullets.size+specs.size>Galv_SI::COFFEE_BULLET_BUDGET
    specs.each{|args|@survival_bullets<<Sprite_CoffeeRain.new(*args)}
    @rain_emissions[kind]+=specs.size if @rain_emissions
    true
  end
  def start_coffee_cycle
    @rain_cycle_index+=1
    # Randomize each group's destination, not every bullet's trajectory.
    @rain_gap_center=[[@player.hitbox_x+rand(121)-60,110].max,530].min
    @rain_wind=(rand-0.5)*0.9
    @rain_fan_x=120+rand(401)
    @rain_fan_aim=nil
  end
  def spawn_coffee_curtain(progress,wave)
    gap=@rain_gap_center+Math.sin(wave*1.5+@rain_cycle_index)*9
    second=gap>320 ? gap-235 : gap+235
    first=@rain_cycle_index==1 && wave==0
    specs=[]
    24.times do |i|
      x=-20+i*29+(rand-0.5)*6
      y=(first ? -18 : -45)-(i%5)*7+Math.sin(i*0.83+wave*1.2)*9-rand(5)
      vx=@rain_wind+(i%3-1)*0.08+(rand-0.5)*0.06
      vy=2.35+progress*1.05+rand*0.23
      landing=x+vx*(350-y)/vy
      next if (landing-gap).abs<48 || (landing-second).abs<31
      specs<<[x,y,vx,vy,first ? 0 : 20,0.001,0.0,0.42,:curtain]
    end
    rain_packet(specs,:curtain)
  end
  def spawn_coffee_fan(progress)
    x=@rain_fan_x;y=-45
    @rain_fan_aim ||= Math.atan2(@player.hitbox_y-y,@player.hitbox_x-x)
    count=progress>=0.55 ? 8 : 6 # Even spread leaves a gap at the aimed point.
    spread=0.60+progress*0.12
    specs=[]
    count.times do |i|
      a=@rain_fan_aim+(i-(count-1)/2.0)*spread/(count-1)
      speed=2.25+progress*0.75+(i%2)*0.08
      specs<<[x,y,Math.cos(a)*speed,Math.sin(a)*speed,22,0.001,0.0,0.42,:fan]
    end
    rain_packet(specs,:fan)
  end
  def update_coffee_drop_event
    @survival_tick+=1
    @coffee_rain_time+=1;t=@coffee_rain_time
    if t<=Galv_SI::COFFEE_RAIN_TIME
      progress=t.to_f/Galv_SI::COFFEE_RAIN_TIME
      cycle_length=180-(progress*20).to_i
      start_coffee_cycle if @rain_cycle_tick==0
      # Woven curtains, then an aimed spread; the final beat stays quiet.
      spawn_coffee_curtain(progress,0) if @rain_cycle_tick==0
      spawn_coffee_curtain(progress,1) if @rain_cycle_tick==28
      spawn_coffee_curtain(progress,2) if @rain_cycle_tick==56
      spawn_coffee_curtain(progress,3) if progress>=0.65 && @rain_cycle_tick==82
      spawn_coffee_fan(progress) if @rain_cycle_tick==106 || @rain_cycle_tick==124
      @rain_cycle_tick=(@rain_cycle_tick+1)%cycle_length
    end
    update_survival_bullets
    return if @dead
    if t>Galv_SI::COFFEE_RAIN_TIME && @survival_bullets.empty? && @survival_splats.empty?
      finish_current_event
    end
  end

  def start_gravity_well_event
    clear_screen_for_event
    @event_active=true;@event_type=:gravity_well;@event_reward_given=false
    @gravity_well_phase=:active;@gravity_well_timer=0
    @gravity_well_spawn_count=0;@gravity_spawn_timer=12;@survival_tick=0
    @gravity_pull_x=@gravity_pull_y=0.0
    @gravity_saved_player_z=@player.z;@player.z=140
    @gravity_well_sprite=Sprite_GravityWell.new(nil,Galv_SI::GRAVITY_WELL_X,Galv_SI::GRAVITY_WELL_Y)
    @gravity_well_sprite.z=100;@gravity_well_sprite.opacity=210
    survival_canvas
  end
  def gravity_eye_protected?
    @event_type==:gravity_well && [:active,:gather].include?(@gravity_well_phase) &&
      Math.hypot(@player.hitbox_x-Galv_SI::GRAVITY_WELL_X,@player.hitbox_y-Galv_SI::GRAVITY_WELL_Y)<=Galv_SI::GRAVITY_EYE_RADIUS
  end
  def pull_player_toward_gravity_well(force)
    dx=Galv_SI::GRAVITY_WELL_X-@player.hitbox_x;dy=Galv_SI::GRAVITY_WELL_Y-@player.hitbox_y
    distance=Math.hypot(dx,dy);return if distance<1.0
    @gravity_pull_x+=dx/distance*force;@gravity_pull_y+=dy/distance*force
    sx=@gravity_pull_x.round;sy=@gravity_pull_y.round
    @player.x+=sx;@player.y+=sy;@gravity_pull_x-=sx;@gravity_pull_y-=sy
    @player.x=[[@player.x,@player.width/2].max,Graphics.width-@player.width/2].min
    @player.y=[[@player.y,@player.height].max,Graphics.height].min
  end
  def spawn_gravity_well_bullet
    # Uniform perimeter distance selects a random point outside the entire map.
    margin=48;w=Graphics.width+margin*2;h=Graphics.height+margin*2;u=rand*(w+h)*2
    if u<w;x=-margin+u;y=-margin
    elsif u<w+h;x=Graphics.width+margin;y=-margin+u-w
    elsif u<2*w+h;x=Graphics.width+margin-(u-w-h);y=Graphics.height+margin
    else;x=-margin;y=Graphics.height+margin-(u-2*w-h)
    end
    index=@gravity_well_spawn_count;duration=180+rand(61)
    @survival_bullets<<Sprite_GravityBullet.new(x,y,duration,index%4==3,index)
    @gravity_well_spawn_count+=1
  end
  def release_gravity_well_objects
    @gravity_pull_x=@gravity_pull_y=0.0
    @survival_bullets.each_with_index do |bullet,index|
      next unless bullet.is_a?(Sprite_GravityBullet)
      bullet.release!(2.8+rand*1.9,20+(index%6)*12)
    end
  end
  def update_gravity_well_event
    @survival_tick+=1;@gravity_well_timer+=1;@gravity_well_sprite.update
    case @gravity_well_phase
    when :active
      t=@gravity_well_timer;@gravity_spawn_timer-=1
      if t<=600 && @gravity_spawn_timer<=0
        spawn_gravity_well_bullet;@gravity_spawn_timer=5+rand(4)
      end
      pull_player_toward_gravity_well(0.10+0.06*t/Galv_SI::GRAVITY_WELL_ACTIVE_TIME.to_f)
      update_survival_bullets
      if !@dead && t>=Galv_SI::GRAVITY_WELL_ACTIVE_TIME
        @gravity_well_phase=:gather;@gravity_well_timer=0
      end
    when :gather
      pull_player_toward_gravity_well(0.10);update_survival_bullets
      @gravity_well_sprite.flash(Color.new(255,185,120,160),30) if @gravity_well_timer==90
      if !@dead && @gravity_well_timer>=Galv_SI::GRAVITY_WELL_GATHER_TIME
        @gravity_well_phase=:release;@gravity_well_timer=0
        release_gravity_well_objects
      end
    when :release
      # No attraction, no residual movement, no circular arena during the blast.
      update_survival_bullets
      @gravity_well_sprite.opacity=[220-@gravity_well_timer,0].max
      if !@dead && ((@gravity_well_timer>=90 && @survival_bullets.empty?) || @gravity_well_timer>=Galv_SI::GRAVITY_RELEASE_TIME)
        finish_current_event
      end
    end
  end
  def cleanup_gravity_well
    if @gravity_well_sprite
      @gravity_well_sprite.dispose unless @gravity_well_sprite.disposed?
      @gravity_well_sprite=nil
    end
    clear_survival_projectiles
  end

  def survival_dot(bmp,x,y,color,size=2)
    bmp.fill_rect(x.round-1,y.round-1,size+2,size+2,@survival_colors[0])
    bmp.fill_rect(x.round,y.round,size,size,color)
  end
  def survival_ring(bmp,x,y,radius,color,count=72)
    count.times{|i|a=i*Math::PI*2/count;survival_dot(bmp,x+Math.cos(a)*radius,y+Math.sin(a)*radius,color)}
  end
  def update_survival_visuals
    return unless @survival_overlay
    bmp=@survival_overlay.bitmap;bmp.clear
    if survival_event? && !@dead && @event_type==:gravity_well
      draw_gravity_field(bmp)
    end
    @survival_traces.each do |trace|
      bmp.fill_rect(trace[0]-2,trace[1],4,7,@survival_colors[4]);trace[2]-=1
    end
    @survival_traces.reject!{|trace|trace[2]<=0}
    @survival_splats.each do |s|
      x,y,age,kind=s;radius=3+age*0.7;color=@survival_colors[kind==:coffee ? 4 : 3]
      6.times{|i|a=i*Math::PI/3;survival_dot(bmp,x+Math.cos(a)*radius,y+Math.sin(a)*radius*0.4,color,1)}
      s[2]+=1
    end
    @survival_splats.reject!{|s|s[2]>=20}
  end
  def draw_gravity_field(bmp)
    x=Galv_SI::GRAVITY_WELL_X;y=Galv_SI::GRAVITY_WELL_Y;clock=@survival_tick.to_i
    if @gravity_well_phase!=:release
      survival_ring(bmp,x,y,Galv_SI::GRAVITY_EYE_RADIUS,@survival_colors[2],40)
      8.times{|i|a=i*Math::PI/4-clock*0.02;survival_dot(bmp,x+Math.cos(a)*24,y+Math.sin(a)*24,@survival_colors[2],1)}
    end
    @survival_bullets.each do |bullet|
      next unless bullet.is_a?(Sprite_GravityBullet) && bullet.wait>0 && bullet.incoming?
      px=[[bullet.fx,12].max,628].min;py=[[bullet.fy,82].max,468].min
      survival_dot(bmp,px,py,@survival_colors[2],2)
    end
    if @gravity_well_phase==:gather && @gravity_well_timer>=90
      survival_ring(bmp,x,y,55+(@gravity_well_timer%30)*1.2,@survival_colors[1],32)
    elsif @gravity_well_phase==:release && @gravity_well_timer<35
      survival_ring(bmp,x,y,35+@gravity_well_timer*5,@survival_colors[1],40)
    end
  end
end
class Window_InvaderEventTest < Window_Command
  def window_width;420;end
  def visible_line_number;11;end
  def make_command_list
    Galv_SI::TEST_EVENT_TYPES.each_with_index{|type,i|add_command(Galv_SI::TEST_EVENT_NAMES[i],type)}
    add_command('Vierie (Beam 6)', :vierie_beam6)
    add_command('Minigame đầy đủ',:normal)
    add_command('Quay lại',:cancel)
  end
end
class Scene_InvaderEventTest < Scene_Base
  def start
    super
    @help=Window_Base.new(90,45,460,90)
    @help.contents.font.size=20
    @help.draw_text(0,0,@help.contents.width,28,'INVADERS — Chọn event để thử',1)
    @help.contents.font.size=17
    @help.draw_text(0,28,@help.contents.width,25,'↑/↓ Chọn   Z Bắt đầu   X Quay lại',1)
    @commands=Window_InvaderEventTest.new(110,140)
    (Galv_SI::TEST_EVENT_TYPES+[:vierie_beam6,:normal]).each{|type|@commands.set_handler(type,method(:launch))}
    @commands.set_handler(:cancel,method(:return_scene))
  end
  def launch
    $game_temp.invader_test_event=@commands.current_symbol
    SceneManager.call(Scene_Invaders)
  end
end

# Boss damage is drawn from alien3 at runtime. Cache.space owns the source
# bitmap; each damaged copy and flying fragment owns and disposes its bitmap.
class Sprite_InvaderBossFragment < Sprite
  def initialize(viewport, image, x, y, vx, vy, life, spin)
    super(viewport)
    self.bitmap = image
    self.ox = image.width / 2
    self.oy = image.height / 2
    self.x = x
    self.y = y
    self.z = 160
    @vx, @vy, @life, @spin = vx, vy, life, spin
  end

  def update
    super
    self.x += @vx
    self.y += @vy
    @vy += 0.13
    self.angle += @spin
    @life -= 1
    self.opacity = [@life * 17, 255].min if @life < 15
  end

  def finished?; @life <= 0; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_InvaderBossHitDrop < Sprite
  def initialize(viewport, image, x, y, vx, vy, life)
    super(viewport)
    self.bitmap = image # Shared by the scene; this sprite must not dispose it.
    self.ox = image.width / 2
    self.oy = image.height / 2
    self.x = x
    self.y = y
    self.z = 165
    @vx, @vy, @life = vx, vy, life
  end

  def update
    super
    self.x += @vx
    self.y += @vy
    @vy += 0.07
    @life -= 1
    self.opacity = [@life * 32, 255].min if @life < 8
  end

  def finished?; @life <= 0; end
end

class Sprite_InvaderBossEcho < Sprite
  def initialize(viewport, boss)
    super(viewport)
    source = boss.bitmap
    self.bitmap = Bitmap.new(source.width, source.height)
    bitmap.blt(0, 0, source, source.rect)
    self.ox = source.width / 2
    self.oy = source.height / 2
    self.x = boss.x
    self.y = boss.y
    self.z = 90
    self.color = Color.new(115, 45, 215, 160)
    self.opacity = 150
    @life = 60
  end

  def update
    super
    @life -= 1
    self.opacity = [@life * 3, 150].min
  end

  def finished?; @life <= 0; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_Alien < Sprite
  BOSS_CHIPS = [Rect.new(1, 10, 17, 16), Rect.new(32, 10, 17, 16),
                Rect.new(3, 27, 16, 15), Rect.new(31, 27, 16, 15)]
  CLONE_BOSS_CHIPS = [Rect.new(2, 13, 14, 13), Rect.new(34, 13, 13, 13),
                      Rect.new(6, 35, 15, 12), Rect.new(29, 35, 15, 12)]
  attr_reader :boss_damage_level
  attr_reader :clone_boss_damage_level

  alias invader_boss_original_dispose dispose
  def dispose
    if @boss_damage_frames
      @boss_damage_frames.each { |image| image.dispose unless image.disposed? }
      @boss_damage_frames = nil
    end
    if @clone_boss_damage_frames
      @clone_boss_damage_frames.each { |image| image.dispose unless image.disposed? }
      @clone_boss_damage_frames = nil
    end
    invader_boss_original_dispose
  end

  def boss_chip_span(index, width, row)
    span = width - 2 - (row % 4) * 2
    start = index.even? ? 0 : width - span
    [start, span]
  end

  def remove_boss_chip(image, rect, index)
    rect.height.times do |row|
      start, span = boss_chip_span(index, rect.width, row)
      image.clear_rect(rect.x + start, rect.y + row, span, 1)
    end
  end

  def make_boss_chip(index)
    source = Cache.invader_motion(3, @alien_animation_frame || 0)
    rect = BOSS_CHIPS[index]
    image = Bitmap.new(rect.width, rect.height)
    image.blt(0, 0, source, rect)
    rect.height.times do |row|
      start, span = boss_chip_span(index, rect.width, row)
      image.clear_rect(0, row, start, 1) if start > 0
      tail = rect.width - start - span
      image.clear_rect(start + span, row, tail, 1) if tail > 0
    end
    side = index.even? ? -1 : 1
    px = x + (rect.x + rect.width / 2.0 - source.width / 2.0) * zoom_x
    py = y + (rect.y + rect.height / 2.0 - source.height / 2.0) * zoom_y
    Sprite_InvaderBossFragment.new(viewport, image, px, py,
      side * 2.4, index < 2 ? -2.3 : 0.5, 34, side * 7)
  end

  def advance_boss_damage
    return [] unless event_spiral_boss? && @hp > 0
    stage = [[(@mhp - @hp) * 5 / @mhp, 4].min, 0].max
    previous = @boss_damage_level || 0
    return [] if stage <= previous
    fragments = (previous...stage).map { |index| make_boss_chip(index) }
    frames = 4.times.map do |frame|
      source = Cache.invader_motion(3, frame)
      image = Bitmap.new(source.width, source.height)
      image.blt(0, 0, source, source.rect)
      stage.times { |index| remove_boss_chip(image, BOSS_CHIPS[index], index) }
      image
    end
    previous_frames = @boss_damage_frames
    @boss_damage_frames = frames
    self.bitmap = frames[@alien_animation_frame || 0]
    previous_frames.each { |image| image.dispose unless image.disposed? } if previous_frames
    @boss_damage_level = stage
    fragments
  end

  alias wcf_clone_boss_original_alien0_animation update_alien0_animation
  def update_alien0_animation
    return wcf_clone_boss_original_alien0_animation unless
      event_clone_boss? && @clone_boss_damage_frames
    return if x < -50 || x > Graphics.width + 50 ||
      y < -50 || y > Graphics.height + 50
    cycle = [0, 1, 2, 1, 0, 3, 0]
    frame = cycle[((Graphics.frame_count + @id * 4) / 6) % cycle.size]
    return if @alien0_frame == frame
    self.bitmap = @clone_boss_damage_frames[frame]
    @alien0_frame = frame
  end

  def make_clone_boss_chip(index)
    source = Cache.invader_jelly_pulse(@alien0_frame || 0)
    rect = CLONE_BOSS_CHIPS[index]
    image = Bitmap.new(rect.width, rect.height)
    image.blt(0, 0, source, rect)
    rect.height.times do |row|
      start, span = boss_chip_span(index, rect.width, row)
      image.clear_rect(0, row, start, 1) if start > 0
      tail = rect.width - start - span
      image.clear_rect(start + span, row, tail, 1) if tail > 0
    end
    unless boss_fragment_has_pixels?(image)
      image.dispose
      return nil
    end
    side = index.even? ? -1 : 1
    px = x + (rect.x + rect.width / 2.0 - source.width / 2.0) * zoom_x
    py = y + (rect.y + rect.height / 2.0 - source.height / 2.0) * zoom_y
    Sprite_InvaderBossFragment.new(viewport, image, px, py,
      side * (2.0 + index * 0.2), index < 2 ? -2.5 : 0.2, 36, side * 8)
  end

  def advance_clone_boss_damage
    return [] unless event_clone_boss? && @hp > 0
    stage = if @hp <= 50
      4
    elsif @hp <= 125
      3
    elsif @hp <= 250
      2
    elsif @hp <= 375
      1
    else
      0
    end
    previous = @clone_boss_damage_level || 0
    return [] if stage <= previous
    fragments = (previous...stage).map { |index| make_clone_boss_chip(index) }.compact
    frames = 4.times.map do |frame|
      source = Cache.invader_jelly_pulse(frame)
      image = Bitmap.new(source.width, source.height)
      image.blt(0, 0, source, source.rect)
      stage.times { |index| remove_boss_chip(image, CLONE_BOSS_CHIPS[index], index) }
      image
    end
    old = @clone_boss_damage_frames
    @clone_boss_damage_frames = frames
    self.bitmap = frames[@alien0_frame || 0]
    old.each { |image| image.dispose unless image.disposed? } if old
    @clone_boss_damage_level = stage
    fragments
  end

  def break_clone_boss_apart
    return [] unless event_clone_boss?
    source = bitmap
    fragments = []
    4.times do |row|
      4.times do |col|
        left = col * source.width / 4
        top = row * source.height / 4
        width = (col + 1) * source.width / 4 - left
        height = (row + 1) * source.height / 4 - top
        image = Bitmap.new(width, height)
        image.blt(0, 0, source, Rect.new(left, top, width, height))
        unless boss_fragment_has_pixels?(image)
          image.dispose
          next
        end
        px = x + (left + width / 2.0 - source.width / 2.0) * zoom_x
        py = y + (top + height / 2.0 - source.height / 2.0) * zoom_y
        fragments << Sprite_InvaderBossFragment.new(viewport, image, px, py,
          (col - 1.5) * 1.5, (row - 2.0) * 1.1, 42, (col.even? ? -1 : 1) * (5 + row))
      end
    end
    fragments
  end

  def boss_fragment_has_pixels?(image)
    image.height.times do |row|
      image.width.times { |col| return true if image.get_pixel(col, row).alpha > 0 }
    end
    false
  end

  def break_boss_apart
    return [] unless event_spiral_boss?
    source = bitmap
    fragments = []
    5.times do |row|
      5.times do |col|
        left = col * source.width / 5
        top = row * source.height / 5
        width = (col + 1) * source.width / 5 - left
        height = (row + 1) * source.height / 5 - top
        image = Bitmap.new(width, height)
        image.blt(0, 0, source, Rect.new(left, top, width, height))
        unless boss_fragment_has_pixels?(image)
          image.dispose
          next
        end
        px = x + (left + width / 2.0 - source.width / 2.0) * zoom_x
        py = y + (top + height / 2.0 - source.height / 2.0) * zoom_y
        vx = (col - 2) * 1.05 + (row.even? ? -0.3 : 0.3)
        vy = (row - 2) * 0.65 - 2.0
        fragments << Sprite_InvaderBossFragment.new(viewport, image,
          px, py, vx, vy, 42, (col.even? ? -1 : 1) * (4 + row))
      end
    end
    fragments
  end
end

class Scene_Invaders < Scene_Base
  BOSS_HIT_COLORS = {
    :red   => [Color.new(99, 17, 50), Color.new(255, 99, 121)],
    :cyan  => [Color.new(27, 71, 125), Color.new(134, 245, 255)],
    :teal  => [Color.new(25, 87, 87), Color.new(117, 255, 216)],
    :cream => [Color.new(112, 47, 38), Color.new(255, 237, 161)],
    :pink  => [Color.new(102, 30, 90), Color.new(255, 145, 232)]
  }
  BOSS_HIT_FLASH = {
    :red=>Color.new(255, 85, 110, 90),
    :cyan=>Color.new(105, 225, 255, 100),
    :teal=>Color.new(110, 255, 215, 100),
    :cream=>Color.new(255, 232, 150, 100),
    :pink=>Color.new(255, 135, 220, 100)
  }

  def show_invader_boss_damage(enemy)
    @explodes.concat(enemy.advance_boss_damage)
  end

  def show_invader_boss_impact(enemy)
    @boss_hit_particles ||= []
    frame = Graphics.frame_count
    return if frame - (@boss_hit_last_frame || -100) < 3 || @boss_hit_particles.size >= 28
    @boss_hit_last_frame = frame
    palette = if enemy.respond_to?(:event_clone_boss?) && enemy.event_clone_boss?
      :cyan
    elsif enemy.respond_to?(:event_bat_boss?) && enemy.event_bat_boss?
      :teal
    elsif enemy.respond_to?(:event_beanie_boss?) && enemy.event_beanie_boss?
      :cream
    elsif enemy.respond_to?(:event_vierie_boss?) && enemy.event_vierie_boss?
      :pink
    else
      :red
    end
    @boss_hit_bitmaps ||= {}
    unless @boss_hit_bitmaps[palette]
      dark, light = BOSS_HIT_COLORS[palette]
      image = Bitmap.new(5, 5)
      image.fill_rect(0, 2, 5, 1, dark)
      image.fill_rect(2, 0, 1, 5, dark)
      image.fill_rect(1, 1, 3, 3, light)
      image.set_pixel(2, 2, Color.new(255, 255, 245))
      @boss_hit_bitmaps[palette] = image
    end
    origin_x = enemy.x + rand(23) - 11
    origin_y = enemy.y + rand(19) - 9
    4.times do
      angle = rand * Math::PI * 2
      speed = 1.3 + rand * 1.7
      @boss_hit_particles << Sprite_InvaderBossHitDrop.new(@viewport1,
        @boss_hit_bitmaps[palette], origin_x, origin_y,
        Math.cos(angle) * speed, Math.sin(angle) * speed - 0.4, 13 + rand(7))
    end
    enemy.flash(BOSS_HIT_FLASH[palette], 5)
  end

  alias wcf_boss_hit_original_update update
  def update
    wcf_boss_hit_original_update
    return unless @boss_hit_particles
    @boss_hit_particles.each_with_index do |particle, index|
      particle.update
      next unless particle.finished?
      particle.dispose
      @boss_hit_particles[index] = nil
    end
    @boss_hit_particles.compact!
  end

  alias wcf_boss_hit_original_dispose_graphics dispose_graphics
  def dispose_graphics
    if @boss_hit_particles
      @boss_hit_particles.each { |particle| particle.dispose if particle && !particle.disposed? }
      @boss_hit_particles.clear
    end
    if @boss_hit_bitmaps
      @boss_hit_bitmaps.each_value { |image| image.dispose unless image.disposed? }
      @boss_hit_bitmaps.clear
    end
    wcf_boss_hit_original_dispose_graphics
  end

  alias wcf_boss_original_orbit_bullets ensure_orbit_bullets
  def ensure_orbit_bullets(enemy)
    return if enemy.respond_to?(:event_spiral_boss?) && enemy.event_spiral_boss?
    wcf_boss_original_orbit_bullets(enemy)
  end

  alias wcf_boss_original_finish_event finish_current_event
  def finish_current_event
    boss_event = @event_type == :spiral_fan_boss
    wcf_boss_original_finish_event
    if boss_event
      @boss_phase = nil
      @boss_next_phase = nil
      @boss_pending_wing = nil
      @boss_pending_ring = nil
      @boss_curtain_rows.clear
      @boss_echo_queue.clear
    end
  end

  alias invader_boss_original_enemy_death handle_enemy_death
  def handle_enemy_death(enemy)
    if enemy.respond_to?(:firework_line_enemy?) && enemy.firework_line_enemy?
      destroy_enemy(Galv_SI::ENEMY_BASE_SCORE)
      show_firework_defeat(enemy)
      remove_enemy_orbit_bullets(enemy)
      return
    end
    if enemy.respond_to?(:event_spiral_boss?) && enemy.event_spiral_boss?
      @explodes.concat(enemy.break_boss_apart)
      24.times do |index|
        angle = index * Math::PI / 12.0
        speed = 1.8 + (index % 5) * 0.45
        size = 3 + index % 3
        image = Bitmap.new(size, size)
        image.fill_rect(0, 0, size, size,
          Color.new(index.even? ? 205 : 150, 18, 45))
        @explodes << Sprite_InvaderBossFragment.new(@viewport1, image,
          enemy.x, enemy.y, Math.cos(angle) * speed,
          Math.sin(angle) * speed - 1.0, 32 + index % 8, index.even? ? 7 : -7)
      end
      @explodes << Sprite_Splosion.new(@viewport1, enemy.x, enemy.y, 2)
    end
    invader_boss_original_enemy_death(enemy)
  end
end

# Alien0's boss event owns its copies, movement, damage and shot schedule.
# Regular alien0 splitting and the other six events still use their own paths.
class Scene_Invaders < Scene_Base
  def clone_boss_enemy
    @enemies.find { |enemy| enemy && enemy.event_clone_boss? }
  end

  def clone_boss_copies
    @enemies.select { |enemy| enemy && enemy.event_clone_copy? }
  end

  def start_clone_boss_event
    @event_active = true
    @event_type = :clone_boss
    @event_reward_given = false
    @clone_boss_clock = 0
    @clone_boss_round = 0
    @clone_boss_queue = []
    boss = Sprite_Alien.new(@viewport1, @alien_count, 0)
    @alien_count += 1
    boss.x = 320; boss.y = 105
    boss.zoom_x = boss.zoom_y = 1.55
    boss.z = 120
    boss.hp = Galv_SI::CLONE_BOSS_HP
    boss.instance_variable_set(:@mhp, Galv_SI::CLONE_BOSS_HP)
    boss.event_role = :clone_boss
    @enemies << boss
    keep_player_clear_of_event_spawns([boss])
    begin_clone_boss_preparation(boss)
  end

  def clone_boss_positions(pattern)
    case pattern
    when :curtain then [[130, 165], [510, 165], [265, 205], [375, 205], [90, 255], [550, 255]]
    when :chase   then [[145, 170], [495, 170], [220, 185], [420, 185], [100, 235], [540, 235]]
    when :merge   then [[135, 190], [505, 190], [165, 245], [475, 245], [250, 270], [390, 270]]
    else               [[145, 160], [495, 160], [105, 225], [535, 225], [230, 245], [410, 245]]
    end
  end

  def clone_boss_pressure_level(boss)
    return 0 if boss.hp > 375
    return 1 if boss.hp > 250
    boss.hp > 125 ? 2 : 3
  end

  def clone_boss_flight_speed(boss)
    3.2 + clone_boss_pressure_level(boss) * 0.65
  end

  def clone_boss_bullet_bonus(boss)
    clone_boss_pressure_level(boss) * 0.30
  end

  def begin_clone_boss_preparation(boss)
    @clone_boss_phase = :prepare
    @clone_boss_tick = 0
    @clone_boss_pattern = [:crossfan, :curtain, :chase, :merge][@clone_boss_round % 4]
    level = clone_boss_pressure_level(boss)
    count = 2 + level + rand(2)
    positions = clone_boss_positions(@clone_boss_pattern)
    positions = positions[0, 2] + positions[2..-1].shuffle[0, count - 2]
    count.times do |index|
      copy = Sprite_Alien.new(@viewport1, @alien_count, 0)
      @alien_count += 1
      copy.x = boss.x + (index.even? ? -62 : 62)
      copy.y = boss.y + (index < 2 ? 10 : 56)
      copy.zoom_x = copy.zoom_y = 0.74 + level * 0.04
      copy.opacity = 0
      copy.z = 110
      copy.hp = Galv_SI::CLONE_COPY_HP + level
      copy.instance_variable_set(:@mhp, copy.hp)
      copy.event_role = :clone_copy
      copy.event_center_x, copy.event_base_y = positions[index]
      copy.event_fire_timer = index
      copy.event_drop_state = :idle
      copy.instance_variable_set(:@clone_orbit_angle, rand * Math::PI * 2)
      copy.instance_variable_set(:@clone_orbit_radius, 11 + rand(7))
      copy.instance_variable_set(:@clone_orbit_direction, index.even? ? 1 : -1)
      @enemies << copy
    end
    @clone_spawned_count = count
    @clone_merged_count = 0
    @clone_merge_queued = false
  end

  def move_clone_toward(enemy, target_x, target_y, speed)
    dx = target_x - enemy.x; dy = target_y - enemy.y
    distance = Math.hypot(dx, dy)
    return if distance < 0.01
    step = [speed / distance, 1.0].min
    enemy.x += dx * step; enemy.y += dy * step
  end

  def update_clone_boss_orbit(copy, boss)
    angle = copy.instance_variable_get(:@clone_orbit_angle)
    direction = copy.instance_variable_get(:@clone_orbit_direction)
    angle += direction * (0.035 + clone_boss_pressure_level(boss) * 0.012)
    copy.instance_variable_set(:@clone_orbit_angle, angle)
    radius = copy.instance_variable_get(:@clone_orbit_radius)
    target_x = copy.event_center_x + Math.cos(angle) * radius
    target_y = copy.event_base_y + Math.sin(angle) * radius * 0.7
    move_clone_toward(copy, target_x, target_y, clone_boss_flight_speed(boss))
  end

  def update_clone_boss_event_pre_base
    return if @dead
    @clone_boss_tick += 1
    @clone_boss_clock += 1
    return if @clone_boss_phase == :victory
    boss = clone_boss_enemy
    return unless boss
    if @clone_boss_phase == :drain
      move_clone_toward(boss, 320, 105, 1.6)
      clone_boss_copies.each do |copy|
        move_clone_toward(copy, boss.x, boss.y, clone_boss_flight_speed(boss))
        copy.opacity = [copy.opacity - 7, 0].max
        remove_clone_boss_copy(copy) if copy.opacity == 0
      end
      update_clone_boss_queue
      if clone_boss_copies.empty? && @clone_boss_queue.empty? &&
          @elazors.none? { |shot| shot && !shot.disposed? }
        @clone_boss_round += 1
        begin_clone_boss_preparation(boss)
      end
      return
    end
    boss.x = 320 + Math.sin(@clone_boss_clock * 0.018) * 64
    boss.y = 105 + Math.sin(@clone_boss_clock * 0.027) * 8
    if @clone_boss_phase == :prepare
      clone_boss_copies.each do |copy|
        update_clone_boss_orbit(copy, boss)
        copy.opacity = [copy.opacity + 5, 205].min
      end
      limit = Galv_SI::CLONE_PREP_FRAMES - clone_boss_pressure_level(boss) * 10
      if @clone_boss_tick >= limit
        @clone_boss_phase = :attack
        @clone_boss_tick = 0
      end
    elsif @clone_boss_phase == :attack
      update_clone_boss_attack(boss)
      update_clone_boss_queue
      @clone_boss_phase = :drain if @clone_boss_tick >= clone_boss_attack_length
    end
  end

  def clone_boss_attack_length
    case @clone_boss_pattern
    when :crossfan then 185
    when :curtain then 195
    when :chase then 80 + @clone_spawned_count * 45
    else 245
    end
  end

  def update_clone_boss_attack(boss)
    bonus = clone_boss_bullet_bonus(boss)
    case @clone_boss_pattern
    when :crossfan
      clone_boss_copies.each { |copy| update_clone_boss_orbit(copy, boss) }
      if @clone_boss_tick <= 155 && @clone_boss_tick % 35 == 15
        fire_clone_boss_fan(boss, 5, 0.18, 3.0 + bonus)
        clone_boss_copies.each { |copy| fire_clone_boss_fan(copy, 4, 0.17, 3.1 + bonus) }
      end
    when :curtain
      clone_boss_copies.each { |copy| update_clone_boss_orbit(copy, boss) }
      if @clone_boss_tick <= 164 && @clone_boss_tick % 30 == 14
        fire_clone_boss_fan(boss, 3, 0.21, 2.8 + bonus)
        clone_boss_copies.each { |copy| fire_clone_boss_curtain(copy, bonus) }
      end
    when :chase
      update_clone_boss_chase(boss)
      fire_clone_boss_fan(boss, 3, 0.18, 2.8 + bonus) if @clone_boss_tick % 48 == 20
    when :merge
      clone_boss_copies.each do |copy|
        move_clone_toward(copy, boss.x, boss.y, 3.8 + clone_boss_pressure_level(boss) * 0.6)
        if Math.hypot(copy.x - boss.x, copy.y - boss.y) < 12
          @clone_merged_count += 1
          boss.flash(Color.new(255, 215, 110, 100), 10)
          remove_clone_boss_copy(copy)
        end
      end
      if @clone_boss_tick >= 130 && !@clone_merge_queued
        @clone_merge_queued = true
        gap = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
        (1 + @clone_merged_count).times do |index|
          @clone_boss_queue << [@clone_boss_tick + index * 23, boss.x, boss.y, gap, index]
        end
      end
    end
  end

  def clone_boss_bullet_room?(count)
    @elazors.count { |shot| shot && !shot.disposed? } + count <= Galv_SI::CLONE_BULLET_BUDGET
  end

  def fire_clone_boss_fan(source, count, spread, speed)
    return false unless clone_boss_bullet_room?(count)
    angle = Math.atan2(@player.hitbox_y - source.y, @player.hitbox_x - source.x)
    count.times do |index|
      direction = angle + (index - (count - 1) / 2.0) * spread
      fire_pattern_bullet(source.x, source.y, Math.cos(direction) * speed,
        Math.sin(direction) * speed, 'elazor')
    end
    true
  end

  def fire_clone_boss_curtain(copy, bonus)
    return false unless clone_boss_bullet_room?(3)
    [-1, 0, 1].each do |offset|
      fire_pattern_bullet(copy.x + offset * 21, -16, 0, 3.6 + bonus, 'elazor')
    end
    true
  end

  def update_clone_boss_chase(boss)
    clone_boss_copies.each do |copy|
      state = copy.event_drop_state
      start = 24 + copy.event_fire_timer * 45
      update_clone_boss_orbit(copy, boss) if state == :idle
      if state == :idle && @clone_boss_tick >= start
        copy.event_drop_state = :windup
        copy.event_drop_speed = 0
        copy.event_target_x = @player.hitbox_x
        copy.flash(Color.new(255, 240, 100, 150), 15)
      elsif state == :windup
        copy.event_drop_speed += 1
        copy.opacity = copy.event_drop_speed % 6 < 3 ? 110 : 220
        if copy.event_drop_speed >= 18
          copy.event_drop_state = :dive
          copy.opacity = 235
          frames = 70.0 - clone_boss_pressure_level(boss) * 8.0
          copy.instance_variable_set(:@clone_dive_vx, (copy.event_target_x - copy.x) / frames)
          copy.instance_variable_set(:@clone_dive_vy, (Graphics.height + 50 - copy.y) / frames)
        end
      elsif state == :dive
        copy.x += copy.instance_variable_get(:@clone_dive_vx)
        copy.y += copy.instance_variable_get(:@clone_dive_vy)
        remove_clone_boss_copy(copy) if copy.y > Graphics.height + 45
      end
    end
  end

  def fire_clone_boss_ring(x, y, gap, index)
    count = 16
    directions = (0...count).map { |n| n * Math::PI * 2 / count }
    directions.reject! do |direction|
      Math.atan2(Math.sin(direction - gap), Math.cos(direction - gap)).abs < 0.52
    end
    return false unless clone_boss_bullet_room?(directions.size)
    boss = clone_boss_enemy
    speed = 2.8 + index * 0.18 + (boss ? clone_boss_bullet_bonus(boss) : 0)
    directions.each do |direction|
      fire_pattern_bullet(x, y, Math.cos(direction) * speed,
        Math.sin(direction) * speed, 'elazor')
    end
    true
  end

  def update_clone_boss_queue
    @clone_boss_queue.reject! do |shot|
      next false if @clone_boss_tick < shot[0]
      fire_clone_boss_ring(shot[1], shot[2], shot[3], shot[4])
    end
  end

  def remove_clone_boss_copy(copy)
    @enemies.delete(copy)
    copy.dispose unless copy.disposed?
  end

  def clone_boss_contact?(enemy)
    return false unless @player && !@dead
    half_x = @player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS : @player.width / 6.0
    half_y = @player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS : @player.height / 2.0
    (@player.hitbox_x - enemy.x).abs < half_x + enemy.width / 2.0 &&
      (@player.hitbox_y - enemy.y).abs < half_y + enemy.height / 2.0
  end

  def show_clone_boss_phase_shift(boss, level)
    color = [Color.new(255, 188, 77), Color.new(255, 135, 73),
             Color.new(244, 73, 62)][level - 1]
    14.times do |index|
      angle = index * Math::PI * 2 / 14.0
      speed = 1.6 + level * 0.45
      @explodes << Sprite_FireworkSpark.new(@viewport1, boss.x, boss.y,
        color, Math.cos(angle) * speed, Math.sin(angle) * speed)
    end
    boss.flash(Color.new(255, 213, 130, 185), 28)
  end

  def update_clone_boss_enemies
    @enemies.each_with_index do |enemy, index|
      next unless enemy && (enemy.event_clone_boss? || enemy.event_clone_copy?)
      enemy.update
      if @clone_boss_phase == :victory
        enemy.opacity = [enemy.opacity - 10, 0].max
        move_clone_toward(enemy, 320, 105, 3.0)
        if enemy.opacity == 0
          enemy.dispose
          @enemies[index] = nil
        end
        next
      end
      targetable = enemy.event_clone_boss? ||
        (enemy.opacity >= 100 && [:prepare, :attack].include?(@clone_boss_phase))
      if targetable && enemy_hit?(enemy)
        previous_level = clone_boss_pressure_level(enemy) if enemy.event_clone_boss?
        enemy.hp -= 1
        if enemy.hp <= 0
          if enemy.event_clone_boss?
            @clone_boss_phase = :victory
            @clone_boss_tick = 0
            @clone_boss_queue.clear
            destroy_enemy(150)
            @explodes.concat(enemy.break_clone_boss_apart)
            @explodes << Sprite_Splosion.new(@viewport1, enemy.x, enemy.y, 2)
          else
            destroy_enemy(2)
            @explodes << Sprite_Splosion.new(@viewport1, enemy.x, enemy.y, 0.7)
          end
          enemy.dispose
          @enemies[index] = nil
        else
          if enemy.event_clone_boss?
            @explodes.concat(enemy.advance_clone_boss_damage)
            show_invader_boss_impact(enemy)
            level = clone_boss_pressure_level(enemy)
            show_clone_boss_phase_shift(enemy, level) if level > previous_level
          else
            enemy.flash(Color.new(255, 220, 120, 95), 6)
          end
        end
      elsif targetable && clone_boss_contact?(enemy)
        if damage_player(Galv_SI::COLLIDE_DAMAGE) && enemy.event_clone_boss?
          push_player_from_invader_boss(enemy)
        end
      end
    end
    @enemies.compact!
    @nukeall = false
  end

  def update_clone_boss_event
    return unless @clone_boss_phase == :victory
    return if @clone_boss_tick < 30 || !clone_boss_copies.empty?
    return if @elazors.any? { |shot| shot && !shot.disposed? }
    finish_current_event
    @clone_boss_phase = nil
  end

  alias wcf_clone_boss_original_update_elazors update_elazors
  def update_elazors
    return wcf_clone_boss_original_update_elazors unless
      @event_type == :clone_boss && @clone_boss_phase == :victory && !@dead
    @elazors.each_with_index do |shot, index|
      next unless shot
      shot.update(@player.x, @player.y)
      shot.opacity = [shot.opacity - 10, 0].max
      if shot.opacity == 0 || shot.x < -80 || shot.x > Graphics.width + 80 ||
          shot.y < -80 || shot.y > Graphics.height + 80
        shot.dispose
        @elazors[index] = nil
      end
    end
    @elazors.compact!
  end
end

# Doi con owns its movement and attacks. The ordinary alien1 death handler
# must never drop a bad powerup when this boss is defeated.
class Sprite_BatBossCurse < Sprite
  attr_reader :held

  def initialize(viewport, x, y, vx = 0, vy = 0, held = false)
    super(viewport)
    self.bitmap = Cache.space('powerup_bad')
    self.ox = bitmap.width / 2
    self.oy = bitmap.height / 2
    self.x = x
    self.y = y
    self.z = 125
    @vx, @vy = vx, vy
    @held = held
    @anchor_x, @anchor_y = x, y
    @age = rand(60)
    @tilt = rand(2) == 0 ? -1 : 1
    self.angle = rand(91) - 45
  end

  def update
    super
    @age += 1
    if @held
      self.x = @anchor_x + Math.sin(@age * 0.055) * 5
      self.y = @anchor_y + Math.sin(@age * 0.075) * 5
    else
      self.x += @vx
      self.y += @vy
    end
    self.angle += @tilt * 0.8
  end

  def width; bitmap.width * zoom_x; end
  def height; bitmap.height * zoom_y; end

  def gone?
    x < -50 || x > Graphics.width + 50 || y < -50 || y > Graphics.height + 50
  end
end

# Crescent.png is a 5x5 animation sheet. Its second row contains the red
# crescent frames; the projectile follows a quadratic curve instead of a line.
class Sprite_BatBossCrescent < Sprite
  def initialize(viewport, sx, sy, tx, ty, side, speed_bonus = 0)
    super(viewport)
    self.bitmap = Cache.animation('Crescent', 0)
    self.src_rect.set(0, 96, 96, 96)
    self.ox = self.oy = 48
    self.zoom_x = self.zoom_y = 0.78
    self.z = 145
    @sx, @sy = sx, sy
    @ex, @ey = tx, ty
    @cx = (sx + tx) / 2.0 + side * 125
    @cy = (sy + ty) / 2.0 - 55
    @age = 0
    @duration = [58 - speed_bonus, 40].max
    self.x, self.y = sx, sy
  end

  def update
    super
    @age += 1
    t = [@age.to_f / @duration, 1.0].min
    inv = 1.0 - t
    self.x = inv * inv * @sx + 2 * inv * t * @cx + t * t * @ex
    self.y = inv * inv * @sy + 2 * inv * t * @cy + t * t * @ey
    frames = [0, 1, 2, 3, 4, 3, 2, 1]
    self.src_rect.x = frames[(@age / 4) % frames.size] * 96
    vx = 2 * inv * (@cx - @sx) + 2 * t * (@ex - @cx)
    vy = 2 * inv * (@cy - @sy) + 2 * t * (@ey - @cy)
    self.angle = Math.atan2(vy, vx) * 180.0 / Math::PI - 90
    self.opacity = [255, (@duration - @age) * 28].min
  end

  def hit?(player)
    return false if @age < 6 || @age >= @duration
    radius = player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS : player.width / 6.0
    Math.hypot(x - player.hitbox_x, y - player.hitbox_y) < 24 + radius
  end

  def gone?; @age >= @duration; end
end

class Sprite_BatBossSafeZone < Sprite
  attr_reader :cx, :cy, :radius
  def initialize(viewport, cx, cy, radius)
    super(viewport)
    @cx, @cy, @radius = cx, cy, radius
    self.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(150, 0, 30, 85))
    (-radius..radius).each do |dy|
      span = Math.sqrt(radius * radius - dy * dy).to_i
      bitmap.clear_rect(cx - span, cy + dy, span * 2 + 1, 1)
    end
    72.times do |i|
      angle = i * Math::PI * 2 / 72.0
      x = (cx + Math.cos(angle) * radius).round
      y = (cy + Math.sin(angle) * radius).round
      bitmap.fill_rect(x - 2, y - 2, 5, 5, Color.new(255, 220, 105, 235))
    end
    self.z = 115
  end

  def update
    super
    self.opacity = 190 + Math.sin(Graphics.frame_count * 0.14) * 55
  end

  def safe?(player)
    Math.hypot(player.hitbox_x - @cx, player.hitbox_y - @cy) <= @radius -
      (player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS : player.width / 6.0)
  end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_Alien < Sprite
  alias wcf_bat_boss_original_dispose dispose
  def dispose
    if @bat_damage_frames
      @bat_damage_frames.each { |frame| frame.dispose unless frame.disposed? }
      @bat_damage_frames = nil
    end
    wcf_bat_boss_original_dispose
  end

  alias wcf_bat_boss_original_animation update_invader_animation
  def update_invader_animation
    return wcf_bat_boss_original_animation unless event_bat_boss? && @bat_damage_frames
    cycle = Galv_SI::ALIEN1_MOTION
    frame = cycle[((Graphics.frame_count + @id * 4) / 5) % cycle.size]
    return if @alien_animation_frame == frame
    self.bitmap = @bat_damage_frames[frame]
    @alien_animation_frame = frame
  end

  def bat_boss_chip_rect(index, source)
    w = source.width / 3
    h = source.height / 3
    x = index.odd? ? source.width - w - 2 : 2
    y = index >= 2 ? source.height - h - 2 : 2
    Rect.new(x, y, w, h)
  end

  def advance_bat_boss_damage
    return [] unless event_bat_boss? && @hp > 0
    stage = [375, 250, 125, 50].count { |threshold| @hp <= threshold }
    old_stage = @bat_damage_level || 0
    return [] if stage <= old_stage
    source = Cache.invader_motion(1, @alien_animation_frame || 0)
    fragments = (old_stage...stage).map do |index|
      rect = bat_boss_chip_rect(index, source)
      chip = Bitmap.new(rect.width, rect.height)
      chip.blt(0, 0, source, rect)
      px = x + (rect.x + rect.width / 2.0 - source.width / 2.0) * zoom_x
      py = y + (rect.y + rect.height / 2.0 - source.height / 2.0) * zoom_y
      Sprite_InvaderBossFragment.new(viewport, chip, px, py,
        index.even? ? -2.4 : 2.4, -2.2 + index * 0.5, 38, index.even? ? -7 : 7)
    end
    frames = 4.times.map do |frame|
      original = Cache.invader_motion(1, frame)
      image = Bitmap.new(original.width, original.height)
      image.blt(0, 0, original, original.rect)
      stage.times do |index|
        rect = bat_boss_chip_rect(index, original)
        remove_boss_chip(image, rect, index)
      end
      image
    end
    previous = @bat_damage_frames
    @bat_damage_frames = frames
    self.bitmap = frames[@alien_animation_frame || 0]
    previous.each { |frame| frame.dispose unless frame.disposed? } if previous
    @bat_damage_level = stage
    fragments
  end

  def break_bat_boss_apart
    return [] unless event_bat_boss?
    source = bitmap
    pieces = []
    4.times do |row|
      4.times do |col|
        left = col * source.width / 4
        top = row * source.height / 4
        width = (col + 1) * source.width / 4 - left
        height = (row + 1) * source.height / 4 - top
        image = Bitmap.new(width, height)
        image.blt(0, 0, source, Rect.new(left, top, width, height))
        unless boss_fragment_has_pixels?(image)
          image.dispose
          next
        end
        px = x + (left + width / 2.0 - source.width / 2.0) * zoom_x
        py = y + (top + height / 2.0 - source.height / 2.0) * zoom_y
        pieces << Sprite_InvaderBossFragment.new(viewport, image, px, py,
          (col - 1.5) * 1.8, (row - 2.0) * 1.2, 44, col.even? ? -6 : 6)
      end
    end
    pieces
  end
end

class Scene_Invaders < Scene_Base
  def bat_boss_enemy
    @enemies.find { |enemy| enemy && !enemy.disposed? && enemy.event_bat_boss? }
  end

  def bat_boss_level(boss)
    return 0 if boss.hp > 375
    return 1 if boss.hp > 250
    boss.hp > 125 ? 2 : 3
  end

  def start_bat_boss_event
    @event_active = true
    @event_type = :bat_boss
    @event_reward_given = false
    @bat_boss_phase = :recover
    @bat_boss_tick = 0
    @bat_boss_round = 0
    @bat_next_group = :debuff
    @bat_last_debuff = nil
    @bat_last_attack = nil
    @bat_boss_visuals = []
    @bat_boss_curses = []
    @bat_boss_crescents = []
    @bat_boss_safe_zone = nil
    @bat_boss_lines = []
    boss = Sprite_Alien.new(@viewport1, @alien_count, 1)
    @alien_count += 1
    boss.x = 320
    boss.y = 105
    boss.zoom_x = boss.zoom_y = 1.55
    boss.z = 120
    boss.hp = Galv_SI::BAT_BOSS_HP
    boss.instance_variable_set(:@mhp, Galv_SI::BAT_BOSS_HP)
    boss.event_role = :bat_boss
    @enemies << boss
    keep_player_clear_of_event_spawns([boss])
  end

  def bat_boss_line(x1, y1, x2, y2, thickness = 22)
    dx, dy = x2 - x1, y2 - y1
    {:cx=>(x1 + x2) / 2.0, :cy=>(y1 + y2) / 2.0,
     :angle=>Math.atan2(dy, dx), :half_len=>Math.hypot(dx, dy) / 2.0,
     :thickness=>thickness}
  end

  def bat_boss_warning(line)
    @bat_boss_visuals << Sprite_EventLineWarning.new(@viewport1,
      line[:cx], line[:cy], line[:angle], line[:half_len], 8)
  end

  def bat_boss_clear_visuals
    (@bat_boss_visuals || []).each do |sprite|
      next unless sprite
      sprite.bitmap.dispose if sprite.bitmap && !sprite.bitmap.disposed?
      sprite.dispose unless sprite.disposed?
    end
    @bat_boss_visuals = []
  end

  def bat_boss_cleanup
    bat_boss_clear_visuals
    (@bat_boss_curses || []).each { |sprite| sprite.dispose unless sprite.disposed? }
    @bat_boss_curses = []
    (@bat_boss_crescents || []).each { |sprite| sprite.dispose unless sprite.disposed? }
    @bat_boss_crescents = []
    if @bat_boss_safe_zone
      @bat_boss_safe_zone.dispose unless @bat_boss_safe_zone.disposed?
      @bat_boss_safe_zone = nil
    end
    @bat_boss_lines = []
    $galv_invader_reverse_controls_frames = 0
  end

  def bat_boss_begin_attack(boss)
    @bat_boss_tick = 0
    @bat_boss_drain_hit = false
    @bat_boss_slash_hit = false
    group = @bat_next_group
    if group == :debuff
      choices = [:throw_cans, :rain_cans, :heal_cans] - [@bat_last_debuff]
      @bat_boss_kind = choices.sample
      @bat_last_debuff = @bat_boss_kind
      @bat_next_group = :attack
    else
      choices = [:slash_barrage, :bite, :crescent_barrage, :safe_ring] - [@bat_last_attack]
      @bat_boss_kind = choices.sample
      @bat_last_attack = @bat_boss_kind
      @bat_next_group = :debuff
    end
    @bat_boss_round += 1
    @bat_boss_target_x = @player.hitbox_x
    @bat_boss_target_y = @player.hitbox_y
    case @bat_boss_kind
    when :throw_cans
      @bat_boss_phase = :debuff_throw
      boss.flash(Color.new(190, 75, 245, 185), 36)
    when :rain_cans
      @bat_boss_phase = :rain_setup
      @bat_rain_dir = rand(2) == 0 ? -1 : 1
      boss.flash(Color.new(190, 75, 245, 150), 30)
    when :heal_cans
      @bat_boss_phase = :debuff_heal
      count = 3 + (bat_boss_level(boss) >= 2 ? 1 : 0)
      count.times do |index|
        x = 125 + index * (390.0 / [count - 1, 1].max)
        y = 165 + (index % 2) * 40
        @bat_boss_curses << Sprite_BatBossCurse.new(@viewport1, x, y, 0, 0, true)
      end
      boss.flash(Color.new(235, 55, 125, 170), 36)
    when :slash_barrage
      @bat_boss_phase = :slash_setup
      @bat_boss_cut = 0
    when :bite
      @bat_boss_phase = :bite_warn
      line = bat_boss_line(boss.x, boss.y, @bat_boss_target_x, @bat_boss_target_y, 34)
      @bat_boss_lines = [line]
      bat_boss_warning(line)
      boss.flash(Color.new(235, 45, 75, 180), 36)
    when :crescent_barrage
      @bat_boss_phase = :crescent_cast
      boss.flash(Color.new(245, 75, 105, 170), 34)
    when :safe_ring
      @bat_boss_phase = :safe_warn
      x = [[@player.hitbox_x + (rand(2) == 0 ? -140 : 140), 105].max, 535].min.to_i
      y = [[@player.hitbox_y + (rand(2) == 0 ? -90 : 90), 165].max, 385].min.to_i
      @bat_boss_safe_zone = Sprite_BatBossSafeZone.new(@viewport1, x, y, 48)
      bat_boss_make_safe_lines(0).each { |line| bat_boss_warning(line) }
    end
  end

  def bat_boss_spawn_curse(boss, level)
    count = 2 + (level >= 2 ? 1 : 0)
    aim = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
    count.times do |index|
      direction = aim + (index - (count - 1) / 2.0) * 0.24
      speed = 2.65 + level * 0.30
      @bat_boss_curses << Sprite_BatBossCurse.new(@viewport1, boss.x, boss.y,
        Math.cos(direction) * speed, Math.sin(direction) * speed)
    end
  end

  def bat_boss_start_slash_cut(boss)
    bat_boss_clear_visuals
    @bat_boss_tick = 0
    @bat_boss_slash_hit = false
    x = [[@player.hitbox_x, 100].max, 540].min
    y = [[@player.hitbox_y, 100].max, 400].min
    angles = [0, Math::PI / 4, Math::PI / 2, -Math::PI / 4]
    angle = angles[(@bat_boss_cut + rand(angles.size)) % angles.size]
    @bat_boss_lines = [bat_boss_line(x - Math.cos(angle) * 340,
      y - Math.sin(angle) * 340, x + Math.cos(angle) * 340,
      y + Math.sin(angle) * 340)]
    @bat_boss_lines.each { |line| bat_boss_warning(line) }
    @bat_boss_phase = :slash_warn
  end

  def bat_boss_make_safe_lines(wave)
    zone = @bat_boss_safe_zone
    return [] unless zone
    lines = []
    10.times do |row|
      y = 52 + row * 45 + (wave.odd? ? 8 : 0)
      dy = (y - zone.cy).abs
      if dy < zone.radius + 22
        span = Math.sqrt((zone.radius + 22)**2 - dy**2).to_i
        left = zone.cx - span
        right = zone.cx + span
        lines << bat_boss_line(0, y, left, y, 16) if left > 16
        lines << bat_boss_line(right, y, Graphics.width, y, 16) if right < Graphics.width - 16
      else
        lines << bat_boss_line(0, y, Graphics.width, y, 16)
      end
    end
    lines
  end

  def bat_boss_show_slashes
    bat_boss_clear_visuals
    @bat_boss_lines.each do |line|
      @bat_boss_visuals << Sprite_EventSlash.new(@viewport1,
        line[:cx], line[:cy], line[:angle], line[:half_len], line[:thickness])
    end
    RPG::SE.new(*Galv_SI::SLASH_EVENT_SE).play
  end

  def bat_boss_update_curses
    @bat_boss_curses.each_with_index do |orb, index|
      orb.update
      if orb.held && enemy_hit?(orb)
        @explodes << Sprite_Splosion.new(@viewport1, orb.x, orb.y, 0.45)
        orb.dispose
        @bat_boss_curses[index] = nil
      elsif orb.gone?
        orb.dispose
        @bat_boss_curses[index] = nil
      elsif !@dead && Math.hypot(orb.x - @player.hitbox_x,
          orb.y - @player.hitbox_y) < (@player.focus_mode? ? 13 : 19)
        apply_bad_powerup
        $galv_invader_reverse_controls_frames = Galv_SI::BAT_CURSE_FRAMES
        orb.dispose
        @bat_boss_curses[index] = nil
      end
    end
    @bat_boss_curses.compact!
  end

  def bat_boss_update_crescents
    @bat_boss_crescents.each_with_index do |blade, index|
      blade.update
      damage_player(1) if !@dead && blade.hit?(@player)
      if blade.gone?
        blade.dispose
        @bat_boss_crescents[index] = nil
      end
    end
    @bat_boss_crescents.compact!
  end

  def bat_boss_update_visuals
    @bat_boss_visuals.each_with_index do |sprite, index|
      next unless sprite.is_a?(Sprite_EventSlash)
      sprite.update
      if sprite.done?
        sprite.bitmap.dispose if sprite.bitmap && !sprite.bitmap.disposed?
        sprite.dispose
        @bat_boss_visuals[index] = nil
      end
    end
    @bat_boss_visuals.compact!
  end

  def bat_boss_slash_hit?
    px, py = @player.hitbox_x, @player.hitbox_y
    radius = @player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS :
      [@player.width / 6.0, 4].max
    @bat_boss_lines.any? do |line|
      point_hits_slash_line?(px, py, line[:cx], line[:cy], line[:angle],
        line[:half_len], line[:thickness], radius)
    end
  end

  def bat_boss_recover
    bat_boss_clear_visuals
    if @bat_boss_safe_zone
      @bat_boss_safe_zone.dispose unless @bat_boss_safe_zone.disposed?
      @bat_boss_safe_zone = nil
    end
    @bat_boss_lines = []
    @bat_boss_phase = :recover
    @bat_boss_tick = 0
  end

  def update_bat_boss_event
    @bat_boss_tick += 1
    bat_boss_update_curses
    bat_boss_update_crescents
    bat_boss_update_visuals
    @bat_boss_safe_zone.update if @bat_boss_safe_zone
    if @dead
      bat_boss_cleanup
      return
    end
    if @bat_boss_phase == :victory
      finish_current_event if @bat_boss_tick >= 44
      return
    end
    boss = bat_boss_enemy
    return unless boss
    level = bat_boss_level(boss)
    case @bat_boss_phase
    when :recover
      point = [[180, 115], [460, 120], [320, 100]][@bat_boss_round % 3]
      move_event_boss_toward(boss, point[0], point[1], 3.0 + level * 0.4)
      bat_boss_begin_attack(boss) if @bat_boss_tick >= [46 - level * 4, 32].max
    when :debuff_throw
      if @bat_boss_tick == 14 || @bat_boss_tick == 42 ||
          @bat_boss_tick == 70 || (level >= 2 && @bat_boss_tick == 98)
        bat_boss_spawn_curse(boss, level)
      end
      if @bat_boss_tick >= (level >= 2 ? 120 : 92)
        @bat_boss_phase = :debuff_drain
        @bat_boss_tick = 0
      end
    when :rain_setup
      target_x = @bat_rain_dir > 0 ? 48 : Graphics.width - 48
      move_event_boss_toward(boss, target_x, 90, 5.0)
      if Math.hypot(boss.x - target_x, boss.y - 90) < 6 || @bat_boss_tick > 95
        @bat_boss_phase = :debuff_rain
        @bat_boss_tick = 0
      end
    when :debuff_rain
      boss.x += @bat_rain_dir * (5.1 + level * 0.4)
      if @bat_boss_tick % [14 - level, 10].max == 1
        @bat_boss_curses << Sprite_BatBossCurse.new(@viewport1, boss.x, boss.y,
          @bat_rain_dir * 0.25, 3.0 + level * 0.25)
      end
      if boss.x < -30 || boss.x > Graphics.width + 30
        @bat_boss_phase = :debuff_drain
        @bat_boss_tick = 0
      end
    when :debuff_drain
      if @bat_boss_curses.empty? || @bat_boss_tick >= 210
        @bat_boss_curses.each { |can| can.dispose unless can.disposed? }
        @bat_boss_curses.clear
        bat_boss_recover
      end
    when :debuff_heal
      cans = @bat_boss_curses.select { |can| can.held && !can.disposed? }
      if cans.empty? || @bat_boss_tick >= 420
        cans.each { |can| can.dispose unless can.disposed? }
        @bat_boss_curses.clear
        bat_boss_recover
      elsif @bat_boss_tick >= 30
        nearest = cans.min_by { |can| Math.hypot(can.x - boss.x, can.y - boss.y) }
        move_event_boss_toward(boss, nearest.x, nearest.y, 3.6 + level * 0.45)
        if Math.hypot(nearest.x - boss.x, nearest.y - boss.y) < 24
          boss.hp = [boss.hp + Galv_SI::BAT_BOSS_CAN_HEAL, boss.mhp].min
          boss.flash(Color.new(245, 80, 145, 175), 20)
          @explodes << Sprite_Splosion.new(@viewport1, nearest.x, nearest.y, 0.55)
          nearest.dispose
          @bat_boss_curses.delete(nearest)
        end
      end
    when :slash_setup
      move_event_boss_toward(boss, 320, 95, 5.0)
      bat_boss_start_slash_cut(boss) if Math.hypot(boss.x - 320, boss.y - 95) < 9 || @bat_boss_tick >= 55
    when :slash_warn
      if @bat_boss_tick >= [36 - level * 3, 26].max
        bat_boss_show_slashes
        @bat_boss_phase = :slash_active
        @bat_boss_tick = 0
      end
    when :slash_active
      @bat_boss_slash_hit = damage_player(1) if !@bat_boss_slash_hit && bat_boss_slash_hit?
      if @bat_boss_tick >= Galv_SI::SLASH_EVENT_SLASH_TIME
        @bat_boss_cut += 1
        if @bat_boss_cut < 5 + level
          bat_boss_start_slash_cut(boss)
        else
          bat_boss_recover
        end
      end
    when :bite_warn
      boss.opacity = @bat_boss_tick % 10 < 5 ? 125 : 255
      if @bat_boss_tick >= [40 - level * 3, 28].max
        boss.opacity = 255
        bat_boss_clear_visuals
        @bat_boss_phase = :bite_dash
        @bat_boss_tick = 0
        @bat_boss_dash_frames = [22 - level * 2, 16].max
        @bat_boss_dash_vx = (@bat_boss_target_x - boss.x) / @bat_boss_dash_frames.to_f
        @bat_boss_dash_vy = (@bat_boss_target_y - boss.y) / @bat_boss_dash_frames.to_f
      end
    when :bite_dash
      boss.x += @bat_boss_dash_vx
      boss.y += @bat_boss_dash_vy
      if @bat_boss_tick >= @bat_boss_dash_frames
        @bat_boss_phase = :bite_recover
        @bat_boss_tick = 0
      end
    when :bite_recover
      bat_boss_recover if @bat_boss_tick >= 16
    when :crescent_cast
      count = 3 + level
      if @bat_boss_tick >= 20 && (@bat_boss_tick - 20) % 28 == 0 &&
          (@bat_boss_tick - 20) / 28 < count
        side = ((@bat_boss_tick - 20) / 28).even? ? -1 : 1
        @bat_boss_crescents << Sprite_BatBossCrescent.new(@viewport1,
          boss.x, boss.y, @player.hitbox_x, @player.hitbox_y + 35,
          side, level * 3)
      end
      bat_boss_recover if @bat_boss_tick > 20 + (count - 1) * 28 && @bat_boss_crescents.empty?
    when :safe_warn
      if @bat_boss_tick >= 78
        bat_boss_clear_visuals
        @bat_boss_phase = :safe_active
        @bat_boss_tick = 0
      end
    when :safe_active
      if @bat_boss_tick % 26 == 1
        @bat_boss_lines = bat_boss_make_safe_lines(@bat_boss_tick / 26)
        bat_boss_show_slashes
        damage_player(1) unless @bat_boss_safe_zone.safe?(@player)
      end
      bat_boss_recover if @bat_boss_tick >= (6 + level) * 26 + 18
    end
  end

  alias wcf_bat_boss_original_update_enemies update_enemies
  def update_enemies
    return wcf_bat_boss_original_update_enemies unless @event_active && @event_type == :bat_boss
    if @dead
      bat_boss_cleanup
      @nukeall = false
      return
    end
    @sound_timer += 1
    boss = bat_boss_enemy
    if boss && @bat_boss_phase != :victory
      boss.update
      if enemy_hit?(boss)
        old_level = bat_boss_level(boss)
        boss.hp -= 1
        if boss.hp <= 0
          @explodes.concat(boss.break_bat_boss_apart)
          @explodes << Sprite_Splosion.new(@viewport1, boss.x, boss.y, 2)
          destroy_enemy(150)
          boss.dispose
          @enemies.delete(boss)
          bat_boss_cleanup
          @bat_boss_phase = :victory
          @bat_boss_tick = 0
          clear_enemy_projectiles
        else
          @explodes.concat(boss.advance_bat_boss_damage)
          show_invader_boss_impact(boss)
          if bat_boss_level(boss) > old_level
            boss.flash(Color.new(230, 75, 165, 170), 25)
          end
        end
      elsif clone_boss_contact?(boss)
        if damage_player(Galv_SI::COLLIDE_DAMAGE)
          if @bat_boss_phase == :bite_dash && !@bat_boss_drain_hit
            boss.hp = [boss.hp + Galv_SI::BAT_BOSS_DRAIN_HEAL, boss.mhp].min
            @bat_boss_drain_hit = true
            boss.flash(Color.new(235, 45, 75, 150), 20)
            8.times do |index|
              angle = index * Math::PI * 2 / 8.0
              @explodes << Sprite_FireworkSpark.new(@viewport1, @player.x, @player.y,
                Color.new(230, 55, 80), Math.cos(angle) * 1.5, Math.sin(angle) * 1.5)
            end
          end
          push_player_from_invader_boss(boss)
        end
      end
    end
    @nukeall = false
  end

  alias wcf_bat_boss_original_finish_current_event finish_current_event
  def finish_current_event
    bat_boss_cleanup if @event_type == :bat_boss
    wcf_bat_boss_original_finish_current_event
  end

  alias wcf_bat_boss_original_dispose_graphics dispose_graphics
  def dispose_graphics
    bat_boss_cleanup if @bat_boss_visuals || @bat_boss_curses
    wcf_bat_boss_original_dispose_graphics
  end
end

# Beanie's projectiles reuse the same small alien2 art as Coffee Rain.
class Sprite_BeanieShot < Sprite
  def initialize(viewport, x, y, vx, vy, turn = 0.0)
    super(viewport)
    self.bitmap = Cache.space('alien2')
    self.ox = bitmap.width / 2
    self.oy = bitmap.height / 2
    self.zoom_x = self.zoom_y = 0.42
    self.x, self.y = x, y
    self.z = 130
    @speed = Math.hypot(vx, vy)
    @direction = Math.atan2(vy, vx)
    @turn = turn
    @age = 0
  end

  def update
    super
    @age += 1
    @direction += @turn
    self.x += Math.cos(@direction) * @speed
    self.y += Math.sin(@direction) * @speed
    self.angle = 90 - @direction * 180.0 / Math::PI
  end

  def hit?(player)
    return false if @age < 6
    radius = player.focus_mode? ? Galv_SI::FOCUS_HITBOX_RADIUS : player.width / 6.0
    Math.hypot(x - player.hitbox_x, y - player.hitbox_y) < 10 + radius
  end

  def gone?
    x < -55 || x > Graphics.width + 55 || y < -55 ||
      y > Graphics.height + 55 || @age > 360
  end
end

class Sprite_BeanieSteamWarning < Sprite
  def initialize(viewport, x)
    super(viewport)
    self.bitmap = Bitmap.new(50, Graphics.height)
    0.step(Graphics.height - 1, 16) do |y|
      bitmap.fill_rect(0, y, 50, 8, Color.new(255, 188, 90, 150))
    end
    self.ox = 25
    self.x = x
    self.z = 115
  end

  def update
    super
    self.opacity = (125 + Math.sin(Graphics.frame_count * 0.18) * 80).to_i
  end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_BeanieSteam < Sprite
  def initialize(viewport, x)
    super(viewport)
    self.bitmap = Bitmap.new(48, Graphics.height)
    0.step(Graphics.height - 1, 16) do |y|
      bitmap.fill_rect(8, y, 32, 12, Color.new(255, 225, 166, 105))
      bitmap.fill_rect(2, y + 3, 44, 6, Color.new(155, 92, 64, 65))
      bitmap.fill_rect(17, y + 1, 14, 10, Color.new(255, 249, 218, 125))
    end
    self.ox = 24
    self.oy = Graphics.height / 2
    self.x = x
    self.y = Graphics.height + Graphics.height / 2
    self.z = 120
    @age = 0
  end

  def update
    super
    @age += 1
    self.y = Graphics.height + Graphics.height / 2 - [@age * 11, Graphics.height].min
    self.opacity = [255, (150 - @age) * 8].min if @age > 118
  end

  def hit?(player)
    return false if @age < 28 || @age > 128
    top = y - Graphics.height / 2
    (player.hitbox_x - x).abs < (player.focus_mode? ? 20 : 26) &&
      player.hitbox_y >= top && player.hitbox_y <= Graphics.height
  end

  def gone?; @age >= 150; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_Alien < Sprite
  alias wcf_beanie_original_dispose dispose
  def dispose
    if @beanie_damage_frames
      @beanie_damage_frames.each { |frame| frame.dispose unless frame.disposed? }
      @beanie_damage_frames = nil
    end
    wcf_beanie_original_dispose
  end

  alias wcf_beanie_original_animation update_event_alien2_animation
  def update_event_alien2_animation
    return wcf_beanie_original_animation unless event_beanie_boss? && @beanie_damage_frames
    cycle = [0, 1, 2, 3, 2, 1]
    frame = cycle[((Graphics.frame_count + @id * 4) / 8) % cycle.size]
    return if @beanie_animation_frame == frame
    self.bitmap = @beanie_damage_frames[frame]
    @beanie_animation_frame = frame
  end

  def beanie_chip_rect(index, image)
    w = image.width / 3
    h = image.height / 3
    Rect.new(index.odd? ? image.width - w - 2 : 2,
      index >= 2 ? image.height - h - 2 : 2, w, h)
  end

  def advance_beanie_damage
    return [] unless event_beanie_boss? && hp > 0
    stage = [375, 250, 125, 50].count { |threshold| hp <= threshold }
    previous_stage = @beanie_damage_level || 0
    return [] if stage <= previous_stage
    source = Cache.invader_demon_cast(@beanie_animation_frame || 0)
    fragments = (previous_stage...stage).map do |index|
      rect = beanie_chip_rect(index, source)
      chip = Bitmap.new(rect.width, rect.height)
      chip.blt(0, 0, source, rect)
      px = x + (rect.x + rect.width / 2.0 - source.width / 2.0) * zoom_x
      py = y + (rect.y + rect.height / 2.0 - source.height / 2.0) * zoom_y
      Sprite_InvaderBossFragment.new(viewport, chip, px, py,
        index.even? ? -2.0 : 2.0, -2.3 + index * 0.5, 38, index.even? ? -7 : 7)
    end
    frames = 4.times.map do |frame|
      original = Cache.invader_demon_cast(frame)
      image = Bitmap.new(original.width, original.height)
      image.blt(0, 0, original, original.rect)
      stage.times { |index| remove_boss_chip(image, beanie_chip_rect(index, original), index) }
      image
    end
    old = @beanie_damage_frames
    @beanie_damage_frames = frames
    self.bitmap = frames[@beanie_animation_frame || 0]
    old.each { |frame| frame.dispose unless frame.disposed? } if old
    @beanie_damage_level = stage
    fragments
  end

  def break_beanie_apart
    return [] unless event_beanie_boss?
    source = bitmap
    fragments = []
    4.times do |row|
      4.times do |col|
        left = col * source.width / 4
        top = row * source.height / 4
        width = (col + 1) * source.width / 4 - left
        height = (row + 1) * source.height / 4 - top
        image = Bitmap.new(width, height)
        image.blt(0, 0, source, Rect.new(left, top, width, height))
        unless boss_fragment_has_pixels?(image)
          image.dispose
          next
        end
        px = x + (left + width / 2.0 - source.width / 2.0) * zoom_x
        py = y + (top + height / 2.0 - source.height / 2.0) * zoom_y
        fragments << Sprite_InvaderBossFragment.new(viewport, image, px, py,
          (col - 1.5) * 1.7, (row - 2.0) * 1.1, 44, col.even? ? -6 : 6)
      end
    end
    fragments
  end
end

class Scene_Invaders < Scene_Base
  def beanie_boss_enemy
    @enemies.find { |enemy| enemy && !enemy.disposed? && enemy.event_beanie_boss? }
  end

  def beanie_stage(boss)
    return 0 if boss.hp > 300
    boss.hp > 150 ? 1 : 2
  end

  def start_beanie_boss_event
    @event_active = true
    @event_type = :beanie_boss
    @event_reward_given = false
    @beanie_phase = :rest
    @beanie_tick = 0
    @beanie_clock = 0
    @beanie_round = 0
    @beanie_last_attack = nil
    @beanie_bullets = []
    @beanie_steam = []
    @beanie_warnings = []
    boss = Sprite_Alien.new(@viewport1, @alien_count, 2)
    @alien_count += 1
    boss.x = 320
    boss.y = 100
    boss.zoom_x = boss.zoom_y = 1.55
    boss.z = 120
    boss.hp = Galv_SI::BEANIE_BOSS_HP
    boss.instance_variable_set(:@mhp, Galv_SI::BEANIE_BOSS_HP)
    boss.event_role = :beanie_boss
    @enemies << boss
    keep_player_clear_of_event_spawns([boss])
  end

  def beanie_cleanup
    (@beanie_bullets || []).each { |shot| shot.dispose unless shot.disposed? }
    (@beanie_steam || []).each { |steam| steam.dispose unless steam.disposed? }
    (@beanie_warnings || []).each { |warning| warning.dispose unless warning.disposed? }
    @beanie_bullets = []
    @beanie_steam = []
    @beanie_warnings = []
  end

  def beanie_clear_warnings
    (@beanie_warnings || []).each { |warning| warning.dispose unless warning.disposed? }
    @beanie_warnings = []
  end

  def beanie_shots_room?(count)
    @beanie_bullets.size + count <= Galv_SI::BEANIE_BULLET_BUDGET
  end

  def beanie_fire_shots(specs)
    return false unless beanie_shots_room?(specs.size)
    specs.each do |x, y, vx, vy, turn|
      @beanie_bullets << Sprite_BeanieShot.new(@viewport1, x, y, vx, vy, turn)
    end
    true
  end

  def beanie_fire_espresso(boss, level, small = false)
    count = small ? 3 : 7 + level * 2
    spread = small ? 0.42 : 1.22
    speed = (small ? 3.25 : 4.0) + level * 0.35
    aim = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
    specs = count.times.map do |index|
      angle = aim + (index - (count - 1) / 2.0) * spread / (count - 1)
      [boss.x, boss.y + 20, Math.cos(angle) * speed,
       Math.sin(angle) * speed, 0.0]
    end
    beanie_fire_shots(specs)
  end

  def beanie_fire_latte(boss, level, wave)
    count = 18 + level * 2
    speed = 2.5 + level * 0.25 + (wave.odd? ? 0.25 : 0)
    gap = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x) +
      Math.sin(wave * 1.4) * 0.22
    specs = []
    count.times do |index|
      angle = index * Math::PI * 2.0 / count + wave * 0.10
      difference = Math.atan2(Math.sin(angle - gap), Math.cos(angle - gap)).abs
      next if difference < 0.42
      specs << [boss.x + Math.cos(angle) * 24, boss.y + Math.sin(angle) * 24,
        Math.cos(angle) * speed, Math.sin(angle) * speed, 0.0]
    end
    beanie_fire_shots(specs)
  end

  def beanie_fire_spill(boss, level)
    count = 4 + level
    angles = count.times.map do |index|
      (index - (count - 1) / 2.0) * 0.16
    end
    angles.reject! { |angle| angle.abs < 0.07 }
    specs = angles.map do |angle|
      direction = Math::PI / 2 + angle
      speed = 2.8 + level * 0.25
      [boss.x, boss.y + 20, Math.cos(direction) * speed,
       Math.sin(direction) * speed, angle < 0 ? -0.008 : 0.008]
    end
    beanie_fire_shots(specs)
  end

  def beanie_begin_attack(boss)
    choices = [:espresso, :latte, :steam, :spill] - [@beanie_last_attack]
    @beanie_last_attack = choices.sample
    @beanie_phase = @beanie_last_attack
    @beanie_tick = 0
    @beanie_round += 1
    boss.flash(Color.new(255, 190, 85, 125), 28)
    case @beanie_phase
    when :steam
      lanes = [72, 142, 212, 282, 352, 422, 492, 562].shuffle
      @beanie_lanes = lanes[0, 3 + (beanie_stage(boss) == 2 ? 1 : 0)]
      @beanie_lanes.each do |x|
        @beanie_warnings << Sprite_BeanieSteamWarning.new(@viewport1, x)
      end
      @beanie_phase = :steam_warn
    when :spill
      @beanie_spill_direction = rand(2) == 0 ? -1 : 1
      @beanie_phase = :spill_setup
    end
  end

  def beanie_drain_phase
    @beanie_phase = :drain
    @beanie_tick = 0
  end

  def beanie_update_projectiles
    victory = @beanie_phase == :victory
    @beanie_bullets.each_with_index do |shot, index|
      shot.update
      if victory
        shot.opacity = [shot.opacity - 12, 0].max
      elsif !@dead && shot.hit?(@player)
        damage_player(1)
      end
      if shot.gone? || shot.opacity <= 0
        shot.dispose
        @beanie_bullets[index] = nil
      end
    end
    @beanie_bullets.compact!
    @beanie_steam.each_with_index do |steam, index|
      steam.update
      if victory
        steam.opacity = [steam.opacity - 12, 0].max
      elsif !@dead && steam.hit?(@player)
        damage_player(1)
      end
      if steam.gone? || steam.opacity <= 0
        steam.dispose
        @beanie_steam[index] = nil
      end
    end
    @beanie_steam.compact!
    @beanie_warnings.each { |warning| warning.update }
  end

  def update_beanie_boss_event
    @beanie_tick += 1
    @beanie_clock += 1
    beanie_update_projectiles
    if @dead
      beanie_cleanup
      return
    end
    if @beanie_phase == :victory
      finish_current_event if @beanie_tick >= 42 &&
        @beanie_bullets.empty? && @beanie_steam.empty?
      return
    end
    boss = beanie_boss_enemy
    return unless boss
    level = beanie_stage(boss)
    if [:rest, :espresso, :latte, :steam_warn, :steam_active, :drain].include?(@beanie_phase)
      tx = 320 + Math.sin(@beanie_clock * 0.017) * 105
      ty = 102 + Math.sin(@beanie_clock * 0.031) * 10
      move_event_boss_toward(boss, tx, ty, 2.4 + level * 0.2)
    end
    case @beanie_phase
    when :rest
      beanie_begin_attack(boss) if @beanie_tick >= [95 - level * 8, 72].max
    when :espresso
      count = 3 + level
      if @beanie_tick >= 18 && (@beanie_tick - 18) % 34 == 0 &&
          (@beanie_tick - 18) / 34 < count
        beanie_fire_espresso(boss, level)
      end
      beanie_drain_phase if @beanie_tick >= 18 + (count - 1) * 34 + 25
    when :latte
      count = 3 + level
      if @beanie_tick >= 20 && (@beanie_tick - 20) % 42 == 0 &&
          (@beanie_tick - 20) / 42 < count
        beanie_fire_latte(boss, level, (@beanie_tick - 20) / 42)
      end
      beanie_fire_espresso(boss, level, true) if level == 2 &&
        [76, 118].include?(@beanie_tick)
      beanie_drain_phase if @beanie_tick >= 20 + (count - 1) * 42 + 26
    when :steam_warn
      if @beanie_tick >= 55
        beanie_clear_warnings
        @beanie_lanes.each { |x| @beanie_steam << Sprite_BeanieSteam.new(@viewport1, x) }
        @beanie_phase = :steam_active
        @beanie_tick = 0
      end
    when :steam_active
      beanie_fire_espresso(boss, level, true) if @beanie_tick == 70 ||
        (level >= 1 && @beanie_tick == 110)
      beanie_drain_phase if @beanie_tick >= 150
    when :spill_setup
      x = @beanie_spill_direction > 0 ? 60 : Graphics.width - 60
      move_event_boss_toward(boss, x, 100, 5.1)
      if Math.hypot(boss.x - x, boss.y - 100) < 7 || @beanie_tick >= 110
        @beanie_phase = :spill_active
        @beanie_tick = 0
      end
    when :spill_active
      boss.x += @beanie_spill_direction * (4.7 + level * 0.45)
      beanie_fire_spill(boss, level) if @beanie_tick % [14 - level, 11].max == 1
      beanie_drain_phase if boss.x < -35 || boss.x > Graphics.width + 35
    when :drain
      if (@beanie_bullets.empty? && @beanie_steam.empty?) || @beanie_tick >= 360
        @beanie_phase = :rest
        @beanie_tick = 0
      end
    end
  end

  alias wcf_beanie_original_update_enemies update_enemies
  def update_enemies
    return wcf_beanie_original_update_enemies unless @event_active && @event_type == :beanie_boss
    if @dead
      beanie_cleanup
      @nukeall = false
      return
    end
    @sound_timer += 1
    boss = beanie_boss_enemy
    if boss && @beanie_phase != :victory
      boss.update
      if enemy_hit?(boss)
        boss.hp -= 1
        if boss.hp <= 0
          @explodes.concat(boss.break_beanie_apart)
          @explodes << Sprite_Splosion.new(@viewport1, boss.x, boss.y, 2)
          destroy_enemy(150)
          boss.dispose
          @enemies.delete(boss)
          beanie_clear_warnings
          @beanie_phase = :victory
          @beanie_tick = 0
        else
          @explodes.concat(boss.advance_beanie_damage)
          show_invader_boss_impact(boss)
        end
      elsif clone_boss_contact?(boss)
        push_player_from_invader_boss(boss) if damage_player(Galv_SI::COLLIDE_DAMAGE)
      end
    end
    @nukeall = false
  end

  alias wcf_beanie_original_finish_current_event finish_current_event
  def finish_current_event
    beanie_cleanup if @event_type == :beanie_boss
    wcf_beanie_original_finish_current_event
  end

  alias wcf_beanie_original_dispose_graphics dispose_graphics
  def dispose_graphics
    beanie_cleanup if @beanie_bullets || @beanie_steam || @beanie_warnings
    wcf_beanie_original_dispose_graphics
  end
end

# Vierie's shield graphic and its collision gap share the same coordinates.
class Sprite_VierieShield < Sprite
  attr_reader :gap_offset
  attr_accessor :held_visible
  def initialize(viewport, boss)
    super(viewport)
    @boss = boss
    self.bitmap = Bitmap.new(184, 36)
    self.ox = 92
    self.oy = 18
    self.z = 135
    @gap_offset = 0
    @gap_half = 29
    @pulse_frames = 0
    self.opacity = 0
    redraw
    update
  end

  def configure(offset, half)
    return if @gap_offset == offset && @gap_half == half
    @gap_offset, @gap_half = offset, half
    redraw
  end

  def redraw
    bitmap.clear
    left = 92 + @gap_offset - @gap_half
    right = 92 + @gap_offset + @gap_half
    dark = Color.new(22, 65, 101, 210)
    blue = Color.new(59, 188, 230, 195)
    bright = Color.new(172, 248, 255, 235)
    [[4, left - 4], [right, 180 - right]].each do |start, length|
      next if length <= 0
      bitmap.fill_rect(start, 6, length, 23, dark)
      bitmap.fill_rect(start + 2, 9, [length - 4, 1].max, 15, blue)
      bitmap.fill_rect(start + 2, 8, [length - 4, 1].max, 2, bright)
    end
    bitmap.fill_rect(left - 2, 3, 3, 28, bright)
    bitmap.fill_rect(right, 3, 3, 28, bright)
  end

  def pulse!
    @pulse_frames = 12
    self.opacity = 150
  end

  def update
    super
    factor = @boss.zoom_x / 1.55
    self.x = @boss.x
    self.y = @boss.y + 35 * factor
    self.zoom_x = self.zoom_y = factor
    @pulse_frames -= 1 if @pulse_frames > 0
    self.opacity = @held_visible ? 225 : (@pulse_frames > 0 ? @pulse_frames * 12 : 0)
  end

  def gap_x; @boss.x + @gap_offset * zoom_x; end
  def gap_half; @gap_half * zoom_x; end
  def shield_half; 92 * zoom_x; end
  def shield_y; y; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_VierieReflect < Sprite_PatternBullet
  def initialize(viewport, x, y, vx, vy)
    super(viewport, x, y, vx, vy, 'elazor_reflect')
    self.angle = Math.atan2(vx, vy) * 180.0 / Math::PI
  end
end

class Sprite_VierieRicochet < Sprite_PatternBullet
  def initialize(viewport, x, y, vx, vy)
    super(viewport, x, y, vx, vy, 'elazor_reflect')
    @walls_active = true
    self.angle = Math.atan2(vx, vy) * 180.0 / Math::PI
  end

  def release!; @walls_active = false; end

  def update(player_x = nil, player_y = nil)
    super(player_x, player_y)
    if @walls_active
      bounced = false
      if x <= 21 || x >= Graphics.width - 21
        self.x = [[x, 21].max, Graphics.width - 21].min
        @vx = -@vx
        bounced = true
      end
      if y <= 21 || y >= Graphics.height - 21
        self.y = [[y, 21].max, Graphics.height - 21].min
        @vy = -@vy
        bounced = true
      end
      if bounced
        speed = [Math.hypot(@vx, @vy) * 1.11, 9.0].min
        angle = Math.atan2(@vy, @vx) + (rand - 0.5) * 0.36
        @vx = Math.cos(angle) * speed
        @vy = Math.sin(angle) * speed
        flash(Color.new(150, 236, 255), 10)
      end
    end
    self.angle = Math.atan2(@vx, @vy) * 180.0 / Math::PI
  end
end

class Sprite_VierieArena < Sprite
  def initialize(viewport)
    super(viewport)
    self.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    self.z = 145
    blue = Color.new(49, 142, 193, 205)
    shine = Color.new(160, 240, 255, 235)
    bitmap.fill_rect(13, 13, Graphics.width - 26, 9, blue)
    bitmap.fill_rect(13, Graphics.height - 22, Graphics.width - 26, 9, blue)
    bitmap.fill_rect(13, 13, 9, Graphics.height - 26, blue)
    bitmap.fill_rect(Graphics.width - 22, 13, 9, Graphics.height - 26, blue)
    bitmap.fill_rect(20, 20, Graphics.width - 40, 2, shine)
    bitmap.fill_rect(20, Graphics.height - 22, Graphics.width - 40, 2, shine)
    bitmap.fill_rect(20, 20, 2, Graphics.height - 40, shine)
    bitmap.fill_rect(Graphics.width - 22, 20, 2, Graphics.height - 40, shine)
    @active = true
  end

  def update
    super
    self.opacity = @active ? (205 + Math.sin(Graphics.frame_count * 0.09) * 35).to_i :
      [opacity - 12, 0].max
  end

  def release!; @active = false; end
  def faded?; !@active && opacity <= 0; end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_VierieLaneCue < Sprite
  def initialize(viewport)
    super(viewport)
    width = Graphics.width / 3
    self.bitmap = Bitmap.new(width, Graphics.height)
    self.z = 85
    warning = Color.new(245, 95, 130, 100)
    edge = Color.new(255, 155, 177, 205)
    bitmap.fill_rect(4, 0, width - 8, 55, warning)
    bitmap.fill_rect(4, Graphics.height - 14, width - 8, 14, warning)
    bitmap.fill_rect(3, 0, 3, Graphics.height, edge)
    bitmap.fill_rect(width - 6, 0, 3, Graphics.height, edge)
    self.visible = false
  end

  def point_to(lane)
    self.x = lane * (Graphics.width / 3)
    self.visible = true
  end

  def update
    super
    self.opacity = (140 + Math.sin(Graphics.frame_count * 0.17) * 45).to_i
  end

  def dispose
    bitmap.dispose if bitmap && !bitmap.disposed?
    super
  end
end

class Sprite_Alien < Sprite
  alias wcf_vierie_original_dispose dispose
  def dispose
    if @vierie_damage_frames
      @vierie_damage_frames.each do |mode|
        mode.each { |frame| frame.dispose unless frame.disposed? }
      end
      @vierie_damage_frames = nil
    end
    wcf_vierie_original_dispose
  end

  alias wcf_vierie_original_animation update_invader_animation
  def update_invader_animation
    return wcf_vierie_original_animation unless event_vierie_boss? && @vierie_damage_frames
    cycle = Galv_SI::ALIEN4_MOTION
    frame = cycle[((Graphics.frame_count + @id * 4) / 12) % cycle.size]
    image = @vierie_damage_frames[@shield_mode ? 1 : 0][frame]
    self.bitmap = image unless bitmap.equal?(image)
    @alien_animation_frame = frame
  end

  def vierie_chip_rect(index, source)
    width = source.width / 3
    height = source.height / 3
    Rect.new(index.odd? ? source.width - width - 2 : 2,
      index >= 2 ? source.height - height - 2 : 2, width, height)
  end

  def advance_vierie_damage
    return [] unless event_vierie_boss? && hp > 0
    stage = [375, 250, 125, 50].count { |threshold| hp <= threshold }
    previous = @vierie_damage_level || 0
    return [] if stage <= previous
    source = bitmap
    fragments = (previous...stage).map do |index|
      rect = vierie_chip_rect(index, source)
      chip = Bitmap.new(rect.width, rect.height)
      chip.blt(0, 0, source, rect)
      px = x + (rect.x + rect.width / 2.0 - source.width / 2.0) * zoom_x
      py = y + (rect.y + rect.height / 2.0 - source.height / 2.0) * zoom_y
      Sprite_InvaderBossFragment.new(viewport, chip, px, py,
        index.even? ? -2.3 : 2.3, -2.4 + index * 0.6, 38, index.even? ? -7 : 7)
    end
    frames = 2.times.map do |mode|
      4.times.map do |frame|
        original = Cache.invader_motion(4, frame, mode == 1)
        image = Bitmap.new(original.width, original.height)
        image.blt(0, 0, original, original.rect)
        stage.times { |index| remove_boss_chip(image, vierie_chip_rect(index, original), index) }
        image
      end
    end
    old = @vierie_damage_frames
    @vierie_damage_frames = frames
    self.bitmap = frames[@shield_mode ? 1 : 0][@alien_animation_frame || 0]
    old.each { |mode| mode.each { |frame| frame.dispose unless frame.disposed? } } if old
    @vierie_damage_level = stage
    fragments
  end

  def break_vierie_apart
    return [] unless event_vierie_boss?
    source = bitmap
    fragments = []
    4.times do |row|
      4.times do |col|
        left = col * source.width / 4
        top = row * source.height / 4
        width = (col + 1) * source.width / 4 - left
        height = (row + 1) * source.height / 4 - top
        image = Bitmap.new(width, height)
        image.blt(0, 0, source, Rect.new(left, top, width, height))
        unless boss_fragment_has_pixels?(image)
          image.dispose
          next
        end
        px = x + (left + width / 2.0 - source.width / 2.0) * zoom_x
        py = y + (top + height / 2.0 - source.height / 2.0) * zoom_y
        fragments << Sprite_InvaderBossFragment.new(viewport, image, px, py,
          (col - 1.5) * 1.7, (row - 2.0) * 1.1, 44, col.even? ? -6 : 6)
      end
    end
    fragments
  end
end

class Scene_Invaders < Scene_Base
  def vierie_boss_enemy
    @enemies.find { |enemy| enemy && !enemy.disposed? && enemy.event_vierie_boss? }
  end

  def vierie_level(boss)
    return 0 if boss.hp > 375
    return 1 if boss.hp > 250
    boss.hp > 125 ? 2 : 3
  end

  def start_vierie_boss_event
    @event_active = true
    @event_type = :vierie_boss
    @event_reward_given = false
    @vierie_phase = :rest
    @vierie_tick = 0
    @vierie_clock = 0
    @vierie_last_attack = nil
    @vierie_gap_offset = 0
    @vierie_ricochets = []
    @vierie_arena = nil
    @vierie_lane_cue = nil
    @vierie_bash_pass = 0
    @vierie_bash_lane = nil
    @vierie_bash_step = nil
    @vierie_reflect_cooldown = 0
    @vierie_beam_damage_cooldown = 0
    @vierie_growth = 1.55
    boss = Sprite_Alien.new(@viewport1, @alien_count, 4)
    @alien_count += 1
    boss.x = 320
    boss.y = 105
    boss.zoom_x = boss.zoom_y = 1.55
    boss.z = 120
    boss.hp = Galv_SI::VIERIE_BOSS_HP
    boss.instance_variable_set(:@mhp, Galv_SI::VIERIE_BOSS_HP)
    boss.event_role = :vierie_boss
    @enemies << boss
    @vierie_shield = Sprite_VierieShield.new(@viewport1, boss)
    @vierie_shield.visible = false
    @vierie_shield_on = false
    vierie_set_shield(false)
    keep_player_clear_of_event_spawns([boss])
  end

  def vierie_cleanup
    if @vierie_arena
      @vierie_arena.dispose unless @vierie_arena.disposed?
      @vierie_arena = nil
    end
    if @vierie_lane_cue
      @vierie_lane_cue.dispose unless @vierie_lane_cue.disposed?
      @vierie_lane_cue = nil
    end
    @vierie_ricochets = []
    if @vierie_shield
      @vierie_shield.dispose unless @vierie_shield.disposed?
      @vierie_shield = nil
    end
  end

  def vierie_set_shield(enabled)
    boss = vierie_boss_enemy
    return unless boss
    enabled = !!enabled
    if @vierie_shield_on != enabled || boss.alien4_shield_mode? != enabled
      @vierie_shield_on = enabled
      boss.instance_variable_set(:@shield_mode, enabled)
      boss.refresh_alien4_bitmap
      boss.update_invader_animation
    end
    if @vierie_shield
      @vierie_shield.visible = enabled
      @vierie_shield.held_visible = @vierie_phase == :bash
      half = @vierie_phase == :bash ? 0 : 38 - vierie_level(boss)
      offset = @vierie_phase == :bash ? 0 : @vierie_gap_offset
      @vierie_shield.configure(offset, half)
    end
  end

  def vierie_reflect_shot(boss, x, y)
    return if @vierie_reflect_cooldown.to_i > 0 || @elazors.size >= 52
    dx = @player.hitbox_x - x
    dy = @player.hitbox_y - y
    distance = [Math.hypot(dx, dy), 1.0].max
    speed = 3.7 + vierie_level(boss) * 0.32
    vx, vy = dx / distance * speed, dy / distance * speed
    @elazors << Sprite_VierieReflect.new(@viewport1, x, y, vx, vy)
    @vierie_reflect_cooldown = 10
  end

  def vierie_intercept_shots(boss)
    blocked_beams = []
    return blocked_beams unless @vierie_shield_on && @vierie_shield
    shield_y = @vierie_shield.shield_y
    @plazors.each_with_index do |shot, index|
      next unless shot && !shot.disposed?
      close_x = (shot.x - boss.x).abs <= @vierie_shield.shield_half +
        (shot.beam? ? 0 : shot.hit_width / 2.0)
      close_y = shot.beam? ?
        (shot.y >= shield_y || shot.beam_hit_enemy?(boss)) :
        ((shot.y - shield_y).abs <= shot.hit_height / 2.0 + 12 ||
          vierie_shot_hits_boss?(shot, boss))
      next unless close_x && close_y
      margin = shot.beam? ? 7 : [shot.hit_width / 2.0, 12].min
      next if !shot.beam? &&
        (shot.x - @vierie_shield.gap_x).abs <= @vierie_shield.gap_half - margin
      @vierie_shield.pulse!
      vierie_reflect_shot(boss, shot.x, shield_y)
      if shot.beam?
        blocked_beams << shot
      else
        shot.dispose
        @plazors[index] = nil
      end
    end
    @plazors.compact!
    blocked_beams
  end

  def vierie_shot_hits_boss?(shot, boss)
    return shot.beam_hit_enemy?(boss) if shot.beam?
    half_w = shot.hit_width / 2.0
    half_h = shot.hit_height / 2.0
    (shot.x - boss.x).abs < half_w + boss.width / 2.0 &&
      (shot.y - boss.y).abs < half_h + boss.height / 2.0
  end

  def vierie_boss_hit?(boss)
    excluded = vierie_intercept_shots(boss)
    if @vierie_beam_damage_cooldown.to_i > 0
      @plazors.each { |shot| excluded << shot if shot && shot.beam? }
    end
    excluded.uniq!
    @plazors.reject! { |shot| excluded.include?(shot) } unless excluded.empty?
    incoming = @plazors.find { |shot| shot && vierie_shot_hits_boss?(shot, boss) }
    previous_mode = boss.instance_variable_get(:@shield_mode)
    boss.instance_variable_set(:@shield_mode, false)
    begin
      hit = enemy_hit?(boss)
    ensure
      boss.instance_variable_set(:@shield_mode, previous_mode)
    end
    @plazors.concat(excluded) unless excluded.empty?
    @vierie_last_hit_beam = hit && incoming && incoming.beam?
    @vierie_beam_damage_cooldown = 3 if @vierie_last_hit_beam
    hit ? (@vierie_phase == :absorb ? 4 : 1) : 0
  end

  def vierie_begin_attack(boss)
    choices = [:ricochet, :counter, :bash, :absorb] - [@vierie_last_attack]
    choices.delete(:absorb) if @vierie_growth >= 2.55
    @vierie_last_attack = choices.sample
    @vierie_phase = @vierie_last_attack
    @vierie_tick = 0
    @vierie_gap_offset = ([-36, -18, 18, 36] - [@vierie_gap_offset]).sample
    if @vierie_phase == :ricochet
      @vierie_arena = Sprite_VierieArena.new(@viewport1)
      @vierie_ricochets = []
    elsif @vierie_phase == :bash
      @vierie_bash_pass = 0
      @vierie_lane_cue ||= Sprite_VierieLaneCue.new(@viewport1)
      vierie_choose_bash_lane(boss, true)
    end
    vierie_set_shield([:counter, :bash].include?(@vierie_phase))
  end

  def vierie_begin_drain
    @vierie_arena.release! if @vierie_arena
    vierie_release_ricochets unless @vierie_arena
    @vierie_lane_cue.visible = false if @vierie_lane_cue
    @vierie_phase = :drain
    @vierie_tick = 0
    vierie_set_shield(false)
  end

  def vierie_fire_ricochet(boss, level)
    return if @elazors.size >= 46
    count = 3 + level
    aim = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
    count.times do |index|
      angle = aim + (index - (count - 1) / 2.0) * 0.24
      speed = 3.7 + level * 0.26
      shot = Sprite_VierieRicochet.new(@viewport1, boss.x, boss.y + 27,
        Math.cos(angle) * speed, Math.sin(angle) * speed)
      @vierie_ricochets << shot
      @elazors << shot
    end
  end

  def vierie_fire_counter_pair(boss, level)
    return if @elazors.size >= 48
    aim = Math.atan2(@player.hitbox_y - boss.y, @player.hitbox_x - boss.x)
    [-0.23, 0.23].each do |offset|
      angle = aim + offset
      speed = 3.3 + level * 0.24
      @elazors << Sprite_VierieReflect.new(@viewport1, boss.x, boss.y + 30,
        Math.cos(angle) * speed, Math.sin(angle) * speed)
    end
  end

  def vierie_choose_bash_lane(boss, first = false)
    options = [0, 1, 2] - [@vierie_bash_lane]
    @vierie_bash_lane = options.sample
    @vierie_bash_target_x = (Graphics.width / 3.0) * (@vierie_bash_lane + 0.5)
    @vierie_bash_step = :prepare
    @vierie_bash_tick = 0
    boss.y = -boss.height / 2.0 - 5 unless first
    @vierie_lane_cue.point_to(@vierie_bash_lane)
  end

  def vierie_update_bash(boss, level)
    @vierie_bash_tick += 1
    if @vierie_bash_step == :prepare
      move_event_boss_toward(boss, @vierie_bash_target_x, 55, 10.0)
      if @vierie_bash_tick >= 44
        @vierie_bash_step = :dive
        @vierie_bash_tick = 0
        boss.x = @vierie_bash_target_x
        boss.y = 55
      end
    else
      boss.x = @vierie_bash_target_x
      boss.y += 10.5 + level * 0.8
      if boss.y > Graphics.height + boss.height / 2.0 + 5
        @vierie_bash_pass += 1
        if @vierie_bash_pass >= 3 + level
          boss.y = -boss.height / 2.0 - 5
          vierie_begin_drain
        else
          vierie_choose_bash_lane(boss)
        end
      end
    end
    @vierie_lane_cue.update if @vierie_lane_cue && @vierie_lane_cue.visible
  end

  def vierie_bash_contact?
    return false unless @vierie_phase == :bash && @vierie_bash_step == :dive
    return false unless @vierie_shield && @player
    (@player.hitbox_x - @vierie_shield.x).abs < @vierie_shield.shield_half &&
      (@player.hitbox_y - @vierie_shield.shield_y).abs < 23
  end

  def vierie_update_arena
    return unless @vierie_arena
    @vierie_arena.update
    return unless @vierie_arena.faded?
    @vierie_arena.dispose
    @vierie_arena = nil
    vierie_release_ricochets
  end

  def vierie_release_ricochets
    @vierie_ricochets.each do |shot|
      shot.release! if shot && !shot.disposed?
    end
    @vierie_ricochets.clear
  end

  def update_vierie_boss_event
    @vierie_tick += 1
    @vierie_clock += 1
    @vierie_reflect_cooldown -= 1 if @vierie_reflect_cooldown.to_i > 0
    @vierie_beam_damage_cooldown -= 1 if @vierie_beam_damage_cooldown.to_i > 0
    vierie_update_arena
    if @dead
      vierie_cleanup
      return
    end
    if @vierie_phase == :victory
      finish_current_event if @vierie_tick >= 42 &&
        !@vierie_arena && @elazors.empty?
      return
    end
    boss = vierie_boss_enemy
    return unless boss
    level = vierie_level(boss)
    vierie_set_shield([:counter, :bash].include?(@vierie_phase))
    if @vierie_phase == :bash
      vierie_update_bash(boss, level)
    elsif @vierie_phase != :absorb
      tx = 320 + Math.sin(@vierie_clock * 0.015) * 95
      ty = 105 + Math.sin(@vierie_clock * 0.029) * 10
      speed = boss.y < 0 ? 8.0 : 2.7 + level * 0.2
      move_event_boss_toward(boss, tx, ty, speed)
    end
    @vierie_shield.update if @vierie_shield
    case @vierie_phase
    when :rest
      vierie_begin_attack(boss) if @vierie_tick >= [70 - level * 5, 55].max
    when :ricochet
      @player.x = [[@player.x, 35].max, Graphics.width - 35].min
      @player.y = [[@player.y, 35].max, Graphics.height - 35].min
      vierie_fire_ricochet(boss, level) if @vierie_tick >= 22 &&
        (@vierie_tick - 22) % [33 - level * 2, 27].max == 0
      vierie_begin_drain if @vierie_tick >= 222
    when :counter
      vierie_fire_counter_pair(boss, level) if @vierie_tick % 48 == 0
      vierie_begin_drain if @vierie_tick >= 190
    when :absorb
      vierie_begin_drain if @vierie_tick >= 190
    when :drain
      ready = (boss.y - 105).abs < 18
      if ready && (@elazors.empty? || @vierie_tick >= 360)
        @vierie_phase = :rest
        @vierie_tick = 0
        vierie_set_shield(false)
      end
    end
  end

  alias wcf_vierie_original_update_enemies update_enemies
  def update_enemies
    return wcf_vierie_original_update_enemies unless @event_active && @event_type == :vierie_boss
    if @dead
      vierie_cleanup
      @nukeall = false
      return
    end
    @sound_timer += 1
    boss = vierie_boss_enemy
    if boss && @vierie_phase != :victory
      boss.update
      damage = vierie_boss_hit?(boss)
      if damage > 0
        boss.hp -= damage
        if @vierie_phase == :absorb
          growth = @vierie_last_hit_beam ? 0.012 : 0.028
          @vierie_growth = [@vierie_growth + growth, 2.55].min
          boss.zoom_x = boss.zoom_y = @vierie_growth
          boss.flash(Color.new(110, 205, 255, 120), 8)
        end
        if boss.hp <= 0
          @explodes.concat(boss.break_vierie_apart)
          @explodes << Sprite_Splosion.new(@viewport1, boss.x, boss.y, 2)
          destroy_enemy(150)
          boss.dispose
          @enemies.delete(boss)
          @vierie_arena.release! if @vierie_arena
          vierie_release_ricochets
          @vierie_lane_cue.visible = false if @vierie_lane_cue
          if @vierie_shield
            @vierie_shield.dispose unless @vierie_shield.disposed?
            @vierie_shield = nil
          end
          @vierie_phase = :victory
          @vierie_tick = 0
        else
          @explodes.concat(boss.advance_vierie_damage)
          show_invader_boss_impact(boss)
        end
      end
      unless boss.disposed?
        if vierie_bash_contact?
          damage_player(Galv_SI::COLLIDE_DAMAGE)
        elsif clone_boss_contact?(boss)
          push_player_from_invader_boss(boss) if damage_player(Galv_SI::COLLIDE_DAMAGE)
        end
      end
    end
    @nukeall = false
  end

  alias wcf_vierie_original_update_elazors update_elazors
  def update_elazors
    return wcf_vierie_original_update_elazors unless
      @event_type == :vierie_boss && @vierie_phase == :victory && !@dead
    @elazors.each_with_index do |shot, index|
      next unless shot
      shot.update(@player.x, @player.y)
      shot.opacity = [shot.opacity - 12, 0].max
      if shot.opacity <= 0 || shot.x < -80 || shot.x > Graphics.width + 80 ||
          shot.y < -80 || shot.y > Graphics.height + 80
        shot.dispose
        @elazors[index] = nil
      end
    end
    @elazors.compact!
  end

  alias wcf_vierie_original_finish_current_event finish_current_event
  def finish_current_event
    vierie_cleanup if @event_type == :vierie_boss
    wcf_vierie_original_finish_current_event
  end

  alias wcf_vierie_original_dispose_graphics dispose_graphics
  def dispose_graphics
    vierie_cleanup if @vierie_shield || @vierie_arena || @vierie_lane_cue
    wcf_vierie_original_dispose_graphics
  end

  alias wcf_vierie_original_restart_invader_game restart_invader_game
  def restart_invader_game
    wcf_vierie_original_restart_invader_game
    apply_vierie_beam_preset if @hub_beam6
  end
end
