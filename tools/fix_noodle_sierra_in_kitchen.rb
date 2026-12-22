# frozen_string_literal: true
# Surgical rewrite of the noodle route's office/kitchen staging and its Test
# Hub party checkpoint. No map tile, event coordinate, event page condition,
# or other route is changed.
require_relative 'apply_approved_script_deviations'

def noodle_command(code, indent, *parameters)
  cmd = RPG::EventCommand.allocate
  cmd.instance_variable_set(:@code, code)
  cmd.instance_variable_set(:@indent, indent)
  cmd.instance_variable_set(:@parameters, parameters)
  cmd
end

def noodle_script(text, indent = 0)
  noodle_command(355, indent, text)
end

def noodle_say(face, index, lines, indent = 0, pop = false)
  result = [noodle_command(101, indent, face, index, 0, 2)]
  lines.each_with_index do |line, i|
    result << noodle_command(401, indent, (i == 0 ? (pop ? '\\bm[0] ' : '\\cbm ') : '') + line)
  end
  result
end

def noodle_text(command)
  command.instance_variable_get(:@parameters)[0].to_s
end

def noodle_code(command)
  command.instance_variable_get(:@code)
end

root = File.expand_path('..', __dir__)
paths = [37, 14, 38, 69].to_h { |id| [id, File.join(root, 'Data', format('Map%03d.rvdata2', id))] }
maps = paths.transform_values { |path| Marshal.load(File.binread(path)) }
before = maps.transform_values do |map|
  events = map.instance_variable_get(:@events)
  {
    :tiles => Marshal.dump(map.instance_variable_get(:@data)),
    :positions => events.transform_values { |e| [e.instance_variable_get(:@x), e.instance_variable_get(:@y)] },
    :page_counts => events.transform_values { |e| e.instance_variable_get(:@pages).length }
  }
end

# Map037's approved preparation sequence now first reaches the ordinary office.
# The existing two branches and their Variable 50 values remain intact.
prep = maps[37].instance_variable_get(:@events).fetch(1)
              .instance_variable_get(:@pages).fetch(1)
              .instance_variable_get(:@list)
prep_transfer = prep.find { |c| noodle_code(c) == 201 && c.instance_variable_get(:@parameters) == [0, 14, 14, 6, 8, 2] }
raise 'Map037 noodle transfer missing' unless prep_transfer
prep.insert(prep.index(prep_transfer), noodle_script(
  "$game_self_switches[[38,1,'B']]=false; $game_self_switches[[14,25,'B']]=false # WCF_NOODLE_STAGE_RESET"))
prep_transfer.instance_variable_set(:@parameters, [0, 38, 9, 37, 8, 2])

# Map014's kitchen must start ordinary. The existing automatic parallax/BGM
# keeper switches to Christmas only after E025 has called Sierra.
kitchen_events = maps[14].instance_variable_get(:@events)
keeper = kitchen_events.fetch(24)
keeper.instance_variable_get(:@pages).each do |page|
  list = page.instance_variable_get(:@list)
  cmd = list.find { |c| noodle_code(c) == 355 && noodle_text(c).include?('WCF_WANDERER_KITCHEN') }
  raise 'Map014 kitchen parallax keeper missing' unless cmd
  old = '([38,39].include?($game_variables[49]) || ($game_switches[55] && $game_variables[51]==3))'
  raise 'Map014 kitchen condition changed' unless noodle_text(cmd).include?(old)
  cmd.instance_variable_set(:@parameters, [noodle_text(cmd).sub(old,
    "(($game_switches[55] && $game_variables[51]==3) ? $game_self_switches[[14,25,'B']] : [38,39].include?($game_variables[49]))")])
end

cook = kitchen_events.fetch(25).instance_variable_get(:@pages).fetch(0).instance_variable_get(:@list)
raise 'Map014 cook event changed' unless cook.length == 49 &&
  noodle_text(cook[9]).include?('Quỳ!! Hello') &&
  cook[47].instance_variable_get(:@parameters) == [0, 38, 14, 21, 2, 2]

# Preserve the authored cooking animations and Gallery commands, then insert
# the two branch-specific comments after Sierra's response.
branch = cook[12..42]
trust_finish = branch.find { |c| noodle_code(c) == 401 && noodle_text(c).include?('duy nhất mà Leo nhung nhớ mãi!') }
raise 'Bully noodle completion changed' unless trust_finish
trust_finish.instance_variable_set(:@parameters, ['duy nhất mà Leo sẽ nhung'])
branch.insert(branch.index(trust_finish) + 1, noodle_command(401, 1, 'nhớ mãi!!'))
normal_comment = branch.find { |c| noodle_code(c) == 401 && noodle_text(c).include?('Chà không sao đâu!') }
raise 'Hải Quỳ kitchen comment changed' unless normal_comment
normal_comment.instance_variable_set(:@parameters, ['\\cbm Chà không sao đâu,'])
branch.insert(1, *noodle_say('HaiQuy_Giangsinh_Emote1', 2, [
    'Trời. Nghe tội nghiệp dữ vậy',
    'bây? Sierra, ngươi không cần dọn',
    'giúp chúng đâu, có gì để chúng',
    'tự dọn.'
  ], 1))
branch.each_with_index.to_a.reverse_each do |cmd, index|
  if noodle_code(cmd) == 212 && cmd.instance_variable_get(:@parameters)[1] == 151
    branch.insert(index, noodle_script('$game_player.transparent=true # WCF_NOODLE_COOK_CG', 1))
  end
end
hide_indices = branch.each_index.select do |i|
  noodle_code(branch[i]) == 355 && noodle_text(branch[i]).include?('WCFGalleryScene.hide')
end
raise 'Expected two noodle Gallery endings' unless hide_indices.size == 2
branch.insert(hide_indices[1], *noodle_say('HaiQuy_Giangsinh_Emote', 0, [
  'Tôi sẽ cất nó vào tủ lạnh để',
  'xíu nữa hâm lại vậy!'
], 1))
branch.insert(hide_indices[0], *noodle_say('HaiQuy_Giangsinh_Emote1', 7, [
  'Giờ thì dùng Flamescion Cluster',
  'để giữ nóng cái nồi này lâu hơn',
  'thôi. Và…switch!'
], 1))

prefix = [
  noodle_script("$game_player.transparent=false; $game_self_switches[[14,25,'B']]=false; $game_map.change_parallax('Map_Wanderer_Office_Kitchen_base',false,false,0,0); RPG::BGM.new('WandererOffice',80,100).play # WCF_NOODLE_KITCHEN_BEFORE_SIERRA"),
  *cook[1..7],
  noodle_command(111, 0, 1, 50, 0, 1, 0),
  *noodle_say('', 0, [
    'Tôi bước vào bếp, lôi hết nguyên liệu',
    'mà Aira đã dịch chuyển vào tủ lạnh.'
  ], 1),
  *noodle_say('', 0, [
    'Trước khi để Aira nắm quyền kiểm',
    'soát cơ thể, tôi đã ra lệnh cho',
    'Sierra, AI của văn phòng, trang trí',
    'lại văn phòng giúp tôi.'
  ], 1),
  noodle_command(411, 0),
  *noodle_say('', 0, [
    'Tôi ba chân bốn cẳng chạy vô bếp,',
    'lôi mọi nguyên liệu sẵn có từ chiếc',
    'túi đi chợ.'
  ], 1),
  *noodle_say('', 0, [
    'Aira đã mua đúng nguyên liệu theo',
    'công thức mà tôi chốt sổ sao? Ôi,',
    'yêu Aira quá đi mất!!'
  ], 1),
  noodle_command(412, 0),
  *noodle_say('HaiQuy_Giangsinh_Emote', 1, [
    'Sierra! Trang trí hộ tôi văn',
    'phòng Wanderer theo chủ đề mùa',
    'đông mà cô thích đi!'
  ], 0, true),
  *noodle_say('Wanderer_Normal', 0, ['Đã rõ!'], 0, true),
  noodle_script("$game_self_switches[[14,25,'B']]=true; $game_self_switches[[38,1,'B']]=true; $game_map.screen.start_shake(6,6,35); $game_map.screen.start_flash(Color.new(190,225,255,170),26); RPG::SE.new('sfx_smash',75,90).play; $game_map.change_parallax('Map_Wanderer_Office_Kitchen__Chrismast_base',false,false,0,0) # WCF_NOODLE_SIERRA_KITCHEN"),
  noodle_command(230, 0, 26),
  *noodle_say('', 0, [
    'Ối! Sierra!! Cậu làm gì thế?',
    'Sierra!! Nhiều tuyết quá rồi!!'
  ]),
  *noodle_say('', 0, [
    'Tôi nghe thấy tiếng la toáng của',
    'Kohi và Shylvie ở bên ngoài phòng họp.',
    'Nối tiếp sau đó là tiếng chén dĩa',
    'vỡ tanh bành.'
  ])
]
tail = cook[43..-1]
tail_transfer = tail.find { |c| noodle_code(c) == 201 }
raise 'Map014 cook exit missing' unless tail_transfer
tail_transfer.instance_variable_set(:@parameters, [0, 38, 24, 11, 2, 2])
cook.replace(prefix + branch + tail)

# Map038 E001 page 2 has two visits. On the first, show the office greeting,
# then enter the kitchen. On the second, emerge from its actual doorway into
# the snowy map. The common meeting-room cutscene stays on other route pages.
office = maps[38].instance_variable_get(:@events).fetch(1)
              .instance_variable_get(:@pages).fetch(2)
              .instance_variable_get(:@list)
raise 'Map038 noodle page changed' unless office.length == 72 &&
  office[6].instance_variable_get(:@parameters) == [23] &&
  office[10].instance_variable_get(:@parameters) == [24]

entry = [
  noodle_command(111, 0, 12, "!$game_self_switches[[38,1,'B']] && $game_variables[51]==3"),
  noodle_script("$game_map.shadows.set_color(0,0,0); $game_map.shadows.show; $game_map.shadows.set_opacity(255); $game_player.transparent=true # WCF_NOODLE_OFFICE_ENTRY_BLACK", 1),
  noodle_script("RPG::BGM.new('WandererOffice',80,100).play # WCF_NOODLE_OFFICE_ENTRY_BGM", 1),
  noodle_command(117, 1, 22),
  noodle_script('wcf_party_fruit_greeting # WCF_NOODLE_SHYLVIE_GREETING', 1),
  *noodle_say('CV_Giangsinh_Emote1', 1, ['Quỳ!! Hello!'], 1),
  *noodle_say('', 0, [
    'Người đầu tiên tôi gặp khi vừa mở',
    'cửa là Shylvie. Trên tay Shylvie',
    'đang cầm một đĩa hoa quả đầy ú ụ.'
  ], 1),
  *noodle_say('HaiQuy_Giangsinh_Emote', 1, [
    'A…Shylvie!! Mọi người chuẩn bị',
    'đến đâu rồi?'
  ], 1),
  *noodle_say('CV_Giangsinh_Emote1', 1, [
    'Đã xong đâu. Leo với Hakase đi',
    'mua đồ để trang trí mà giờ',
    'chưa thấy về.'
  ], 1),
  *noodle_say('HaiQuy_Giangsinh_Emote', 1, ['Có ai đang dùng bếp không?'], 1),
  *noodle_say('CV_Giangsinh_Emote1', 1, [
    'Không á! Bà cứ thoải mái dùng',
    'đi!'
  ], 1),
  noodle_script('ms_pro_cam_ignore_player(false); ms_pro_cam_focus_on(-1); wcf_party_walk(-1, [[24,11]], 5); $game_player.set_direction(8) # WCF_NOODLE_ENTER_KITCHEN', 1),
  noodle_script('$game_map.shadows.set_opacity(255,20) # WCF_NOODLE_ENTER_KITCHEN_BLACK', 1),
  noodle_command(230, 1, 20),
  noodle_script("wcf_party_fruit_exit; $game_temp.instance_variable_set(:@wcf_snow_hidden,nil); $game_self_switches[[38,1,'B']]=true # WCF_NOODLE_KITCHEN_STAGE", 1),
  noodle_command(201, 1, 0, 14, 14, 6, 8, 2),
  noodle_command(115, 1),
  noodle_command(412, 0)
]

snow_entry = [
  noodle_script("$game_map.change_parallax('Map_Wanderer_Office_GiangSinh_Base',false,false,0,0); del_layer(38,0); layer(38,0,['Map_Wanderer_Office_GiangSinh_Top',0,0,255,200,0,0,0]); refresh_layers; map_effects.clear; map_effects.active=true; map_effects.set_zoom(110,0,false); $game_player.moveto(24,11); $game_player.set_graphic('!$HaiQuy_GiangSinh',0); $game_player.set_direction(2); ms_pro_cam_ignore_player(true); ms_pro_cam_center_at(24,11,1); ms_pro_cam_wait_for_scrolling # WCF_NOODLE_SNOW_OFFICE_SETUP"),
  noodle_script('$game_player.transparent=false; ms_pro_cam_ignore_player(false); ms_pro_cam_focus_on(-1); $game_map.shadows.set_opacity(0,20) # WCF_NOODLE_KITCHEN_EXIT_REVEAL'),
  noodle_command(230, 0, 20),
  noodle_script('wcf_party_walk(-1, [[30,16]], 4); $game_player.set_direction(2) # WCF_NOODLE_EXIT_KITCHEN_WALK'),
  *noodle_say('HaiQuy_Giangsinh_Emote', 1, ['Kohi, Shylvie! Mọi người-'], 0, true),
  noodle_script("RPG::SE.new('sfx_smash',75,90).play; $game_map.screen.start_shake(7,6,24); $game_map.shadows.set_opacity(255,10) # WCF_NOODLE_SNOW_HIT"),
  noodle_command(230, 0, 10)
]
office.replace(office[0..1] + entry + office[2..4] + snow_entry + office[14..-1])

hub = maps[69].instance_variable_get(:@events).fetch(24)
              .instance_variable_get(:@pages).fetch(0)
              .instance_variable_get(:@list)
hub_choices = hub.select do |c|
  noodle_code(c) == 355 && noodle_text(c).start_with?('WCFTestHub.prepare(:noodle_party,')
end
raise 'Expected both Test Hub noodle-party choices' unless hub_choices.size == 2
hub_choices.each do |c|
  c.instance_variable_set(:@parameters, [
    noodle_text(c) + '; $game_self_switches[[38,1,"B"]]=true # WCF_NOODLE_PARTY_STAGE'
  ])
end

maps.each do |id, map|
  events = map.instance_variable_get(:@events)
  after = {
    :tiles => Marshal.dump(map.instance_variable_get(:@data)),
    :positions => events.transform_values { |e| [e.instance_variable_get(:@x), e.instance_variable_get(:@y)] },
    :page_counts => events.transform_values { |e| e.instance_variable_get(:@pages).length }
  }
  raise "Map#{id} authored data changed" unless after == before[id]
end

maps.each { |id, map| File.binwrite(paths.fetch(id), Marshal.dump(map)) }
puts 'Updated Map037 E001 p1, Map014 E024/E025, Map038 E001 p2, Map069 E024; preserved tiles, event positions and page counts.'
