import Foundation

struct ZBWalkthroughChunk: Identifiable, Hashable, Sendable {
    let id: String
    let notation: String
    let name: String
    let detail: String
}

struct ZBWalkthrough: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let goal: String
    let chunks: [ZBWalkthroughChunk]
    let handPlan: String
    let trap: String
    let drill: String
}

enum ZBWalkthroughStore {
    static let all: [ZBWalkthrough] = [
        ZBWalkthrough(
            id: "zb-why",
            title: "Why ZBLL Exists",
            goal: "Finish F2L with the last-layer edges already oriented, then use one algorithm instead of OLL plus PLL.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U R' U", name: "Sexy trigger", detail: "The familiar two-move rhythm becomes the engine for the whole one-look solve."),
                ZBWalkthroughChunk(id: "c2", notation: "R U2 R'", name: "Final orientation", detail: "A U2 double flick and closing R' settle the last layer in one pass.")
            ],
            handPlan: "Right wrist stays on R for every trigger. Right index flicks U, left index flicks U'.",
            trap: "ZBLL only applies when all last-layer edges are up. Check the cross before committing.",
            drill: "Set up F2L solved plus a yellow cross, then call the family name before executing."
        ),
        ZBWalkthrough(
            id: "zb-eo-check",
            title: "EO Gate Before ZBLL",
            goal: "Turn a dot or line into a cross, then recognize whether the solve continues into ZBLL or standard OLL.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "F", name: "Front setup", detail: "Lifts the unoriented edges into the sexy-move window."),
                ZBWalkthroughChunk(id: "c2", notation: "R U R' U'", name: "Sexy trigger", detail: "Flips the target edges while the cube stays square."),
                ZBWalkthroughChunk(id: "c3", notation: "F'", name: "Front restore", detail: "Right thumb lifts F' back to home grip, leaving the cross up.")
            ],
            handPlan: "Left-index F, right-wrist sexy, right-thumb F'. Do not regrip after F'.",
            trap: "This trigger breaks F2L. Use it only in OLL; during ZB flow, orient edges with ZBLS instead.",
            drill: "From dot, line, and cross states, say the EO state before touching the cube."
        ),
        ZBWalkthrough(
            id: "zb-auf-rotation",
            title: "AUF Is Not a Rotation",
            goal: "Separate top-layer alignment from whole-cube frame changes so a correct algorithm does not land on the wrong case.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "y", name: "Set the frame", detail: "Both hands rotate the cube around U-D so the case matches the diagram."),
                ZBWalkthroughChunk(id: "c2", notation: "R U R' U'", name: "Aligned trigger", detail: "With the front fixed, the trigger lands on the intended slot."),
                ZBWalkthroughChunk(id: "c3", notation: "y'", name: "Restore frame", detail: "Return to the original solving grip without changing the top layer.")
            ],
            handPlan: "Rotate with both hands. Keep U flicks with the right index while the frame is rotated.",
            trap: "U changes only the top layer. y changes every sticker and your front reference.",
            drill: "Call out U, U2, U', y, y' from ten random setups before executing anything."
        ),
        ZBWalkthrough(
            id: "zb-recognition-order",
            title: "Shape First, Edges Second",
            goal: "Build a fixed recognition order: corner shape, edge cycle, AUF, then algorithm.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U2 R'", name: "First shape read", detail: "The opening trigger gives you time to lock the corner family before the edge read."),
                ZBWalkthroughChunk(id: "c2", notation: "U' R U R'", name: "Edge confirmation", detail: "The U' and R pair separate the similar-looking edge cycles."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R U' R'", name: "Final cycle", detail: "The last pair completes the permutation while the corner shape stays solved.")
            ],
            handPlan: "Keep the cube still during recognition. Move only after the family name is out loud.",
            trap: "Reading edges before the corner shape mixes T, U, and Pi cases under pressure.",
            drill: "Ten cases: name shape only. Then ten: name shape plus edge cycle. Then execute."
        ),
        ZBWalkthrough(
            id: "zb-subset-ladder",
            title: "The 493-Case Ladder",
            goal: "Learn ZBLL in a frequency order instead of trying to memorize 493 isolated algorithms.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U R' U", name: "Warm-up sexy", detail: "The trigger you already know becomes the first chunk of many ZBLL cases."),
                ZBWalkthroughChunk(id: "c2", notation: "R U2 R'", name: "U2 close", detail: "The double flick is the common speed gate between recognition and execution.")
            ],
            handPlan: "Automate the first two moves of each family so attention stays on case identification.",
            trap: "A full 493 list is a reference, not a starting curriculum. Learn the ladder first.",
            drill: "T and U, then L and Pi and H, then Sune and Anti-Sune, then PLL/O."
        ),
        ZBWalkthrough(
            id: "zb-drill-path",
            title: "Five-Stage ZB Practice",
            goal: "Practice recognition and execution separately before joining them in a real solve.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U R' U", name: "Execution rep", detail: "Run the trigger slowly and cleanly before adding a timer."),
                ZBWalkthroughChunk(id: "c2", notation: "R U2 R'", name: "Timed close", detail: "The U2 double flick and closing R' decide whether the run stays regrip-free.")
            ],
            handPlan: "Keep the same home grip from ZBLS into ZBLL. No micro-regrip between steps.",
            trap: "A slow algorithm can hide a slow read, and a fast read can hide a shaky trigger. Track them separately.",
            drill: "Shape ID, case ID, timed ID, algorithm recall, then ZBLS into ZBLL on a full solve."
        ),
        ZBWalkthrough(
            id: "zbls-01",
            title: "ZBLS 01 · Connected Pair",
            goal: "Insert a connected last pair and orient every last-layer edge without a separate OLL step.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "y", name: "Frame the slot", detail: "Rotate so the pair is in front-right and the left hand can anchor."),
                ZBWalkthroughChunk(id: "c2", notation: "R' F' R", name: "Open with F'", detail: "Opens the slot while F' starts flipping the last-layer edges."),
                ZBWalkthroughChunk(id: "c3", notation: "U2", name: "Pair alignment", detail: "Double flick brings the corner and edge together over the open slot."),
                ZBWalkthroughChunk(id: "c4", notation: "L R' F' L' R", name: "Insert and orient", detail: "Alternating hands load the pair, insert it, and finish edge orientation."),
                ZBWalkthroughChunk(id: "c5", notation: "y'", name: "Restore grip", detail: "Return to the original front face without changing the completed cube.")
            ],
            handPlan: "Left thumb pushes F'. Right wrist handles R and R'. Rotate with both hands.",
            trap: "Case numbers are database-specific. Match the connected-pair shape, not the number.",
            drill: "Set up the connected pair five times, then solve with eyes on the slot only."
        ),
        ZBWalkthrough(
            id: "zbls-02",
            title: "ZBLS 02 · Split Pair",
            goal: "Control a separated corner and edge, join them in the last slot, and leave the cross up.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "L F L'", name: "Corner control", detail: "Left wrist opens, left thumb pushes F, left wrist closes around the corner."),
                ZBWalkthroughChunk(id: "c2", notation: "U2", name: "Edge alignment", detail: "The double flick brings the edge across the top to meet the corner."),
                ZBWalkthroughChunk(id: "c3", notation: "R' L F R L'", name: "Join and insert", detail: "The mixed left-right sequence pairs the pieces and inserts while orienting edges.")
            ],
            handPlan: "Left wrist for L and L', left thumb for F, right wrist for R'. Keep the cube square.",
            trap: "Read which side the corner belongs to before the first L. Mirroring mid-alg loses the pair.",
            drill: "Run L F L' slowly by itself, then add U2 and the finish."
        ),
        ZBWalkthrough(
            id: "zbls-03",
            title: "ZBLS 03 · Edge Flip With D",
            goal: "Flip a stubborn last-layer edge while inserting the pair, using D as a real keyhole rather than a setup.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "F D B'", name: "Keyhole opening", detail: "F and D expose the corner while B' pulls the flipped edge into reach."),
                ZBWalkthroughChunk(id: "c2", notation: "R' B", name: "Edge capture", detail: "Right wrist and back pull lock the edge orientation before the restore."),
                ZBWalkthroughChunk(id: "c3", notation: "D' F2", name: "Bottom restore", detail: "D' restores the first layer and F2 re-squares the front face."),
                ZBWalkthroughChunk(id: "c4", notation: "U' F", name: "Finish EO", detail: "The final U' and F leave every last-layer edge oriented.")
            ],
            handPlan: "Right ring finger owns D and D'. B' is a ring-finger pull. F2 is a single double push.",
            trap: "D moves here are part of the algorithm. Do not cancel them mentally as setup.",
            drill: "Drill D' F2 on its own until the bottom layer returns exactly."
        ),
        ZBWalkthrough(
            id: "zbls-04",
            title: "ZBLS 04 · Corner First",
            goal: "Lock a corner already over its slot, then use D to bring the edge in without disturbing solved pairs.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' D'", name: "Corner lock", detail: "R' opens just enough, then D' shifts the keyhole under the corner."),
                ZBWalkthroughChunk(id: "c2", notation: "L F L'", name: "Edge delivery", detail: "The left trigger takes the edge while the corner stays pinned."),
                ZBWalkthroughChunk(id: "c3", notation: "D R2", name: "Rebuild slot", detail: "D restores the bottom layer and R2 closes the pair in one wrist snap."),
                ZBWalkthroughChunk(id: "c4", notation: "U R'", name: "Final insert", detail: "U aligns the last layer and R' finishes insertion with the cross intact.")
            ],
            handPlan: "Right ring for D', left wrist for L, right wrist double on R2.",
            trap: "Compare with case 03: this one starts from the corner side, not the edge side.",
            drill: "Call corner-first or edge-first before choosing the algorithm."
        ),
        ZBWalkthrough(
            id: "zbls-07",
            title: "ZBLS 07 · Side Insert",
            goal: "Handle a pair straddling the slot by alternating hands cleanly before the final insert.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "L R' F' L'", name: "Split the pair", detail: "Alternating L and R' opens both sides while F' starts the edge flip."),
                ZBWalkthroughChunk(id: "c2", notation: "R U2", name: "Line up", detail: "Right wrist closes, then the U2 double flick aligns the separated pieces."),
                ZBWalkthroughChunk(id: "c3", notation: "L F' L'", name: "Side insert", detail: "The left-side trigger inserts the pair and completes edge orientation.")
            ],
            handPlan: "Left wrist, right wrist, left thumb, left wrist, right wrist, right-index double flick.",
            trap: "Losing handedness in the alternating opening is the usual failure. Slow it down first.",
            drill: "Say left-right-left-left-right-U2 out loud while executing."
        ),
        ZBWalkthrough(
            id: "zbls-42",
            title: "ZBLS 42 · Quick Insert",
            goal: "Use a familiar R U' R' opening to insert the pair and hide the EO cost in a left-side finish.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U' R'", name: "Familiar opening", detail: "R opens, left index U', R' closes around the target pieces."),
                ZBWalkthroughChunk(id: "c2", notation: "F' L'", name: "Left setup", detail: "Left thumb and left wrist take the pair away from the slot."),
                ZBWalkthroughChunk(id: "c3", notation: "U2 L F", name: "Insert and orient", detail: "U2 double flick aligns, L inserts, and final F leaves the cross up.")
            ],
            handPlan: "Right wrist up, left-index U', right wrist down, then left-thumb F' and left-side insert.",
            trap: "Skipping the final F leaves F2L solved but the edges unoriented.",
            drill: "After every rep, verify the yellow cross before moving on."
        ),
        ZBWalkthrough(
            id: "zbll-t-01",
            title: "ZBLL T1 · AlgDB T #1",
            goal: "Solve a T-shaped corner case and its edge cycle in one algorithm with a final frame rotation.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' U R U2 R'", name: "First corner setup", detail: "Opens the right slot and starts the T corner shape while U2 aligns the top."),
                ZBWalkthroughChunk(id: "c2", notation: "U2 R' U' R U' R'", name: "Edge cycle", detail: "Alternating U2, U' and right triggers swap the edges without touching F2L."),
                ZBWalkthroughChunk(id: "c3", notation: "U2 R U2 R", name: "Finish corners", detail: "Two U2 double flicks with closing R moves settle the corner orientation."),
                ZBWalkthroughChunk(id: "c4", notation: "y", name: "Frame restore", detail: "The final y is part of the case; it returns the cube to your normal grip.")
            ],
            handPlan: "Right wrist rolls with small U flicks. Both U2 turns are index-middle double flicks.",
            trap: "The trailing y is not optional. Skipping it leaves the top layer correct but the cube facing the wrong way.",
            drill: "Drill T1 and T2 side by side so the split happens during recognition."
        ),
        ZBWalkthrough(
            id: "zbll-t-02",
            title: "ZBLL T2 · AlgDB T #2",
            goal: "Distinguish the second T edge cycle from T1 and execute the same corner shape with a different U rhythm.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' U R U2 R'", name: "Shared T opening", detail: "Identical to T1, so the decision point comes after this chunk."),
                ZBWalkthroughChunk(id: "c2", notation: "U' R U2 R'", name: "Second cycle", detail: "A single U' instead of U2 changes which edges swap."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R U' R'", name: "Closing pair", detail: "Two left-index U' flicks and right triggers finish the permutation."),
                ZBWalkthroughChunk(id: "c4", notation: "U R y", name: "Final alignment", detail: "Right-index U and the y rotation restore the solved frame.")
            ],
            handPlan: "Keep the right wrist loose. Let the left index own both U' turns.",
            trap: "A missed U' here changes the edge cycle, not just the AUF.",
            drill: "Run T1, T2, T1, T2 and call the difference before each start."
        ),
        ZBWalkthrough(
            id: "zbll-u-01",
            title: "ZBLL U1 · AlgDB U #1",
            goal: "Use the rotated-frame version of a U-family case to orient corners and permute edges in one run.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "y'", name: "Frame setup", detail: "Rotates the cube so the U bar matches this algorithm's diagram."),
                ZBWalkthroughChunk(id: "c2", notation: "R' U2 R' U2 R", name: "Corner stack", detail: "Repeated U2 double flicks with R' triggers build the U corner shape."),
                ZBWalkthroughChunk(id: "c3", notation: "U R' U R", name: "Edge alignment", detail: "Single U flicks swap the surrounding edges while the corners hold."),
                ZBWalkthroughChunk(id: "c4", notation: "U2 R U2 R'", name: "Second stack", detail: "Another U2 pair finishes the corner orientation."),
                ZBWalkthroughChunk(id: "c5", notation: "U' R", name: "Final AUF", detail: "Left-index U' and the last R trigger lock the case.")
            ],
            handPlan: "Rotate first, then use index-middle for every U2. Do not regrip before the last R'.",
            trap: "The leading y' is part of the algorithm, not a comfort rotation.",
            drill: "Compare U1 and U2 execution time before choosing a default."
        ),
        ZBWalkthrough(
            id: "zbll-u-02",
            title: "ZBLL U2 · AlgDB U #2",
            goal: "Solve the same U family without a rotation, using repeated R2 and U2 engines.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U2 R'", name: "Open and close", detail: "Opens the slot, double-flicks U2, then closes in home grip."),
                ZBWalkthroughChunk(id: "c2", notation: "U2 R2", name: "Double swap", detail: "R2 and U2 exchange opposite top-layer pieces at once."),
                ZBWalkthroughChunk(id: "c3", notation: "U R' U R'", name: "First cycle", detail: "Right-index U moves and R' triggers walk the edges around."),
                ZBWalkthroughChunk(id: "c4", notation: "U' R U R", name: "Reverse cycle", detail: "Left-index U' reverses the flow while R and R keep the frame stable."),
                ZBWalkthroughChunk(id: "c5", notation: "U2 R2", name: "Final swap", detail: "The closing double swap leaves the U corners and edges solved.")
            ],
            handPlan: "Right wrist double turns must end in home grip or the next U2 flick will be late.",
            trap: "R2 is one wrist snap. Do not turn it as two separate R moves.",
            drill: "Drill R2 U2 pairs until they feel like one rhythm."
        ),
        ZBWalkthrough(
            id: "zbll-l-01",
            title: "ZBLL L1 · AlgDB L #1",
            goal: "Solve an L-shaped corner case with a trailing y' that restores the solving grip.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R U2 R' U2 R'", name: "L block setup", detail: "The first U2 and R' pair build the L shape while keeping the right hand anchored."),
                ZBWalkthroughChunk(id: "c2", notation: "U' R U R", name: "Edge walk", detail: "Left-index U' and right triggers cycle the edges around the block."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R' U2 R' U2 R", name: "Close the L", detail: "A second U2 pair completes the corner orientation."),
                ZBWalkthroughChunk(id: "c4", notation: "y'", name: "Frame restore", detail: "Return to your normal front face without disturbing the solved layer.")
            ],
            handPlan: "U2 uses index plus middle. The final y' uses both hands.",
            trap: "Do not switch to a mirror mid-alg just because L cases feel awkward.",
            drill: "Keep L1 and L2 in one bucket and compare first-move decisions."
        ),
        ZBWalkthrough(
            id: "zbll-l-02",
            title: "ZBLL L2 · AlgDB L #2",
            goal: "Use extra R2 turns to reverse the edge order of the L shape while keeping the same corner family.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R2 U R'", name: "Double open", detail: "R2 changes the edge order immediately; U aligns the top layer."),
                ZBWalkthroughChunk(id: "c2", notation: "U R' U2 R'", name: "Corner climb", detail: "The U2 double flick and R' triggers build the mirrored L shape."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R' U R2", name: "Edge reversal", detail: "Two single U flicks and an R2 swap the edges back into place."),
                ZBWalkthroughChunk(id: "c4", notation: "U R U' R2", name: "Final pair", detail: "The last R2 closes the permutation with the L corners solved."),
                ZBWalkthroughChunk(id: "c5", notation: "y", name: "Frame restore", detail: "The trailing y brings you back to the original grip.")
            ],
            handPlan: "Right wrist doubles at a steady rhythm. Keep U flicks small between them.",
            trap: "The first R2 is the decision point between L1 and L2.",
            drill: "Five reps L1, five reps L2, then random mix."
        ),
        ZBWalkthrough(
            id: "zbll-h-01",
            title: "ZBLL H1 · AlgDB H #1",
            goal: "Solve the H edge pattern with a steady repeated U' rhythm after setting the frame.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "y", name: "Frame setup", detail: "Rotates the H case into the expected front alignment."),
                ZBWalkthroughChunk(id: "c2", notation: "R U2 R'", name: "Initial open", detail: "A U2 double flick opens and closes the right slot cleanly."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R U' R'", name: "First U' run", detail: "Left-index U' flicks pull the H edges into their swap positions."),
                ZBWalkthroughChunk(id: "c4", notation: "U' R' U' R U' R'", name: "Second U' run", detail: "The longer run completes the H pattern without a PLL."),
                ZBWalkthroughChunk(id: "c5", notation: "U2 R", name: "Final AUF", detail: "U2 double flick and the last R trigger finish the case.")
            ],
            handPlan: "Keep a steady right-wrist and left-index U' rhythm; do not speed up mid-run.",
            trap: "Lose count of the U' flicks and the H pattern lands one turn short.",
            drill: "Count U' flicks out loud during slow reps, then remove the voice."
        ),
        ZBWalkthrough(
            id: "zbll-h-02",
            title: "ZBLL H2 · AlgDB H #2",
            goal: "Use the short H case once recognition is instant and the repeated U rhythm is reliable.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' U' R", name: "Reverse open", detail: "R' closes, left index U' aligns, R reopens the slot."),
                ZBWalkthroughChunk(id: "c2", notation: "U' R' U", name: "Edge swap", detail: "A U' and R' pair starts the H edge exchange."),
                ZBWalkthroughChunk(id: "c3", notation: "R U' R'", name: "Second swap", detail: "Right-index U' closes the opposite side of the H pattern."),
                ZBWalkthroughChunk(id: "c4", notation: "U2 R", name: "Final AUF", detail: "U2 double flick and R bring the last layer home.")
            ],
            handPlan: "Right wrist down-up-down with alternating U and U' flicks; finish on U2.",
            trap: "H2 is short but easy to misread as H1 under time pressure.",
            drill: "Compare H1 and H2 speed over twenty random H cases."
        ),
        ZBWalkthrough(
            id: "zbll-pi-01",
            title: "ZBLL Pi1 · AlgDB Pi #1",
            goal: "Solve a Pi-shaped corner case with a double-rotation finish that restores the normal grip.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' U' R", name: "Reverse trigger", detail: "Opens the case with left-index U' and a right-wrist close."),
                ZBWalkthroughChunk(id: "c2", notation: "U R U2 R'", name: "Pi build", detail: "The U2 double flick builds the three-corner Pi block."),
                ZBWalkthroughChunk(id: "c3", notation: "U' R U' R2", name: "Edge cycle", detail: "Two U' flicks and an R2 swap the top edges around the block."),
                ZBWalkthroughChunk(id: "c4", notation: "U2 R", name: "Corner close", detail: "Final U2 and R settle the oriented corners."),
                ZBWalkthroughChunk(id: "c5", notation: "y2", name: "Frame restore", detail: "The y2 is part of the algorithm and returns the cube to your solving face.")
            ],
            handPlan: "Right wrist rolls with a U2 double flick, then a controlled y2 with both hands.",
            trap: "Pi and U look similar. Read the three-corner block before the edge cycle.",
            drill: "Set Pi and U cases side by side and name them without executing."
        ),
        ZBWalkthrough(
            id: "zbll-pi-02",
            title: "ZBLL Pi2 · AlgDB Pi #2",
            goal: "Use repeated R2 turns to solve the Pi edge pattern while preserving the three-corner block.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "R' U2 R2", name: "Double setup", detail: "R' opens, U2 double flick aligns, R2 starts the Pi edge swap."),
                ZBWalkthroughChunk(id: "c2", notation: "U R2", name: "First swap", detail: "Right-index U and R2 move the next edge pair."),
                ZBWalkthroughChunk(id: "c3", notation: "U R2 U2 R'", name: "Second swap", detail: "Another R2 plus U2 completes the cycle and closes the right layer."),
                ZBWalkthroughChunk(id: "c4", notation: "y2", name: "Frame restore", detail: "The final y2 brings the cube back to your normal front.")
            ],
            handPlan: "Right wrist double turns at a steady rhythm; avoid regripping between them.",
            trap: "R2 is one snap. Two separate R moves change the case.",
            drill: "Drill R2 U R2 U2 R' as a single chunk."
        ),
        ZBWalkthrough(
            id: "zbll-su-03",
            title: "ZBLL Sune · AlgDB S #3",
            goal: "Bridge full OLL into ZBLL by using the Sune trigger you already know after an EO-solved F2L.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "y", name: "Frame setup", detail: "Rotates the Sune case so the headlights match the familiar trigger."),
                ZBWalkthroughChunk(id: "c2", notation: "R U R' U", name: "First sexy", detail: "The opening sexy move starts orienting the Sune corners."),
                ZBWalkthroughChunk(id: "c3", notation: "R U2 R'", name: "Sune close", detail: "U2 double flick and R' finish corners and leave the edges solved."),
                ZBWalkthroughChunk(id: "c4", notation: "y", name: "Frame restore", detail: "Return to the original grip with both hands.")
            ],
            handPlan: "Sexy, sexy, U2 close. The U2 is index then middle, never one finger.",
            trap: "With edges already oriented, this same trigger solves the entire last layer. No PLL follows.",
            drill: "Run Sune ZBLL immediately after a ZBLS rep that produced a cross."
        ),
        ZBWalkthrough(
            id: "zbll-as-03",
            title: "ZBLL Anti-Sune · AlgDB AS #3",
            goal: "Solve the mirrored Sune corner shape with a left-hand trigger and a y2 restore.",
            chunks: [
                ZBWalkthroughChunk(id: "c1", notation: "L U2 L'", name: "Left antisune open", detail: "Left wrist opens, U2 double flick aligns, left wrist closes."),
                ZBWalkthroughChunk(id: "c2", notation: "U' L U' L'", name: "Mirror run", detail: "Left-index U' turns and left triggers finish the mirrored corner shape."),
                ZBWalkthroughChunk(id: "c3", notation: "y2", name: "Frame restore", detail: "The y2 returns the cube to your normal solving face.")
            ],
            handPlan: "Left wrist leads, U2 uses index plus middle, left index owns both U' turns.",
            trap: "Headlights point toward you for Anti-Sune and away for Sune. Mixing them is the common error.",
            drill: "Drill Sune and Anti-Sune back to back until the headlight read is instant."
        )
    ]

    static func walkthrough(for lessonID: String) -> ZBWalkthrough? {
        all.first { $0.id == lessonID }
    }
}


