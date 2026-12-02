---
name: villaro-autocad-2d
description: Draft and revise detailed Villaro furniture 2D drawings in AutoCAD 2024 from photos, dimensioned references and approved measurements, using the Villaro manual sheet style, editable 1:1 mm geometry and complete visible feature coverage. Use when the user asks for a furniture drawing, a measurement brief, a change to an existing furniture DWG, a KASA or archive DWG review, or a check of which drawing is active in AutoCAD.
---

# Villaro furniture 2D

Use simple English for progress updates, errors, questions, measurement forms, approval requests and handover. Accept any input language and follow the user's language preference. Keep supplied names, addresses, drawing IDs, sizes, units and exact CAD commands. Briefly explain necessary technical terms.

## Start here for each request

For a new item or an existing DWG revision, follow the [repeatable drawing workflow](references/workflow.md) from the entry that matches the request, including in a fresh chat. Use the [measurement form](references/brief.md) for new items. A clear unmarked photo can start a new brief. Accept measurements typed in chat or supplied separately. For a new measured drawing, wait for the user's approval of this job and brief version before creating geometry, even when a photo or an earlier design is reused. For an explicitly requested [photo-only test drawing](references/workflow.md#photo-only-test-drawing), use photo-based working geometry and follow the user's sheet-label preference. Resume a confirmed brief only for the same job and version. For an existing furniture revision, follow [same-DWG revisions](references/workflow.md#revise-the-same-furniture-dwg). Read the exact open AutoCAD document, including unsaved manual edits, and save the change at that same full path. Confirm only ambiguities that affect the requested change.

For advice, photo review, and status requests, do only the requested review. For an archive DWG or reusable examples, use the [native source checks](references/source-checks.md#review-a-native-dwg-archive) and the [KASA drawing review](references/kasa-approved-drawings.md) when relevant. For an export, use the last verified saved revision and the requested formats. Start a desktop or background CAD stage only when that stage needs it. Use one drawing job at a time on the same AutoCAD desktop and finish the worker before moving to the next drawing. Keep a compact project record so a new chat can resume without rereading old chats, photos or logs.

## Standing handover preferences

Give the editable DWG for a drawing job. Generate and share a user-facing PDF only when the user explicitly asks for PDF. Put native Villaro dimensions and applicable feature callouts on furniture drawings. For a photo-only test, use the same drawing conventions and record which sizes come from the photo or from assumptions. Apply the default study labels when the user leaves labelling open. Respect an explicit request for a visual-only sheet.

## Draw and verify

- Use the [A3 DWT](assets/Villaro-A3-Furniture.dwt), the [manual sheet conventions](references/manual-drafting.md) and the [drafting standard](references/villaro-style.md). Draw native 1:1 mm geometry on meaningful layers. Set the main floor/datum at 0,0 where applicable. Choose plan, front and side for normal furniture jobs. Use one side when symmetry is established and add rear, another end or a keyed section/detail when it explains a shape or joint. Keep the reference image undistorted. Show loose-cushion size and count in the appropriate view and use a keyed profile where a particular cushion has a shape the main views cannot show.
- Draw every supported visible physical feature in its owner view, including panels, reveals, junctions, carving, real stitching and flat/round piping. Use [contour shading](references/villaro-style.md#rounded-upholstery) to show curved and sloped form. Use native Ø/R dimensions on genuine circular geometry and profile controls for freeform curves. Use a foaming detail when the build-up is confirmed. Put each applicable finished size, thickness, gap, offset and profile value on the actual drawing. Keep unresolved facts in the brief or job record.
- Review numeric CAD measurements and source-to-drawing visual coverage independently. Follow the [detail checks](references/drawing.md) for real endpoints, small visible features, correct arc direction, tangent joins, nested spacing, mirrored views and readable plotted leaders/dimensions. Check only affected work after a revision. Preserve unrelated manual edits.
- Use the [AutoCAD adapter](references/autocad.md). For Core Console, use the [supervised launcher](scripts/Invoke-VillaroCore.ps1) and confirm that only its own worker has exited. Save the working DWG and [show the same editable desktop tab](references/autocad.md#save-and-show-the-working-dwg), unless the user asks to skip opening. A requested export requires no second approval. Keep the exact full DWG path and record available for a follow-up. Give the user the saved path and the actual verification result.

Use AutoCAD's native tools or a supported CAD API on the exact job. Leave dialogs that need user input to the user. Read only the reference needed for the current action. [Windows setup](SETUP.md).

## Running in Claude

- The AutoCAD connector is the local MCP server `villaro-autocad`. Its tools appear as `mcp__villaro-autocad__inspect`, `mcp__villaro-autocad__draw`, `mcp__villaro-autocad__revise` and so on. If they are missing, tell the user to run `Install-Villaro-Claude.cmd` and restart Claude. Do not invent another endpoint.
- In Claude Code (the Code tab of the Claude desktop app, or the `claude` CLI) on Windows, run the helper scripts from this skill's base directory with Windows PowerShell 5.1, for example `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<skill dir>\scripts\Open-VillaroTemplate.ps1"`. Use the absolute base directory shown when the skill loads. Never use `pwsh` (PowerShell 7) for these COM helpers.
- In a Claude desktop chat without a local shell, only the connector tools reach AutoCAD. Do the brief, review and connector work there. For a step that needs a helper script (opening the DWT, Core Console, save-and-show), say which step needs it and ask the user to continue in Claude Code. Do not claim that the step was done.
- Keep job records, staged drawings and outputs in the user's project folder, never inside the installed skill folder.

