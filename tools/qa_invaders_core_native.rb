# encoding: UTF-8
# Runs real RGSS objects/methods with injected input and a simulated frame clock.
# Renderer snapshots are native. This is not physical keyboard playtesting/FPS QA.
module InvadersCoreQA
  class << self
    attr_accessor :scene, :pressed, :triggered, :checks, :metrics
  end
  self.pressed=[];self.triggered=[];self.checks=0;self.metrics={}
  def self.log(text);File.open('native.log','ab'){|f|f.write(text+"\r\n")};end
  def self.assert(value,text)
    raise text unless value
    self.checks+=1;log('PASS '+text)
  end
  def self.iv(key);scene.instance_variable_get('@'+key.to_s);end
  def self.set(key,value);scene.instance_variable_set('@'+key.to_s,value);end
  def self.cleanup
    return unless scene
    scene.dispose_graphics
    viewport=scene.instance_variable_get(:@viewport)
    viewport.dispose if viewport
    self.scene=nil
  end
  def self.fresh
    cleanup
    self.pressed=[];self.triggered=[]
    self.scene=Scene_Invaders.new
    SceneManager.instance_variable_set(:@scene,scene)
    scene.start
    set(:spawn_timer,99999)
    scene
  end
  def self.tick(count=1)
    count.times {scene.update;self.triggered=[]}
  end
  def self.shot(name)
    iv(:score_window).update
    image=Graphics.snap_to_bitmap
    image.save('captures/'+name+'.png');image.dispose
  end
  def self.test_hitboxes
    fresh
    player=iv(:player);hx=player.hitbox_x;hy=player.hitbox_y
    assert(scene.player_hit?(hx,hy),'normal hitbox includes the ship center')
    assert(scene.player_hit?(hx,player.y-1),'normal hitbox includes the visible lower body')
    assert(scene.player_hit?(hx,player.y-player.height+1),'normal hitbox includes the visible upper body')
    assert(!scene.player_hit?(hx,player.y+2),'normal hitbox excludes empty space below ship')
    assert(!scene.player_hit?(hx,player.y-player.height-2),'normal hitbox excludes empty space above ship')
    self.pressed=[:A];player.update
    assert([hx,hy]==[player.hitbox_x,player.hitbox_y],'focus keeps the same hitbox center')
    assert(scene.player_hit?(hx,hy),'focus hitbox includes the same center')
    assert(!scene.player_hit?(hx+5,hy),'focus hitbox shrinks to four pixels')
    dot=player.instance_variable_get(:@focus_dot)
    assert((dot.x-hx).abs<=1 && (dot.y-hy).abs<=1,'native focus marker matches hitbox center')
    self.pressed=[:UP];200.times{player.update}
    assert(player.y-player.height>=0,'whole ship stays visible at top boundary')
    self.pressed=[:DOWN];200.times{player.update}
    assert(player.y<=Graphics.height,'whole ship stays visible at bottom boundary')
    metrics[:hitbox]={:center=>[hx,hy],:height=>player.height,:focus_radius=>Galv_SI::FOCUS_HITBOX_RADIUS}
  end
  def self.test_damage
    fresh
    player=iv(:player)
    10.times {iv(:elazors)<<Sprite_PatternBullet.new(nil,player.hitbox_x,player.hitbox_y,0,0)}
    scene.update_elazors
    assert(iv(:player_shields)==9 && !iv(:dead),'ten overlapping bullets cost one shield in the same update')
    assert(!scene.damage_player(1),'a second hazard is rejected during damage protection')
    44.times{scene.update_shared_timers}
    assert(!scene.damage_player(1),'protection still covers the 44th frame')
    scene.update_shared_timers
    assert(scene.damage_player(1) && iv(:player_shields)==8,'damage is accepted again at frame 45')
    assert(scene.player_hit?(player.hitbox_x,player.hitbox_y),'protection does not disable item/contact geometry')
    pupil=Sprite_Powerup.new(nil,0,0);pupil.x=player.hitbox_x;pupil.y=player.hitbox_y
    iv(:pups)<<pupil;scene.update_pups
    assert(iv(:player_shields)==10,'healing pickups still work during damage protection')
    fresh
    assert(!scene.damage_player(0) && iv(:damage_cooldown)==0,'zero damage does not start invulnerability')
    set(:bonus_shields,1)
    scene.damage_player(3)
    assert(iv(:bonus_shields)==0 && iv(:player_shields)==8,'damage beyond bonus shield reaches normal shields')
    fresh
    scene.damage_player(100)
    assert(iv(:dead) && iv(:player_shields)==0,'lethal damage still enters minigame game over')
    assert(!scene.damage_player(1),'dead player cannot take repeated damage')
    metrics[:damage]={:cluster_shield_loss=>1,:iframe_frames=>Galv_SI::DAMAGE_IFRAMES}
  end
  def self.test_fire_and_controls
    fresh
    self.pressed=[:C]
    60.times{scene.update_shared_timers;scene.update_player_actions;scene.update_plazors}
    # First shot has left the screen by the final tick; count shots via audio-free hook.
    assert(iv(:plazors).size.between?(7,8),'held normal fire produces a bounded, regular stream')
    fresh
    set(:gun_type,2);set(:guns,6)
    self.pressed=[:C];self.triggered=[:C]
    scene.update_player_actions;self.triggered=[]
    30.times{scene.update_shared_timers;scene.update_player_actions}
    assert(iv(:plazors).size==1 && scene.toggle_beam_active?,'held Z toggles Lv6 beam only once')
    self.triggered=[:C];scene.update_player_actions;self.triggered=[]
    assert(!scene.toggle_beam_active?,'the next Z press switches the beam off')
    20.times{scene.update_player_actions}
    assert(!scene.toggle_beam_active?,'continuing to hold Z does not switch the beam back on')
    self.triggered=[:C];scene.update_player_actions;self.triggered=[]
    scene.damage_player(1);scene.update_player_actions
    assert(!scene.toggle_beam_active?,'damage stops beam and held Z does not restart it')
    fresh
    Galv_SI::MAX_SHOTS.times{iv(:plazors)<<Sprite_Lazor.new(nil,320,240)}
    set(:nuke_count,1);self.pressed=[:C];self.triggered=[:B]
    scene.update_player_actions
    assert(iv(:nuke_count)==0,'full shot limit does not swallow the nuke input')
    self.triggered=[:X];scene.update_player_actions
    assert(SceneManager.scene_is?(Scene_Map),'full shot limit does not swallow exit input')
    metrics[:fire]={:interval_frames=>Galv_SI::FIRE_INTERVAL,:beam_press_toggle_preserved=>true}
  end
  def self.test_relief
    fresh
    set(:game_time,7200);set(:spawn_timer,0)
    base=scene.current_spawn_range
    scene.do_powerup(999)
    assert(scene.current_spawn_range==base.map{|n|n*2},'Zzzz doubles actual normal spawn intervals')
    assert(iv(:spawn_timer)>=base[0]*2,'Zzzz also delays the pending normal spawn')
    alien=Sprite_Alien.new(nil,0,0);alien.instance_variable_set(:@shot_timer,70)
    scene.enemy_shoot(alien,:aimed_single)
    assert(alien.instance_variable_get(:@shot_timer)==140,'Zzzz doubles actual normal shot cooldown')
    set(:event_preparing,true);300.times{scene.update_shared_timers}
    assert(iv(:pressure_relief_frames)==600,'Zzzz countdown pauses during preparation')
    set(:event_preparing,false);set(:event_active,true)
    300.times{scene.update_shared_timers}
    alien.instance_variable_set(:@shot_timer,70);scene.enemy_shoot(alien,:aimed_single)
    assert(iv(:pressure_relief_frames)==600,'Zzzz countdown pauses throughout a special event')
    assert(alien.instance_variable_get(:@shot_timer)==70,'Zzzz leaves special-event shooting timing unchanged')
    set(:event_active,false)
    599.times{scene.update_shared_timers}
    assert(scene.pressure_relief?,'Zzzz lasts through the 599th normal-wave frame')
    scene.update_shared_timers
    assert(!scene.pressure_relief? && scene.current_spawn_range==base,'Zzzz expires after 600 normal-wave frames')
    alien.dispose
    fresh
    set(:event_active,true);set(:spawn_timer,0)
    base=scene.current_spawn_range
    scene.do_powerup(999)
    assert(iv(:spawn_timer)>=base[0]*2,'Zzzz picked up during an event also delays the first resumed spawn')
    metrics[:relief]={:normal_frames=>600,:interval_multiplier=>2,:special_events_paused=>true}
  end
  def self.test_full_update_loop
    fresh
    class << scene
      attr_accessor :qa_shots
      alias qa_original_player_shoot player_shoot
      def player_shoot
        self.qa_shots=qa_shots.to_i+1
        qa_original_player_shoot
      end
    end
    scene.do_powerup(999)
    self.pressed=[:C]
    tick(180)
    assert(scene.qa_shots==23,'full scene update fires at one shot per eight frames')
    assert(iv(:game_time)==180 && iv(:pressure_relief_frames)==420,'shared clocks tick once per complete scene update')
    assert(iv(:random_event_timer)==180,'normal scheduler advances once per complete scene update')
    scene.damage_player(100);iv(:game_over).opacity=255
    self.triggered=[:C];tick
    assert(!iv(:dead) && iv(:player_shields)==10,'Z retry through the real scene update recreates a playable run')
    assert(iv(:game_time)==0 && iv(:pressure_relief_frames)==0,'actual retry resets both elapsed time and relief state')
    metrics[:full_update]={:frames=>180,:shots=>23,:retry_through_update=>true}
  end
  def self.test_cleanup_and_hud
    fresh
    player=iv(:player)
    powerup=Sprite_Powerup.new(nil,0,1);powerup.y=Graphics.height+100
    bad=Sprite_BadPowerup.new(nil,320,Graphics.height+100)
    iv(:pups)<<powerup;iv(:bad_pups)<<bad
    scene.update_pups;scene.update_bad_pups
    assert(powerup.disposed? && !iv(:pups).include?(powerup),'offscreen powerup is removed and disposed')
    assert(bad.disposed? && !iv(:bad_pups).include?(bad),'offscreen bad powerup is removed and disposed')
    explosions=2.times.map{e=Sprite_Splosion.new(nil,320,100);e.instance_variable_set(:@timer,0);e}
    set(:explodes,explosions.dup);scene.update_splosions
    assert(iv(:explodes).empty? && explosions.all?{|e|e.disposed?},'adjacent expired explosions are cleaned together')
    window=iv(:score_window)
    class << window
      attr_accessor :qa_redraws, :qa_text
      alias qa_original_draw_hud draw_hud
      alias qa_original_draw_text draw_text
      def draw_hud(values)
        self.qa_redraws=qa_redraws.to_i+1
        self.qa_text=[]
        qa_original_draw_hud(values)
      end
      def draw_text(*args)
        self.qa_text << [args, contents.text_size(args[4]).width] if qa_text
        qa_original_draw_text(*args)
      end
    end
    window.qa_redraws=0
    120.times{window.update}
    assert(window.qa_redraws==0,'unchanged HUD does not redraw every frame')
    10.times{$game_variables[19]+=1;window.refresh}
    window.update
    assert(window.qa_redraws==1,'ten score changes coalesce into one HUD redraw')
    set(:gun_type,2);set(:guns,6);set(:nuke_count,5);set(:bonus_shields,10)
    set(:pressure_relief_frames,600);set(:event_preparing,true);set(:event_prep_timer,300)
    $galv_invader_reverse_controls_frames=180
    window.update
    window.qa_text.each do |entry|
      args,width=entry;x,y,w,h,text=args
      assert(x>=0 && y>=0 && x+w<=window.contents.width && y+h<=window.contents.height,'HUD rectangle stays in contents: '+text)
      assert(width<=w,'HUD text fits real RGSS font: '+text)
    end
    shot('hud-effects-beam')
    fresh
    shot('hud-normal')
    refs={:flash=>iv(:flash),:aura=>iv(:aura_overlay),:player=>iv(:player)}
    own=refs[:flash].bitmap;cache=refs[:player].bitmap
    scene.damage_player(100);over=iv(:game_over)
    scene.restart_invader_game
    assert(refs.values.all?{|s|s.disposed?},'retry disposes every old scene-owned sprite')
    assert(own.disposed?,'retry disposes owned flash bitmap')
    assert(!cache.disposed? && Cache.space('player').equal?(cache),'retry preserves borrowed cache bitmap')
    assert(over.disposed? && iv(:game_over).nil?,'retry clears disposed game-over reference')
    assert(iv(:damage_cooldown)==0 && iv(:pressure_relief_frames)==0 && iv(:nuke_count)==0,'retry resets only transient minigame state')
    8.times do
      scene.damage_player(100);scene.restart_invader_game
      assert(!iv(:dead) && iv(:game_over).nil?,'repeated retry remains usable')
    end
    scene.dispose_graphics;scene.dispose_graphics
    assert(iv(:flash).nil? && iv(:player).nil?,'cleanup is idempotent')
    metrics[:hud]={:steady_redraws_in_120_updates=>0,:ten_changes_redraws=>1,:retries=>9}
  end
  def self.test_scheduler_and_event_scope
    fresh
    choices=120.times.map{scene.choose_next_event_type}
    assert(choices.each_cons(2).all?{|a,b|a!=b},'original event bag avoids immediate repeats')
    event_count=Galv_SI::TEST_EVENT_TYPES.size
    assert(choices.uniq.size==event_count,'all authored events are available')
    assert(choices.each_slice(event_count).all?{|bag|bag.uniq.size==bag.size},'event bag is restored')
    $game_variables[19]=998;TransformMagic.lock(:gamemerr)
    scene.destroy_enemy(2)
    assert($game_variables[19]==1000 && TransformMagic.unlocked?(:gamemerr),'Gamemerr still unlocks at 1000 on Map019')
    fresh
    self.triggered=[:X];scene.update_player_actions
    previous=scene;previous.terminate;self.scene=nil
    assert(SceneManager.scene_is?(Scene_Map),'actual terminate returns to map without a dispose error')
  end
  def self.test_event_nuke_lock
    types=Galv_SI::TEST_EVENT_TYPES
    types.each do |type|
      fresh;scene.send('start_'+type.to_s+'_event')
      set(:nuke_count,3);set(:difficulty,4.0);set(:shoot_difficulty,8.0)
      bullet=Sprite_PatternBullet.new(nil,40,40,0,1,'orbit_bullet')
      iv(:orbit_bullets)<<bullet
      state=[iv(:nuke_count),iv(:difficulty),iv(:shoot_difficulty),iv(:flash).opacity,$game_variables[19],iv(:enemies).map{|a|[a.object_id,a.hp]}]
      self.audio_events=[]
      scene.use_nuke
      after=[iv(:nuke_count),iv(:difficulty),iv(:shoot_difficulty),iv(:flash).opacity,$game_variables[19],iv(:enemies).map{|a|[a.object_id,a.hp]}]
      assert(state==after && !iv(:nukeall),'direct nuke call changes no state during '+type.to_s)
      assert(!bullet.disposed? && iv(:orbit_bullets).include?(bullet),'blocked nuke leaves event projectiles intact: '+type.to_s)
      assert(audio_events.empty?,'blocked nuke is silent: '+type.to_s)
      self.triggered=[:B];scene.update_player_actions;self.triggered=[]
      assert(iv(:nuke_count)==3 && !iv(:nukeall),'keyboard X is also blocked during '+type.to_s)
    end
    fresh;set(:nuke_count,2);set(:event_preparing,true)
    scene.use_nuke
    assert(iv(:nuke_count)==2 && !iv(:nukeall),'nuke is locked throughout event preparation')
    set(:event_preparing,false);set(:event_active,false)
    scene.use_nuke
    assert(iv(:nuke_count)==1 && iv(:nukeall),'nuke becomes usable again in normal waves')
    assert(iv(:flash).opacity==225,'normal-wave nuke retains its original effect')
    fresh;set(:nuke_count,5)
    window=iv(:score_window);window.update
    shown=window.contents.get_pixel(15,40).alpha
    set(:event_preparing,true);set(:event_prep_timer,300);window.update
    locked=window.contents.get_pixel(15,40).alpha
    assert(locked<shown,'HUD dims held bombs while event preparation locks them')
    set(:event_preparing,false);set(:event_active,true);window.update
    assert(window.contents.get_pixel(15,40).alpha==locked,'bombs remain visibly disabled during the event')
    set(:event_active,false);window.update
    assert(window.contents.get_pixel(15,40).alpha==shown,'bomb icons recover when the event ends')
    metrics[:event_nuke_lock]={:original_events=>6,:preparation_locked=>true,:keyboard_and_direct_call_locked=>true,:normal_nuke_preserved=>true}
  end
  def self.test_demon_buff_visuals
    original=Cache.space('alien2')
    pixels=50.times.flat_map{|y|50.times.map{|x|c=original.get_pixel(x,y);[c.red,c.green,c.blue,c.alpha]}}
    4.times do |i|
      frame=Cache.invader_demon_cast(i)
      assert(frame.width==50 && frame.height==50,'wing frame retains original collision dimensions: '+i.to_s)
      assert(Cache.invader_demon_cast(i).equal?(frame),'wing frames are cached: '+i.to_s)
      assert((13..37).all?{|x|50.times.all?{|y|a=frame.get_pixel(x,y);b=original.get_pixel(x,y);[a.red,a.green,a.blue,a.alpha]==[b.red,b.green,b.blue,b.alpha]}},'face and central body are unchanged: '+i.to_s)
    end
    assert(pixels==50.times.flat_map{|y|50.times.map{|x|c=original.get_pixel(x,y);[c.red,c.green,c.blue,c.alpha]}},'wing animation never edits the original cached art')
    assert(Cache.invader_demon_cast(3).get_pixel(0,25).alpha==0 && original.get_pixel(0,25).alpha>0,'cast frames visibly fold the lateral wings')
    fresh
    caster=Sprite_Alien.new(nil,100,2);caster.x=240;caster.y=150
    target=Sprite_Alien.new(nil,101,0);target.x=390;target.y=260
    iv(:enemies).concat([caster,target]);scene.update_enemies
    assert(target.speed_mul==1.35 && caster.speed_mul==1.0,'buff keeps its existing multiplier and excludes the caster')
    baseline=[caster.x,caster.y,caster.hp,caster.width,caster.height,caster.pattern_name,
      target.x,target.y,target.hp,target.speed_mul,target.pattern_name,$game_variables[19]]
    frames=[]
    36.times do |i|
      scene.update_aura_overlay;frames<<caster.bitmap.object_id
      shot('buff-charge') if i==16
      shot('buff-release') if i==30
    end
    after=[caster.x,caster.y,caster.hp,caster.width,caster.height,caster.pattern_name,
      target.x,target.y,target.hp,target.speed_mul,target.pattern_name,$game_variables[19]]
    assert(after==baseline,'casting changes no position, HP, collision size, pattern, multiplier or score')
    assert(frames.uniq.size==4,'caster plays all four wing poses')
    effects=iv(:buff_effects);canvas=iv(:aura_overlay).bitmap
    assert(effects.instance_variable_get(:@pulses).size>0,'casting releases a localized magic pulse')
    assert(effects.instance_variable_get(:@targets).key?(target),'buff recipient is tracked for local feedback')
    assert([[0,0],[639,0],[0,479],[639,479],[40,400]].all?{|x,y|canvas.get_pixel(x,y).alpha==0},'buff leaves distant background pixels transparent')
    history=effects.instance_variable_get(:@targets)[target][:history]
    12.times{target.x+=3;scene.update_aura_overlay}
    assert(history.size==3 && history.last[0]<target.x+1,'afterimages follow the actual movement history with a bounded trail')
    sheet=Sprite.new;sheet.z=900;sheet.bitmap=Bitmap.new(600,180)
    sheet.bitmap.fill_rect(sheet.bitmap.rect,Color.new(18,25,45))
    4.times{|i|sheet.bitmap.stretch_blt(Rect.new(i*150,15,150,150),Cache.invader_demon_cast(i),original.rect)}
    shot('demon-wing-poses');sheet.bitmap.dispose;sheet.dispose
    second=Sprite_Alien.new(nil,102,2);second.x=480;second.y=150;iv(:enemies)<<second
    scene.update_aura_overlay
    caster.dispose;iv(:enemies).delete(caster);scene.update_aura_overlay
    assert(effects.instance_variable_get(:@targets).key?(target),'buff feedback persists while another caster remains')
    second.dispose;iv(:enemies).delete(second);target.speed_mul=1.0;scene.update_aura_overlay
    assert(effects.instance_variable_get(:@targets).empty?,'recipient feedback stops after the last caster leaves')
    assert(effects.instance_variable_get(:@particles).size>0,'ending the buff breaks its glow into small motes')
    40.times{scene.update_aura_overlay}
    assert(effects.instance_variable_get(:@particles).empty? && effects.instance_variable_get(:@pulses).empty?,'end-of-buff effects have a finite lifetime')
    shot('buff-ended')
    fresh;scene.start_coffee_drop_event
    140.times{scene.update}
    drops=iv(:survival_bullets)
    assert(!drops.empty? && drops.all?{|s|s.bitmap.equal?(original)},'coffee rain retains the original red demon art')
    assert(iv(:buff_effects).instance_variable_get(:@sources).empty?,'red rain projectiles never become visual buff casters')
    fresh;caster=Sprite_Alien.new(nil,103,2);caster.x=240;caster.y=150;iv(:enemies)<<caster
    12.times{scene.update_aura_overlay}
    assert(!caster.bitmap.equal?(original),'active caster is using its animated cached frame')
    scene.begin_event_preparation;scene.update_aura_overlay
    assert(caster.bitmap.equal?(original),'event preparation restores the original source sprite')
    assert(iv(:buff_effects).instance_variable_get(:@sources).empty?,'preparation removes all caster visual state')
    fresh;caster=Sprite_Alien.new(nil,104,2);caster.x=240;caster.y=150;iv(:enemies)<<caster
    15.times{scene.update_aura_overlay}
    effects=iv(:buff_effects);owned=iv(:aura_overlay).bitmap;cached=caster.bitmap
    scene.damage_player(100);scene.update_aura_overlay
    assert(effects.instance_variable_get(:@sources).empty?,'player death stops all casting visuals')
    scene.restart_invader_game
    assert(owned.disposed? && !cached.disposed? && !original.disposed?,'retry disposes the canvas and preserves cached wing art')
    assert(iv(:buff_effects).instance_variable_get(:@targets).empty?,'retry starts without stale recipient feedback')
    fresh
    mini=Sprite_Alien.new(nil,105,0);mini.make_mini;mini.x=460;mini.y=300;mini.speed_mul=1.35
    caster=Sprite_Alien.new(nil,106,2);caster.x=100;caster.y=150
    iv(:enemies).concat([caster,mini]);scene.update_aura_overlay
    effects=iv(:buff_effects);effects.instance_variable_get(:@targets)[mini][:history]=[[400,300],[401,300],[402,300]]
    scene.update_aura_overlay;canvas=iv(:aura_overlay).bitmap
    assert((421..435).all?{|x|(270..330).all?{|y|canvas.get_pixel(x,y).alpha==0}},'mini-alien afterimages retain the mini sprite scale')
    fresh
    16.times do |i|
      alien=Sprite_Alien.new(nil,200+i,i<4 ? 2 : 0);alien.x=65+(i%8)*70;alien.y=140+(i/8)*140
      alien.speed_mul=i<4 ? 1.0 : 1.35;iv(:enemies)<<alien
    end
    32.times{scene.update_aura_overlay}
    canvas=iv(:aura_overlay).bitmap;started=Time.now
    240.times{scene.update_aura_overlay}
    elapsed=Time.now-started;effects=iv(:buff_effects)
    assert(iv(:aura_overlay).bitmap.equal?(canvas),'casting reuses one canvas across sustained updates')
    assert(effects.instance_variable_get(:@sources).size==4 && effects.instance_variable_get(:@targets).size==12,'visual state remains bounded for a full sixteen-enemy wave')
    assert(effects.instance_variable_get(:@pulses).size<=8 && effects.instance_variable_get(:@particles).size<=64,'pulse and particle pools stay within their caps')
    metrics[:demon_buff_visuals]={:wing_poses=>4,:cast_period=>120,:buff_multiplier=>1.35,:event_props_unchanged=>true,:fullscreen_tint=>false}
    metrics[:demon_buff_visuals][:canvas_update_ms_16_enemies]=elapsed*1000/240
  end
  def self.run
    folder=File.expand_path('.').tr('\\','/')
    prefix=File.expand_path(INVADERS_QA_ROOT+'/Save').tr('\\','/')+'/'
    raise 'QA must stay inside private Save fixture' unless folder.start_with?(prefix)
    ['Save/ItemLibrary.rvdata2','Save/ItemLibrary.rvdata2.bak'].each{|p|File.delete(p) if File.file?(p)}
    DataManager.init;DataManager.setup_new_game;$game_map.setup(19)
    $game_temp.clear_common_event
    test_hitboxes
    test_damage
    test_fire_and_controls
    test_relief
    test_full_update_loop
    test_cleanup_and_hud
    test_arcade_presentation
    test_scheduler_and_event_scope
    test_event_nuke_lock
    test_demon_buff_visuals
    cleanup
    File.open('result.marshal','wb'){|f|f.write(Marshal.dump({:complete=>true,:checks=>checks,:metrics=>metrics,:ruby=>RUBY_VERSION}))}
    log('COMPLETE checks='+checks.to_s)
  rescue Exception=>error
    log('FAIL '+error.class.to_s+': '+error.message+"\r\n"+error.backtrace.join("\r\n"))
  end
end
module InvadersCoreQA
  class << self;attr_accessor :audio_events;end
  self.audio_events=[]
  def self.test_arcade_presentation
    fresh
    set(:game_time,240);set(:player_shields,5);set(:nuke_count,3);set(:guns,3)
    $game_variables[19]=840
    window=iv(:score_window);25.times{window.update}
    icons=window.instance_variable_get(:@hud_icons)
    color=window.contents.get_pixel(76,12)
    dark=icons['heart_dark'].get_pixel(18,12)
    assert([color.red,color.green,color.blue]==[dark.red,dark.green,dark.blue],'half-heart empty half uses the black silhouette')
    assert(window.contents.get_pixel(64,12).green>30,'half-heart filled half retains colored artwork')
    assert(!window.instance_variable_get(:@previous_values)[14].nil?,'HUD receives local elapsed time for temporary hints')
    shot('hud-half-hearts')
    owned=icons.values.dup
    scene.damage_player(100);iv(:game_over).opacity=255;window.update
    assert(window.z>iv(:game_over).z,'score and retry hints remain above the game-over image')
    art=Cache.space('game-over');shown=iv(:game_over).bitmap
    assert(shown.width==art.width && shown.height==art.height,'game-over artwork retains its full original dimensions')
    assert([335,350,370,390,450].all?{|y|[180,250,320,400].all?{|x|a=shown.get_pixel(x,y);b=art.get_pixel(x,y);[a.red,a.green,a.blue,a.alpha]==[b.red,b.green,b.blue,b.alpha]}},'lower game-over artwork and baked instructions are preserved')
    assert(!shown.equal?(art),'game-over owns its copy without taking ownership of Cache art')
    shot('hud-result')
    cleanup
    assert(owned.all?{|bitmap|bitmap.disposed?},'all generated HUD icons are disposed with the window')
    fresh;set(:event_preparing,true);set(:event_prep_timer,300)
    iv(:score_window).update
    canvas=iv(:score_window).contents
    assert((250..350).all?{|x|(55..80).all?{|y|canvas.get_pixel(x,y).alpha==0}},'event preparation has no five-second counter on the HUD')
    assert(scene.invader_hud_state[12]==0,'hidden countdown no longer changes the HUD state each second')
    fresh
    self.audio_events=[];self.pressed=[:C]
    tick(180)
    shots=audio_events.select{|row|row[0]=='WCF_Invader_Shot'}
    assert(shots.size==8,'180 frames of held fire produce eight SE instead of 23')
    assert(shots.each_cons(2).all?{|a,b|b[3]-a[3]>=24},'player SE spacing is at least 24 frames')
    assert(shots.all?{|row|row[1]==24 && row[2]==105},'player shot uses the quieter configured volume and pitch')
    self.audio_events=[]
    30.times{scene.play_arcade_se(:enemy,Galv_SI::ASE)}
    assert(audio_events.size==1,'simultaneous enemy shots coalesce into one quiet SE')
    self.audio_events=[]
    before=$game_variables[19]
    30.times{scene.destroy_enemy(2)}
    assert(audio_events.size==1,'simultaneous kills coalesce into one hit SE')
    assert($game_variables[19]==before+60,'SE batching never drops score awards')
    scene.damage_player(100);scene.restart_invader_game
    assert(iv(:arcade_se_frames).empty?,'retry resets audio cooldowns for an immediate first shot')
    metrics[:audio]={:volleys_in_180_frames=>23,:player_se=>8,:minimum_se_interval=>24,:quiet_volume=>24}
    metrics[:visual_hud]={:heart_capacity=>5,:shield_points_per_heart=>2,:black_empty_halves=>true,:owned_icons_disposed=>true}
  end
end
class RPG::SE
  alias arcade_qa_original_play play
  def play
    InvadersCoreQA.audio_events << [name,volume,pitch,0] if name==Galv_SI::NSE[0]
    if name.start_with?('WCF_Invader_')
      time=InvadersCoreQA.scene ? InvadersCoreQA.iv(:game_time) : 0
      InvadersCoreQA.audio_events << [name,volume,pitch,time]
    end
    self
  end
end
module Graphics
  def self.update;self.frame_count+=1;end
end
module Input
  def self.update;end
  def self.press?(key);InvadersCoreQA.pressed.include?(key);end
  def self.trigger?(key);InvadersCoreQA.triggered.include?(key);end
  def self.repeat?(key);trigger?(key);end
end
