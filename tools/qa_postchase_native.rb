# encoding: UTF-8
# Review from the authored post-chase Test Hub checkpoint; QTE is excluded.
module PostChaseQA
  class << self
    attr_accessor :last_map,:idle_age,:last_pause,:messages,:states,:issues,
      :last_progress,:progress_frame,:arrival36
  end
  self.idle_age=0
  self.messages=[]
  self.states=[]
  self.issues=[]
  def self.state
    PrologueQA.state.merge(:hint=>$game_variables[41],
      :chase_cleared=>$game_switches[36],
      :opacity=>$game_map.shadows.opacity,
      :parallax=>$game_map.parallax_name,
      :bgm=>RPG::BGM.last.name)
  end
  def self.issue(code,detail={})
    x={:code=>code,:state=>state,:detail=>detail}
    issues << x
    PrologueQA.log('ISSUE '+x.inspect)
  end
  def self.finish(ok,reason)
    return if @finished
    @finished=true
    missing=[69,25,35,36]-PrologueQA.maps
    issue('ROUTE_MAP_MISSING',:missing=>missing) unless missing.empty?
    issue('WRONG_HINT',:expected=>1) unless arrival36 && arrival36[:hint]==1
    x=state.merge(:complete=>ok,:reason=>reason,:maps=>PrologueQA.maps,
      :issues=>issues,:messages=>messages.size,:states=>states,
      :arrival36=>arrival36,:checkpoint=>:post_chase)
    PrologueQA.write('completion.marshal',x)
    PrologueQA.write('messages.marshal',messages)
    PrologueQA.write('states.marshal',states)
    PrologueQA.log((ok ? 'COMPLETE ' : 'BLOCKED ')+reason+' '+x.inspect)
    SceneManager.exit
  end
  def self.input
    PrologueQA.key=nil
    PrologueQA.direction=0
    scene=SceneManager.scene
    win=scene && scene.instance_variable_get(:@message_window)
    PrologueQA.pause_age=win && win.pause ? PrologueQA.pause_age+1 : 0
    if scene.is_a?(Scene_SimplePhoneChat)
      PrologueQA.key=:C if PrologueQA.frame % 6==0
      return
    end
    return unless scene.is_a?(Scene_Map)
    choice=win && win.instance_variable_get(:@choice_window)
    if choice && choice.active
      wanted='Đi tới checkpoint'
      index=$game_message.choices.index(wanted)
      issue('UNKNOWN_CHOICE',:choices=>$game_message.choices) unless index
      choice.select(index || $game_message.choices.size-1)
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
    if $game_map.map_id==69
      e=$game_map.events[14]
      goals=[[2,0,-1],[4,1,0],[6,-1,0],[8,0,1]].map{|d,dx,dy|[[e.x+dx,e.y+dy],d]}
      result=PrologueQA.path_to(goals)
      unless result
        issue('CHECKPOINT_UNREACHABLE') unless @unreachable
        @unreachable=true
        return
      end
      if result[0]
        PrologueQA.direction=result[0]
      elsif result[1] && $game_player.direction!=result[1]
        PrologueQA.direction=result[1]
      else
        PrologueQA.key=:C
      end
    end
  end
  def self.observe(scene)
    return if @finished
    map=$game_map.map_id
    if last_map!=map
      self.last_map=map
      PrologueQA.maps << map
      row=state
      states << row
      self.arrival36=row if map==36
      PrologueQA.log('MAP '+row.inspect)
      PrologueQA.shot('map_%02d'%map)
    end
    win=scene.instance_variable_get(:@message_window)
    if win && win.pause && PrologueQA.current && PrologueQA.pause_age>=4 &&
        last_pause!=PrologueQA.current[:id]
      self.last_pause=PrologueQA.current[:id]
      row=PrologueQA.current.merge(state).merge(:text=>$game_message.all_text,
        :face=>[$game_message.face_name,$game_message.face_index],
        :window=>PrologueQA.rect(win),
        :pop=>win.instance_variable_get(:@pop_message_id))
      messages << row
      PrologueQA.log('MESSAGE '+row.inspect)
      x,y,w,h=row[:window]
      issue('MESSAGE_OUTSIDE_SCREEN',:id=>row[:id]) if x<0 || y<0 ||
        x+w>Graphics.width || y+h>Graphics.height
    end
    if !$game_message.busy? && !$game_map.interpreter.running? &&
        $game_player.movable?
      self.idle_age+=1
      states << state if idle_age==4
    else
      self.idle_age=0
    end
    progress=[map,$game_map.interpreter.instance_variable_get(:@index),messages.size]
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
  def self.input; PostChaseQA.input; end
  def self.observe(scene); PostChaseQA.observe(scene); end
end
class Game_System
  alias postchase_qa_initialize initialize
  def initialize
    postchase_qa_initialize
    set_instantmsg(true)
  end
end
class Window_Message
  alias postchase_qa_input_pause input_pause
  def input_pause
    postchase_qa_input_pause
  end
end
class Scene_Title
  alias postchase_qa_title_update update
  def update
    if PrologueQA.maps.include?(36)
      PostChaseQA.finish(true,'Reached ending and Title')
    else
      postchase_qa_title_update
    end
  end
end
