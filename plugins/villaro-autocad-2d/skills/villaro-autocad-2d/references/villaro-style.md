# Villaro furniture drafting standard

Use this standard for every new furniture drawing and any requested restyle. It controls the graphic settings and drawing decisions where legacy examples, title frames or adapter defaults differ. The installed [A3 AutoCAD template](../assets/Villaro-A3-Furniture.dwt) already contains these settings at 1:10 and preserves the 0,0 furniture datum. Apply [the AutoCAD setup helper](../scripts/villaro-style.lsp) before drawing at another primary scale or when starting from an older template. Keep an active unrelated drawing out of the operation. On a revision, inspect the current document and apply its approved style to the edited views. A full restyle follows an explicit request.

## Sheet and annotation

- Start with landscape A3, the Villaro double border and right-hand notes and title column. Prefer 1:10 for a single item that fits clearly. Choose a larger sheet, a suitable checked viewport scale, or a detail when the job needs it. Use only that job's client, site, item, quantity, date, drawing and revision fields. Place material and finish specifications in the column when they apply. Record the actual printed scale.
- Keep Model unlocked and in millimetres at 1:1 with the front floor datum at 0,0. Align Plan above Front View. Put View A at the right and use a keyed viewing arrow in plan. Add the other side and Back View when shape, joints, seams, fittings or voids differ or are otherwise hidden. Use the view label below each view. Include an undistorted **REFERENCE IMAGE** with breathing room when a source photo is supplied.
- Add an isometric when it clarifies how the parts wrap or meet. Add a matching section or keyed Detail A/B when a layer, fixing, joint, moulding, carving, turned part, mechanism, reveal or upholstery junction is too small or obscured in the main views. Use a circled or boxed source region and matching detail title. A section mark indicates the actual cut position and viewing direction. Use a consistent red markup layer for detail and section references when plotting in colour. Keep furniture and details native 1:1, and enlarge the viewport. A separate cushion sheet or cover pattern requires the user's request.
- Use Arial for dimensions and material notes. Paper heights are 2.5 mm for dimension numerals and notes, 4.0 mm for view and detail titles, and 2.2 mm for title fields. Titles can use the installed house frame styling. Use short feature-specific leaders with a solid arrow at the actual part, one clear landing and enough space to read the note. Mark materials, finishes and build-up only when the current job confirms them.
- In dark Model, show dimensions, measurements, arrows and material notes in red. Use cyan for the primary upholstered boundary where it needs to stand apart from the neutral general outline. Use quieter grey for secondary edges and true surface contours, and a light view label under each view. For a grooved or channelled design, carry each physical line around the curve and stop it at its real edge. Use a compact finish callout or the reference image for printed fabric stripes. Keep a photo or multi-view image in its own reference area with its proportions intact. Confirm which feature a photo dimension measures before using it in CAD.

## Foaming detail

For upholstered furniture with a confirmed build-up, add a labelled **FOAMING DETAIL** keyed to the relevant seat, arm or back. Draw adjoining closed profiles in their actual order and thickness. Use editable ByLayer hatches and a clear profile edge. At a readable detail scale put the individual thickness chain and total on the left, actual wrap or setback dimensions at their edges, and short red material leaders on the right. Use a break in the section when the drawing shows only part of the assembly. Print with the named colour page setup when the colour is needed to read the section, and include the material labels for either plot style.

Use blue for fabric, cyan for polyfill, green for soft foam, magenta for PU foam, and yellow for HR foam, using the preloaded V-FOAM layers. Show only the layers and construction the current job supports. A visible outer profile can be dimensioned from the design even when the inner build-up still needs confirmation. Carry the same section and annotation method to other layered assemblies with their own supported materials.

## Fixed lineweights

All values below are physical millimetres on paper. Keep geometry, dimensions and text editable. Assign weights ByLayer and keep polyline width zero for linework. Use dark-model greys and a verified plot style to maintain contrast. Preview any solid material shades at sheet scale. Source sheet PDF hairlines and legacy object overrides do not set this schedule.

| Layer | Use | Weight |
|---|---|---:|
| V-SECTION-CUT | True cut outline through material | 0.30 |
| V-VISIBLE | Main visible silhouette and exposed principal members | 0.25 |
| V-UPHOLSTERY | Primary upholstered silhouette where shown in cyan | 0.25 |
| V-PIPING | Raised welt, piping and visible returns | 0.20 |
| V-EDGE | Inside edges, exposed joints and step boundaries | 0.18 |
| V-FRAME | Sheet frame and title grid | 0.18 |
| V-GROOVE, V-STITCH, V-HIDDEN, V-CONTOUR | Grooves, fine trim, stitching, hidden edges and contours | 0.13 |
| V-DETAIL-MARK | Keyed detail envelope and section marker | 0.13 |
| V-DIM, V-NOTES | Dimension strokes, witness strokes and note leaders | 0.09 |
| V-FIELDS, V-VIEW-TITLE, V-REFERENCE | Sheet field text, view labels and photo boundary | 0.13 |
| V-WOOD-SOLID | Editable grey fill on evidenced exposed timber | 0.09 for any attached outline |
| V-FOAM-FABRIC, V-FOAM-POLYFILL, V-FOAM-SOFT, V-FOAM-PU, V-FOAM-HR | Editable coloured fills for confirmed upholstery layers | 0.09 for any attached outline |

Physical visible edges and piping are continuous. Show the separate edges of piping when both are visible, or use one piping path if it forms a shared outline. Use one close-dashed path per visible stitch row, with 1.0 mm dash + 0.3 mm gap on paper. Hidden edges use 1.5 mm dash + 0.75 mm gap on paper. Centre lines use long-short strokes only where a centre provides a useful datum.

## Measurements and curves

- Use native dimensions. Apply **V-DIM-LIN** to straight dimensions with a continuous line, _ArchTick diagonal strokes, and ISO-style dashed extension lines. Paper defaults are 1.8 mm tick size, 2.4 mm witness dash + 0.6 mm gap, 0.625 mm witness offset and text gap, 1.25 mm witness extension, and 3.75 mm chain baseline spacing. Keep horizontal text above the line and vertical text aligned along it. Use a short continuous witness where a dashed segment cannot show at least one useful dash. Keep leaders and witnesses out of the part drawing as much as possible.
- Place detail and local measurements in the closest row. Put component chains next and the length/depth/height outermost. Dimension from actual finished edges, faces, centres and tangencies. Give local widths, heights, offsets, component thicknesses and gaps as applicable. Check chain totals. Use EQ only when you verify equal spacing in geometry and provide the actual dimension where it matters for fabrication. Keep all measurement factors 1. Display whole mm by default, increasing precision for an actual fractional value that matters. Never replace a real dimension with contradictory text.
- Match the reference's circular-curve convention. Use native **V-DIM-CURVE** on the actual arc or circle, with a diagonal tick, a compact sloping dimension line, and the **Ø** or **R** text aligned with that line. Land the mark on the correct fillet and keep the annotation clear of neighbouring parts, other curves and views. On a furniture corner Ø denotes the diameter of the parent circle, so Ø200 represents R100. Label the feature if Ø might be mistaken for a hole or round member. Use native R where the job specifically calls for a radius or where R is needed to avoid ambiguity. Circular holes and turned cylinders take their actual Ø, and a tight or ambiguous feature can use an outside dimension or enlarged detail. Use pointed arrowheads for material and finish leaders.
- Build circular profiles with native arcs and tangent joins. Construct continuously varying upholstery or freeform profiles with tangent splines or appropriate ellipses, and give true extents, stations, rises, ordinates, or a keyed full-size profile as needed. Keep the actual return and inside offset. Check the signed curve direction, outside and inside tangency, offset spacing and mirrored ends at close zoom. Verify each meaningful curve callout against the geometry.
- Paper lengths in the setup helper assume a single primary model plot scale. Run with that scale denominator, for example 10 for 1:10. Keep measurements at 1:1. For separately scaled details use a matching view-specific annotation style or paper-space dimensions, and verify the effective line patterns in each viewport. Do not multiply the furniture size to enlarge a detail.

## Rounded upholstery

Use the [rounded upholstery example](visual/rounded-upholstery.png) when a curved upholstered arm, back, shell or cushion needs **contour shading**. These fine lines give a flat view the appearance of a rounded surface. They are graphic marks.

- Draw the actual inner and outer profile first. Add fine, solid, editable surface lines on **V-CONTOUR** (0.13 mm) within the rounded zone. In plan, carry them around the return with tangent joins to the straight runs. Use concentric arcs for a verified circular parallel return. Use curved paths or projected stations for a non-circular, tapered or freeform return.
- In front, back or side views, project only the visible part of those paths into that view. Continue a band through a straight-looking run of the same rounded face. Trim at the actual silhouette, seam, tangent limit, sloped rim, scoop or occluding part. Leave genuinely planar fields open. Use the quietest line spacing that still reads as rounded at the intended print scale. The sample line count and spacing are graphic choices.
- On an upright cylindrical surface, put optional vertical guide strokes at angular stations on the visible half. In elevation, the horizontal offset is x = R × sin(θ), with θ measured from the front-facing radius. Even angular spacing projects closer together near the silhouette. Omit strokes that merge at the intended plot size. For each visible face, trim to its own height limits and to the actual sloping or scooped boundary. Locate different end heights from the same datum.
- Carry the same convention into the cushion or profile detail where the return needs its own view. Show the actual outer envelope, inner return, thickness and relevant curve size. Preserve unequal or handed cushions when the source shows them.
- Use a sloping native **V-DIM-CURVE** Ø or R callout on the true circular profile. For a freeform curve, show measured offsets and stations. Keep contour shading off fabrication dimension chains. Draw physical stitching, piping and channels on their own layers with their own evidence and callouts.

## Use these checks where the furniture needs them

For each visible or approved fabrication feature, show the actual editable linework in its owner view, land the annotation on that feature, and add a keyed close-up if the part or dimension is too small at sheet scale. A lineweight legend, material note or feature register is insufficient. Apply the following rules on every new job wherever relevant.

| Feature | Draw and label |
|---|---|
| Circular curve, arc or fillet | The true arc and both tangent junctions. Add the native parent-circle Ø or R. Where fabrication depends on how much of the circle is used, show centre/tangent stations and the sweep angle. Give arc length separately from chord length when either is needed. |
| Freeform curve | The actual editable spline or ellipse and its adjoining edges. Add width, rise/depth, offsets and key stations or a dimensioned profile detail. |
| Stitching | Each visible stitched row along its real path and through the turns, on V-STITCH. Point to the row and specify single/double rows, offset, spacing and stitch pitch wherever confirmed and needed. A dashed line pattern is a graphic convention. |
| Piping / welt | Its visible solid path, clipped at occlusions and distinct from stitching. Show the separate projected edge when visible. Use an actual section diameter and setout callout where confirmed, with a detail when necessary. |
| Carving, flutes, moulding or turning | The actual motif or repeated profile, its limits, direction and termination, plus a keyed view or section for relief depth, cross-section, pitch, repeat count and margins as applicable. Dimension exceptions separately. |

| Furniture | What the view or detail should show and dimension |
|---|---|
| Sofa, armchair, couch, ottoman, footrest, dining chair | Clear seat between arms, finished seat height, base and plinth, front/rear shell and upholstery breaks, exposed timber, loose cushion envelope and quantity, piping and stitch paths, setback, corner notation and contact/overlap at the seat and arm. Show a foam or fixing section only with support from the job. |
| Beds and headboards | Mattress opening as well as outer frame, rail and skirting heights, clearances and offsets, headboard thickness/shape, base or lift/storage mechanism where specified, and any separate leg/turning detail. Show moving and closed positions if needed. |
| Centre, side, coffee and dining tables, consoles | Top plan/profile, overhang and finished edge, section through layered tops, leg/base spacing and setback, underside frame and stops, thickness and actual hole/fixing centres. Show both pieces of a nested set with separate dimensions and any shared placement view. Knit together cut and assembled views with matching section labels. |
| Cabinets, credenzas, drawer units | Exterior and internal/section views of shelves, dividers, fronts, channels, carcass, kicks, clear openings, gaps, pull positions and door or drawer travel where it matters. Use a keyed profile for flutes, stepped rails, mouldings, carved details and turned feet. |
| Any bespoke curved, carved or profiled part | Shape in the owner view, finish on the correct face, curve controls/diameter where supported, relief, thickness, locations and repeated pitch, and a keyed enlargement for small transitions. Check the visible junction against the source photo or original. |

## Acceptance

On the exact job, read the native weights, active dimension style, arrow blocks, linetypes, text heights, scale and factors. Match every applicable arc, stitch path, welt, carving and small profile in the feature inventory to saved geometry, the owner view and legible callout or detail. Check those features on a dark Model view and at the intended sheet size. Check for reversed corner curves, accidental tangent breaks, false hole callouts, unusable witness dashes, clipping at the side column, competing leaders, crowded chains, and source-image distortion. Check the actual numbers separately. Keep the user's live AutoCAD drawing and manual changes as the source for revisions.

## Evidence for these defaults

The KASA furniture DWG contains 2,324 model-space objects and two empty paper layouts. It has 216 native dimensions, including 189 rotated, four aligned and 23 diametric. The dominant setup is ISO-25 with object overrides for _ArchTick, 0 decimal places, Arial, and ACAD_ISO02W100 on the witnesses. That dash is 12 units on and 3 off before entity or print scaling. The source uses different model-space text heights, tick sizes and linetype scales. Its explicit weights include 0.13 mm on text and one stitching layer, 0.25 mm on many objects, and 0.30 mm on several furniture/fabric layers. Its original plot-style file is unspecified.

The supplied 2d_designs.zip archive contains 48 PDFs and 112 pages. It includes 102 drafted sheets, nine marked-up reference scans and one logo page, plus a separate plot log. Sixty-five drafted pages are A3 or equivalent. Across vector exports, approximately 0.25, 0.30, 0.13 and 0.085 mm strokes recur, alongside hairline exports. Plan plus front, keyed View A, the photo field and the right title column are the strongest shared layout. The screenshot corroborates those conventions, including Ø calls on actual corners and a supplementary isometric. The fixed weights and annotation sizes above normalize real source variations for future jobs.
