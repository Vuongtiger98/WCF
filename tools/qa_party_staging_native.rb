# encoding: UTF-8
# Isolated RGSS observer for the three non-noodle Christmas entry pages.
module PartyStagingQA
  CONFIG = Marshal.load(File.binread('party-case.marshal'))
  class << self
    attr_accessor :frame, :issues, :last_message, :last_pause, :free_roam
  end
  self.frame = 0
  self.issues = []

  def self.issue(name, details = {})
    row = {:name => name, :details => details, :frame => PrologueQA.frame}
    issues << row
    PrologueQA.log('ISSUE ' + row.inspect)
  end

  def self.finish(ok, reason)
    return if @finished
    @finished = true
    result = {:complete => ok, :reason => reason, :issues => issues,
      :maps => PrologueQA.maps, :free_roam => free_roam,
      :hub_event => CONFIG[:hub_event], :frames => PrologueQA.frame}
    PrologueQA.write('completion.marshal', result)
    PrologueQA.log('COMPLETE ' + result.inspect)
    PrologueQA.shot('completion') if SceneManager.scene_is?(Scene_Map)
    SceneManager.exit
  end

  def self.input
    PrologueQA.key = nil
    PrologueQA.direction = 0
    return if @finished
    scene = SceneManager.scene
    win = scene && scene.instance_variable_get(:@message_window)
    PrologueQA.pause_age = win && win.pause ? PrologueQA.pause_age + 1 : 0
    return unless scene.is_a?(Scene_Map)
    choice = win && win.instance_variable_get(:@choice_window)
    if choice && choice.active
      choice.select(0)
      PrologueQA.key = :C if PrologueQA.frame % 6 == 0
      return
    end
    if win && win.pause
      PrologueQA.key = :C if PrologueQA.pause_age >= 18 && PrologueQA.pause_age % 6 == 0
      return
    end
    return if $game_message.busy? || $game_map.interpreter.running? ||
      $game_player.moving? || !$game_player.movable?
    PrologueQA.interact(CONFIG[:hub_event]) if $game_map.map_id == 69
  end

  def self.observe(scene)
    map = $game_map
    if PrologueQA.last_map != map.map_id
      PrologueQA.last_map = map.map_id
      PrologueQA.maps << map.map_id
      PrologueQA.log('MAP ' + map.map_id.to_s)
    end
    win = scene.instance_variable_get(:@message_window)
    if CONFIG[:hub_event] == 23 && map.map_id == 14 && win && win.pause &&
        PrologueQA.current && PrologueQA.current[:event] == 25 &&
        PrologueQA.pause_age >= 4 && !@kitchen_checked
      @kitchen_checked = true
      cook = map.events[25]
      issue('DUPLICATE_HQ_KITCHEN') if cook && cook.character_name != '' &&
        !cook.transparent && !$game_player.transparent &&
        $game_player.character_name != ''
      PrologueQA.shot('test_hub_kitchen')
    end
    if CONFIG[:hub_event] == 23 && map.map_id == 14 && !@cook_animation_seen
      cook = map.events[25]
      sprites = scene.instance_variable_get(:@spriteset)
      characters = sprites && sprites.instance_variable_get(:@character_sprites)
      sprite = characters && characters.find do |entry|
        entry.instance_variable_get(:@character).equal?(cook)
      end
      active = sprite && sprite.instance_variable_get(:@animation)
      visible_effect = active && active.values.compact.any? do |animation|
        animation.sprites.any? { |effect| effect && effect.visible }
      end
      if visible_effect
        @cook_animation_seen = true
        issue('COOK_ANIMATION_HIDDEN') unless sprite.visible
        effects = active.values.compact.flat_map { |animation| animation.sprites }
        PrologueQA.log('ANIMATION ' + effects.select { |effect| effect && effect.visible }.
          map { |effect| [effect.x, effect.y, effect.z, effect.width, effect.height] }.inspect)
        PrologueQA.shot('kitchen_animation_start')
      end
    end
    if CONFIG[:hub_event] == 23 && @cook_animation_seen &&
        !@cook_animation_late_shot && map.map_id == 14 &&
        PrologueQA.frame >= (@cook_animation_first_frame ||= PrologueQA.frame) + 12
      @cook_animation_late_shot = true
      PrologueQA.shot('kitchen_animation_late')
      finish(true, 'Test Hub kitchen animation rendered')
      return
    end
    if CONFIG[:hub_event] == 23 && map.map_id == 38 && @kitchen_checked
      issue('COOK_ANIMATION_MISSING') unless @cook_animation_seen
      finish(false, 'Kitchen ended without rendered animation')
      return
    end
    if map.map_id == 38 && win && win.pause && PrologueQA.current &&
        PrologueQA.pause_age >= 4 && last_pause != PrologueQA.current[:id]
      self.last_pause = PrologueQA.current[:id]
      message = $game_message.all_text
      if message.include?('Leo') && message.include?('Hakase')
        PrologueQA.shot('guest_dialogue') unless @guest_shot
        @guest_shot = true
      end
    end
    if map.map_id == 38 && !$game_message.busy? &&
        !map.interpreter.running? && $game_player.movable?
      @office_idle_age = (@office_idle_age || 0) + 1
      if @office_idle_age >= 60
        self.free_roam = true
        finish(true, 'Reached Christmas idle scene')
      end
    else
      @office_idle_age = 0
    end
    finish(false, 'Frame limit') if PrologueQA.frame > 15000
  end
end

class Game_Interpreter
  alias party_qa_walk wcf_party_walk
  def wcf_party_walk(id, points, speed = 5)
    result = party_qa_walk(id, points, speed)
    PartyStagingQA.issue('WALK_FAILED', :actor => id, :points => points) unless result
    result
  end
end

module PrologueQA
  def self.input; PartyStagingQA.input; end
  def self.observe(scene); PartyStagingQA.observe(scene); end
end
