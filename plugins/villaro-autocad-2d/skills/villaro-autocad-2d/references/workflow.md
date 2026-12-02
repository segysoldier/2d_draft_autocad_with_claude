# Villaro workflow for any chat

Use this sequence each time Villaro drafts or revises furniture. Keep job data in one project record. Starting another chat changes how the job is located. The approved geometry, drawing path and review requirements come from the job.

## Start with the user's intent

| Request | Do the work needed for this request |
|---|---|
| **New furniture or new measured drawing** | Start at intake below. A plain photo can establish shape. A reference DWG can supply evidence for the new job. |
| **Draw a test from photos at provisional size** | For an explicit visual test or concept request, follow [photo-only test drawing](#photo-only-test-drawing). |
| **Resume a brief** | Read the named project record. If the exact version is approved and its geometry inputs still apply, continue from its saved stage. For an unapproved or changed brief, show the relevant version or changes before creating geometry. |
| **Revise a working drawing** | Use [same-DWG revisions](#revise-the-same-furniture-dwg). An unambiguous request authorizes the affected edit. Ask only about intent, envelope conflicts or fabrication inputs that the edit actually needs. |
| **Review photos or ask a drafting question** | Review the supplied material and answer. Use read-only CAD only if the requested answer requires reading a DWG. |
| **Check or export an existing drawing** | Read the requested area or verified saved revision. If the drawing changed, confirm the affected work. Run only the requested checks or format export. |

If multiple jobs arrive together, collect their inputs separately and work through each approved drawing on the same desktop in order. Keep one working record per item. An open drawing from a different item can stay open. Start the next background worker after the previous worker's exit is confirmed. The supervised launcher already enforces one managed Core Console worker per desktop session.

## Revise the same furniture DWG

1. Resolve the existing working DWG to its exact full path. Use the file identified by the user, the established job record, or the unambiguous working tab for this furniture. Keep that path as the save target through verification and handover.
2. If the drawing is open, read the affected native entities in the live AutoCAD document, including unsaved manual moves, additions, deletions and property edits. Use the job record to locate the item and its handles. Refresh stale handles, positions and measurements from the current geometry or manual annotations where they affect the request. If the drawing is confirmed closed, read its latest saved state at the recorded path.
3. Apply the prompt to that current state. Preserve unrelated manual edits. Recheck affected views, dimensions, leaders and linked details. If the live state changes during a delay, reread the affected objects before applying or retrying a write.
4. Save the updated working DWG at the same full path. Record the revision and affected handles in the job record and update the title field when applicable. Verify the saved work at that path. A separate filename, revision copy or Save As delivery requires an explicit request.
5. If the exact live tab is busy, use one short read-only retry when the command is likely to finish. For a persistent busy state, lock or access failure, keep the requested edit pending for the same file and identify what is blocking it. Resume from a fresh read of the live document after it clears. Keep any internal staging in the work area.

## New item, from reference to DWG

### 1. Intake and feature inventory

Read the provided photos, sketch, specification or dimensioned original once. Give the item a job ID. A plain photo is enough to begin the visual inventory. Establish the front, floor or relevant datum and left/right orientation. Record any supplied finished envelope or leave it open for the brief. Build a part inventory from all available views. If photos are reused or marked up, sources disagree, or details span sheets, apply the relevant [source checks](source-checks.md) and record the accepted source or owner for each affected item.

**For every new measured drawing**, obtain the item and its intended shape, at least one usable design source, the finished width/length × depth × height and units, and the parts or details that the job needs to reproduce. The source can be a clear photo, an approved original DWG/PDF, a dimensioned sketch or a precise design specification. Put the orientation, datum and drawing views in the brief. Accept verified source values, sizes typed in chat, numbers from a separate supplied reference, or clearly proposed design values for confirmation. Treat marks on a photo as an optional way to show where a value or detail belongs.

**For an exact copy or a fabrication-critical fit**, use the angles and dimensions that resolve the actual object. A square-on front and side often resolve width, depth, heights and rake. Add a top, back, opposite side or underside when it shows a different profile or construction. For an unclear seam, flat/round piping, stitch, reveal, leg joint, turning or carving, identify the feature and accept a typed description, an unmarked close-up or a separate sketch or section, as the detail requires. Get actual edge locations, thicknesses, gaps, levels, hardware centres and curve controls where those values govern the build. Use a known size in the same plane for any photo estimate. For a true circular curve confirm Ø or R and its limits. For a changing curve get a profile or measured stations.

**When the job needs them**, collect materials, finish samples, upholstery build-up, hardware, quantity and client/site/title details. Use the approved project fields. If you only have one photo, record what it establishes and propose the missing design choices where evidence supports the shape. Ask about an unseen part only if it affects the requested drawing or fabrication scope.

### 2. Show the brief and get approval

Use the [confirmation form](brief.md#measurement-form) with the job ID, version and source labels. Group the response as **Read from your references**, **Measurements and details to confirm**, and **Other design or instructions**. List each visible physical feature with its own part or feature ID, source region, view and necessary dimensions. Identify any proposed sizes and the exact part or view that remains unclear. Ask for an explicit OK or equivalent to that brief. If the user changes a dimension or feature, update the relevant row, show the change and confirm the new version before starting a new DWG.

Save one compact project record before writing CAD. Start from the [record shape](job-record.json). Put it in the project's work folder as `<DWG stem>.villaro.json` unless the project already has a known job-record path. Record the approved version and actual user approval text, absolute working DWG path, source references, views and accepted properties. Each feature row needs an ID, owner view, source region and applicable values with their evidence. Add the measured CAD handles to the same rows after drawing. List outstanding inputs needed for the requested CAD scope in `unresolved_required`. Keep unresolved optional information in notes. When ready to draw, run [Test-VillaroBrief.ps1](../scripts/Test-VillaroBrief.ps1) once against that record and the intended DWG path. It checks that the saved record is complete and the approval points to the current brief. Read the approval from the conversation and bind it to the intended job before recording it. For an existing clear revision, use the applicable live or closed-drawing state in [same-DWG revisions](#revise-the-same-furniture-dwg) without starting another new-item brief. Older job records can still be used.

### 3. Draft in the house style

Open the Villaro A3 template and choose one supported CAD route for the current operation. Build actual outer and inner geometry from accepted values with one datum across views. Fill the reference image area. Apply [manual sheet conventions](manual-drafting.md) for view ownership, dimension chains, presentation simplicity, title fields and readable keyed details. Apply [rounded surface linework](villaro-style.md#rounded-upholstery) where it shows form. Draw the approved physical seams, stitch rows, piping, grooves and other details on their own layers.

### 4. Verify the drawing and show the DWG

Check the native overall and local dimensions, common datums, return/curve direction, tangencies and required offsets. Independently compare the shown features to the photos and approved brief. Check the visible source details, projected contour clipping, leader/witness landings and readability at the intended sheet scale. If a revision or handover uses linked views, trace each affected reference in the plotted set and check the current component, drawing revision and caption. Save and show the verified DWG. Record which checks passed, the exact DWG path, revision, dependent handles and any linked assets. When the exact tab is already verified visible and editable after the save, reuse that verification.

Report the exact DWG path and the record path so the next chat can find the job. For rework, reread changed geometry and check affected views and dimensions. If the user explicitly requests PDF, plot the current verified revision through the native export route. Use the requested format and revision for other exports. If a required check or desktop handoff could not be verified, name it in the handover.

## Photo-only test drawing

When the user explicitly asks to draw a test or visual study and the measurements needed for a confirmed drawing are incomplete, use the supplied images to establish the visible silhouette, component order, returns, surface treatments and clear spaces. Use suitable provisional 1:1 mm working geometry if an editable CAD drawing is requested. Record its assumed sizes and ambiguous views in the job record. Use **PHOTO-BASED TEST** and **PROVISIONAL DIMENSIONS (mm)** in the sheet notes by default when showing working sizes. For an explicit clean-sheet request, keep the dimensions and use the normal title block and notes. Record which figures are supplied and which are inferred in the job record and identify them at handover. A presentation choice leaves fabrication approval open. Use the [furniture annotation checklist](manual-drafting.md#check-the-information-on-the-sheet) and normal Villaro native dimensions for the available geometry. Mark inferred working values as provisional in the brief and job record. Record supplied figures with their original units and witnesses. An explicit visual-only request can use **DIMENSIONS TO CONFIRM** and omit the numbers. Follow measured-drawing approval and preflight when the user wants confirmed fabrication dimensions.

## Keep each CAD run focused

- Batch related CAD reads, writes and eligible audit steps for the same staged drawing. Use batched native dimension checks and one visual review per completed state. Recheck the area that changed after a correction. Use the working record and prior successful checks for unchanged areas.
- Choose the desktop connector for supported live edits and inspections. Start Core Console only for a needed background operation, such as a staged job, unavailable desktop operation or necessary plot check. Reuse proven scripts and confirm scope against the current file before each write. If a run fails, read its short error receipt and repair the specific failing stage. Inspect whether the first run already made the intended change before resuming.
- Use [read-only result reuse](autocad.md#reusing-unchanged-read-only-results) for eligible saved snapshots when an identical inspection is requested. Reuse requires matching inputs and verified expected outputs. For current live geometry, a changed DWG, a draft, a save or a plot, run the applicable stage on its actual input.
- Run a visual proof only when the current review needs it. Share a PDF when the user explicitly asks for PDF. Save a completed checkpoint before moving on. On reopening a project, load the one active record and the reference relevant to the requested action.

## Prompts you can reuse

> Use /villaro-autocad-2d for a **new furniture drawing**. Use the attached references and the Villaro manual sheet standard. Show me the brief for this item and ask for the sizes or details you need before drawing.

> Use /villaro-autocad-2d to **revise this existing DWG**. The full path is [path]. Start from my current manual edits, change [part and requested change], and save to this same DWG.
