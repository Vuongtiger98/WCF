# encoding: UTF-8
# Disposable, command-driven review of the authored storage/memory cutscenes.
module StorageQA
  class << self
    attr_accessor :last_map, :idle_age, :last_pause, :pauses, :states,
      :issues, :stage, :last_progress, :progress_frame, :reading,
      :simulated_maze, :visited_storage, :visited_memory
  end
  self.idle_age = 0
  self.pauses = []
  self.states = []
  self.issues = []
  self.stage = 0
  self.reading = false
  def self.state
    PrologueQA.state.merge(:stage=>stage, :key_hint=>$game_switches[37],
      :form_changed=>$game_switches[40], :key=>$game_switches[38],
      :storage_light=>$game_switches[39], :memory=>$game_switches[42],
      :sprite=>$game_player.character_name,
      :parallax=>$game_map.parallax_name,
      :opacity=>$game_map.shadows.opacity)
  end
  def self.issue(code, detail={})
    row={:code=>code,:state=>state,:detail=>detail}
    issues << row
    PrologueQA.log('ISSUE '+row.inspect)
  end
  def self.finish(ok,reason)
    return if @finished
    @finished=true
    expected=[69,10,22,26,24,28,34,29]
    issue('ROUTE_MAP_MISSING',:missing=>expected-PrologueQA.maps) unless
      (expected-PrologueQA.maps).empty?
    issue('STORAGE_KEY_NOT_FOUND') unless $game_switches[38]
    issue('STORAGE_LIGHT_NOT_LIT') unless $game_switches[39]
    issue('MEMORY_PATH_NOT_EXPLORED') unless visited_memory
    result=state.merge(:complete=>ok,:reason=>reason,:maps=>PrologueQA.maps,
      :issues=>issues,:states=>states,:pauses=>pauses.size,
      :simulated_maze_exit=>simulated_maze,
      :storage_free=>visited_storage,:memory_free=>visited_memory)
    PrologueQA.write('completion.marshal',result)
    PrologueQA.write('messages.marshal',pauses)
    PrologueQA.write('states.marshal',states)
    PrologueQA.log((ok ? 'COMPLETE ' : 'BLOCKED ')+reason+' '+result.inspect)
    SceneManager.exit
  end
  def self.interact(eid)
    e=$game_map.events[eid]
    return :unreachable unless e && e.list && e.list.size>1
    goals=if e.normal_priority?
      [[2,0,-1],[4,1,0],[6,-1,0],[8,0,1]].map do |d,dx,dy|
        [[e.x+dx,e.y+dy],d]
      end
    else
      [[[e.x,e.y],nil]]
    end
    path=PrologueQA.path_to(goals)
    return :unreachable unless path
    if path[0]
      PrologueQA.direction=path[0]
    elsif path[1] && $game_player.direction!=path[1]
      PrologueQA.direction=path[1]
    else
      PrologueQA.key=:C
      return :pressed
    end
    :moving
  end
  def self.input
    PrologueQA.key=nil
    PrologueQA.direction=0
    scene=SceneManager.scene
    win=scene && scene.instance_variable_get(:@message_window)
    PrologueQA.pause_age=win && win.pause ? PrologueQA.pause_age+1 : 0
    if reading
      PrologueQA.key=:B if PrologueQA.frame % 6==0
      return
    end
    return unless scene.is_a?(Scene_Map)
    choice=win && win.instance_variable_get(:@choice_window)
    if choice && choice.active
      wanted=case $game_map.map_id
        when 69 then 'Đi tới checkpoint'
        when 10 then 'Xuống Atlantis'
      end
      idx=$game_message.choices.index(wanted) if wanted
      issue('UNKNOWN_CHOICE',:choices=>$game_message.choices) unless idx
      choice.select(idx || $game_message.choices.size-1)
      PrologueQA.key=:C if PrologueQA.frame % 6==0
      return
    end
    if win && win.pause
      PrologueQA.key=:C if PrologueQA.pause_age>=18 &&
        PrologueQA.pause_age % 6==0
      return
    end
    return if $game_message.busy? || $game_map.interpreter.running? ||
      $game_player.moving? || !$game_player.movable?
    return if idle_age<5
    eid=case $game_map.map_id
      when 69 then File.file?('maze-only.txt') ? 11 : 4
      when 22
        if !$game_switches[37] then 41
        elsif !$game_switches[40] then 16
        elsif !$game_switches[38] then 21
        else 41 end
      when 26
        if !$game_switches[39] then 15
        elsif stage==0 then 16
        elsif stage==1 then 19
        else 20 end
      when 24 then 2
      when 28
        unless simulated_maze
          self.simulated_maze=true
          $game_player.moveto(14,65)
          PrologueQA.log('SIMULATED_MAZE_EXIT_POSITION [14,65]')
        end
        2
    end
    if eid
      result=interact(eid)
      self.stage=1 if $game_map.map_id==26 && eid==16 && result==:pressed
      self.stage=2 if $game_map.map_id==26 && eid==19 && result==:pressed
      if result==:unreachable && @last_unreachable != [$game_map.map_id,eid]
        @last_unreachable=[$game_map.map_id,eid]
        issue('EVENT_UNREACHABLE',:event=>eid)
      end
    end
  end
  def self.observe(scene)
    return if @finished
    map=$game_map.map_id
    if last_map!=map
      self.last_map=map
      PrologueQA.maps << map
      states << state
      PrologueQA.log('MAP '+state.inspect)
      PrologueQA.shot('map_%02d'%map)
      return finish(true,'Reached chase handoff') if map==29
    end
    win=scene.instance_variable_get(:@message_window)
    if win && win.pause && PrologueQA.current && PrologueQA.pause_age>=4 &&
        last_pause!=PrologueQA.current[:id]
      self.last_pause=PrologueQA.current[:id]
      row=PrologueQA.current.merge(state).merge(:text=>$game_message.all_text,
        :face=>[$game_message.face_name,$game_message.face_index],
        :window=>PrologueQA.rect(win),
        :pop=>win.instance_variable_get(:@pop_message_id))
      pauses << row
      PrologueQA.log('MESSAGE '+row.inspect)
      x,y,w,h=row[:window]
      issue('MESSAGE_OUTSIDE_SCREEN',:id=>row[:id]) if x<0 || y<0 ||
        x+w>Graphics.width || y+h>Graphics.height
    end
    if !$game_message.busy? && !$game_map.interpreter.running? &&
        $game_player.movable?
      self.idle_age+=1
      if idle_age==4
        states << state
        PrologueQA.log('FREE '+state.inspect)
        self.visited_storage=true if map==26
        self.visited_memory=true if map==24
        issue('FREE_ROAM_BLACK') if [22,24,26].include?(map) &&
          $game_map.screen.brightness==0
      end
    else
      self.idle_age=0
    end
    progress=[map,$game_player.x,$game_player.y,
      $game_map.interpreter.instance_variable_get(:@index),pauses.size,stage,
      $game_switches[37],$game_switches[38],$game_switches[39]]
    if last_progress!=progress
      self.last_progress=progress
      self.progress_frame=PrologueQA.frame
    elsif PrologueQA.frame-(progress_frame||0)>3600
      issue('NO_PROGRESS')
      finish(false,'No logical progress for 3600 frames')
    end
    finish(false,'Logical frame limit') if PrologueQA.frame>120000
  end
end
module PrologueQA
  def self.input; StorageQA.input; end
  def self.observe(scene); StorageQA.observe(scene); end
end
module WCFDiaryReader
  class << self
    alias storage_qa_read read
    def read(book_id)
      StorageQA.reading=true
      storage_qa_read(book_id)
    ensure
      StorageQA.reading=false
    end
  end
end
class Game_System
  alias storage_qa_initialize initialize
  def initialize
    storage_qa_initialize
    set_instantmsg(true)
  end
end
class Window_Message
  alias storage_qa_input_pause input_pause
  def input_pause
    @storage_qa_pause_id ||= 0
    @storage_qa_pause_id += 1
    storage_qa_input_pause
  end
end
