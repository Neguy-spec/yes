const fs = require('fs');
const vm = require('vm');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const ctx = { window: {} };
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(path.join(ROOT, 'Tools/alg_list.js'), 'utf8'), ctx);

function clean(raw) {
  return raw
    .replace(/[()]/g, ' ')
    .replace(/\u2019/g, "'")
    .replace(/([URFDLBMESurfdlb])2'/g, (_, base) => base + '2')
    .replace(/\s+/g, ' ')
    .trim();
}

function alternatives(raw) {
  const seen = new Set();
  const out = [];
  for (const part of String(raw).split('/')) {
    const value = clean(part);
    if (!value || seen.has(value)) continue;
    seen.add(value);
    out.push(value);
  }
  return out;
}

function moveCount(alg) {
  return alg.split(' ').filter(Boolean).filter((token) => !/^[xyz]/.test(token)).length;
}

function rankAlternatives(list, primary) {
  const seen = new Set();
  const values = [];
  for (const alg of [primary].concat(list || [])) {
    if (alg == null) continue;
    const value = clean(alg);
    if (!value || seen.has(value)) continue;
    seen.add(value);
    values.push(value);
  }
  values.sort((a, b) => moveCount(a) - moveCount(b) || a.localeCompare(b));
  return values;
}

function sw(value) {
  return JSON.stringify(String(value));
}

function pad(value, width) {
  return String(value).padStart(width, '0');
}

function focusText(alg) {
  const count = moveCount(alg);
  const speed = count <= 7 ? '12-15 TPS' : count <= 11 ? '10-12 TPS' : '8-10 TPS';
  return {
    focus: 'Shortest route: ' + count + ' HTM. Every move below has a hand, finger and 3D cue.',
    tps: speed
  };
}

function lessonLiteral(lesson) {
  const focus = focusText(lesson.algorithm);
  const comparison = lesson.alternativeComparison == null ? 'nil' : sw(lesson.alternativeComparison);
  return [
    '        CubeLesson(',
    '            id: ' + sw(lesson.id) + ',',
    '            title: ' + sw(lesson.title) + ',',
    '            category: .' + lesson.category + ',',
    '            difficulty: .' + lesson.difficulty + ',',
    '            algorithm: ' + sw(lesson.algorithm) + ',',
    '            setupOverride: nil,',
    '            maskMode: .' + lesson.maskMode + ',',
    '            startSolved: false,',
    '            recognitionCue: ' + sw(lesson.recognitionCue) + ',',
    '            whyItWorks: ' + sw(lesson.whyItWorks) + ',',
    '            alternativeComparison: ' + comparison + ',',
    '            keyFingertrickFocus: ' + sw(focus.focus) + ',',
    '            targetTPS: ' + sw(focus.tps),
    '        )'
  ].join('\n');
}

const optionTargets = [];
function addOptions(lessonID, algs, source, primary) {
  optionTargets.push({ id: lessonID, algs, source, primary });
}

const existingSource = fs.readFileSync(path.join(ROOT, 'FILES/lessonsRahh.swift'), 'utf8');
const existingLessons = [];
const lessonRegex = /CubeLesson\(\s*id: "([^"]+)",[\s\S]*?algorithm: "([^"]*)"/g;
let match;
while ((match = lessonRegex.exec(existingSource)) !== null) {
  existingLessons.push({ id: match[1], algorithm: clean(match[2]) });
}

const pools = [];
function addPool(caseAlgorithms) {
  const normalized = caseAlgorithms.map(clean);
  pools.push(normalized);
  return normalized;
}

(ctx.OLL.OLL || []).forEach((entry) => addPool(alternatives(entry)));
Object.values(ctx.PLL).forEach((entry) => addPool(alternatives(Array.isArray(entry) ? entry[0] : entry)));
(ctx.F2L.F2L || []).forEach((entry) => addPool(alternatives(entry)));
Object.values(ctx.COLL).forEach((cases) => cases.forEach((entry) => addPool(alternatives(entry))));
Object.values(ctx.ZBLS).forEach((cases) => cases.forEach((entry) => addPool(alternatives(entry))));
Object.values(ctx.zbll_full).forEach((cases) => cases.forEach((entry) => addPool([entry])));
Object.values(ctx.algdbZBLL).forEach((cases) => cases.forEach((entry) => addPool(alternatives(entry))));

function exactPoolFor(algorithm) {
  const needle = clean(algorithm);
  return pools.find((pool) => pool.includes(needle)) || null;
}

function indexedPool(index) {
  const oll = ctx.OLL.OLL || [];
  const f2l = ctx.F2L.F2L || [];
  if (index >= 0 && index < oll.length) return alternatives(oll[index]);
  if (index >= 0 && index < f2l.length) return alternatives(f2l[index]);
  return null;
}

existingLessons.forEach((lesson) => {
  let pool = exactPoolFor(lesson.algorithm);
  const ollIndex = /^oll-(\d+)$/.exec(lesson.id);
  const f2lIndex = /^f2l-(\d+)$/.exec(lesson.id);
  if (!pool && ollIndex) pool = alternatives(ctx.OLL.OLL[Number(ollIndex[1]) - 1] || '');
  if (!pool && f2lIndex) pool = alternatives(ctx.F2L.F2L[Number(f2lIndex[1]) - 1] || '');
  const pllKey = /^pll-([a-z]+)$/.exec(lesson.id);
  if (!pool && pllKey) {
    const entry = ctx.PLL[pllKey[1].toUpperCase()] || ctx.PLL[pllKey[1]];
    if (entry) pool = alternatives(Array.isArray(entry) ? entry[0] : entry);
  }
  addOptions(lesson.id, pool || [], 'Curriculum', lesson.algorithm);
});

const collLessons = [];
let collNumber = 1;
for (const [familyKey, cases] of Object.entries(ctx.COLL)) {
  cases.forEach((raw, index) => {
    const algs = rankAlternatives(alternatives(raw), null);
    const algorithm = algs[0];
    const id = 'coll-' + pad(collNumber, 2);
    collLessons.push({
      id,
      title: 'COLL ' + familyKey + ' · Case ' + (index + 1),
      category: 'coll',
      difficulty: 'alternative',
      algorithm,
      maskMode: 'oll',
      recognitionCue: 'COLL ' + familyKey + ' case ' + (index + 1) + '. Corners are permuted while all edges stay oriented.',
      whyItWorks: 'One corner-permutation algorithm solves the corners without disturbing edge orientation, so it bridges 2-Look OLL into full OLL and ZBLL.',
      alternativeComparison: algs.length + ' source algorithms for this COLL case. The shortest route is selected first.'
    });
    addOptions(id, algs, 'Alg Trainer COLL', algorithm);
    collNumber += 1;
  });
}

const zblsLibraryLessons = [];
for (let setNumber = 1; setNumber <= 41; setNumber += 1) {
  const cases = ctx.ZBLS[String(setNumber)] || [];
  cases.forEach((raw, index) => {
    const algs = rankAlternatives(alternatives(raw), null);
    const algorithm = algs[0];
    const id = 'lib-zbls-' + pad(setNumber, 2) + '-' + pad(index + 1, 2);
    zblsLibraryLessons.push({
      id,
      title: 'ZBLS Library ' + pad(setNumber, 2) + '.' + (index + 1),
      category: 'zblsLibrary',
      difficulty: 'alternative',
      algorithm,
      maskMode: 'f2l',
      recognitionCue: 'ZBLS set ' + pad(setNumber, 2) + ' case ' + (index + 1) + '. Insert the last F2L pair while orienting every last-layer edge.',
      whyItWorks: 'This route finishes F2L and sets up one-look last layer. The finger-leading move is coached move by move.',
      alternativeComparison: algs.length + ' source algorithms. The shortest case route is selected first.'
    });
    addOptions(id, algs, 'Alg Trainer ZBLS', algorithm);
  });
}

const familyForSet = (key) => {
  if (key.startsWith('Pi')) return 'PI';
  if (key.startsWith('AS')) return 'AS';
  return key[0];
};

const zbllLibraryLessons = [];
for (const [setName, cases] of Object.entries(ctx.zbll_full)) {
  cases.forEach((raw, index) => {
    const family = familyForSet(setName);
    const algs = rankAlternatives([raw], null);
    const masterCases = ctx.algdbZBLL[family] || [];
    const needle = clean(raw);
    const masterCase = masterCases.find((entry) => alternatives(entry).includes(needle));
    if (masterCase) alternatives(masterCase).forEach((alg) => algs.push(alg));
    const ranked = rankAlternatives(algs, null);
    const algorithm = ranked[0];
    const id = 'lib-zbll-' + setName.toLowerCase() + '-' + pad(index + 1, 2);
    zbllLibraryLessons.push({
      id,
      title: 'ZBLL ' + setName + ' · Case ' + (index + 1),
      category: 'zbllLibrary',
      difficulty: 'intermediate',
      algorithm,
      maskMode: 'oll',
      recognitionCue: 'ZBLL ' + family + ' family. Read the corner shape first, then trace the edge cycle.',
      whyItWorks: 'One-look last layer after edge orientation. The selected route is the shortest available from the combined databases.',
      alternativeComparison: ranked.length + ' source algorithms for this case.'
    });
    addOptions(id, ranked, 'AlgDB ZBLL', algorithm);
  });
}

const pllOrder = ['Ua', 'Ub', 'H', 'Z', 'Aa', 'Ab', 'E', 'Ga', 'Gb', 'Gc', 'Gd', 'Ra', 'Rb', 'Ja', 'Jb', 'Na', 'Nb', 'Y', 'F', 'T', 'V'];
pllOrder.forEach((key, index) => {
  const entry = ctx.PLL[key];
  const algs = rankAlternatives(alternatives(Array.isArray(entry) ? entry[0] : entry || ''), null);
  const id = 'lib-zbll-pll-' + pad(index + 1, 2);
  zbllLibraryLessons.push({
    id,
    title: 'ZBLL PLL/O · ' + key,
    category: 'zbllLibrary',
    difficulty: 'intermediate',
    algorithm: algs[0],
    maskMode: 'oll',
    recognitionCue: 'PLL/O case ' + key + '. Edges are already oriented; recognition is pure permutation.',
    whyItWorks: 'Every PLL algorithm is also a ZBLL algorithm once the last-layer edges are oriented.',
    alternativeComparison: algs.length + ' source algorithms for this PLL.'
  });
  addOptions(id, algs, 'Alg Trainer PLL', algs[0]);
});

const extraLines = [
  'import Foundation',
  '',
  'extension CubeCurriculum {',
  '    static let extraLessons: [CubeLesson] = collLessons + zblsLibraryLessons + zbllLibraryLessons',
  '',
  '    static let collLessons: [CubeLesson] = [',
  collLessons.map(lessonLiteral).join(',\n'),
  '    ]',
  '',
  '    static let zblsLibraryLessons: [CubeLesson] = [',
  zblsLibraryLessons.map(lessonLiteral).join(',\n'),
  '    ]',
  '',
  '    static let zbllLibraryLessons: [CubeLesson] = [',
  zbllLibraryLessons.map(lessonLiteral).join(',\n'),
  '    ]',
  '}',
  ''
].join('\n');

const optionLines = [];
optionLines.push('import Foundation');
optionLines.push('');
optionLines.push('struct AlgorithmOption: Identifiable, Hashable, Sendable {');
optionLines.push('    let id: String');
optionLines.push('    let label: String');
optionLines.push('    let algorithm: String');
optionLines.push('    let source: String');
optionLines.push('');
optionLines.push('    var moves: [CubeMove] {');
optionLines.push('        AlgorithmParser.parse(algorithm)');
optionLines.push('    }');
optionLines.push('');
optionLines.push('    var moveCountHTM: Int {');
optionLines.push('        moves.filter { $0.base != .x && $0.base != .y && $0.base != .z }.count');
optionLines.push('    }');
optionLines.push('');
optionLines.push('    var fingertrickFocus: String {');
optionLines.push('        moves.map { "\\($0.notation): \\($0.fingertrick.hand.rawValue) \\($0.fingertrick.finger.rawValue), \\($0.fingertrick.summary)" }.joined(separator: " · ")');
optionLines.push('    }');
optionLines.push('');
optionLines.push('    var chunks: [String] {');
optionLines.push('        let sequence = moves.map(\\.notation)');
optionLines.push('        guard !sequence.isEmpty else { return [] }');
optionLines.push('        var result: [String] = []');
optionLines.push('        var current: [String] = []');
optionLines.push('        for move in sequence {');
optionLines.push('            current.append(move)');
optionLines.push('            if current.count == 3 {');
optionLines.push('                result.append(current.joined(separator: " "))');
optionLines.push('                current = []');
optionLines.push('            }');
optionLines.push('        }');
optionLines.push('        if !current.isEmpty { result.append(current.joined(separator: " ")) }');
optionLines.push('        return result');
optionLines.push('    }');
optionLines.push('}');
optionLines.push('');
optionLines.push('enum AlgorithmAlternativeStore {');
optionLines.push('    static let rawOptions: [String: [String]] = [');

for (const target of optionTargets) {
  const ranked = rankAlternatives(target.algs, target.primary);
  if (!ranked.length) continue;
  const values = [target.source].concat(ranked).map(sw);
  optionLines.push('        ' + sw(target.id) + ': [' + values.join(', ') + '],');
}

optionLines.push('    ]');
optionLines.push('');
optionLines.push('    static func htm(_ algorithm: String) -> Int {');
optionLines.push('        AlgorithmParser.parse(algorithm).filter { $0.base != .x && $0.base != .y && $0.base != .z }.count');
optionLines.push('    }');
optionLines.push('');
optionLines.push('    static func options(for lesson: CubeLesson) -> [AlgorithmOption] {');
optionLines.push('        var source = "Curriculum"');
optionLines.push('        var algorithms: [String] = []');
optionLines.push('        if let raw = rawOptions[lesson.id], !raw.isEmpty {');
optionLines.push('            source = raw[0]');
optionLines.push('            algorithms = Array(raw.dropFirst())');
optionLines.push('        }');
optionLines.push('        if !algorithms.contains(lesson.algorithm) { algorithms.append(lesson.algorithm) }');
optionLines.push('        var seen = Set<String>()');
optionLines.push('        algorithms = algorithms.filter { seen.insert($0).inserted }');
optionLines.push('        algorithms.sort { htm($0) < htm($1) || (htm($0) == htm($1) && $0 < $1) }');
optionLines.push('        return algorithms.enumerated().map { index, algorithm in');
optionLines.push('            let label = index == 0 ? "Shortest · Easy" : index == 1 ? "Fast Alt" : index == 2 ? "Balanced" : "Alt \\(index + 1)"');
optionLines.push('            return AlgorithmOption(id: "\\(lesson.id)-a\\(index + 1)", label: label, algorithm: algorithm, source: source)');
optionLines.push('        }');
optionLines.push('    }');
optionLines.push('');
optionLines.push('    static var totalOptions: Int {');
optionLines.push('        rawOptions.values.reduce(0) { $0 + max(0, $1.count - 1) }');
optionLines.push('    }');
optionLines.push('}');
optionLines.push('');
optionLines.push('extension CubeLesson {');
optionLines.push('    var completeFingertrickScript: String {');
optionLines.push('        moves.map { "\\($0.notation) · \\($0.fingertrick.hand.rawValue) / \\($0.fingertrick.finger.rawValue): \\($0.fingertrick.summary). \\($0.fingertrick.tip)" }.joined(separator: "\\n")');
optionLines.push('    }');
optionLines.push('}');
optionLines.push('');

fs.writeFileSync(path.join(ROOT, 'FILES/extraLessonsRahh.swift'), extraLines);
fs.writeFileSync(path.join(ROOT, 'FILES/algorithmAlternativesRahh.swift'), optionLines.join('\n'));

console.log('generated', collLessons.length, 'COLL,', zblsLibraryLessons.length, 'ZBLS library,', zbllLibraryLessons.length, 'ZBLL library lessons');
console.log('generated', optionTargets.length, 'lesson option groups,', optionTargets.reduce((sum, t) => sum + rankAlternatives(t.algs, t.primary).length, 0), 'algorithm options');
