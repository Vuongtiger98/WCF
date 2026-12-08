# encoding: UTF-8
# Summarize recorded text from disposable route QA runs, without writing game data.
require 'json'
root=File.expand_path('..',__dir__)
ARGV.each do |name|
  dir=File.join(root,'Save',name)
  next unless File.file?(File.join(dir,'messages.marshal'))
  messages=Marshal.load(File.binread(File.join(dir,'messages.marshal')))
  counts={:messages=>messages.size,:over_4_lines=>0,:long_lines=>0,
    :missing_local_face=>0,:pop=>0}
  examples=[]
  messages.each do |row|
    content=row[:text].to_s
    face=row[:face].is_a?(Array) ? row[:face][0].to_s : ''
    limit=face.empty? ? 40 : 33
    lines=content.lines.map{|s|s.chomp.gsub(/\\(?:c?bm\[\d+\]|cbm|C\[\d+\]|N\[\d+\]|V\[\d+\])/, '').strip}
    lines.pop while lines.last==''
    counts[:pop]+=1 if row[:pop]
    counts[:over_4_lines]+=1 if lines.size>4
    long=lines.each_with_index.select{|s,i|s.scan(/\X/).size>limit}
    counts[:long_lines]+=long.size
    counts[:missing_local_face]+=1 if !face.empty? &&
      !File.file?(File.join(root,'Graphics','Faces',face+'.png'))
    if lines.size>4 || !long.empty?
      examples << {:map=>row[:map],:event=>row[:event],:command=>row[:command],
        :id=>row[:id],:face=>face,:line_count=>lines.size,
        :over=>long.map{|s,i|[i+1,s.scan(/\X/).size,s]},:text=>content}
    end
  end
  puts JSON.generate({:case=>name,:counts=>counts,:examples=>examples.take(8)})
end
