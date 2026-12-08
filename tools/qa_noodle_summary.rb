# encoding: UTF-8
# Summarize the two isolated route runs and compare visible lines to source text.
require 'json'
require 'digest'

root = File.expand_path('..', __dir__)
base = File.join(root, 'Save/NoodleQA_20261207_r2')
compact = File.read(File.join(root, 'docs/kich ban/GAME_SCRIPT_AI_COMPACT_V2.md'), encoding: 'UTF-8')
docx = File.read(File.join(base, 'source-docx.txt'), encoding: 'UTF-8')

def visible(text)
  text.to_s.unicode_normalize(:nfc).
    gsub(/\\(?:cbm|bm\[[^\]]*\]|[cC]\[[^\]]*\]|[fF][sS]\[[^\]]*\])/, '').
    gsub(/\\[.!|><^{}]/, '').strip
end

def normalized(text)
  visible(text).downcase.gsub(/[[:space:]\u00a0]/, '').
    gsub('…', '...').gsub(/[“”]/, '"').gsub(/[‘’]/, "'")
end

source_a = normalized(compact)
source_b = normalized(docx)
unmatched = {}
overflow = {}
bad_faces = {}
cases = []

%w[trust refuse].each do |branch|
  run = File.join(base, branch)
  result = Marshal.load(File.binread(File.join(run, 'completion.marshal')))
  messages = Marshal.load(File.binread(File.join(run, 'messages.marshal')))
  phases = Marshal.load(File.binread(File.join(run, 'phases.marshal')))
  manifest = JSON.parse(File.read(File.join(run, 'production-before.json')))
  source_unchanged = manifest.all? do |path, hash|
    Digest::SHA256.file(File.join(root, path)).hexdigest == hash
  end
  pack = Marshal.load(File.binread(File.join(run, 'Data/Scripts.rvdata2')))
  preserved = Marshal.dump(pack.reject { |entry| entry[1] == 'LOCAL Spicy Noodle Route QA' }) ==
    File.binread(File.join(root, 'Data/Scripts.rvdata2'))
  messages.each do |message|
    next unless [19, 20, 37, 14, 38, 36].include?(message[:map])
    text = visible(message[:text])
    face, face_index = message[:face]
    if !face.empty? && (!(0..7).include?(face_index) ||
        Dir[File.join(root, 'Graphics/Faces', face + '.*')].empty?)
      bad_faces[[message[:map], face, face_index]] = true
    end
    lengths = text.lines.map { |line| line.rstrip.scan(/\P{M}\p{M}*/).size }
    maximum = face.empty? ? 40 : 33
    if lengths.size > 4 || lengths.any? { |length| length > maximum }
      key = [message[:map], message[:event], message[:command], text]
      overflow[key] ||= {:map => message[:map], :event => message[:event],
        :command => message[:command], :text => text, :lengths => lengths,
        :maximum => maximum, :branches => []}
      overflow[key][:branches] << branch
    end
    lines = text.lines.map(&:strip).reject(&:empty?)
    known = lines.all? do |line|
      needle = normalized(line)
      needle.size < 8 || source_a.include?(needle) || source_b.include?(needle)
    end
    unless known
      key = [message[:map], text]
      unmatched[key] ||= {:map => message[:map], :text => text, :branches => []}
      unmatched[key][:branches] << branch
    end
  end
  cases << {:branch => branch, :complete => result[:complete],
    :maps => result[:maps], :choices => result[:choices],
    :issues => result[:issues].map { |row| row[:code] },
    :hint => result[:arrival36] && result[:arrival36][:hint],
    :free_roam => result[:free_roam], :pauses => messages.size,
    :source_unchanged => source_unchanged, :original_scripts_preserved => preserved,
    :layers => phases.select { |row| row[:map] == 38 }.
      flat_map { |row| row[:layers] }.uniq.grep(/Wanderer_Party_/)}
end

summary = {:cases => cases, :overflow => overflow.values, :bad_faces => bad_faces.keys,
  :unmatched_source => unmatched.values,
  :note => 'Text substring matching is a review lead, not proof of authored origin.'}
File.write(File.join(base, 'summary.json'), JSON.pretty_generate(summary))
puts JSON.pretty_generate({:cases => cases.map { |row|
  row.slice(:branch, :complete, :maps, :issues, :hint, :pauses,
    :source_unchanged, :original_scripts_preserved)},
  :overflow => overflow.size, :bad_faces => bad_faces.size,
  :unmatched_source => unmatched.size})
