# frozen_string_literal: true
# Applies the writer-approved 2026-12-20 script decisions to existing events.
# No event coordinates, map tiles, or event page conditions are rebuilt.
module RPG
  class Map; end
  class Event; end
  class Event::Page; end
  class Event::Page::Condition; end
  class Event::Page::Graphic; end
  class EventCommand; end
  class MoveRoute; end
  class MoveCommand; end
  class AudioFile; end
  class BGM; end
  class BGS; end
  class ME; end
  class SE; end
end
class Table
  def self._load(raw)
    obj = allocate
    obj.instance_variable_set(:@raw, raw)
    obj
  end

  def _dump(_depth = -1)
    @raw
  end
end

ROOT = File.expand_path("..", __dir__)
BACKUP = File.join(ROOT, "tools/recovery/approved_script_deviations_20261220")

def command(code, indent, *parameters)
  c = RPG::EventCommand.allocate
  c.instance_variable_set(:@code, code)
  c.instance_variable_set(:@indent, indent)
  c.instance_variable_set(:@parameters, parameters)
  c
end

def params(c); c.instance_variable_get(:@parameters); end
def code(c); c.instance_variable_get(:@code); end
def indent(c); c.instance_variable_get(:@indent); end
def set_params(c, p); c.instance_variable_set(:@parameters, p); end
def script(s, d=0); command(355, d, s); end
def wait(n=1, d=0); command(230, d, n); end

FACES = {
  :quy=>["HaiQuy_Giangsinh_Emote",1],
  :kohi=>["Kohi_Giangsinh_Emote1",1],
  :shylvie=>["CV_Giangsinh_Emote1",1],
  :hakase=>["Hakase_Giangsinh_Emote",1],
  :leo=>["Leo_Giangsinh_Emote",1],
  :bully=>["BullyQuy_Thuongphuc_Emote",1],
  :none=>["",0]
}

def wrap_words(text, max=32)
  out = []
  line = ""
  text.unicode_normalize(:nfc).split(/\s+/).each do |word|
    if !line.empty? && (line.length + word.length + 1) > max
      out << line
      line = word
    else
      line = line.empty? ? word : "#{line} #{word}"
    end
  end
  out << line unless line.empty?
  out
end

def say(speaker, text, d=0)
  face, index = FACES.fetch(speaker)
  max = speaker == :none ? 39 : 32
  lines = wrap_words(text, max)
  result = []
  lines.each_slice(4) do |slice|
    result << command(101,d,face,index,0,2)
    slice.each_with_index { |line,i| result << command(401,d,(i == 0 ? (speaker == :bully ? "\\bm[2] " : "\\cbm ") : "") + line) }
  end
  result
end

def condition(expr,d=0); command(111,d,12,expr); end
def end_condition(d=0); command(412,d); end
def show_gift(id,d=0); script("WCFGalleryScene.show(#{id}) # WCF_APPROVED_RETURN_GIFT",d); end
def hide_gift(d=0); script("WCFGalleryScene.hide # WCF_APPROVED_RETURN_GIFT",d); end
def phone_call(expr,d=0)
  [script("GroupChatPreset.#{expr}",d),wait(1,d),script("PhoneGroupChatSave.save_current_cutscene(:wanderer_group, true) # WCF_APPROVED_CHAT",d)]
end

def scene_dress(d)
  a=[]
  a+=say(:kohi,"Quỳ! Quỳ!! Bà sao vậy?",d)
  a+=say(:quy,"À… Tui đang ngồi đoán xem bà tặng gì cho tui ấy mà!",d)
  a+=say(:kohi,"Thôi đừng đoán! Bà mở ra xem đi!",d)
  a+=say(:none,"Kohi nhón người trao hộp quà cho tôi. Tôi vui vẻ đón lấy, cẩn thận mở từng lớp giấy gói.",d)
  a<<show_gift(81,d)
  a+=say(:kohi,"Giáng sinh vui vẻ nha Quỳ! Hi vọng bà thích chiếc đầm xòe này!",d)
  a+=say(:none,"Kohi tặng tôi một chiếc đầm xòe nhiều lớp bằng vải voan màu bạc hà. Đây là thiết kế tôi từng thấy trong sổ của Kohi.",d)
  a+=say(:quy,"Thích á? Không, tui… YÊU NÓ!! NÓ ĐẸP XUẤT SẮC, ĐẸP SỐ DZÁCH, ĐẸP HẾT CHỖ KHEN LUÔN!!",d)
  a+=say(:kohi,"Trời ơi, bà làm tui ngại quá…!!",d)
  a<<hide_gift(d)
end

def scene_wand(d)
  a=[]
  a+=say(:hakase,"Quỳ! Quỳ!! Cậu sao vậy?",d)
  a+=say(:quy,"A… Tớ đang tò mò là cậu sẽ tặng quà gì cho tớ đó!",d)
  a+=say(:hakase,"Vậy hả! Vậy cậu đoán xem!!",d)
  a+=say(:shylvie,"Thiệt luôn hả Hakase!? Bả có thể đoán trước tương lai đó!! Mất vui!",d)
  a+=say(:none,"Shylvie la lên, tôi quay qua lườm Shylvie một cái.",d)
  a+=say(:quy,"Để tớ đoán nhé… Là gấu bông Sonic hả?",d)
  a<<show_gift(58,d)
  a+=say(:hakase,"Sai rồi! Là một chiếc gậy phép thuật!!",d)
  a+=say(:none,"Hakase đập tay một cái. Chiếc gậy phép có cánh chuồn chuồn, đính ngọc đỏ rơi xuống tay tôi.",d)
  a+=say(:quy,"Gậy phép thuật!! Nhìn quen lắm! Phải chăng Hakase làm cây gậy này dựa trên tiểu thuyết tớ viết?",d)
  a+=say(:hakase,"Đúng vậy!! Mà nó không phải là đồ chơi đâu, nó là gậy phép thật đấy!",d)
  a<<hide_gift(d)
  a+=say(:none,"Tôi quơ nhẹ cây gậy. Một vụ nổ xảy ra; mọi người vội giơ khiên lên.",d)
  a+=say(:quy,"Ui da… Là hàng thật này!",d)
  a+=say(:hakase,"Thấy chưa! Tớ nói rồi mà cậu không tin!!",d)
end

def scene_knuckles(d)
  a=[]
  a+=say(:leo,"Quỳ! Quỳ!! Bà sao vậy?",d)
  a+=say(:quy,"A… Tui đang tò mò là ông sẽ tặng quà gì cho tui đó!",d)
  a+=say(:leo,"Trời! Khỏi phải đoán! Quà đây!!",d)
  a+=say(:none,"Leo đặt trước mặt tôi một túi quà xanh dương khổng lồ, buộc chiếc nơ đỏ siêu to. Tôi tháo nơ xuống.",d)
  a<<show_gift(68,d)
  a+=say(:none,"Một con Knuckles bông tỷ lệ 1:1 xuất hiện trước mắt tôi.",d)
  a+=say(:quy,"ÔI… TRỜI ĐẤT… MẸ ƠI… TO KHIẾP…",d)
  a+=say(:none,"Tôi ôm Knuckles vào lòng, sung sướng nhảy cẫng lên.",d)
  a+=say(:quy,"Tui luôn muốn có một con!! Cảm ơn ông nha Leo!! Thích quá xá!!",d)
  a<<hide_gift(d)
end

def scene_cheesecake(d)
  a=[]
  a+=say(:kohi,"Quỳ! Quỳ!! Bà sao vậy?",d)
  a+=say(:quy,"A… Tui đang tò mò về máy pha cà phê ấy mà!",d)
  a+=say(:kohi,"Gì chứ! Bà phải tò mò về quà tui sắp tặng bà chứ!",d)
  a+=say(:quy,"À ừ…!! Vậy bà tính tặng tui gì đó!",d)
  a+=say(:kohi,"Đợi tui xíu!",d)
  a+=say(:none,"Kohi lon ton bước vào bếp, mở tủ lạnh. Mắt tôi dán chặt vào chiếc bánh phô mai màu cam trên tay Kohi.",d)
  a<<show_gift(44,d)
  a+=say(:kohi,"Bữa bà nói bà chưa ăn bánh phô mai cam mà đúng không!",d)
  a+=say(:quy,"Nên là… Kohi đã làm nó cho tui sao?!",d)
  a+=say(:kohi,"Yup!",d)
  a+=say(:quy,"Ôi! Trông nó ngon quá!! Tui có thể ăn nó luôn không?",d)
  a+=say(:kohi,"Được chứ!",d)
  a+=say(:quy,"Itadaki-múc!",d)
  a+=say(:none,"Tôi cạp hết chiếc bánh; mọi người trố mắt nhìn.",d)
  a+=say(:leo,"Ờm Quỳ à… Bà ăn cả đĩa à…?",d)
  a+=say(:quy,"Đâu có!",d)
  a+=say(:none,"Chiếc miệng sau đầu tôi ợ ra chiếc đĩa sạch kin kít.",d)
  a+=say(:quy,"Tui luôn muốn được ăn bánh phô mai!! Cảm ơn Kohi nhiều nhiều lắm!!",d)
  a<<hide_gift(d)
end

def scene_tails(d)
  a=[]
  a+=say(:shylvie,"Quỳ! Quỳ!! Bà sao vậy?",d)
  a+=say(:quy,"A… Tui đang tò mò là bà sẽ tặng quà gì cho tui đó!",d)
  a+=say(:shylvie,"Trời? Nay biết tò mò luôn? Tui còn tưởng là bà đã đoán ra được rồi cơ.",d)
  a+=say(:quy,"Ơ? Thế để tui đoán nhé?",d)
  a+=say(:shylvie,"Ừ đoán đi.",d)
  a+=say(:quy,"Ừm… Là… Gấu bông?",d)
  a+=say(:shylvie,"Chậc! Đúng là không thể giấu được bà mà!",d)
  a<<show_gift(78,d)
  a+=say(:none,"Shylvie lôi từ túi không gian một gấu bông màu vàng hai đuôi. Là Tails!",d)
  a+=say(:quy,"LÀ TAILS?! UI!! DỄ THƯƠNG QUÁ XÁ!! AAAAAAAAAAAAAA",d)
  a+=say(:none,"Tôi ôm chặt Tails, vui sướng nhảy cẫng lên.",d)
  a+=say(:shylvie,"Tui biết thừa là bà thích mấy nhân vật bé trai mà, thừa nhận đi.",d)
  a+=say(:quy,"Không thừa nhận!",d)
  a+=say(:shylvie,"Không thừa nhận thì tui sẽ lấy Tails về!",d)
  a+=say(:quy,"TUI THÍCH SỰ DỄ THƯƠNG Ứ Ừ CỦA CÁC NHÂN VẬT ẢO AAAAAAAAA",d)
  a+=say(:quy,"Aaaa, cảm giác này… đã quá đi!! Cảm ơn Shylvie nha!!",d)
  a+=say(:kohi,"Bả thực sự thích bé trai…",d)
  a<<hide_gift(d)
end

def scene_gundam(d)
  a=[]
  a+=say(:hakase,"Quỳ! Quỳ!! Cậu sao vậy?",d)
  a+=say(:quy,"A… Tớ đang tò mò là cậu sẽ tặng quà gì cho tớ đó!",d)
  a+=say(:hakase,"Vậy hả! Vậy cậu đoán xem!!",d)
  a+=say(:shylvie,"Thiệt luôn hả Hakase!? Bả có thể đoán trước tương lai đó!! Mất vui!",d)
  a+=say(:quy,"Để tớ đoán nhé… Là gấu bông Sonic hả?",d)
  a<<show_gift(73,d)
  a+=say(:hakase,"Sai rồi! Là Gundam RG 78-EX!",d)
  a+=say(:none,"Hakase đập tay. Nguyên hộp mô hình Gundam to chà bá rơi xuống đầu tôi.",d)
  a+=say(:hakase,"Ấy!! Tớ xin lỗi!! Cậu có đau không!",d)
  a+=say(:quy,"Không… Nó… đáng… hự…",d)
  a+=say(:none,"Hộp Gundam dài hơn cả vai tôi, cao gần bằng tôi. Bên trong có quá trời gói lắp ráp và phụ kiện!",d)
  a<<hide_gift(d)
end

def gift_return_block(original)
  a=[]
  a<<condition("!($game_variables[42] == 4 && $game_variables[43] == 2)")
  a+=say(:none,"Đột nhiên điện thoại tôi rung lên. Là số của đồng chí Alpha C-61. Tôi chưa kịp gọi lại thì đồng chí ấy đã nhắn một tràng dài.",1)
  a<<script("GroupChatPreset.alpha_urgent_call",1)<<wait(1,1)
  a+=say(:quy,"Tôi biết ngay mà. Từ lúc tổng hợp hồ sơ tôi đã thấy nghi nghi. Đành vậy, cứu người vẫn quan trọng nhất.",1)
  a+=say(:quy,"Tiếc ghê, vậy là không được xem phim 'Ở nhà một mình' cùng mọi người tại Wanderer Office rồi.",1)
  choices = [
    ["$game_variables[42] == 4 && $game_variables[43] == 1",scene_dress(2)],
    ["($game_variables[42] == 4 || $game_variables[42] == 2) && $game_variables[43] == 3",scene_wand(2)],
    ["($game_variables[42] == 4 || $game_variables[42] == 2) && $game_variables[43] == 4 || ($game_variables[42] == 1 || $game_variables[42] == 3) && $game_variables[43] == 3",scene_knuckles(2)],
    ["$game_variables[42] == 2 && $game_variables[43] == 1",scene_cheesecake(2)],
    ["$game_variables[42] == 2 && $game_variables[43] == 2",scene_tails(2)],
    ["($game_variables[42] == 1 || $game_variables[42] == 3) && $game_variables[43] == 1",scene_gundam(2)],
    ["($game_variables[42] == 1 || $game_variables[42] == 3) && $game_variables[43] == 4",scene_dress(2)]
  ]
  choices.each do |expr,scene|
    a<<condition(expr,1)
    a.concat(scene)
    a<<end_condition(1)
  end
  a<<condition("($game_variables[42] == 1 || $game_variables[42] == 3) && $game_variables[43] == 2",1)
  original[3373..3443].each do |c|
    copy=Marshal.load(Marshal.dump(c))
    copy.instance_variable_set(:@indent,2)
    if code(copy)==401 && params(copy)[0].include?("đang tò mò là ông")
      set_params(copy,[params(copy)[0].sub("ông","bà")])
    end
    a<<copy
  end
  a<<end_condition(1)
  original[3444..3458].each do |c|
    copy=Marshal.load(Marshal.dump(c))
    copy.instance_variable_set(:@indent,1)
    a<<copy
  end
  a<<end_condition(0)
  a
end

def load_map(id)
  path=File.join(ROOT,format("Data/Map%03d.rvdata2",id))
  raw=File.binread(path)
  map=Marshal.load(raw)
  raise "Unsafe Marshal writer for #{File.basename(path)}" unless Marshal.dump(map)==raw
  [path,map]
end
def list(map,event,page=0)
  map.instance_variable_get(:@events).fetch(event).instance_variable_get(:@pages).fetch(page).instance_variable_get(:@list)
end
def set_list(map,event,page,value)
  map.instance_variable_get(:@events).fetch(event).instance_variable_get(:@pages).fetch(page).instance_variable_set(:@list,value)
end
def find_index(a, text)
  result=a.each_index.select { |i| params(a[i]).any? { |p| p.is_a?(String) && p.include?(text) } }
  raise "Expected one '#{text}', found #{result.size}" unless result.size==1
  result.first
end
def find_after(a,text,after)
  index=((after+1)...a.size).find{|i|params(a[i]).any?{|p|p.is_a?(String) && p.include?(text)}}
  raise "Missing '#{text}' after #{after}" unless index
  index
end
def save_map(path,map)
  require "fileutils"
  FileUtils.mkdir_p(BACKUP)
  backup=File.join(BACKUP,File.basename(path))
  File.binwrite(backup,File.binread(path)) unless File.exist?(backup)
  File.binwrite(path,Marshal.dump(map))
  puts "updated #{File.basename(path)}"
end

def replace_chat(map,event,target,page=0,end_marker="Thế là xong!!")
  a=list(map,event,page)
  start=find_index(a,"[Điện thoại — Wanderer Office]")-1
  ending=find_index(a,end_marker)-1
  raise "unexpected old chat" unless code(a[start])==101 && code(a[ending])==101
  a[start...ending]=phone_call("gift_announcement(:#{target})")
  set_list(map,event,page,a)
end

def insert_stone_chat(a, target, special=nil)
  pos=a.index { |c| code(c)==122 && params(c)[0]==58 }
  raise "stone branch missing" unless pos
  suffix=special ? ", :#{special}" : ""
  a.insert(pos,*phone_call("gift_announcement(:#{target}#{suffix})",indent(a[pos])))
end

def run
  decisions=JSON.parse(File.read(File.join(ROOT,"docs/tai-lieu-game/production/wcf-script-deviation-decisions.json")))
  expected=%w[GIFT-001 GIFT-003 GIFT-004 GIFT-005 GIFT-006 GIFT-007 ROUTE-001 ROUTE-002 ROUTE-003 ROUTE-004 ROUTE-005 ROUTE-006]
  raise "decisions changed" unless expected.all?{|k| decisions.fetch("decisions").fetch(k).fetch("decision")=="fix"} && decisions["decisions"]["GIFT-002"]["decision"]=="keep"
  pending=[]
  [38,37,57,58,59,64,23,66,36].each do |id|
    path,map=load_map(id)
    puts "checking Map#{id}"
    case id
    when 38
      a=list(map,7)
      raise "Map38 E7 layout changed" unless params(a[3310])[0].include?("Đột nhiên") && params(a[3459])[0]==45
      a[3309..3458]=gift_return_block(a)
      # Missing opening of the knife-and-pan gift for Shylvie (source p560-571).
      i=find_index(a,"Ố, là gì thế")-1
      a.insert(i,*say(:none,"Shylvie ngạc nhiên nhìn túi quà to bự. Tôi gật đầu, ra hiệu cho bà mở ra xem.",2),*say(:shylvie,"ÔI…!! CÁI NÀY…!!",2),show_gift(52,2))
      i=find_index(a,"Hả ? Nhìn trước")-1
      a.insert(i,*say(:shylvie,"Một bộ dao và chảo hoàn toàn mới toanh!! Tôi cứ nghĩ là bà sẽ tặng tôi một chiếc khiên siêu xịn từ Atlantis chứ! Bà lại nhìn trước tương lai đúng không?",2))
      i=find_after(a,"À vậy hả",find_index(a,"Hả ? Nhìn trước"))-1
      a.insert(i,*say(:shylvie,"Không lý nào bà mua đúng bộ tôi đang định mua được! NÓ QUÁ LÀ TUYỆT VỜI QUỲ Ạ!!",2))
      i=find_index(a,"Quỳ à, tương lai")-1
      a.insert(i,*say(:shylvie,"Đâu ra! Tôi thích bỏ xừ mà!! Thời kỳ cọ chảo bị khét hay phục hồi chảo bị lủng đã qua rồi Leo ơi!!",2),*say(:none,"Shylvie khoe bộ dao và chảo với Leo. Cả hai ngước nhìn lên trần nhà, rơm rớm nước mắt.",2),hide_gift(2))
      i=find_after(a,"Giáng sinh an lành, Leo",find_index(a,"Quỳ à, tương lai"))-1
      a.insert(i,*say(:shylvie,"Hạnh phúc đó Hakase à…! Là hạnh phúc đó!",2))
      i=find_index(a,"Hả, thảm họa")-1
      a.insert(i,*say(:shylvie,"Sự hạnh phúc đó, Kohi à… Họ đã ngăn chặn được thảm họa… tạm thời.",2))
      set_list(map,7,0,a)
      b=list(map,120)
      i=find_index(b,"Hakase xé giấy")-1
      b.insert(i,*say(:quy,"Happy Merry Chích Mớt Gozai múc Hakase!",0),*say(:none,"Vì lo lắng nên tôi loạn ngôn, khiến mọi người bật cười.",0),*say(:hakase,"Cảm ơn Hải Quỳ nha!! Tớ có thể mở quà được không?",0),*say(:quy,"Được chứ! Anh mở đi!",0))
      i=find_index(b,"Đây là…sách")-1
      b.insert(i,*say(:hakase,"Cái này là gì vậy Hải Quỳ?",0))
      set_list(map,120,0,b)
    when 37
      a=list(map,1)
      i=find_index(a,"Biểu cảm Shylvie")-1
      a.insert(i,*say(:quy,"Shylvie sẽ nghĩ gì khi nhìn thấy món quà này?",2),*say(:quy,"Shylvie sẽ thích nó chứ?",2))
      set_list(map,1,0,a)
    when 57 then replace_chat(map,2,:hakase,1)
    when 58 then replace_chat(map,2,:kohi)
    when 59 then replace_chat(map,1,:shylvie,0,"Đọc tin nhắn xong")
    when 64
      # Preserve all player/event coordinates and the user's Same as Player priorities.
      [2,3,4].each do |eid|
        a=list(map,eid)
        hits=a.each_index.select{|i|code(a[i])==401 && params(a[i])[0].start_with?("\\cbm M") && params(a[i])[0].end_with?("?") && params(a[i])[0].unicode_normalize(:nfc).length==40}
        raise "Map64 E#{eid} purchase prompts changed" unless hits.size==({2=>1,3=>2,4=>1}[eid])
        hits.reverse.each do |i|
          first,_,last=params(a[i])[0].rpartition(" ")
          set_params(a[i],[first])
          a.insert(i+1,command(401,indent(a[i]),last))
        end
        set_list(map,eid,0,a)
      end
      {2=>:hakase,4=>:leo}.each do |eid,target|
        a=list(map,eid)
        insert_stone_chat(a,target)
        set_list(map,eid,0,a)
      end
      a=list(map,3)
      first=find_index(a,"BÀ MUA THẬT HẢ?!")-1
      last=find_index(a,"Quên rồi.")
      a.slice!(first..last) # These are Shylvie's phone lines, not Kohi's shop dialogue.
      # Show the phone while the shop is visible, before the fade to black.
      fades=a.each_index.select{|i| code(a[i])==355 && params(a[i])[0].include?("WCF_SHY_REVIEW_SHOP_EXIT")}
      raise "Map64 E3 exits changed" unless fades.size==2
      t=fades.last
      a.insert(t,*phone_call("gift_announcement(:kohi)",2))
      t=a.each_index.find{|i| code(a[i])==355 && params(a[i])[0].include?("WCF_SHY_REVIEW_SHOP_EXIT")}
      a.insert(t,*phone_call("gift_announcement(:shylvie, :stone)",2))
      set_list(map,3,0,a)
    when 23
      {4=>:hakase,5=>:shylvie}.each do |page,target|
        a=list(map,3,page)
        a.unshift(*phone_call("gift_announcement(:#{target})"))
        set_list(map,3,page,a)
      end
    when 66
      a=list(map,1)
      i=find_index(a,"Đá phong thủy đó Hakase")-1
      a.insert(i,*say(:hakase,"Cái này là gì vậy Hải Quỳ?"))
      set_list(map,1,0,a)
    when 36
      additions={
        17=>["Ta chỉ có thể kể cho ngươi Bad Ending thôi!","Nhưng mà ta không kể đâu.","Vì kể xong ngươi sẽ đi thực hành liền. Tốn mạng lắm.","Nếu ngươi muốn quay lại để tìm Best Ending thì quay lại liền đi."],
        24=>["Ồ, ngươi nhận ra rồi à?","Nếu mà ngươi muốn tặng thì cứ tặng đi, ta không cản đâu."],
        25=>["Chứ tặng cái này tổn thọ quá chừng."],
        27=>["Ta biết ngươi đã từng hoặc đang có ý định tặng hắn một cuốn sách phép khác.","Nhưng mà nghe ta nói này."]
      }
      additions.each do |page,lines|
        a=list(map,1,page)
        if page == 27
          i=find_index(a,"Nhưng nghe ta nói này")
          set_params(a[i],["\\bm[2] Ma vương phải có áo choàng!"])
          a.delete_at(i+1) if params(a[i+1])[0].include?("vương phải có áo choàng")
          i-=1 # insert before the restored Ma vương message header
          lines.each{|line|parts=say(:bully,line); a.insert(i,*parts); i+=parts.size}
          set_list(map,1,page,a)
          next
        end
        i=a.index{|c|code(c)==230 && params(c)[0]==12}
        raise "hint fade missing #{page}" unless i
        lines.each{|line|parts=say(:bully,line); a.insert(i,*parts); i+=parts.size}
        set_list(map,1,page,a)
      end
    end
    pending<<[path,map]
  end
  pending.each{|path,map|save_map(path,map)}
end

require "json"
run if $PROGRAM_NAME == __FILE__
