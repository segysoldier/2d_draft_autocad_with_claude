# Windows setup for Claude

This skill comes with the measurement form, rulebook, visual references, the A3 DWT template, a matching DXF for connector compatibility, the helper scripts and the original Windows AutoCAD connector (`VillaroAutoCAD.exe`, a local stdio MCP server).

Requires Windows, full AutoCAD 2024 and the Claude desktop app or Claude Code. Run AutoCAD and Claude under the same Windows user and privilege level. Open AutoCAD with a drawing before the first test.

`Install-Villaro-Claude.cmd` does the following under the current Windows account:

1. It checks every package file against `payload-sha256.json`.
2. It copies the connector to `%LOCALAPPDATA%\Villaro\AutoCAD2024`. The connector executable and `template.dxf` must stay together.
3. It copies this skill to `%USERPROFILE%\.claude\skills\villaro-autocad-2d` for Claude Code.
4. It registers the MCP server `villaro-autocad` for Claude Code (user scope) and for the Claude desktop app (`claude_desktop_config.json`).
5. It writes `villaro-autocad-2d-skill.zip` to the Desktop. Upload it under Claude Settings > Capabilities > Skills to use the skill in desktop chats.

Existing files and configs are backed up under `%LOCALAPPDATA%\Villaro\SetupBackups` first.

Where each part runs:

- **Claude Code** (Code tab in the desktop app, or the `claude` CLI on Windows): full workflow. It has the connector tools and a local shell for the PowerShell helpers (template opening, Core Console, save and show).
- **Claude desktop chat**: brief, review and connector tools (inspect, draw, revise, export). Helper scripts cannot run there, because uploaded skills run in a cloud sandbox.
- **Web or mobile chat**: no access to the local connector. Do not substitute a remote endpoint.

First test: open AutoCAD with a drawing, start Claude, and ask: "Use /villaro-autocad-2d and tell me which drawing is active in AutoCAD."

Use the [workflow for any chat](references/workflow.md) for new furniture, revisions, reviews and exports. Keep the drawing and its project record available when continuing in another chat. Export and image attachment may open native dialogs. The user handles those dialogs. The connector has no direct working-save or raster-preview tool. Store job records and outputs in the chosen project folder, outside the installed skill. `scripts/Open-VillaroTemplate.ps1` opens a fresh drawing from the DWT without the legacy DXF opener. `scripts/Show-VillaroDrawing.ps1` checks the interactive desktop and exact drawing path. Both need Windows PowerShell 5.1 and AutoCAD 2024 in the same interactive Windows account as Claude.
