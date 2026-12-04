import Foundation

struct ZBAcademyCard: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let bullets: [String]
    let drill: String
}

enum ZBAcademyData {
    static let steps: [ZBAcademyCard] = [
        ZBAcademyCard(
            id: "step-00",
            title: "0. Prerequisites",
            subtitle: "What must be automatic before ZB helps",
            symbol: "checkmark.seal.fill",
            bullets: [
                "Solve F2L without hunting: every slot insert must be predictable.",
                "Know EO at a glance: cross, line, dot, or already oriented.",
                "U2 must be an index-middle double flick, and R2 must be one wrist snap.",
                "Never rely on a y rotation to find a front slot."
            ],
            drill: "Ten solves where you call the next slot before you insert the current pair."
        ),
        ZBAcademyCard(
            id: "step-01",
            title: "1. Advanced Cross",
            subtitle: "Plan the whole cross before the first turn",
            symbol: "circlebadge.fill",
            bullets: [
                "Find all four D edges and their target centers before moving.",
                "Solve the two opposite edges first; the remaining edges use the middle slice as space.",
                "Keep unsolved edges away from D so they do not block a solved one.",
                "Turn D quietly. Regrip only when the plan changes."
            ],
            drill: "Eight crosses with eyes closed on the final two edges."
        ),
        ZBAcademyCard(
            id: "step-02",
            title: "2. First Three Pairs",
            subtitle: "F2L before the ZB decision",
            symbol: "square.grid.2x2.fill",
            bullets: [
                "Solve three slots normally and leave the fourth slot open.",
                "Watch the last corner and edge while you solve the third pair.",
                "Do not pre-orient last-layer edges with random F moves; that breaks F2L.",
                "Keep the cube frame fixed so the last slot is always FR unless you choose otherwise."
            ],
            drill: "Stop after three pairs and name where the last corner and edge are."
        ),
        ZBAcademyCard(
            id: "step-03",
            title: "3. Choose The Last-Slot Path",
            subtitle: "ZBLS only when the payoff is real",
            symbol: "arrow.branch",
            bullets: [
                "If the last pair is simple and EO is already close, run ZBLS.",
                "If the pair is buried, solve it normally and use OLL plus PLL.",
                "If you do not know the matching ZBLL case, take the normal CFOP route.",
                "ZB is a shortcut after recognition, not a reason to force every solve."
            ],
            drill: "Twenty stops: choose ZBLS or normal F2L and say why."
        ),
        ZBAcademyCard(
            id: "step-04",
            title: "4. Read The Last Pair",
            subtitle: "Connected, split, or hidden",
            symbol: "eye.fill",
            bullets: [
                "Connected pair: corner and edge already touch in U or in the slot.",
                "Split pair: corner and edge are separated; find the corner home first.",
                "Hidden pair: one piece is in the slot or D layer; use a keyhole idea.",
                "Name the shape before touching U."
            ],
            drill: "Set up five of each pair type and identify them in under two seconds."
        ),
        ZBAcademyCard(
            id: "step-05",
            title: "5. Run ZBLS",
            subtitle: "Insert the pair and orient edges together",
            symbol: "square.on.circle",
            bullets: [
                "ZBLS solves the last pair and flips LL edges in one sequence.",
                "Protect the three solved slots; never open them unless the algorithm says so.",
                "D moves in a ZBLS alg are real; they are not a setup you undo later.",
                "Finish with the pair inserted and a yellow cross on top."
            ],
            drill: "Six ZBLS reps, verifying cross and three solved slots after each."
        ),
        ZBAcademyCard(
            id: "step-06",
            title: "6. EO Gate",
            subtitle: "The cross decides the next move",
            symbol: "circle.grid.3x3.fill",
            bullets: [
                "Cross up: continue to ZBLL.",
                "Line or dot: your ZBLS did not happen; use OLL instead.",
                "Do not try to rescue EO with F R U R' U' F' after F2L is solved.",
                "Treat the gate as a hard check, not a vibe."
            ],
            drill: "After every ZBLS attempt, say cross or stop before looking at corners."
        ),
        ZBAcademyCard(
            id: "step-07",
            title: "7. Read The ZBLL Family",
            subtitle: "Shape, edges, AUF, alg",
            symbol: "brain.head.profile",
            bullets: [
                "Name the corner family first: T, U, L, Pi, Sune, Anti-Sune, H, or PLL/O.",
                "Then read the edge cycle and headlights direction.",
                "Then set AUF: U, U2, U', or none.",
                "Only then start the algorithm. Never execute while still naming."
            ],
            drill: "Ten case reads with no execution. Accuracy only."
        ),
        ZBAcademyCard(
            id: "step-08",
            title: "8. Frame And AUF",
            subtitle: "Rotations are not AUF",
            symbol: "rotate.3d",
            bullets: [
                "U changes only the top layer and is part of the case.",
                "y, x, and z change the whole cube and your front reference.",
                "If the diagram shows a leading y, perform it before the triggers.",
                "If the algorithm ends with a rotation, that rotation is part of the solution."
            ],
            drill: "Ten mixed prompts: U, U2, U', y, y', y2. Respond with the correct hand motion."
        ),
        ZBAcademyCard(
            id: "step-09",
            title: "9. Execute Without Regrip",
            subtitle: "Chunk the alg into hand plans",
            symbol: "hand.raised.fingers.spread.fill",
            bullets: [
                "Say chunk names, not single letters: sexy, U2 close, sledge, R2 swap.",
                "Right wrist handles R triggers; left index handles most U' turns.",
                "F and B setups use thumb or index and must be undone by the matching inverse.",
                "Stop on the first sloppy move. A clean slow alg beats a fast miss."
            ],
            drill: "Three clean reps, then three timed reps. Stop if timing adds a regrip."
        ),
        ZBAcademyCard(
            id: "step-10",
            title: "10. Inspect The Result",
            subtitle: "Check before the next solve",
            symbol: "magnifyingglass",
            bullets: [
                "Confirm the whole last layer is solved, not just the cross.",
                "If only AUF is left, fix it and record the AUF error.",
                "If edges are solved but corners are not, record it as a family read error.",
                "If F2L broke, record it as an execution or regrip error."
            ],
            drill: "Keep a three-column log: AUF, recognition, execution."
        ),
        ZBAcademyCard(
            id: "step-11",
            title: "11. Review Loop",
            subtitle: "Turn misses into the next drill",
            symbol: "arrow.triangle.2.circlepath",
            bullets: [
                "One mistake category per session is enough.",
                "Weak family gets blocked practice first, then mixed practice.",
                "Finish every session with five clean successes.",
                "Sleep after a clean run; recall consolidates offline."
            ],
            drill: "Ten-minute loop: read, execute, log, mixed retest."
        )
    ]

    static let cross: [ZBAcademyCard] = [
        ZBAcademyCard(
            id: "cross-01",
            title: "Plan All Four Edges",
            subtitle: "Eyes first, hands second",
            symbol: "eye.fill",
            bullets: [
                "Locate every D edge and its matching center before the first turn.",
                "Assign an order: easiest, opposite, third, last.",
                "Keep the remaining three edges visible while inserting one.",
                "If an edge disappears, stop and relocate it instead of turning blindly."
            ],
            drill: "Inspect for five seconds, then build with eyes closed on the final edge."
        ),
        ZBAcademyCard(
            id: "cross-02",
            title: "Opposites First",
            subtitle: "Symmetry reduces mistakes",
            symbol: "arrow.left.and.right",
            bullets: [
                "Solving white-red and white-orange first leaves the middle slice free.",
                "The last two edges can be routed through the open slice without breaking solved ones.",
                "Use x2 only if it shortens the visual plan; do not rotate to hide a missing edge.",
                "Track the D color, not the side color, on every insertion."
            ],
            drill: "Ten crosses where the first two edges are always opposites."
        ),
        ZBAcademyCard(
            id: "cross-03",
            title: "Quiet D Layer",
            subtitle: "Only turn D with a purpose",
            symbol: "circlebadge.fill",
            bullets: [
                "Every D turn should move a target edge under its center.",
                "Do not wiggle D while looking for the next edge.",
                "Use U and L/R/F/B to bring pieces down; use D to align.",
                "A quiet D layer makes the first F2L pair easier to find."
            ],
            drill: "Cross with a rule: maximum four D turns total."
        ),
        ZBAcademyCard(
            id: "cross-04",
            title: "Slice-Friendly Routing",
            subtitle: "Use the middle as a highway",
            symbol: "arrow.left.and.right.right",
            bullets: [
                "M and wide moves can pass an edge across the cube while D stays solved.",
                "If slice moves are slower for you, use U and face turns instead.",
                "Choose one routing style; mixing them under speed costs time.",
                "Protect already solved cross edges before using a slice."
            ],
            drill: "Five crosses using slice routing, five using face turns. Compare consistency."
        ),
        ZBAcademyCard(
            id: "cross-05",
            title: "Cross Into First Pair",
            subtitle: "Plan one F2L pair during cross",
            symbol: "square.grid.2x2.fill",
            bullets: [
                "While solving the last cross edge, locate the first F2L corner.",
                "Park that corner in U so it is not buried by the final insertion.",
                "Keep the first slot facing you when possible.",
                "The advanced cross is not just faster; it creates a free look at F2L."
            ],
            drill: "After each cross, point to the first pair before the timer starts."
        ),
        ZBAcademyCard(
            id: "cross-06",
            title: "Cross With Keyhole Vision",
            subtitle: "Leave a slot open on purpose",
            symbol: "square.on.circle",
            bullets: [
                "If you plan to use keyhole F2L, leave one D corner unsolved.",
                "That open corner lets some edges insert in four moves.",
                "Do not open a second corner; one keyhole is enough.",
                "Restore the corner before last-layer work."
            ],
            drill: "Five crosses ending with exactly one D corner open."
        ),
        ZBAcademyCard(
            id: "cross-07",
            title: "Advanced Cross Traps",
            subtitle: "The mistakes that cost seconds",
            symbol: "exclamationmark.triangle.fill",
            bullets: [
                "Flipping an edge at the end is slower than placing it correctly the first time.",
                "Rotating the cube to find a center breaks your slot reference.",
                "Turning D after a solved edge is placed needs a reason.",
                "Looking for the next edge mid-insert usually causes a regrip."
            ],
            drill: "Review ten crosses and mark the first error category only."
        ),
        ZBAcademyCard(
            id: "cross-08",
            title: "Cross Drill Ladder",
            subtitle: "Build speed from clean plans",
            symbol: "target",
            bullets: [
                "Stage one: no timer, full plan, perfect orientation.",
                "Stage two: five-second inspection only.",
                "Stage three: timed cross with a fixed first pair callout.",
                "Stage four: mixed random scrambles with ZB intent."
            ],
            drill: "Twenty crosses: five per stage, stop on any regrip."
        )
    ]

    static let f2lAlternatives: [ZBAcademyCard] = [
        ZBAcademyCard(
            id: "f2l-alt-01",
            title: "Keyhole Edge Insert",
            subtitle: "Four moves, one open corner",
            symbol: "square.on.circle",
            bullets: [
                "Leave one D corner unsolved as the keyhole.",
                "Bring the edge above the open slot with D or D'.",
                "Insert with R U' R' or the left mirror.",
                "Restore the keyhole corner before moving on."
            ],
            drill: "Insert five edges using exactly one open corner."
        ),
        ZBAcademyCard(
            id: "f2l-alt-02",
            title: "Extended Keyhole",
            subtitle: "Insert while a slot is still open",
            symbol: "square.grid.2x2.fill",
            bullets: [
                "Use the open corner to slide an edge under a solved slot.",
                "Do not disturb the corner that owns the slot.",
                "Pair the corner after the edge is in place.",
                "Best when the edge is visible but the corner is buried."
            ],
            drill: "Three extended keyholes from different slot angles."
        ),
        ZBAcademyCard(
            id: "f2l-alt-03",
            title: "8355 Sexy-Only",
            subtitle: "One trigger, low memorization",
            symbol: "repeat",
            bullets: [
                "Use R U R' U' repeatedly until the pair appears.",
                "Keep the working corner in U and the target slot open.",
                "Count repetitions so you do not miss the insert moment.",
                "Slower than standard F2L but reliable under recognition stress."
            ],
            drill: "Ten 8355 inserts, calling the insertion moment before R'."
        ),
        ZBAcademyCard(
            id: "f2l-alt-04",
            title: "Hide The Corner",
            subtitle: "Pair first, insert second",
            symbol: "eye.slash.fill",
            bullets: [
                "Move the corner away from the edge with U so the edge can align.",
                "Open the slot only when the pair is truly paired.",
                "Close with a single wrist trigger.",
                "Works well for split pairs that look connected."
            ],
            drill: "Five split pairs solved without cube rotations."
        ),
        ZBAcademyCard(
            id: "f2l-alt-05",
            title: "Back Slot Without y",
            subtitle: "Keep the frame, reach the back",
            symbol: "arrow.up.right",
            bullets: [
                "Use B' U' B or the matching R/B combination.",
                "Keep the left thumb anchored on the front.",
                "Look directly at the back slot instead of rotating to it.",
                "Rotation-free back inserts transfer better to ZB flow."
            ],
            drill: "Eight back-slot inserts with zero y rotations."
        ),
        ZBAcademyCard(
            id: "f2l-alt-06",
            title: "Left-Slot Mirror",
            subtitle: "Train the weak hand",
            symbol: "hand.point.up.left.fill",
            bullets: [
                "Use L' U' L U instead of y into a right trigger.",
                "Right index handles U while the left wrist owns the slot.",
                "Keep the left thumb anchored on F or B.",
                "This is the main alternative to a y rotation."
            ],
            drill: "Ten left-slot inserts before any right-slot reps."
        ),
        ZBAcademyCard(
            id: "f2l-alt-07",
            title: "When Full F2L Wins",
            subtitle: "Do not force alternatives",
            symbol: "checkmark.circle.fill",
            bullets: [
                "If the standard insert is known, execute it instead of hunting for a trick.",
                "Alternatives shine when the pair is hidden or the slot is blocked.",
                "For ZB, avoid alternatives that open solved slots unless they preserve EO.",
                "Pick two alternatives and know them deeply."
            ],
            drill: "Sort ten pairs into standard, keyhole, or mirror before solving."
        ),
        ZBAcademyCard(
            id: "f2l-alt-08",
            title: "Alternative To ZBLS",
            subtitle: "Normal F2L plus OLL is still valid",
            symbol: "arrow.triangle.2.circlepath",
            bullets: [
                "If ZBLS recognition is slow, solve the pair normally.",
                "Use 2-look OLL to orient edges, then full PLL.",
                "You lose the ZB shortcut but keep a reliable solve.",
                "Add ZBLS back one pair shape at a time."
            ],
            drill: "Five solves normal, five solves ZB. Compare total time, not step time."
        )
    ]

    static let zblsMethod: [ZBAcademyCard] = [
        ZBAcademyCard(
            id: "zbls-method-01",
            title: "Read Pair Connection",
            subtitle: "Connected or split",
            symbol: "square.grid.2x2.fill",
            bullets: [
                "Connected pairs can often be inserted with a familiar open-close trigger.",
                "Split pairs need a corner-first or edge-first plan.",
                "Never start L or R before naming the connection.",
                "Case numbers are database-specific; the shape is universal."
            ],
            drill: "Fifteen shape reads using the six ZBLS lessons in this app."
        ),
        ZBAcademyCard(
            id: "zbls-method-02",
            title: "Read Edge Orientation",
            subtitle: "Which edges are already up",
            symbol: "sun.max.fill",
            bullets: [
                "ZBLS algorithms are chosen for the resulting EO pattern, not just the pair.",
                "Track the last-layer edges while the pair moves.",
                "If the pair insert leaves a line or dot, you used the wrong case.",
                "The finish must produce a cross for ZBLL."
            ],
            drill: "After each ZBLS rep, call the EO result before checking corners."
        ),
        ZBAcademyCard(
            id: "zbls-method-03",
            title: "Protect Solved Slots",
            subtitle: "Only the last slot moves",
            symbol: "shield.fill",
            bullets: [
                "Three solved slots are the contract; do not break them for comfort.",
                "D moves are allowed when the algorithm uses a keyhole.",
                "Avoid y rotations that make a left insert feel like a right one.",
                "If a solved slot opens, the algorithm was started from the wrong angle."
            ],
            drill: "Three ZBLS reps with a finger resting on each solved slot."
        ),
        ZBAcademyCard(
            id: "zbls-method-04",
            title: "Keep One Grip",
            subtitle: "No reset between ZBLS and ZBLL",
            symbol: "hand.raised.fingers.spread.fill",
            bullets: [
                "End the ZBLS alg in the same grip the ZBLL alg expects.",
                "Rotations inside the algorithm are part of the plan, not a pause.",
                "If you need to regrip, practice the boundary alone.",
                "The transition is where most ZB solves lose time."
            ],
            drill: "Ten reps of ZBLS into a Sune ZBLL with no hand reset."
        ),
        ZBAcademyCard(
            id: "zbls-method-05",
            title: "Verify The Gate",
            subtitle: "Cross means continue",
            symbol: "circle.grid.3x3.fill",
            bullets: [
                "Check the top cross immediately after ZBLS.",
                "If the cross is missing, stop and use OLL.",
                "Do not fix EO with F moves after F2L is complete.",
                "A hard gate prevents long, confused solves."
            ],
            drill: "Twenty ZBLS reps where you say cross or stop out loud."
        ),
        ZBAcademyCard(
            id: "zbls-method-06",
            title: "Join ZBLS To ZBLL",
            subtitle: "The full flow",
            symbol: "bolt.horizontal.circle",
            bullets: [
                "After the cross gate, name the ZBLL family within two seconds.",
                "Set AUF and frame before the first trigger.",
                "Execute the ZBLL alg without looking at the whole cube.",
                "Log whether the error was ZBLS recognition, ZBLL recognition, or execution."
            ],
            drill: "Twenty full ZB attempts with a one-line log for each."
        )
    ]
}


