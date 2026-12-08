// Rebuild the current test queue from a writer export and the preceding app data.
// Usage: node tools/build_pending_scope.js result.json old-checklist.js old-dialogues.js
const fs = require('fs');
const path = require('path');
const vm = require('vm');

const appRoot = path.resolve(__dirname, '..');
const [reportPath, oldChecklistPath, oldDialoguesPath] = process.argv.slice(2);
if (!reportPath || !oldChecklistPath || !oldDialoguesPath) {
  throw new Error('Pass result.json, previous checklist.js, previous dialogues.js');
}
const report = JSON.parse(fs.readFileSync(reportPath, 'utf8'));
function loadWindowFile(filename, key) {
  const window = {};
  vm.runInNewContext(fs.readFileSync(filename, 'utf8'), { window }, { filename });
  return window[key];
}
const before = loadWindowFile(oldChecklistPath, 'WCF_CONTENT');
const after = loadWindowFile(path.join(appRoot, 'data/checklist.js'), 'WCF_CONTENT');
const oldDialogues = loadWindowFile(oldDialoguesPath, 'WCF_DIALOGUE_DATA');
const dialogues = loadWindowFile(path.join(appRoot, 'data/dialogues.js'), 'WCF_DIALOGUE_DATA');
if (report.contentVersion !== before.meta.version || after.meta.version <= before.meta.version) {
  throw new Error('Report/content versions do not match the requested upgrade');
}
const itemKey = (type, id) => `${type}:${id}`;
const frameKey = (type, id, frameId) => `${type}:${id}:${frameId}`;
const previousItems = new Map(report.items.map(item => [itemKey(item.type, item.itemId), item]));
const forceItems = new Set(['scene:scene-map6', 'scene:scene-askleo-message-review',
  'minigame:fishing']);
const forceChecks = new Set(['open.map6', 'visual.transition', 'update.askleo.phone',
  'update.askleo.mapping', 'fishing.mayu', 'fishing.bom']);
// Runtime no longer enters these archived preparation maps. Map 68 is their
// editor folder and Map 69 is the tester hub.
const excludedDialogueMaps = new Set([47, 48, 49, 51, 60, 65, 68, 69]);
// These checks describe one shared scene or interaction. Branch-specific
// checks (gift/recipient, arrival, exchange, epilogue) remain on each route.
const sharedRouteChecks = new Set([
  'open.map3', 'open.map17', 'open.map6', 'open.map10',
  'prep.sleep', 'prep.outfit', 'prep.light',
  'party.free', 'party.snow',
  'super.bus', 'super.view4', 'super.freeaftergift', 'super.recipient',
  'coffee.map40', 'askleo.three', 'askleo.shopauto', 'askleo.outfit',
  'askleo.party', 'stone.unlock', 'stone.browse', 'noodle.fixedleo',
  'update.askleo.phone', 'update.askleo.mapping',
  'update.askleo.shopcamera', 'update.shylvie.phonecamera',
  'update.shylvie.gallery', 'noodle.map14once',
  'update.noodle.partystructure'
]);
const routeOccurrences = {};
for (const route of after.routes) {
  for (const key of route.checkKeys || []) {
    const commonKey = after.checks[key]?.syncTo || key;
    if (sharedRouteChecks.has(commonKey))
      (routeOccurrences[commonKey] ||= new Set()).add(route.id);
  }
}

function dialogueMap(data) {
  const byMap = {};
  for (const item of data.items) {
    if (item.mapId != null) (byMap[String(item.mapId)] ||= []).push(...(item.frames || []));
  }
  return byMap;
}
const oldByMap = dialogueMap(oldDialogues);
const newByMap = dialogueMap(dialogues);
function itemFrames(type, item, data, byMap) {
  if (type === 'dialogue') return item.frames || [];
  const setup = {
    id: 'setup', kind: 'description', title: 'Đi tới điểm bắt đầu',
    text: [item.start ? `Bắt đầu tại ${item.start}.` : '', ...(item.steps || [])].filter(Boolean).join('\n'),
    source: `${item.id} · setup`
  };
  const checks = (item.checkKeys || []).map((key, index) => {
    const check = data.checks[key] || {};
    return {
      id: `check-${index + 1}-${key.replace(/[^a-z0-9]+/gi, '-')}`,
      kind: 'description', title: check.action || key,
      text: check.result || 'Quan sát và xác nhận diễn biến này trong game.',
      source: key, checkKey: key
    };
  });
  const frames = [setup, ...checks];
  if ((type !== 'map' && type !== 'scene') ||
      (data.meta.version >= 5 && !item.includeMapDialogues)) return frames;
  const match = `${item.id || ''} ${item.title || ''}`.match(/map\s*0*(\d+)/i);
  return match ? [...frames, ...(byMap[String(Number(match[1]))] || [])] : frames;
}
function signature(frame) {
  if (frame.checkKey) return JSON.stringify(['check', frame.checkKey, frame.text]);
  if (frame.id === 'setup') return 'setup';
  return JSON.stringify([frame.kind, frame.text, frame.title, frame.speaker,
    frame.face, frame.faceIndex, frame.pop, frame.popTarget, frame.background,
    frame.position]);
}
function align(oldFrames, newFrames) {
  const n = oldFrames.length, m = newFrames.length;
  const a = oldFrames.map(signature), b = newFrames.map(signature);
  const dp = Array.from({ length: n + 1 }, () => new Uint16Array(m + 1));
  for (let i = n - 1; i >= 0; i--) {
    for (let j = m - 1; j >= 0; j--) {
      dp[i][j] = a[i] === b[j] ? dp[i + 1][j + 1] + 1 :
        Math.max(dp[i + 1][j], dp[i][j + 1]);
    }
  }
  const currentToOld = new Map();
  const oldToCurrent = new Map();
  let i = 0, j = 0;
  while (i < n && j < m) {
    if (a[i] === b[j]) {
      currentToOld.set(j, i);
      oldToCurrent.set(i, j);
      i++; j++;
    } else if (dp[i + 1][j] >= dp[i][j + 1]) i++;
    else j++;
  }
  return { currentToOld, oldToCurrent };
}

const scope = {
  version: after.meta.version,
  sourceExport: report.exportedAt,
  sourceDigest: dialogues.sourceDigest,
  ids: { route: [], scene: [], map: [], minigame: [], dialogue: [] },
  frames: {}, retest: [], positionMap: {}, occurrences: {}, duplicates: {}
};
const retest = new Set();
const activeDialogueIds = new Set();
const claimedSharedChecks = new Set();
const typeNames = { route: 'routes', scene: 'scenes', map: 'maps', minigame: 'minigames' };

function addItem(type, item, previousData, currentData, previousByMap, currentByMap) {
  const key = itemKey(type, item.id);
  const oldItem = previousData.find(entry => entry.id === item.id);
  const baseline = previousItems.get(key);
  const oldFrames = oldItem ? itemFrames(type, oldItem, before, previousByMap) : [];
  const currentFrames = itemFrames(type, item, after, currentByMap);
  const pairs = align(oldFrames, currentFrames);
  const okIds = new Set(baseline?.okFrameIds || []);
  const selected = [];
  const selectedIndices = [];
  let workCount = 0;

  currentFrames.forEach((frame, currentIndex) => {
    const commonKey = after.checks[frame.checkKey]?.syncTo || frame.checkKey;
    if (type === 'route' && sharedRouteChecks.has(commonKey)) return;
    if ((type === 'scene' || type === 'map') && sharedRouteChecks.has(commonKey)) {
      if (claimedSharedChecks.has(commonKey)) return;
      claimedSharedChecks.add(commonKey);
    }
    if (type !== 'dialogue' && ['scene', 'map'].includes(type) &&
        frame.kind !== 'description' && !activeDialogueIds.has(frame.id)) return;
    const oldIndex = pairs.currentToOld.get(currentIndex);
    const oldFrame = oldIndex == null ? null : oldFrames[oldIndex];
    const changed = Boolean(oldItem && !oldFrame);
    const forced = forceItems.has(key) && (forceChecks.has(frame.checkKey) ||
      (type === 'scene' && frame.kind !== 'description' && changed));
    const wasOk = oldFrame && okIds.has(oldFrame.id);
    const needed = !wasOk || changed || forced;
    if (!needed && frame.id !== 'setup') return;
    if (frame.id !== 'setup') workCount++;
    selected.push(frame.id);
    selectedIndices.push(currentIndex);
    if (frame.checkKey && routeOccurrences[commonKey]?.size &&
        (type === 'scene' || type === 'map')) {
      scope.occurrences[frameKey(type, item.id, frame.id)] =
        [...routeOccurrences[commonKey]];
    }
    if (changed || forced) retest.add(frameKey(type, item.id, frame.id));
    if (type === 'dialogue') activeDialogueIds.add(frame.id);
  });
  if (!workCount) return;
  scope.ids[type].push(item.id);
  scope.frames[key] = selected;

  // Old positions are numeric. Map each to the next retained frame, keeping
  // the historical frames and records in localStorage untouched.
  if (oldFrames.length) {
    scope.positionMap[key] = oldFrames.map((_, oldIndex) => {
      const currentIndex = pairs.oldToCurrent.get(oldIndex) ??
        Math.round(oldIndex * (currentFrames.length - 1) / Math.max(oldFrames.length - 1, 1));
      const next = selectedIndices.findIndex(index => index >= currentIndex);
      return next >= 0 ? next : selectedIndices.length - 1;
    });
  }
}

// Dialogue first: scene/map cards only inherit dialogue frames still in scope.
for (const item of dialogues.items) {
  if (excludedDialogueMaps.has(item.mapId)) continue;
  addItem('dialogue', item, oldDialogues.items, dialogues, oldByMap, newByMap);
}
for (const [type, collection] of Object.entries(typeNames)) {
  for (const item of after[collection]) {
    addItem(type, item, before[collection], after, oldByMap, newByMap);
  }
}
// Entire event pages with the same current frames on the same map need only
// one text review. Preserve every original event/page in the source data and
// name the additional interaction points on the representative card.
const identicalPages = new Map();
for (const item of dialogues.items) {
  const key = itemKey('dialogue', item.id);
  if (!scope.ids.dialogue.includes(item.id) || item.mapId == null) continue;
  if (report.proposals.some(p => p.itemId === item.id) ||
      report.issues.some(issue => issue.itemId === item.id)) continue;
  const active = new Set(scope.frames[key]);
  const fingerprints = item.frames.filter(frame => active.has(frame.id)).map(signature);
  const fingerprint = JSON.stringify([item.mapId, fingerprints]);
  if (!identicalPages.has(fingerprint)) {
    identicalPages.set(fingerprint, item);
    continue;
  }
  const representative = identicalPages.get(fingerprint);
  scope.ids.dialogue.splice(scope.ids.dialogue.indexOf(item.id), 1);
  (scope.duplicates[itemKey('dialogue', representative.id)] ||= []).push({
    id: item.id, title: item.title, start: item.start
  });
}
scope.retest = [...retest];
const output = path.join(appRoot, 'data/scope.js');
fs.writeFileSync(output, 'window.WCF_SCOPE = ' + JSON.stringify(scope, null, 2) + ';\n');
console.log(JSON.stringify({ version: scope.version,
  counts: Object.fromEntries(Object.entries(scope.ids).map(([key, value]) => [key, value.length])),
  activeFrames: Object.values(scope.frames).reduce((sum, frames) => sum + frames.length, 0),
  retestFrames: scope.retest.length, output }, null, 2));
