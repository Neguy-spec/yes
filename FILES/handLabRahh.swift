import SwiftUI

enum HandLabFamily: String, CaseIterable, Identifiable {
    case triggers
    case flows
    case f2l
    case oll
    case pll
    case slices
    case control
    case advanced

    var id: String { rawValue }

    var title: String {
        switch self {
        case .triggers: return "Triggers"
        case .flows: return "Flows"
        case .f2l: return "F2L Hands"
        case .oll: return "OLL Hands"
        case .pll: return "PLL Hands"
        case .slices: return "Slices"
        case .control: return "Control"
        case .advanced: return "Advanced"
        }
    }

    var icon: String {
        switch self {
        case .triggers: return "hand.point.up.left.fill"
        case .flows: return "wave.3.right"
        case .f2l: return "square.grid.2x2.fill"
        case .oll: return "sun.max.fill"
        case .pll: return "arrow.triangle.2.circlepath"
        case .slices: return "arrow.left.and.right"
        case .control: return "rotate.3d"
        case .advanced: return "sparkles"
        }
    }

    var color: Color {
        switch self {
        case .triggers: return .blue
        case .flows: return .purple
        case .f2l: return .teal
        case .oll: return .orange
        case .pll: return .pink
        case .slices: return .indigo
        case .control: return .green
        case .advanced: return .red
        }
    }
}

struct HandTutorial: Identifiable, Hashable {
    let id: String
    let title: String
    let family: HandLabFamily
    let notation: String
    let hand: FingerHand
    let fingers: String
    let grip: String
    let motion: String
    let cues: [String]
    let mistakes: [String]
    let drill: String
    let reps: String
    let targetTPS: String

    var moves: [CubeMove] {
        AlgorithmParser.parse(notation)
    }
}

enum HandLab {
    static let all: [HandTutorial] = [
        HandTutorial(
            id: "r-trigger",
            title: "Right R Trigger",
            family: .triggers,
            notation: "R",
            hand: .right,
            fingers: "Index + middle",
            grip: "Home grip, thumbs stay on F and D",
            motion: "Right wrist rolls up, index and middle stay locked on R surface.",
            cues: ["Hit with the fingertips, not the palm", "Stop the face parallel to the floor", "Release back to the same grip"],
            mistakes: ["Wrist collapses inward", "Thumb lifts off the front", "Regrip before the next move"],
            drill: "R R' R R' ×10, then R2 R2 ×10",
            reps: "10 clean pairs",
            targetTPS: "10–14 TPS"
        ),
        HandTutorial(
            id: "r-prime-trigger",
            title: "Right R' Trigger",
            family: .triggers,
            notation: "R'",
            hand: .right,
            fingers: "Index + middle",
            grip: "Home grip, right forearm loose",
            motion: "Wrist rolls down, fingertips pull R back to its start.",
            cues: ["Let the wrist drop instead of pushing with the arm", "Keep the R face square", "Land softly on the same two fingers"],
            mistakes: ["Using the whole hand as a paddle", "Turning past 90 degrees", "Tensing the thumb"],
            drill: "R' R R' R ×10",
            reps: "10 clean pairs",
            targetTPS: "10–14 TPS"
        ),
        HandTutorial(
            id: "r2-double",
            title: "Right R2 Double",
            family: .triggers,
            notation: "R2",
            hand: .right,
            fingers: "Index + middle",
            grip: "Home grip, no repositioning",
            motion: "One continuous wrist snap: 90°, 180°, stop.",
            cues: ["Flick through, do not push slowly", "Middle finger finishes the turn", "Freeze at 180°"],
            mistakes: ["Stopping at 90° and regripping", "Rotating the whole forearm", "Overshooting to 270°"],
            drill: "R2 U2 R2 U2 ×6",
            reps: "6 rounds",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "u-index-flick",
            title: "U Index Flick",
            family: .triggers,
            notation: "U",
            hand: .right,
            fingers: "Right index",
            grip: "Left hand holds the cube, right hand stays on R",
            motion: "Right index flicks the back U sticker from right to left.",
            cues: ["Contact UBR, not the center", "Flick sideways, not downward", "Return index to R immediately"],
            mistakes: ["Dragging the finger across three stickers", "Lifting the right hand off R", "Using the thumb"],
            drill: "R U R' U' ×12",
            reps: "12 repetitions",
            targetTPS: "10–14 TPS"
        ),
        HandTutorial(
            id: "u-prime-left-index",
            title: "U' Left Index Return",
            family: .triggers,
            notation: "U'",
            hand: .left,
            fingers: "Left index",
            grip: "Right hand stays anchored on R",
            motion: "Left index flicks the front U sticker from left to right.",
            cues: ["Use UFL as the contact point", "Opposite direction from the right U flick", "Do not release the right hand"],
            mistakes: ["Using the right hand for every U turn", "Flicking with the middle finger", "Rotating the cube to avoid the left hand"],
            drill: "R U R' U' ×12, alternating U and U' lead",
            reps: "12 repetitions",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "u2-double-flick",
            title: "U2 Double Flick",
            family: .triggers,
            notation: "U2",
            hand: .right,
            fingers: "Index then middle",
            grip: "Right hand home, left hand still",
            motion: "Index flick starts U2, middle flick finishes it without pause.",
            cues: ["Two taps, one motion", "The middle finger replaces the index", "No full-hand swat"],
            mistakes: ["Using only the index", "Stopping halfway", "Moving the whole wrist twice"],
            drill: "R U2 R' U2 ×8",
            reps: "8 rounds",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "l-trigger",
            title: "Left L Trigger",
            family: .triggers,
            notation: "L",
            hand: .left,
            fingers: "Left index + middle",
            grip: "Left thumb anchors on B or D",
            motion: "Left wrist rolls up without a y rotation.",
            cues: ["Mirror the right R trigger", "Keep both thumbs down", "Turn the face, not the cube"],
            mistakes: ["Rotating y to make it a right trigger", "Lifting the left elbow", "Losing the B/D anchor"],
            drill: "L' U' L U ×10",
            reps: "10 repetitions",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "l-prime-trigger",
            title: "Left L' Trigger",
            family: .triggers,
            notation: "L'",
            hand: .left,
            fingers: "Left index + middle",
            grip: "Home grip on the left side",
            motion: "Left wrist rolls down and returns to neutral.",
            cues: ["Index leads the drop", "Keep the left thumb anchored", "Stop square at 90°"],
            mistakes: ["Using a y2 instead", "Grabbing the whole cube", "Over-rotating into the palm"],
            drill: "L' U' L U ×10",
            reps: "10 repetitions",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "sexy-move",
            title: "Sexy Move Flow",
            family: .flows,
            notation: "R U R' U'",
            hand: .both,
            fingers: "Right wrist + both indexes",
            grip: "Home grip for all four moves",
            motion: "R rolls, right index U, R' rolls back, left index U'.",
            cues: ["Four moves, one rhythm", "Right hand never leaves R", "Left index owns U'"],
            mistakes: ["Pause after R", "Use the right index for U'", "Regrip between R and R'"],
            drill: "Sexy ×6, smooth then fast",
            reps: "6 clean cycles",
            targetTPS: "10–14 TPS"
        ),
        HandTutorial(
            id: "reverse-sexy",
            title: "Reverse Sexy Flow",
            family: .flows,
            notation: "U R U' R'",
            hand: .both,
            fingers: "Left index + right wrist",
            grip: "Right hand preloaded on R",
            motion: "Left index U, R opens, left index U', R' closes.",
            cues: ["U starts the pair", "Feel the wrist load before R", "End exactly at home grip"],
            mistakes: ["Starting with the right index", "Rushing the final R'", "Letting the cube tilt"],
            drill: "U R U' R' ×6",
            reps: "6 clean cycles",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "sledgehammer",
            title: "Sledgehammer",
            family: .flows,
            notation: "R' F R F'",
            hand: .right,
            fingers: "Right wrist + right thumb",
            grip: "Right thumb floating on F",
            motion: "R' opens, thumb pushes F, R closes, thumb lifts F'.",
            cues: ["Thumb does the F and F'", "No cube rotation", "Keep the right wrist circular"],
            mistakes: ["Pushing F with the index", "Unanchoring the left hand", "Stopping between R and F"],
            drill: "Sledge ×6",
            reps: "6 clean cycles",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "hedgeslammer",
            title: "Hedgeslammer",
            family: .flows,
            notation: "F R' F' R",
            hand: .right,
            fingers: "Right index + right thumb",
            grip: "Index on F, thumb ready underneath",
            motion: "F pushes with index, thumb lifts F', wrist closes with R.",
            cues: ["Mirror of sledgehammer", "Index owns the first F", "Thumb never leaves the cube"],
            mistakes: ["Using two hands for F", "Pausing before R", " twisting the cube"],
            drill: "Hedge ×6",
            reps: "6 clean cycles",
            targetTPS: "8–11 TPS"
        ),
        HandTutorial(
            id: "left-sexy",
            title: "Left Sexy Mirror",
            family: .flows,
            notation: "L' U' L U",
            hand: .left,
            fingers: "Left wrist + both indexes",
            grip: "Left hand home, no y rotation",
            motion: "Left wrist opens, left index U', left wrist closes, right index U.",
            cues: ["Treat it as a mirror, not a rotation", "Right index finishes U", "Keep the cube square"],
            mistakes: ["Doing y U R U' R'", "Losing the left anchor", "Using the wrong U finger"],
            drill: "Left sexy ×6",
            reps: "6 clean cycles",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "r-u-r-prime",
            title: "R U R' Pair",
            family: .flows,
            notation: "R U R'",
            hand: .both,
            fingers: "Right wrist + right index",
            grip: "Home grip, left hand stable",
            motion: "Open slot, U with right index, close slot.",
            cues: ["Open fast, close faster", "Keep the pair visible", "No pause at R"],
            mistakes: ["Turning U with the left hand here", "Looking at the whole cube", "Regripping on R'"],
            drill: "R U R' ×10",
            reps: "10 repetitions",
            targetTPS: "10–14 TPS"
        ),
        HandTutorial(
            id: "r-prime-u-prime-r",
            title: "R' U' R Pair",
            family: .flows,
            notation: "R' U' R",
            hand: .both,
            fingers: "Right wrist + left index",
            grip: "Home grip, right thumb down",
            motion: "Close slot, U' with left index, reopen with R.",
            cues: ["Left index is the U' trigger", "R' and R are one motion pair", "Hold the grip"],
            mistakes: ["Using right index for U'", "Pausing after R'", "Rotating y"],
            drill: "R' U' R ×10",
            reps: "10 repetitions",
            targetTPS: "10–13 TPS"
        ),
        HandTutorial(
            id: "split-insert",
            title: "Split Pair Insert",
            family: .f2l,
            notation: "U R U' R'",
            hand: .both,
            fingers: "Both indexes + right wrist",
            grip: "Home grip, eyes on the slot",
            motion: "Hide the corner with U, open with R, restore with U', close with R'.",
            cues: ["Track the corner, not the edge", "Open only as wide as needed", "Close with one wrist snap"],
            mistakes: ["Turning U before locating the corner", "Overshooting R", "Losing the paired pair"],
            drill: "Set up 5 split pairs, solve each blind",
            reps: "5 pairs",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "split-hide",
            title: "Split Pair Hide",
            family: .f2l,
            notation: "R U R'",
            hand: .both,
            fingers: "Right wrist + right index",
            grip: "Home grip",
            motion: "Open the slot, slide the corner away with U, close.",
            cues: ["Pair first, insert second", "Keep the edge in sight", "No y rotation"],
            mistakes: ["Inserting an unpaired edge", "Using y to find the slot", "Slow U"],
            drill: "R U R' from 6 angles",
            reps: "6 angles",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "keyhole-three",
            title: "Keyhole Three Insert",
            family: .f2l,
            notation: "D R U' R' D'",
            hand: .both,
            fingers: "Right ring + indexes",
            grip: "Right hand home, left hand steady",
            motion: "Open the bottom corner with D, use the slot as a keyhole, restore D'.",
            cues: ["Keep one D-layer corner open", "Ring finger owns D and D'", "Restore before looking away"],
            mistakes: ["Moving both bottom corners", "Using the thumb for D", "Forgetting the restore"],
            drill: "3 keyhole inserts in a row",
            reps: "3 inserts",
            targetTPS: "7–10 TPS"
        ),
        HandTutorial(
            id: "back-slot-pair",
            title: "Back Slot Pair",
            family: .f2l,
            notation: "B' U' B",
            hand: .both,
            fingers: "Right index + left index",
            grip: "Right hand reaches B, left hand anchors U",
            motion: "Open the back slot, U' to align, close without rotating.",
            cues: ["Look at the back-right slot directly", "Thumb stays on the front", "B' is a pull, B is a push"],
            mistakes: ["Doing y to make it front", "Losing the front anchor", "Flicking B with the wrong finger"],
            drill: "B' U' B ×8",
            reps: "8 repetitions",
            targetTPS: "7–10 TPS"
        ),
        HandTutorial(
            id: "f2l-regripless",
            title: "Regrip-Free F2L",
            family: .f2l,
            notation: "R U R' U R U2 R'",
            hand: .both,
            fingers: "Right wrist + both indexes",
            grip: "Locked home grip through all seven moves",
            motion: "Sexy, sexy, then U2 with index-middle before R'.",
            cues: ["One grip for the whole insert", "Let the U2 double flick happen", "Eyes stay on the slot"],
            mistakes: ["Resetting hands before U2", "Looking at the whole cube", "Slowing on the final R'"],
            drill: "7-move insert ×6 from different angles",
            reps: "6 inserts",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "pair-rotation-free",
            title: "Rotation-Free Left Pair",
            family: .f2l,
            notation: "L U L'",
            hand: .left,
            fingers: "Left wrist + left index",
            grip: "Left hand home, right hand anchors",
            motion: "Open with L, U with left index, close with L'.",
            cues: ["No y, no y'", "Left wrist mirrors R", "Right hand stays still"],
            mistakes: ["Rotating to a right trigger", "Using right index for U", "Lifting the left hand"],
            drill: "L U L' ×10",
            reps: "10 repetitions",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "sune-hands",
            title: "Sune Hands",
            family: .oll,
            notation: "R U R' U R U2 R'",
            hand: .both,
            fingers: "Right wrist + index-middle",
            grip: "Home grip, right hand never leaves R",
            motion: "Sexy, sexy, U2 double flick, final R'.",
            cues: ["Rhythm: sexy sexy U2 close", "U2 uses index then middle", "Keep the headlights facing you"],
            mistakes: ["Regripping before U2", "Using one finger for U2", "Looking at the side stickers"],
            drill: "Sune ×4 clean, then ×4 fast",
            reps: "8 algorithms",
            targetTPS: "9–13 TPS"
        ),
        HandTutorial(
            id: "antisune-hands",
            title: "Antisune Hands",
            family: .oll,
            notation: "R U2 R' U' R U' R'",
            hand: .both,
            fingers: "Right wrist + both indexes",
            grip: "Home grip",
            motion: "Open, U2 double flick, close, left-index U', close again.",
            cues: ["U2 leads", "Left index owns both U' turns", " Finish with a crisp R'"],
            mistakes: ["Using right index for U'", "Slow U2", "Regrip on the last R'"],
            drill: "Antisune ×4",
            reps: "4 algorithms",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "double-sune",
            title: "Double Sune Flow",
            family: .oll,
            notation: "R U R' U R U2 R' U R U2 R'",
            hand: .both,
            fingers: "Right wrist + index-middle",
            grip: "Locked home grip",
            motion: "Sune rhythm into another shorter Sune tail.",
            cues: ["Chunk it as Sune + tail", "Do not reset between chunks", "U2 stays a double flick"],
            mistakes: ["Pausing after the first Sune", "Losing the chunk boundary", "Single-finger U2"],
            drill: "Double Sune ×4",
            reps: "4 algorithms",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "wide-r-oll",
            title: "Wide R OLL Trigger",
            family: .oll,
            notation: "r U R' U' r' F R F'",
            hand: .right,
            fingers: "Right wrist + thumb",
            grip: "Right hand wide on r, then home",
            motion: "Wide r opens two layers, sexy, wide r' restores, sledge finishes.",
            cues: ["r uses the same wrist as R", "Do not switch to two hands", "Sledge thumb takes F'"],
            mistakes: ["Doing r as R plus a separate M", "Regripping after r'", "Pausing before sledge"],
            drill: "Wide R OLL ×4",
            reps: "4 algorithms",
            targetTPS: "7–11 TPS"
        ),
        HandTutorial(
            id: "headlights-oll",
            title: "Headlight Set-Up",
            family: .oll,
            notation: "F R U R' U' F'",
            hand: .both,
            fingers: "Both indexes + right wrist",
            grip: "Right thumb ready on F",
            motion: "F opens, sexy, F' closes with the thumb.",
            cues: ["Set up the headlights first", "F' is a thumb lift", "Keep the cube square"],
            mistakes: ["Pushing F' with the index", "Rotating y to avoid F", "Slow sexy in the middle"],
            drill: "F sexy F' ×6",
            reps: "6 repetitions",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "t-perm-hands",
            title: "T Perm Hands",
            family: .pll,
            notation: "R U R' U' R' F R2 U' R' U' R U R' F'",
            hand: .both,
            fingers: "Right wrist + right thumb",
            grip: "Home grip, thumb takes the final F'",
            motion: "Sexy, R', F, R2, two U' turns, sexy, F'.",
            cues: ["Chunk: sexy / R' F R2 / U' U' / sexy / F'", "R2 is one wrist snap", "Final F' uses the thumb"],
            mistakes: ["Regripping before R2", "Using right index for U'", "Pushing final F' with the index"],
            drill: "T perm ×4",
            reps: "4 algorithms",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "jb-perm-hands",
            title: "Jb Perm Hands",
            family: .pll,
            notation: "R U R' F' R U R' U' R' F R2 U' R'",
            hand: .both,
            fingers: "Right wrist + right thumb",
            grip: "Home grip",
            motion: "Repeated right triggers with one sledge-style F'.",
            cues: ["Keep the right hand anchored", "F' is thumb-controlled", "R2 never gets two moves"],
            mistakes: ["Dropping the thumb", "Mixing in a U2", "Rotating at the end"],
            drill: "Jb perm ×4",
            reps: "4 algorithms",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "a-perm-ring",
            title: "A Perm Ring D",
            family: .pll,
            notation: "x R' U R' D2 R U' R' D2 R2 x'",
            hand: .both,
            fingers: "Right ring + right wrist",
            grip: "After x, left thumb anchors front",
            motion: "Ring finger pushes D2 while the right wrist handles R triggers.",
            cues: ["Ring finger owns D2", "Do not look at the D face", "Finish with one R2 snap"],
            mistakes: ["Using the middle finger for D2", "Regripping after x", "Slow D2"],
            drill: "A perm ×4",
            reps: "4 algorithms",
            targetTPS: "7–10 TPS"
        ),
        HandTutorial(
            id: "u-perm-flick",
            title: "U Perm U Flick",
            family: .pll,
            notation: "R2 U R U R' U' R' U' R' U R'",
            hand: .both,
            fingers: "Right wrist + both indexes",
            grip: "Home grip, no rotations",
            motion: "R2 opens, then a chained U rhythm with alternating U and U' flicks.",
            cues: ["Right index for U, left index for U'", "R2 stays one snap", "Keep the bar facing you"],
            mistakes: ["Using one index for every U", "Pausing after R2", "Rotating y to see the bar"],
            drill: "Ua and Ub ×4 each",
            reps: "8 algorithms",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "h-perm-m2",
            title: "H Perm M2 Engine",
            family: .pll,
            notation: "M2 U M2 U2 M2 U M2",
            hand: .both,
            fingers: "Ring + middle on M",
            grip: "Both thumbs anchor the front",
            motion: "M2 is a ring-middle double flick on the back slice.",
            cues: ["Ring then middle, not one push", "U2 uses the double flick", "Keep the cube flat"],
            mistakes: ["Using the index for M2", "Letting the cube tilt", "Pausing between M2 and U"],
            drill: "M2 U M2 ×6",
            reps: "6 cycles",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "z-perm-slices",
            title: "Z Perm Slice Engine",
            family: .pll,
            notation: "M2 U M2 U M' U2 M2 U2 M' U2",
            hand: .both,
            fingers: "Ring + middle on M",
            grip: "Thumbs anchor front, cube flat",
            motion: "Alternating M2 snaps with a single M' pull.",
            cues: ["M' is one controlled pull", "Do not use the index", "U2 always double flick"],
            mistakes: ["Turning M' into M2", "Tilting the cube", "Losing the thumb anchors"],
            drill: "M2 U M' U2 ×8",
            reps: "8 cycles",
            targetTPS: "7–11 TPS"
        ),
        HandTutorial(
            id: "m-slice-basics",
            title: "M Slice Basics",
            family: .slices,
            notation: "M M' M2",
            hand: .both,
            fingers: "Ring + middle",
            grip: "Thumbs on front-face corners",
            motion: "M follows L direction, M' follows R direction, M2 is a double flick.",
            cues: ["Think L for M, R for M'", "Flick with ring then middle", "Keep both thumbs down"],
            mistakes: ["Using the index finger", "Moving the whole hand", "Rotating the cube instead"],
            drill: "M M' M2 ×8",
            reps: "8 cycles",
            targetTPS: "8–12 TPS"
        ),
        HandTutorial(
            id: "e-slice",
            title: "E Slice Control",
            family: .slices,
            notation: "E E' E2",
            hand: .both,
            fingers: "Both ring fingers",
            grip: "Thumbs on top corners",
            motion: "E follows D direction, E' follows U direction.",
            cues: ["Ring fingers do the work", "Keep the top face level", "No thumb pushing"],
            mistakes: ["Using D turns instead", "Tilting the cube", "Crossing the fingers"],
            drill: "E E' E2 ×8",
            reps: "8 cycles",
            targetTPS: "6–9 TPS"
        ),
        HandTutorial(
            id: "s-slice",
            title: "S Slice Control",
            family: .slices,
            notation: "S S' S2",
            hand: .both,
            fingers: "Both middle fingers",
            grip: "Thumbs on bottom corners",
            motion: "S follows F direction, S' follows B direction.",
            cues: ["Middle fingers lead", "Keep the cube square", "Do not use R/L turns"],
            mistakes: ["Using F instead", "Regripping after S2", "Losing the bottom anchor"],
            drill: "S S' S2 ×8",
            reps: "8 cycles",
            targetTPS: "6–9 TPS"
        ),
        HandTutorial(
            id: "wide-l",
            title: "Wide L Trigger",
            family: .slices,
            notation: "l' U' l",
            hand: .left,
            fingers: "Left ring + middle",
            grip: "Left hand covers two layers",
            motion: "Wide L' opens, left index U', wide L closes.",
            cues: ["Use ring and middle together", "No separate M move", "Right hand anchors"],
            mistakes: ["Doing L' plus M by hand", "Using only the index", "Rotating y"],
            drill: "l' U' l ×8",
            reps: "8 repetitions",
            targetTPS: "7–10 TPS"
        ),
        HandTutorial(
            id: "y-rotation",
            title: "Clean y Rotation",
            family: .control,
            notation: "y",
            hand: .both,
            fingers: "Both hands push-pull",
            grip: "Loose grip, cube held at corners",
            motion: "Right hand pushes U back while left hand pulls it forward.",
            cues: ["Rotate around the U-D axis", "Hands move together", "Stop square"],
            mistakes: ["Gripping too tight", "Rotating around a corner", "Losing the front reference"],
            drill: "y y' y2 ×10",
            reps: "10 cycles",
            targetTPS: "Smooth over speed"
        ),
        HandTutorial(
            id: "x-rotation",
            title: "Clean x Rotation",
            family: .control,
            notation: "x",
            hand: .both,
            fingers: "Both hands push-pull",
            grip: "Thumbs loose",
            motion: "Roll the cube forward around R-L, like an R turn of the whole cube.",
            cues: ["Use for A perms and F/B work", "Keep the roll level", "Land on the exact face"],
            mistakes: ["Half-rotating and regripping", "Tilting sideways", "Using one hand only"],
            drill: "x x' x2 ×10",
            reps: "10 cycles",
            targetTPS: "Smooth over speed"
        ),
        HandTutorial(
            id: "z-rotation",
            title: "Clean z Rotation",
            family: .control,
            notation: "z",
            hand: .both,
            fingers: "Both hands push-pull",
            grip: "Loose, fingers underneath",
            motion: "Roll the cube around F-B, like an F turn of the whole cube.",
            cues: ["Use sparingly", "Keep the front face centered", "Return to home grip"],
            mistakes: ["Over-rotating", "Losing the front face", "Grabbing with the palms"],
            drill: "z z' z2 ×10",
            reps: "10 cycles",
            targetTPS: "Smooth over speed"
        ),
        HandTutorial(
            id: "lazy-cue",
            title: "Lazy Finger Cue",
            family: .control,
            notation: "R U R' U' R U R' U'",
            hand: .both,
            fingers: "Minimum finger travel",
            grip: "Almost no grip change",
            motion: "Each finger returns to its home contact point before the next move.",
            cues: ["Shortest possible finger path", "No hovering hands", "No visual check between moves"],
            mistakes: ["Lifting the hand between moves", "Over-flicking", "Tensing after every trigger"],
            drill: "Sexy ×20 with eyes closed on the last 5",
            reps: "20 repetitions",
            targetTPS: "11–15 TPS"
        ),
        HandTutorial(
            id: "comm-finger-plan",
            title: "Commutator Finger Plan",
            family: .advanced,
            notation: "R U R' U' R' F R2 F'",
            hand: .both,
            fingers: "Right wrist + thumb",
            grip: "Plan the grip before moving",
            motion: "Treat the alg as A B A' B' chunks with one hand plan for each chunk.",
            cues: ["Name the interchange before executing", "Keep the buffer finger fixed", "Pause only at chunk borders"],
            mistakes: ["Executing before planning", "Changing grip mid-interchange", "Rushing the insert"],
            drill: "Plan 3 seconds, execute, replay from memory",
            reps: "10 chains",
            targetTPS: "Accuracy first"
        ),
        HandTutorial(
            id: "blindfold-trigger-memory",
            title: "Blindfold Trigger Memory",
            family: .advanced,
            notation: "R U R' U' R' F R2 F'",
            hand: .both,
            fingers: "Muscle-memory sequence",
            grip: "Fixed home grip",
            motion: "Say the letter pair, close eyes, execute without looking.",
            cues: ["Recall the target before the trigger", "Use the same triggers every time", "Check after, not during"],
            mistakes: ["Opening eyes mid-alg", "Changing the trigger for comfort", "Skipping the buffer check"],
            drill: "5 letter pairs with eyes closed",
            reps: "5 pairs",
            targetTPS: "Accuracy first"
        ),
        HandTutorial(
            id: "speed-saturation",
            title: "Speed Saturation",
            family: .advanced,
            notation: "R U R' U' R U R' U' R U R' U' R U R' U' R U R' U'",
            hand: .both,
            fingers: "All learned triggers",
            grip: "One grip for the entire run",
            motion: "Run the same trigger past the point of comfort to build control.",
            cues: ["Stop on the first sloppy move", "Breathe, then restart", "Track TPS and error count"],
            mistakes: ["Pushing through errors", "Shaking out the hand mid-run", "Ignoring grip decay"],
            drill: "30 seconds on, 30 seconds off ×4",
            reps: "4 rounds",
            targetTPS: "Personal max minus 1"
        )
    ]
}

struct HandLabView: View {
    @State private var family: HandLabFamily = .triggers
    @State private var query: String = ""

    private var tutorials: [HandTutorial] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return HandLab.all.filter { tutorial in
            guard tutorial.family == family else { return false }
            guard !needle.isEmpty else { return true }
            return tutorial.title.lowercased().contains(needle)
                || tutorial.notation.lowercased().contains(needle)
                || tutorial.motion.lowercased().contains(needle)
                || tutorial.fingers.lowercased().contains(needle)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "hand.point.up.left.fill")
                    .font(.title2)
                    .foregroundColor(.pink)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hand Lab")
                        .font(.headline)
                    Text("Slow motion first. Speed is a reward for clean fingers.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }

            TextField("Search a trigger, finger, or algorithm", text: $query)
                .textFieldStyle(.roundedBorder)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(HandLabFamily.allCases) { option in
                        Button(action: { family = option }) {
                            HStack(spacing: 5) {
                                Image(systemName: option.icon)
                                Text(option.title)
                            }
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(family == option ? option.color.opacity(0.22) : Color(.tertiarySystemBackground))
                            .foregroundColor(family == option ? option.color : .primary)
                            .cornerRadius(10)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            Text("\(tutorials.count) tutorials in \(family.title)")
                .font(.caption2.weight(.semibold))
                .foregroundColor(.secondary)

            ForEach(tutorials) { tutorial in
                NavigationLink(destination: HandTutorialDetailView(tutorial: tutorial)) {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(family.color.opacity(0.16))
                                .frame(width: 44, height: 44)
                            Image(systemName: tutorial.family.icon)
                                .foregroundColor(family.color)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(tutorial.title)
                                    .font(.subheadline.weight(.semibold))
                                Spacer()
                                Text(tutorial.hand.rawValue)
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(TrainerTheme.handColor(tutorial.hand))
                            }
                            Text(tutorial.notation)
                                .font(.caption.monospaced().weight(.medium))
                                .foregroundColor(.accentColor)
                                .lineLimit(1)
                            Text(tutorial.motion)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct HandTutorialDetailView: View {
    let tutorial: HandTutorial

    @StateObject private var controller = CubeSceneController()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(tutorial.title)
                        .font(.title3.weight(.bold))
                    Text(tutorial.notation)
                        .font(.subheadline.monospaced().weight(.semibold))
                        .foregroundColor(.accentColor)
                    HStack(spacing: 8) {
                        Label(tutorial.hand.rawValue, systemImage: "hand.point.up.left.fill")
                        Label(tutorial.fingers, systemImage: "figure.hand.circle")
                        Label(tutorial.targetTPS, systemImage: "bolt.fill")
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                }

                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color(.secondarySystemBackground))
                    Cube3DView(controller: controller)
                        .frame(height: 220)
                    Button(action: { controller.resetCamera() }) {
                        Label("Reset View", systemImage: "view.3d")
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 6)
                            .background(.ultraThinMaterial)
                            .cornerRadius(9)
                    }
                    .padding(10)
                }
                .frame(height: 220)

                HStack(spacing: 10) {
                    Button(action: { controller.applySandboxScramble(tutorial.moves) }) {
                        Label("Show Shape", systemImage: "cube.fill")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(11)
                    }
                    Button(action: { controller.resetSandboxSolved() }) {
                        Label("Solved", systemImage: "arrow.counterclockwise")
                            .font(.caption.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(11)
                    }
                }

                coachingBlock(title: "Grip", icon: "hand.raised.fingers.spread.fill", color: .blue, lines: [tutorial.grip])
                coachingBlock(title: "Motion", icon: "wave.3.right", color: tutorial.family.color, lines: [tutorial.motion])
                coachingBlock(title: "Slow-motion cues", icon: "eye.fill", color: .green, lines: tutorial.cues)
                coachingBlock(title: "Regrip traps", icon: "exclamationmark.triangle.fill", color: .orange, lines: tutorial.mistakes)
                coachingBlock(title: "Drill", icon: "target", color: .purple, lines: [tutorial.drill, tutorial.reps])
            }
            .padding()
        }
        .navigationTitle(tutorial.title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            controller.playbackSpeed = 3.0
            controller.configureSandbox(maskMode: .f2l)
            controller.applySandboxScramble(tutorial.moves)
        }
        .onDisappear {
            controller.stopPlayback()
        }
    }

    private func coachingBlock(title: String, icon: String, color: Color, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.subheadline.weight(.bold))
                .foregroundColor(color)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 8) {
                    Circle()
                        .fill(color)
                        .frame(width: 5, height: 5)
                        .padding(.top, 6)
                    Text(line)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer(minLength: 0)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(15)
    }
}
