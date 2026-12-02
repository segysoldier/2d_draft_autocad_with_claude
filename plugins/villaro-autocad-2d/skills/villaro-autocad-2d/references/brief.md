# Intake and chat measurement form

Start with the [input checklist](workflow.md#1-intake-and-feature-inventory). Reuse supplied evidence and ask about missing information in one group. Confirm item, usable source, finished overall size and units, orientation and any fabrication-critical part values. Ask for client, site, quantity and title fields when the job needs them. Use the current local date and job ID. Keep unrelated sample identities and dates out of the form.

## Send photos and measurements separately

Begin with a clear plain photo when available. Read the visible features and use chat for dimensions, units and feature locations. An example reply is “Sofa 2100 × 900 × 900 mm overall. Floor to top of seat 450 mm.” Accept a separate list, sketch, PDF or DWG as well. Photo notes and marked images are optional. If a value is unavailable, name the part and its measurement endpoints in the brief. Where the job permits, offer a clearly labelled proposed size for the user to approve. Use the [photo-only test route](workflow.md#photo-only-test-drawing) if the user explicitly asks to see a drawing before sizes are available.

## New drawing confirmation

For each new measured drawing, show the measurement form before starting a CAD write. Record the user's approval against the exact job and brief version. If the user resumes that same version in a fresh chat, reload the saved approval from the job record. Even when the same images were used before, fill in any reliable details and label values carried over from another job. Ask the user to confirm the overall and required part sizes, any unclear carving, piping or stitching, and the “Other design or instructions” field in that same form. Wait for an explicit OK or equivalent confirmation for this particular drawing. A prior approval or a matching image cannot serve as this confirmation. If the user clearly asks to revise a specific existing working DWG, use the revision steps below.

## Ask questions at each stage

Group questions about all currently unresolved design choices in the current brief. Return the changed rows when new evidence reveals a conflict. Give each question a part ID, the view or feature, the unit, and the points to measure from and to. Separate actual measurements from photo-based proposals. Where the supplied information already resolves a stage, carry it forward. Ask about each distinct visible feature and each exception. One set of answers can cover repeated features after the user confirms their sizes and placement match.

| Stage | Questions to cover |
|---|---|
| 1. Overall setup | Confirm overall length, depth and height, which edges and projections those numbers include, the floor datum, front and left/right orientation, and which source to use if the references disagree. |
| 2. Each part and view | Ask for the applicable length, width, depth, height and thickness of each arm, seat, back, cushion, leg, rail, panel, top, shelf or fitting. Ask for location from a datum, clear openings, gaps, setbacks, overhangs, level changes, counts and spacing. Check whether opposite sides really match. |
| 3. Curves and details | Use the feature questions below. Use a typed description, close-up or separate profile when the path, shape or measurement points are unclear. |
| 4. Fit and approval | Check chains, shared points across views, joint or upholstery reveals, floor clearance and any available section dimensions. Show the resolved brief and any clearly labelled design proposals for approval. |
| 5. Drawing review and revisions | Ask only about details whose position, shape or measurement becomes ambiguous in CAD, or that the user changes or adds. Confirm affected dimensions and dependent parts before making an ambiguous change. |

## Feature questions

In the form, give each visible carving, piping and stitching detail its own identifiable row, even if the user supplied all its sizes. State what you can see and where, for example `C01 / left front apron / photo 2 lower left — repeated leaf carving`. If a line could be a seam, piping, stitch row or shadow, give its feature ID and location. Accept a description in chat or a close-up to resolve it. For photos showing several runs or motifs, group them only when the user confirms they match. Carry confirmed details into the owning CAD view and its applicable dimensions.

| Feature shown or requested | What to ask |
|---|---|
| Stitching and seams | Is this single-row or double-row stitching, or another pattern? Where does each row run, start, end and turn? Ask for offset from the finished edge, spacing between rows if multiple, and stitch pitch when it needs to be specified. Ask separately about seams and raised piping. |
| Piping or welt | Ask for the path, which faces it wraps, flat tape or round cord form, diameter or section width and height, setback, joins, where it ends and any interruptions. |
| Carving, flutes or moulding | Ask for the motif or section profile, raised or recessed form, width/height, depth or projection, pitch and count, first and last positions, edge margins and end treatment. Ask whether repeat patterns and mirrored sides match. |
| Curve or rounded corner | Ask which face or plane curves, whether it bulges outward or rounds inward, and whether it is a circular arc or freeform. For a circular arc, ask for R or Ø and label which it is, plus the start/end tangency points or sweep where needed. For a freeform curve, ask for measured offsets at stations or a marked profile and end directions. |
| Slope, taper or rake | Ask for the direction, start and end levels, horizontal run and rise, or angle and reference plane. Ask for both end widths on a taper and where width is measured. |
| Edge and corner treatment | Ask if the edge is square, rounded, bevelled, stepped or rebated. Ask for the affected edges, thickness, radius or bevel width and angle, step depth or reveal, and where the treatment starts and stops. |

At each stage, invite additions in the same form: “You can also add any measurement, question and answer, or detail I missed. Give the part ID, or describe where it is.” Accept annotated images and free text as well as entries like `S02.Rows=Double`. Add the user's input to the applicable feature row, return changed rows and any conflicts, and check its effect on other views before approval. Carry forward additions made during review as well.

## Measurement form

Show the full form in grouped chat tables, never an automatic HTML file. Use the headings **Read from your references**, **Measurements and details to confirm**, and **Other design or instructions**. Include the job ID, brief version, date, item, sources, finished L × D × H (mm), front direction, datum and planned views. Include client, site, room and quantity where applicable. Use one part row with separately addressable properties rather than repeating long prose for each dimension:

| ID / part / owner view | L | D/W | H | Thickness | Position/gap | Curve/profile/detail | Source/status |
|---|---|---|---|---|---|---|---|
| A01 / left arm / front+plan | … | … | … | … | … | R…, sweep …° | supplied/proposed/unknown |

End the form with an answer field: **Other design or instructions (optional)** — “Is there another design, carving motif, piping or stitch pattern, reference photo, measurement, or instruction you want to add or change? Tell me the part or mark it on a photo.” Record the answer under its part ID or add a row for the new feature. Keep the field optional; no extra approval or form is needed just to leave it blank.

Allow edits such as A01.H=650. Expand rows for genuinely different joints, carvings, repeat exceptions and complex curves. Every applicable property remains identifiable even when grouped. A repeated part may use count, pitch and first/last position. Loose cushions need envelope L × D × H and count/placement in this form, not an extra drawing brief or cover-pattern workflow unless asked.

Register source orientation and physical planes once. L/W is X, D is Y, H is Z above floor. Describe FROM/TO references (edge/face/centre/tangent), normal thickness, out-to-out versus clear size and setbacks. Associate each property with its owning view/callout internally. For multiple references, record the project or room, edition when known, and what the image region or sheet establishes. On a fit item such as a bed, keep the nominal product size and the clear finished opening in separate fields with their original units. Use rulebook part/material vocabulary only as needed; never import example dimensions or quotation rates.

Inventory every visible physical feature across all sources: silhouette, arms, rails, complete exposed frames, panels, feet, openings, zigzag/scalloped edges, seams, stitching, piping, carving, grooves, mouldings, handles, shelves, drawer/door reveals, joints and fittings. Apply only relevant categories; do not add nonexistent decoration or clutter the form with inapplicable rows. Fabric print and shadows are not carved geometry. Carving needs motif shape, bounding sizes, relief depth, margins, end profiles and repeat pitch. Curves need radius/centre/tangencies and directed sweep; a freeform profile needs stations/end tangents rather than a fictitious circle. Keep chord length distinct from arc length.

Use dimensioned originals/CAD as evidence and photos to reconcile appearance; a CAD measurement alone does not prove the physical object. Prefer a supplied value over a photo ratio only after checking that both refer to the same part/plane. Photos require plane-aware calibration and perspective handling, not whole-image X/Y stretching. Source status: supplied, derived (show equation), proposed from image, confirmed design choice, CAD reference, conflict or unknown. Explicit approval accepts a proposed design value, not a claim of physical measurement.

Reconcile local width/depth/height chains and cross-view landmarks before approval. Use the [witness and precision check](source-checks.md#compare-dimensions-by-what-they-measure) where printed or supplied values disagree. Flag incompatible original annotations and user dimensions; ask the specific choice instead of averaging or silently scaling. Unknown critical dimensions need the specific measurement/profile/view or explicit approval of a proposed value. Keep unresolved properties in the chat form/job record only. Before drawing/issuing the requested complete detail, obtain the actual measurement or explicit approval of a clearly proposed design value; batch these decisions in the form. Never silently invent a hidden size or replace a required numeric drawing dimension with TBC or another placeholder.

Track two separate things per feature: visible geometry and dimensional evidence. Internally record source region/plane, visibility (visible/hidden/unclear), geometry handles, dimension/callout handles and unresolved properties. A dimension schedule, feature ID or placeholder note alone is not drawn-feature coverage. Repeated identical parts can share a defined native part plus count/pitch; exceptions need their own geometry.

For manufacturing, capture each applicable part's L/W/D/H, normal thickness, setbacks, face/centre positions, clearances and connections. Add zigzag pitch/depth/count; stitch path/offset and evidenced pitch/rows; piping path/section; handle projection and fixing-hole centres; shelf thickness/level/support; opening clear sizes; carving relief and repeat geometry. Distinguish a visible seam from raised piping, upholstery texture from carving, and an edge shadow from a physical groove. Missing sizes require specific measurements or explicit proposed-value approval; unavailable hidden facts must remain unknown.

Complete all relevant rows before: “Edit IDs or add any measurement, question and answer, or detail I missed. When correct, say OK to draw this brief.” Save the approved form once in the compact job record. For revisions, show changed rows and conflicts only; do not repeat unrelated intake, the full form or image analysis.

## Accepted design values and iterative edits

The user accepts a design-and-review workflow: photo-derived proposed dimensions can become accepted design values when the form is approved. Draw and dimension those values without repeatedly requesting tape measurements simply because their origin is photographic. Their provenance remains in the record; do not describe them as physically measured originals. The user can later change any small part by prompt or manual CAD editing.

An unambiguous revision prompt authorizes the affected change without repeating intake or requiring a full form approval. Show changed values only when useful. If a size is unspecified, use the existing approved design and established relationships to propose a concrete change; ask only where a material ambiguity or overall-size conflict remains. Do not silently change the approved overall envelope to accommodate a local edit.

Manual geometry edits are part of the current design state. Use the [same-DWG revision workflow](workflow.md#revise-the-same-furniture-dwg). Read the affected objects in the exact open drawing, including unsaved edits, and reconcile the older record and dimensions with those objects. Save the prompt revision to the same working filename. Distinguish geometry edits from detached text overrides; a conflicting text override must not silently redefine the physical geometry. Do not regenerate stale stored coordinates over user edits.
