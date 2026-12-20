# encoding: UTF-8
# Logical keyboard observer for an isolated RGSS copy.
module ShyQA
  CONFIG = Marshal.load(File.binread('shy-case.marshal'))
  BRANCHES = {
    'leo' => [1, 4, 25, 'Purple Garnet'],
    'kohi' => [2, 3, 26, 'Diamond Coffee'],
    'shylvie' => [3, 3, 27, 'Congo Tourmaline'],
    'hakase' => [4, 2, 28, 'Rainbow Fluorite']
  }
  # Map064 places multiple stones on the same display event. The side from
  # which the player interacts selects the stone; event ID alone is ambiguous.
  STONE_GOALS = {
    'kohi' => [[13, 13], 8],
    'shylvie' => [[13, 11], 2],
    'hakase' => [[13, 14], 2]
  }
  class << self
    attr_accessor :last_map, :last_recorded, :pause_id, :idle_age,
      :issues, :states, :phases, :last_phase, :progress_frame,
      :last_progress, :shop_free, :party_free, :shop_interactions,
      :arrival36, :shop_chosen
  end
  self.pause_id = 0
  self.idle_age = 0
  self.issues = []
  self.states = []
  self.phases = []
  self.shop_interactions = 0

  def self.log(text); PrologueQA.log(text); end
  def self.write(name, value); PrologueQA.write(name, value); end
  def self.state
    PrologueQA.state.merge(:branch => CONFIG[:branch],
      :shop_choice => $game_variables[57], :stage => $game_variables[58],
      :prep => $game_variables[83], :hint => $game_variables[41],
      :shy_switch => $game_switches[76], :party_switch => $game_switches[77],
      :party_free_switch => $game_switches[77],
      :kul_opacity => $game_map.shadows.opacity,
      :parallax => $game_map.parallax_name, :bgm => RPG::BGM.last.name)
  end
  def self.issue(code, extra = {})
    row = {:code => code, :state => state, :extra => extra}
    issues << row
    log('ISSUE ' + row.inspect)
  end
  def self.finish(complete, reason)
    return if @finished
    @finished = true
    wanted, stone, hint, label = BRANCHES[CONFIG[:branch]]
    expected = [69, 10, 13, 64, 37, 38, 66, 67, 36]
    missing = expected - PrologueQA.maps
    issue('ROUTE_MAP_MISSING', :missing => missing) unless missing.empty?
    issue('WRONG_STONE_CHOICE', :expected => wanted) unless shop_chosen &&
      shop_chosen[:shop_choice] == wanted
    issue('WRONG_ENDING_HINT', :expected => hint) unless arrival36 &&
      arrival36[:hint] == hint
    issue('PARTY_FREE_ROAM_NOT_REACHED') unless party_free
    issue('SHOP_FREE_ROAM_NOT_REACHED') unless shop_free
    issue('SHOP_INTERACTION_NOT_RUN') if shop_interactions < 1
    result = state.merge(:config => CONFIG, :complete => complete,
      :reason => reason, :maps => PrologueQA.maps,
      :choices => PrologueQA.choice_seen, :issues => issues,
      :shop_chosen => shop_chosen, :shop_free => shop_free,
      :party_free => party_free, :shop_interactions => shop_interactions,
      :arrival36 => arrival36, :pauses => PrologueQA.messages.size,
      :phone => $game_config.phone_group_chats.inject({}) { |h, pair|
        h[pair[0]] = pair[1][:messages]; h })
    write('completion.marshal', result)
    write('messages.marshal', PrologueQA.messages)
    write('states.marshal', states)
    write('phases.marshal', phases)
    log((complete ? 'COMPLETE ' : 'BLOCKED ') + reason + ' ' + result.inspect)
    SceneManager.exit
  end
  def self.interact(eid, goal = nil)
    e = $game_map.events[eid]
    return :unreachable unless e && e.list && e.list.size > 1
    goals = if goal
      [goal]
    elsif e.normal_priority?
      [[2, 0, -1], [4, 1, 0], [6, -1, 0], [8, 0, 1]].inject([]) do |a, (d, dx, dy)|
        a << [[e.x + dx, e.y + dy], d]
        a << [[e.x + dx * 2, e.y + dy * 2], d] if
          $game_map.counter?(e.x + dx, e.y + dy)
        a
      end
    else
      [[[e.x, e.y], nil]]
    end
    result = PrologueQA.path_to(goals)
    return :unreachable unless result
    if result[0]
      PrologueQA.direction = result[0]
    elsif result[1] && $game_player.direction != result[1]
      PrologueQA.direction = result[1]
    else
      PrologueQA.key = :C
      return :pressed
    end
    :moving
  end
  def self.choice_index(choices)
    wanted = case $game_map.map_id
    when 69 then 'Đi tới checkpoint'
    when 10 then 'Tới văn phòng Wanderer'
    when 38 then 'Bắt đầu bữa tiệc'
    when 64 then 'Mua viên đá này'
    end
    choice = choices.index(wanted) if wanted
    issue('UNKNOWN_CHOICE', :choices => choices) unless choice
    choice || choices.size - 1
  end
  def self.drive_chat(scene)
    return unless PrologueQA.frame % 6 == 0
    PrologueQA.key = :C
  end
  def self.input
    PrologueQA.key = nil
    PrologueQA.direction = 0
    return if @finished
    scene = SceneManager.scene
    win = scene && scene.instance_variable_get(:@message_window)
    PrologueQA.pause_age = win && win.pause ? PrologueQA.pause_age + 1 : 0
    return drive_chat(scene) if scene.is_a?(Scene_SimplePhoneChat)
    return unless scene.is_a?(Scene_Map)
    choice = win && win.instance_variable_get(:@choice_window)
    if choice && choice.active
      choice.select(choice_index($game_message.choices))
      PrologueQA.key = :C if PrologueQA.frame % 6 == 0
      return
    end
    if win && win.pause
      PrologueQA.key = :C if PrologueQA.pause_age >= 18 &&
        PrologueQA.pause_age % 6 == 0
      return
    end
    return if $game_message.busy? || $game_map.interpreter.running? ||
      $game_player.moving? || !$game_player.movable?
    map_id = $game_map.map_id
    wanted, stone = BRANCHES[CONFIG[:branch]]
    case map_id
    when 69 then interact(4)
    when 13 then interact(98)
    when 64
      return if idle_age < 5
      result = interact(stone, STONE_GOALS[CONFIG[:branch]])
      issue('SHOP_EVENT_UNREACHABLE', :event => stone) if
        result == :unreachable && !@shop_unreachable_reported
      @shop_unreachable_reported = true if result == :unreachable
    when 38
      if $game_switches[77] && $game_variables[58] == 4
        return if idle_age < 5
        result = interact(5)
        issue('LEO_UNREACHABLE', :event => 5) if
          result == :unreachable && !@leo_unreachable_reported
        @leo_unreachable_reported = true if result == :unreachable
      end
    end
  end
  def self.layers
    ($game_map.layers[$game_map.map_id] || []).select { |x| x.is_a?(Array) }.
      map { |x| x[0] }
  end
  def self.observe(scene)
    return if @finished
    map = $game_map
    if last_map != map.map_id
      self.last_map = map.map_id
      PrologueQA.maps << map.map_id
      row = state
      states << row
      self.shop_chosen = row if map.map_id == 37
      self.arrival36 = row if map.map_id == 36
      log('MAP ' + row.inspect)
      PrologueQA.shot('map_%02d' % map.map_id)
    end
    win = scene.instance_variable_get(:@message_window)
    if win && win.pause && PrologueQA.current && PrologueQA.pause_age >= 4 &&
        last_recorded != pause_id
      self.last_recorded = pause_id
      row = PrologueQA.current.merge(state).merge(:pause => pause_id,
        :text => $game_message.all_text,
        :face => [$game_message.face_name, $game_message.face_index],
        :window => PrologueQA.rect(win),
        :pop => win.instance_variable_get(:@pop_message_id),
        :layers => layers)
      bg = win.instance_variable_get(:@wcf_pop_backdrop)
      row[:backdrop] = !!(bg && bg.visible)
      PrologueQA.messages << row
      log('MESSAGE ' + row.inspect)
      x, y, w, h = row[:window]
      issue('MESSAGE_OUTSIDE_SCREEN', :message => row[:id]) if
        x < 0 || y < 0 || x + w > Graphics.width || y + h > Graphics.height
      issue('POP_BACKDROP_MISMATCH', :message => row[:id]) if
        row[:backdrop] != !!row[:pop]
      if map.map_id == 64 && row[:event] == BRANCHES[CONFIG[:branch]][1]
        self.shop_interactions += 1 unless @shop_message_seen
        @shop_message_seen = true
      end
    end
    phase = [map.map_id, map.parallax_name, layers,
      $game_player.character_name, $game_player.transparent,
      $game_switches[77]]
    if last_phase != phase
      self.last_phase = phase
      phases << state.merge(:layers => layers)
    end
    if !$game_message.busy? && !map.interpreter.running? && $game_player.movable?
      self.idle_age += 1
      if idle_age == 4
        row = state
        states << row
        log('FREE ' + row.inspect)
        if map.map_id == 64
          self.shop_free ||= row
          issue('SHOP_FREE_BLACK') if row[:brightness] == 0 ||
            row[:kul_opacity] >= 250
        end
        if map.map_id == 38 && $game_switches[77] && row[:stage] == 4
          self.party_free ||= row
          issue('PARTY_FREE_BLACK') if row[:brightness] == 0 ||
            row[:kul_opacity] >= 250
          issue('PARTY_PLAYER_HIDDEN') if row[:transparent]
        end
      end
    else
      self.idle_age = 0
    end
    progress = [map.map_id, $game_player.x, $game_player.y,
      map.interpreter.instance_variable_get(:@index),
      PrologueQA.messages.size, $game_variables[58]]
    if last_progress != progress
      self.last_progress = progress
      self.progress_frame = PrologueQA.frame
    elsif PrologueQA.frame - (progress_frame || 0) > 3600
      issue('NO_PROGRESS')
      finish(false, 'No logical progress for 3600 frames')
    end
    finish(false, 'Logical frame limit') if PrologueQA.frame > 120000
  end
end

module PrologueQA
  def self.input; ShyQA.input; end
  def self.observe(scene); ShyQA.observe(scene); end
end
class Game_System
  alias shy_qa_initialize initialize
  def initialize
    shy_qa_initialize
    set_instantmsg(true)
  end
end
class Window_Message
  alias shy_qa_input_pause input_pause
  def input_pause
    ShyQA.pause_id += 1
    shy_qa_input_pause
  end
end
class Scene_Title
  alias shy_qa_title_update update
  def update
    if PrologueQA.maps.include?(36)
      ShyQA.finish(true, 'Reached ending and Title')
    else
      shy_qa_title_update
    end
  end
end
