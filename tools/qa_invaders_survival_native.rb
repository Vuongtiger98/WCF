# encoding: UTF-8
# Extends the native shared regression with real gameplay/collision/Hub cases.
module InvadersCoreQA
  def self.survival_fresh(type)
    $game_map.setup(19) unless $game_map.map_id==19
    fresh;srand(4107);scene.send('start_'+type.to_s+'_event')
  end
  def self.invulnerable_recording
    set(:qa_hits,0)
    def scene.damage_player(amount)
      @qa_hits+=1
      false
    end
  end
  def self.test_survival_lifecycle
    timings={}
    [:coffee_drop,:gravity_well].each do |type|
      survival_fresh(type);invulnerable_recording
      count=0;max_bullets=0;early_speed=nil;late_speed=nil;set(:rain_emissions,Hash.new(0))
      while iv(:event_active) && count<1650
        tick;count+=1;max_bullets=[max_bullets,iv(:survival_bullets).size].max
        shot(type.to_s+'-start') if count==35
        shot(type.to_s+'-active') if count==350
        shot(type.to_s+'-late') if count==780
        shot('gravity_well-burst') if type==:gravity_well && iv(:gravity_well_phase)==:release && iv(:gravity_well_timer)==60
        if type==:coffee_drop && [220,900].include?(count)
          speeds=iv(:survival_bullets).select{|b|b.armed?}.map(&:speed)
          mean=speeds.inject(0.0){|a,v|a+v}/[speeds.size,1].max
          count==220 ? early_speed=mean : late_speed=mean
        end
      end
      assert(!iv(:event_active) && count<1600,'survival ends within a finite authored sequence: '+type.to_s)
      assert($game_variables[19]==50,'survival completion awards once: '+type.to_s)
      assert(iv(:survival_bullets).empty?,'completion removes every survival projectile: '+type.to_s)
      assert(!scene.survival_entry_gliding? && !scene.survival_event?,'completion releases special movement and weapon locks: '+type.to_s)
      assert(max_bullets<=(type==:coffee_drop ? Galv_SI::COFFEE_BULLET_BUDGET : 160),'survival projectile count remains bounded: '+type.to_s)
      5.times{tick};assert($game_variables[19]==50,'completion cannot award repeatedly: '+type.to_s)
      timings[type]={:frames=>count,:max_projectiles=>max_bullets,:raw_stationary_contacts=>iv(:qa_hits)}
      if type==:coffee_drop
        assert(late_speed>early_speed+0.5,'rain speed rises substantially between early and late play')
        assert(iv(:rain_emissions).keys.sort==[:curtain,:fan].sort,'woven curtains and aimed fans both emit during the event')
        timings[type][:early_speed]=early_speed;timings[type][:late_speed]=late_speed;timings[type][:layers]=iv(:rain_emissions)
      end
      canvas=iv(:survival_overlay).bitmap
      scene.restart_invader_game
      assert(canvas.disposed? && iv(:survival_overlay).nil?,'retry disposes survival canvas: '+type.to_s)
      assert(!iv(:event_active) && iv(:survival_bullets).empty?,'retry clears survival phase and actor state: '+type.to_s)
    end
    metrics[:survival_lifecycle]=timings
  end
  def self.test_survival_rules
    [:coffee_drop,:gravity_well].each do |type|
      survival_fresh(type)
      active_phase=type==:coffee_drop ? iv(:coffee_rain_time)==0 : iv(:gravity_well_phase)==:active
      assert(active_phase,'survival event starts immediately without an intro phase: '+type.to_s)
      self.pressed=[:C];self.triggered=[:C];scene.update_player_actions;self.triggered=[]
      assert(iv(:plazors).empty?,'survival blocks weapon fire: '+type.to_s)
      set(:nuke_count,3);scene.use_nuke
      assert(iv(:nuke_count)==3,'survival never spends a locked nuke: '+type.to_s)
      pups=iv(:pups).size;20.times{scene.update_pups;scene.update_bad_pups}
      assert(iv(:pups).size==pups,'survival does not generate unrelated pickups: '+type.to_s)
      130.times{tick};scene.damage_player(100);tick
      assert(iv(:dead) && !iv(:event_active) && iv(:survival_bullets).empty?,'death cancels survival and disposes its hazards: '+type.to_s)
      assert($game_variables[19]==0,'death awards no completion points: '+type.to_s)
    end
    survival_fresh(:coffee_drop);invulnerable_recording;260.times{tick}
    rain=iv(:survival_bullets)
    assert(iv(:enemies).empty?,'coffee rain has no cup or wall formations')
    assert(rain.all?{|s|s.is_a?(Sprite_CoffeeRain) && s.bitmap.equal?(Cache.space('alien2'))},'every rain layer reuses the original red demon art')
    assert(rain.map{|s|s.fy.round}.uniq.size>=25,'rain uses many staggered heights instead of synchronized rows')
    assert(rain.map{|s|s.fx.round%64}.uniq.size>=20,'rain does not occupy the former fixed column lattice')
    assert(rain.all?{|s|[:curtain,:fan].include?(s.kind)},'rain consists of authored groups rather than random stray shots')
    actor=Sprite_CoffeeRain.new(100,100,0.0,2.9,0,0.004,0.0008)
    predicted=actor.predict_position(32);32.times{actor.update}
    assert((predicted[0]-actor.fx).abs<0.001 && (predicted[1]-actor.fy).abs<0.001,'accelerating curved rain prediction matches its real trajectory')
    assert(actor.speed>2.9,'rain projectiles continue accelerating after emission');actor.dispose
    actor=Sprite_CoffeeRain.new(100,100,0.0,2.9,0)
    set(:survival_bullets,[actor]);iv(:player).x=114;iv(:player).y=100+iv(:player).height/2
    hw,hh=actor.hit_half_size
    assert(scene.survival_rect_hit?(actor.x,actor.y,hw,hh),'rain collision includes the body of the red sprite')

    first=Sprite_GravityBullet.new(688,180,180,false,0);seed_angle=first.start_theta;radii=[]
    200.times{first.update;radii<<first.radius}
    assert(radii.each_cons(2).all?{|a,b|b<=a},'incoming gravity radius decreases all the way to the eye')
    assert((first.theta-seed_angle-Math::PI*2).abs<1e-8,'each gravity object turns exactly one full revolution')
    assert(first.parked? && !first.gone? && first.radius==0,'collected objects remain parked instead of being deleted')
    assert(!first.armed?,'parked objects do not hurt the player in the eye')
    assert(first.zoom_x==1.0,'gravity orbit bullets retain their original display size even while parked')
    old_id=first.object_id;first.release!(3.6,20);40.times{first.update}
    assert(first.object_id==old_id && first.state==:outward && first.radius>40,'the same collected object is thrown back out');first.dispose

    survival_fresh(:gravity_well);125.times{tick}
    iv(:player).x=320;iv(:player).y=260+iv(:player).height/2
    assert(scene.gravity_eye_protected?,'the central eye is safe during suction')
    near=Sprite_GravityBullet.new(688,260,180);near.instance_variable_set(:@wait,0);near.instance_variable_set(:@age,178)
    set(:survival_bullets,[near]);before=iv(:player_shields);scene.update_survival_bullets
    assert(iv(:player_shields)==before,'an incoming object cannot injure the ship inside the eye')
    scene.clear_survival_projectiles
    iv(:player).x=29;iv(:player).y=450;tick
    assert(Math.hypot(iv(:player).hitbox_x-320,iv(:player).hitbox_y-260)>250,'gravity allows full-screen movement with no circular arena')
    iv(:player).x=470;iv(:player).y=281;set(:gravity_pull_x,0.0);set(:gravity_pull_y,0.0)
    before=iv(:player).x;100.times{scene.pull_player_toward_gravity_well(0.10)}
    assert((before-iv(:player).x).between?(9,11),'weak suction preserves fractional motion without becoming a whole-pixel shove')
    scene.clear_survival_projectiles
    sides=Hash.new(0)
    100.times do
      scene.spawn_gravity_well_bullet;b=iv(:survival_bullets).last
      assert(b.fx<0 || b.fx>640 || b.fy<0 || b.fy>480,'new gravity object starts outside the entire screen')
      side=b.fx<0 ? :left : b.fx>640 ? :right : b.fy<0 ? :top : :bottom;sides[side]+=1
    end
    assert(sides.size==4 && sides.values.min>=5,'random gravity births cover all four outer edges')
    fragments=iv(:survival_bullets).select{|b|b.bitmap.width==50}
    assert(fragments.map{|b|b.bitmap.object_id}.uniq.size==4,'gravity uses all four existing alien sprites')
    assert(fragments.all?{|b|b.zoom_x==0.72},'gravity aliens retain their original scale')
    self.pressed=[:A];iv(:player).update
    dot=iv(:player).instance_variable_get(:@focus_dot)
    assert(dot.visible && dot.z>iv(:player).z,'focus marker stays above the raised ship and vortex while Shift is held')
    self.pressed=[]
    scene.clear_survival_projectiles
    parked=Sprite_GravityBullet.new(688,260,180);parked.park;set(:survival_bullets,[parked])
    set(:gravity_well_phase,:gather);set(:gravity_well_timer,149);set(:gravity_pull_x,0.42);set(:gravity_pull_y,-0.32)
    tick
    assert(iv(:gravity_well_phase)==:release && iv(:gravity_pull_x)==0 && iv(:gravity_pull_y)==0,'burst entry stops suction and clears residual displacement immediately')
    assert(iv(:survival_bullets).first.equal?(parked) && parked.state==:launch,'burst transition keeps the collected object identities')
    before=[iv(:player).x,iv(:player).y];12.times{tick}
    assert([iv(:player).x,iv(:player).y]==before,'there is no attraction during the outbound phase')
    iv(:player).x=320;iv(:player).y=260+iv(:player).height/2
    assert(!scene.gravity_eye_protected?,'the eye protection ends during the outward burst')
    parked.instance_variable_set(:@wait,0);before=iv(:player_shields);scene.update_survival_bullets
    assert(iv(:player_shields)==before-1,'outgoing objects can hit a ship that stays in the eye')
    scene.finish_current_event
    assert(iv(:player).z==0,'gravity restores the original player draw order on exit')
    scene.start_coffee_drop_event;95.times{tick};before=iv(:player_shields);scene.damage_player(1)
    assert(iv(:player_shields)==before-1,'changing events cannot leak eye or intro protection')
    metrics[:gravity_outer_edges]=sides
  end
  def self.test_survival_camping
    cases={:left=>[29,440],:right=>[611,440],:old_center=>[320,291],:old_gap=>[272,291],:top=>[320,43]}
    result={}
    cases.each do |name,position|
      survival_fresh(:coffee_drop);invulnerable_recording
      iv(:player).x=position[0];iv(:player).y=position[1]
      elapsed=0
      while iv(:event_active) && elapsed<1600;tick;elapsed+=1;end
      result[name]=iv(:qa_hits)
      assert(result[name]>0,'coffee rain reaches a previously safe stationary position: '+name.to_s)
    end
    metrics[:rain_stationary_raw_contacts]=result
  end
  def self.test_survival_hub
    cleanup;$game_map.setup(69);$game_temp.clear_common_event
    if defined?(INVADERS_QA_HUB_FIXTURE)
      data=load_data(INVADERS_QA_HUB_FIXTURE)
      $game_map.events[44]=Game_Event.new(69,data.events[44])
    end
    event=$game_map.events[44]
    assert(event && event.normal_priority?,'Hub retains its existing test-machine priority')
    assert(event.list[0].code==355 && event.list[0].parameters[0].include?('Scene_InvaderEventTest'),'Hub launches the complete event selector')
    SceneManager.instance_variable_set(:@scene,Scene_Map.new)
    $game_player.moveto(event.x,event.y+1);$game_player.set_direction(8);$game_player.check_event_trigger_there([0])
    assert(event.starting,'action-button interaction reaches the existing Hub machine');event.clear_starting_flag
    $game_variables[19]=123;$game_variables[20]=456;$game_temp.invader_test_event=nil
    $game_map.interpreter.setup(event.list,44);$game_map.interpreter.update
    assert(SceneManager.scene_is?(Scene_InvaderEventTest),'real event interpreter opens the selector scene')
    menu=SceneManager.scene;menu.start;commands=menu.instance_variable_get(:@commands)
    assert(commands.item_max==Galv_SI::TEST_EVENT_TYPES.size+2,'selector contains every event, full game and back')
    assert(Galv_SI::TEST_EVENT_TYPES.size.times.all?{|i|commands.select(i);commands.current_symbol==Galv_SI::TEST_EVENT_TYPES[i]},'every authored event is selectable by name')
    capture=Graphics.snap_to_bitmap;capture.save('captures/hub-selector.png');capture.dispose
    commands.call_cancel_handler;menu.terminate
    assert(SceneManager.scene_is?(Scene_Map) && $game_temp.invader_test_event.nil? && [$game_variables[19],$game_variables[20]]==[123,456],'X/back from the selector preserves scores and game state')
    $game_map.interpreter.setup(event.list,44);$game_map.interpreter.update
    menu=SceneManager.scene;menu.start;commands=menu.instance_variable_get(:@commands);commands.select(2);menu.launch;menu.terminate
    assert(SceneManager.scene_is?(Scene_Invaders) && $game_temp.invader_test_event==:coffee_drop,'choosing coffee executes the real selector launch')
    self.scene=SceneManager.scene;scene.start
    self.triggered=[:X];scene.update_player_actions;self.triggered=[]
    scene.terminate;self.scene=nil
    assert(SceneManager.scene_is?(Scene_Map) && [$game_variables[19],$game_variables[20]]==[123,456],'A exit from a real Hub launch restores the map and scores')
    (Galv_SI::TEST_EVENT_TYPES+[:normal]).each do |type|
      $game_variables[19]=123;$game_variables[20]=456;$game_temp.invader_test_event=type
      self.scene=Scene_Invaders.new;SceneManager.instance_variable_set(:@scene,scene);scene.start
      if type!=:normal
        65.times{tick}
        assert(iv(:event_type)==type && iv(:event_active),'Hub forces the selected event promptly: '+type.to_s)
      else
        assert(!iv(:event_active) && iv(:random_event_timer)==0,'full-game choice keeps normal progression')
      end
      $game_variables[19]=999;$game_variables[20]=1000;scene.terminate;self.scene=nil
      assert([$game_variables[19],$game_variables[20]]==[123,456],'Hub restores prior score/highscore: '+type.to_s)
      assert($game_temp.invader_test_event.nil?,'Hub clears temporary forcing: '+type.to_s)
    end
    $game_map.setup(19);$game_temp.invader_test_event=:coffee_drop;fresh
    assert(iv(:random_event_timer)==0 && !iv(:hub_test_event),'test selection never affects the real supermarket arcade')
    $game_temp.invader_test_event=nil
  end
  def self.choose_survival_bot_keys(type)
    p=iv(:player);px=p.hitbox_x;py=p.hitbox_y
    actions=[[],[:LEFT],[:RIGHT],[:UP],[:DOWN],[:LEFT,:UP],[:LEFT,:DOWN],[:RIGHT,:UP],[:RIGHT,:DOWN]]
    future_steps=[8,16,24,32]
    hazards=iv(:survival_bullets).reject{|s|s.disposed? || (s.is_a?(Sprite_GravityBullet) && s.parked?)}
    forecasts=future_steps.map do |future|
      hazards.select{|b|b.wait<future}.map{|b|x,y=b.predict_position(future);hw,hh=b.hit_half_size;[x,y,hw,hh,b.is_a?(Sprite_GravityBullet) && b.incoming?]}
    end
    best=nil;best_score=-1e30
    [false,true].each do |focus|
      speed=focus ? Galv_SI::FOCUS_SPEED : Galv_SI::SHIP_SPEED
      pw=focus ? 4.0 : p.width/6.0;ph=focus ? 4.0 : p.height/2.0
      actions.each do |keys|
        dx=(keys.include?(:RIGHT) ? 1 : 0)-(keys.include?(:LEFT) ? 1 : 0)
        dy=(keys.include?(:DOWN) ? 1 : 0)-(keys.include?(:UP) ? 1 : 0)
        norm=dx!=0 && dy!=0 ? Math.sqrt(2) : 1.0
        x=px;y=py;worst=4.0;danger=0.0
        future_steps.each_with_index do |future,j|
          x+=dx*speed/norm*8;y+=dy*speed/norm*8
          if type==:gravity_well && [:active,:gather].include?(iv(:gravity_well_phase))
            rx=x-320;ry=y-260;r=[Math.hypot(rx,ry),1.0].max
            force=iv(:gravity_well_phase)==:gather ? 0.10 : 0.10+0.06*iv(:gravity_well_timer)/720.0
            x-=rx/r*force*8;y-=ry/r*force*8
          end
          x=[[x,p.width/2.0].max,640-p.width/2.0].min;y=[[y,p.height/2.0].max,480-p.height/2.0].min
          eye=type==:gravity_well && [:active,:gather].include?(iv(:gravity_well_phase)) && Math.hypot(x-320,y-260)<=46
          forecasts[j].each do |bx,by,hw,hh,incoming|
            next if incoming && eye
            clearance=[(x-bx).abs/(hw+pw+2),(y-by).abs/(hh+ph+2)].max
            worst=[worst,clearance].min;danger+=[1.15-clearance,0].max
          end
        end
        score=worst*10-danger*18-keys.size*0.02
        if type==:gravity_well
          leave=iv(:gravity_well_phase)==:release || (iv(:gravity_well_phase)==:gather && iv(:gravity_well_timer)>=90)
          target=leave ? 180 : 20
          score-=((Math.hypot(x-320,y-260)-target)/120)**2*2
        else
          score-=((y-345)/250)**2
        end
        if score>best_score;best_score=score;best=keys+(focus ? [:A] : []);end
      end
    end
    best
  end
  def self.test_survival_controlled_play
    results={}
    [:coffee_drop,:gravity_well].each do |type|
      survival_fresh(type);count=0
      while iv(:event_active) && !iv(:dead) && count<1600
        self.pressed=choose_survival_bot_keys(type) if count%6==0
        tick;count+=1
        shot(type.to_s+'-controlled') if count==700
      end
      results[type]={:frames=>count,:remaining_shields=>iv(:player_shields),:dead=>iv(:dead)}
      assert(!iv(:dead) && !iv(:event_active),'directional-input bot can complete survival with real collision and normal health: '+type.to_s)
      assert($game_variables[19]==50,'controlled survival receives its completion award: '+type.to_s)
    end
    metrics[:survival_controlled_play]=results
  end
  def self.test_rain_randomness
    samples=[]
    [4107,7931,4107].each do |seed|
      survival_fresh(:coffee_drop);srand(seed);invulnerable_recording
      280.times{tick}
      samples<<iv(:survival_bullets).map{|b|[b.kind,b.fx.round(3),b.fy.round(3),b.speed.round(3)]}
    end
    assert(samples[0]!=samples[1],'new random seeds produce different rain clouds and overlapping fans')
    assert(samples[0]==samples[2],'rain can be replayed with a fixed seed for regression')
  end
  def self.test_rain_corridors
    survival_fresh(:coffee_drop);srand(7931)
    5.times do
      scene.start_coffee_cycle
      4.times do |wave|
        scene.spawn_coffee_curtain(0.8,wave)
        gap=iv(:rain_gap_center)+Math.sin(wave*1.5+iv(:rain_cycle_index))*9
        bullets=iv(:survival_bullets)
        assert(!bullets.empty?,'curtain group contains visible red demons')
        bullets.each do |bullet|
          landing=bullet.fx+bullet.vx*(350-bullet.fy)/bullet.vy
          assert((landing-gap).abs>bullet.hit_half_size[0]+Galv_SI::FOCUS_HITBOX_RADIUS+12,
            'curtain retains a Shift-sized opening at player height')
          bullet.dispose
        end
        set(:survival_bullets,[])
      end
      scene.spawn_coffee_fan(0.8)
      target=iv(:player).hitbox_x;at_y=iv(:player).hitbox_y
      assert(iv(:survival_bullets).size.even?,'aimed fan has an even bullet count')
      iv(:survival_bullets).each do |bullet|
        landing=bullet.fx+bullet.vx*(at_y-bullet.fy)/bullet.vy
        assert((landing-target).abs>bullet.hit_half_size[0]+Galv_SI::FOCUS_HITBOX_RADIUS,
          'aimed fan leaves a focus gap at the snapshotted player position')
        bullet.dispose
      end
      set(:survival_bullets,[])
    end
  end
  def self.test_rain_seed_survival
    outcomes={}
    [163,4107,7931,12631,23489].each do |seed|
      survival_fresh(:coffee_drop);srand(seed);count=0
      while iv(:event_active) && !iv(:dead) && count<1600
        self.pressed=choose_survival_bot_keys(:coffee_drop) if count%6==0
        tick;count+=1
      end
      outcomes[seed]=iv(:player_shields)
      assert(!iv(:dead) && !iv(:event_active) && iv(:player_shields)>=5,
        'rain remains survivable across a fixed-seed sample: '+seed.to_s)
    end
    metrics[:rain_seed_survival]=outcomes
  end
  def self.test_boss_body_contact
    fresh
    player=iv(:player);player.x=320;player.y=Galv_SI::EVENT2_BOSS_Y+player.height/2.0
    scene.start_spiral_fan_boss_event
    spawned=iv(:enemies).find{|enemy|enemy.event_spiral_boss?}
    assert(player.y-player.height>spawned.y+spawned.height/2.0,
      'boss spawn moves an overlapping ship below the boss artwork')
    assert(spawned.hp==Galv_SI::EVENT2_BOSS_HP && $game_variables[19]==0,
      'boss spawn protection preserves boss health and score')
    fresh
    player=iv(:player);player.x=80;player.y=400
    scene.start_spiral_fan_boss_event
    assert(player.x==80 && player.y==400,'boss spawn leaves an already safe ship untouched')
    fresh
    player=iv(:player);player.x=320;player.y=Galv_SI::EVENT1_BLOCKER_Y+player.height/2.0
    scene.start_firework_line_event
    blocker=iv(:enemies).find{|enemy|enemy.event_blocker?}
    assert(player.y-player.height>blocker.y+blocker.height/2.0,
      'firework spawn also clears an overlapping ship from its blocker')
    survival_fresh(:spiral_fan_boss)
    boss=iv(:enemies).find{|enemy|enemy.event_spiral_boss?}
    scene.apply_spiral_fan_event_positions
    player=iv(:player)
    player.x=boss.x;player.y=boss.y+player.height/2.0
    assert(scene.player_hit?(boss.x,boss.y),'test ship is placed on the boss collision point')
    score=$game_variables[19];shields=iv(:player_shields)
    scene.update_enemies
    assert(!boss.disposed? && iv(:enemies).include?(boss) && boss.hp==Galv_SI::EVENT2_BOSS_HP,
      'ramming the spiral boss does not kill or damage the boss')
    assert($game_variables[19]==score && iv(:event_active),
      'boss contact cannot award its defeat score or finish the event')
    assert(iv(:player_shields)==shields-Galv_SI::COLLIDE_DAMAGE,
      'boss contact hurts the ship once')
    assert(Math.hypot(player.hitbox_x-boss.x,player.hitbox_y-boss.y)>20,
      'boss contact pushes the ship clear of its body')
    scene.update_enemies
    assert(iv(:player_shields)==shields-Galv_SI::COLLIDE_DAMAGE,
      'boss contact respects the normal damage cooldown')
  end
  def self.boss_opaque_pixels(image)
    count=0
    image.height.times{|row|image.width.times{|col|count+=1 if image.get_pixel(col,row).alpha>0}}
    count
  end
  def self.test_boss_damage_visuals
    survival_fresh(:spiral_fan_boss)
    boss=iv(:enemies).find{|enemy|enemy.event_spiral_boss?}
    source=Cache.space('alien3')
    assert(boss.bitmap.equal?(source) && boss.boss_damage_level.nil?,
      'boss begins intact without a health bar')
    shot('boss-intact')
    boss.hp=boss.mhp*4/5+1
    def scene.enemy_hit?(enemy,kill=true);true;end
    scene.update_enemies
    assert(boss.hp==boss.mhp*4/5 && boss.boss_damage_level==1,
      'a real shot at 80 percent HP breaks off the first piece')
    previous_pixels=boss_opaque_pixels(boss.bitmap)
    assert(previous_pixels<boss_opaque_pixels(source),
      'damage removes pixels from the visible boss sprite')
    assert(iv(:explodes).any?{|part|part.is_a?(Sprite_InvaderBossFragment)},
      'the broken piece flies away from the boss')
    20.times{boss.update;scene.update_splosions}
    shot('boss-damage-1')
    [[3,2],[2,3],[1,4]].each do |fifth,stage|
      hp=boss.mhp*fifth/5
      boss.hp=hp
      before=iv(:explodes).size
      scene.show_invader_boss_damage(boss)
      assert(boss.boss_damage_level==stage && iv(:explodes).size==before+1,
        'boss breaks one additional piece at '+hp.to_s+' HP')
      pixels=boss_opaque_pixels(boss.bitmap)
      assert(pixels<previous_pixels,'boss silhouette shrinks at '+hp.to_s+' HP')
      previous_pixels=pixels
      20.times{boss.update;scene.update_splosions}
      shot('boss-damage-'+stage.to_s)
    end
    owned_image=boss.bitmap
    before=iv(:explodes).size
    boss.hp=1
    scene.update_enemies
    assert(boss.disposed? && owned_image.disposed?,
      'defeated boss and its private damage bitmap are disposed')
    assert(iv(:explodes).size>=before+26,
      'boss death emits fragments, red particles, and a large explosion')
    shot('boss-shattered')
    8.times{scene.update_splosions}
    shot('boss-shattered-8')
    12.times{scene.update_splosions}
    shot('boss-shattered-20')
    35.times{scene.update_splosions}
    assert(iv(:explodes).empty?,'all boss fragments are released after their animation')
  end
  class << self;alias run_shared_survival_regression run;end
  def self.run
    File.delete('result.marshal') if File.file?('result.marshal')
    run_shared_survival_regression
    raise 'Shared regression failed' unless File.file?('result.marshal') && Marshal.load(File.binread('result.marshal'))[:complete]
    test_survival_lifecycle;test_survival_rules;test_survival_camping;test_survival_controlled_play;test_rain_randomness;test_rain_corridors;test_rain_seed_survival;test_boss_body_contact;test_boss_damage_visuals;test_survival_hub;cleanup
    File.open('result.marshal','wb'){|f|f.write(Marshal.dump({:complete=>true,:survival_complete=>true,:checks=>checks,:metrics=>metrics,:ruby=>RUBY_VERSION}))}
    log('SURVIVAL COMPLETE checks='+checks.to_s)
  rescue Exception=>error
    File.open('result.marshal','wb'){|f|f.write(Marshal.dump({:complete=>false,:checks=>checks,:metrics=>metrics,:error=>error.message}))}
    log('SURVIVAL FAIL '+error.class.to_s+': '+error.message+"\r\n"+error.backtrace.join("\r\n"))
  end
end
