# encoding: UTF-8
# Appended to an isolated RGSS copy after qa_prologue_native.rb.
module NoodleQA
  CONFIG = Marshal.load(File.binread('noodle-case.marshal'))
  class << self
    attr_accessor :pause_id, :last_recorded, :last_map, :idle_age, :issues,
      :states, :phases, :last_phase, :last_progress, :progress_frame,
      :party_started, :arrival36, :free_roam, :branch_state,
      :kitchen_visited, :kitchen_returned
  end
  self.pause_id = 0
  self.idle_age = 0
  self.issues = []
  self.states = []
  self.phases = []

  def self.log(text); PrologueQA.log(text); end
  def self.write(name, value); PrologueQA.write(name, value); end

  def self.state
    PrologueQA.state.merge(:branch => CONFIG[:branch], :noodle => $game_switches[55],
      :aira_trusted => $game_switches[56], :stage => $game_variables[51],
      :prep => $game_variables[83], :hint => $game_variables[41],
      :party_free => $game_switches[48], :party_continue => $game_switches[59],
      :cook_once => $game_self_switches[[14, 25, 'A']],
      :kul_opacity => $game_map.shadows.opacity,
      :bgm => RPG::BGM.last.name)
  end

  def self.issue(code, extra = {})
    row = {:code => code, :state => state, :extra => extra}
    issues << row
    log('ISSUE ' + row.inspect)
  end

  def self.finish(complete, reason)
    return if @finished
    @finished = true
    expected = CONFIG[:branch] == 'trust' ? [69, 10, 20, 19, 37, 38, 14, 38, 36] :
      [69, 10, 20, 37, 38, 14, 38, 36]
    missing = expected - PrologueQA.maps
    issue('ROUTE_MAP_MISSING', :maps => missing) unless missing.empty?
    issue('WRONG_ENDING_HINT', :expected => 18) unless arrival36 && arrival36[:hint] == 18
    issue('WRONG_PREP_VARIANT', :expected => 47) unless @prep47_seen
    issue('WRONG_BRANCH_SWITCH') unless branch_state &&
      branch_state[:aira_trusted] == (CONFIG[:branch] == 'trust')
    issue('COOK_SCENE_NOT_LOCKED') unless @cook_locked_seen
    issue('FREE_ROAM_NOT_REACHED') unless free_roam
    if CONFIG[:kitchen_roundtrip]
      issue('KITCHEN_ROUNDTRIP_NOT_REACHED') unless kitchen_visited && kitchen_returned
    end
    choice = PrologueQA.choice_seen.find { |row| row[:map] == 20 }
    wanted = CONFIG[:branch] == 'trust' ? 'Tin tưởng' : 'Có cái nịt'
    issue('WRONG_AIRA_CHOICE', :wanted => wanted, :actual => choice) unless
      choice && choice[:text] == wanted
    result = state.merge(:config => CONFIG, :complete => complete,
      :reason => reason, :maps => PrologueQA.maps, :choices => PrologueQA.choice_seen,
      :issues => issues, :arrival36 => arrival36, :free_roam => free_roam,
      :branch_state => branch_state, :kitchen_visited => kitchen_visited,
      :kitchen_returned => kitchen_returned,
      :pauses => PrologueQA.messages.size)
    write('completion.marshal', result)
    write('messages.marshal', PrologueQA.messages)
    write('states.marshal', states)
    write('phases.marshal', phases)
    log((complete ? 'COMPLETE ' : 'BLOCKED ') + reason + ' ' + result.inspect)
    PrologueQA.shot('completion') if SceneManager.scene_is?(Scene_Map)
    SceneManager.exit
  end

  def self.choice_index(choices)
    labels = case $game_map.map_id
    when 69 then ['Đi tới checkpoint']
    when 10 then ['Mua mì cay']
    when 20 then [CONFIG[:branch] == 'trust' ? 'Tin tưởng' : 'Có cái nịt']
    when 38 then ['Bắt đầu bữa tiệc']
    else ['Thôi', 'Hủy', 'Huỷ']
    end
    selected = labels.map { |label| choices.index(label) }.compact.first
    issue('UNKNOWN_CHOICE', :choices => choices) unless selected
    selected || 0
  end

  def self.input
    PrologueQA.key = nil
    PrologueQA.direction = 0
    return if @finished
    scene = SceneManager.scene
    win = scene && scene.instance_variable_get(:@message_window)
    PrologueQA.pause_age = win && win.pause ? PrologueQA.pause_age + 1 : 0
    if scene.is_a?(Scene_SimplePhoneChat)
      PrologueQA.key = :C if PrologueQA.frame % 6 == 0
      return
    end
    return unless scene.is_a?(Scene_Map)
    choice = win && win.instance_variable_get(:@choice_window)
    if choice && choice.active
      choice.select(choice_index($game_message.choices))
      PrologueQA.key = :C if PrologueQA.frame % 6 == 0
      return
    end
    if win && win.pause
      PrologueQA.key = :C if PrologueQA.pause_age >= 18 && PrologueQA.pause_age % 6 == 0
      return
    end
    return if $game_message.busy? || $game_map.interpreter.running? ||
      $game_player.moving? || !$game_player.movable?
    case $game_map.map_id
    when 69
      PrologueQA.interact(4)
    when 38
      if $game_switches[48]
        return if idle_age < 5
        if CONFIG[:kitchen_roundtrip] && !kitchen_returned
          PrologueQA.interact(115)
        else
          PrologueQA.interact(5)
        end
      end
    when 14
      if CONFIG[:kitchen_roundtrip] && kitchen_visited && $game_switches[48]
        if $game_player.x == 24 && $game_player.y == 10
          PrologueQA.direction = 8
        elsif $game_player.x == 24 && $game_player.y == 9
          PrologueQA.direction = 2
        else
          PrologueQA.interact(2)
        end
      end
    when 19, 20, 37
      # These pages are autorun. A free-roam state here may signal a stalled route.
    end
  end

  def self.layer_names(map)
    (map.layers[map.map_id] || []).select { |entry| entry.is_a?(Array) }.
      map { |entry| entry[0] }
  end

  def self.observe(scene)
    return if @finished
    map = $game_map
    if map.map_id == 14 && !@kitchen_sprite_checked &&
        $game_variables[51] == 3 && $game_switches[55] &&
        $game_player.character_name != '' && !$game_player.transparent
      cook = map.events[25]
      if cook && cook.character_name != '' && !cook.transparent
        issue('DUPLICATE_HQ_KITCHEN', :player => $game_player.character_name,
          :event => cook.character_name)
      end
      @kitchen_sprite_checked = true
      PrologueQA.shot('kitchen_hq_check')
    end
    if last_map != map.map_id
      self.last_map = map.map_id
      PrologueQA.maps << map.map_id
      row = state
      states << row
      self.arrival36 = row if map.map_id == 36
      self.branch_state = row if map.map_id == 37
      @prep47_seen = true if map.map_id == 37 && row[:prep] == 47
      self.kitchen_visited = true if map.map_id == 14 && $game_switches[48]
      self.kitchen_returned = true if map.map_id == 38 && kitchen_visited &&
        $game_switches[48]
      log('MAP ' + row.inspect)
      PrologueQA.shot('map_%02d' % map.map_id)
    end
    @cook_locked_seen = true if map.map_id == 14 && $game_self_switches[[14, 25, 'A']]
    win = scene.instance_variable_get(:@message_window)
    if win && win.pause && PrologueQA.current && PrologueQA.pause_age >= 4 &&
        last_recorded != pause_id
      self.last_recorded = pause_id
      row = PrologueQA.current.merge(state).merge(:pause => pause_id,
        :text => $game_message.all_text,
        :face => [$game_message.face_name, $game_message.face_index],
        :window => PrologueQA.rect(win),
        :pop => win.instance_variable_get(:@pop_message_id))
      bg = win.instance_variable_get(:@wcf_pop_backdrop)
      row[:backdrop] = !!(bg && bg.visible)
      framed = WCFFramedCG.instance_variable_get(:@picture)
      row[:framed_cg] = !!(framed && !framed.disposed?)
      row[:layers] = layer_names(map)
      PrologueQA.messages << row
      log('MESSAGE ' + row.inspect)
      if map.map_id == 14 && row[:event] == 25 && !@kitchen_lit_shot
        @kitchen_lit_shot = true
        PrologueQA.shot('kitchen_lit_hq_check')
      end
      if map.map_id == 38 && row[:event] == 1 &&
          row[:text].include?('Leo và Hakase vừa về tới nơi')
        snowman = map.interpreter.instance_variable_get(:@wcf_snowman_buried_sprite)
        issue('SNOWMAN_MISSING_WHEN_GUESTS_ARRIVE') unless
          snowman && !snowman.disposed?
        issue('PLAYER_VISIBLE_WHILE_BURIED') unless $game_player.transparent
        PrologueQA.shot('guests_arrive_snowman')
      elsif map.map_id == 38 && row[:event] == 1 &&
          row[:text].include?('Kohi và Shylvie kéo tôi ra.')
        snowman = map.interpreter.instance_variable_get(:@wcf_snowman_buried_sprite)
        issue('SNOWMAN_STILL_VISIBLE_AFTER_RESCUE') if
          snowman && !snowman.disposed?
        issue('PLAYER_HIDDEN_AFTER_RESCUE') if $game_player.transparent
        PrologueQA.shot('rescue_revealed')
      end
      PrologueQA.shot('snow_rescue_cg') if map.map_id == 38 &&
        row[:event] == 1 && [26, 33].include?(row[:command])
      x, y, w, h = row[:window]
      issue('MESSAGE_OUTSIDE_SCREEN', :message => row[:id], :rect => row[:window]) if
        x < 0 || y < 0 || x + w > Graphics.width || y + h > Graphics.height
      issue('POP_BACKDROP_MISMATCH', :message => row[:id]) if row[:backdrop] != !!row[:pop]
    end
    names = layer_names(map)
    phase = [map.map_id, map.parallax_name, names,
      $game_player.character_name, $game_player.transparent, $game_switches[48]]
    if last_phase != phase
      self.last_phase = phase
      phases << state.merge(:layers => names, :parallax => map.parallax_name)
      if names.any? { |name| name.to_s.include?('Wanderer_Party_') }
        @phase_shots ||= {}
        key = names.join('|')
        unless @phase_shots[key]
          @phase_shots[key] = true
          PrologueQA.shot('party_phase_%02d' % @phase_shots.size)
        end
      end
    end
    if !$game_message.busy? && !map.interpreter.running? && $game_player.movable?
      self.idle_age += 1
      if idle_age == 4
        row = state
        states << row
        log('FREE ' + row.inspect)
        if map.map_id == 38 && $game_switches[48]
          self.free_roam ||= row
          PrologueQA.shot(kitchen_returned ? 'free_roam_after_kitchen' :
            'free_roam_before_kitchen') if idle_age == 4
          unless @free_roam_npcs_recorded
            @free_roam_npcs_recorded = true
            npcs = (2..6).map do |id|
              event = map.events[id]
              [id, event.x, event.y, event.transparent, event.character_name]
            end
            log('FREE_ROAM_NPCS ' + npcs.inspect)
          end
          issue('FREE_ROAM_BLACK', :opacity => row[:kul_opacity]) if
            row[:brightness] == 0 || row[:kul_opacity] >= 250
          issue('FREE_ROAM_PLAYER_HIDDEN') if row[:transparent]
        end
      end
    else
      self.idle_age = 0
    end
    interpreter = map.interpreter
    progress = [map.map_id, $game_player.x, $game_player.y,
      interpreter.instance_variable_get(:@index), PrologueQA.messages.size,
      $game_switches[48]]
    if last_progress != progress
      self.last_progress = progress
      self.progress_frame = PrologueQA.frame
    elsif PrologueQA.frame - (progress_frame || 0) > 3600
      issue('NO_PROGRESS')
      finish(false, 'No logical progress for 3600 frames')
    end
    if PrologueQA.frame % 1800 == 0
      log('PROGRESS ' + state.inspect)
      write('messages.marshal', PrologueQA.messages)
    end
    finish(false, 'Logical frame limit') if PrologueQA.frame > 120000
  end
end

class Game_Interpreter
  alias noodle_qa_party_walk wcf_party_walk
  def wcf_party_walk(id, points, speed = 5)
    result = noodle_qa_party_walk(id, points, speed)
    NoodleQA.issue('PARTY_WALK_FAILED', :actor => id, :target => points) unless result
    result
  end
end

module PrologueQA
  def self.input; NoodleQA.input; end
  def self.observe(scene); NoodleQA.observe(scene); end
end

class Game_System
  alias noodle_qa_initialize initialize
  def initialize
    noodle_qa_initialize
    set_instantmsg(true)
  end
end

class Window_Message
  alias noodle_qa_input_pause input_pause
  def input_pause
    NoodleQA.pause_id += 1
    noodle_qa_input_pause
  end
end

class Scene_Title
  alias noodle_qa_title_update update
  def update
    if PrologueQA.maps.include?(36)
      NoodleQA.finish(true, 'Reached ending and Title')
    else
      noodle_qa_title_update
    end
  end
end
