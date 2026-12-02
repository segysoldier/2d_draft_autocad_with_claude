# Villaro AutoCAD 2D for Claude

The Villaro furniture drawing skill (KASA-approved standard), packaged for **Claude** instead of Codex/ChatGPT.

The skill content, rulebook, A3 DWT, helper scripts and the `VillaroAutoCAD.exe` connector are the same as in the Codex package. What changed:

| Codex package | Claude package |
|---|---|
| Skill in `%USERPROFILE%\.codex\skills` | Skill in `%USERPROFILE%\.claude\skills` (Claude Code) and an uploadable skill ZIP (desktop chat) |
| `[mcp_servers.villaro-autocad]` in `config.toml` | `villaro-autocad` MCP server in Claude Code (user scope) and `claude_desktop_config.json` |
| `$villaro-autocad-2d` | `/villaro-autocad-2d` (or just describe the task, and the skill loads automatically) |
| `agents/openai.yaml` | removed; Claude reads the `SKILL.md` front matter |

## Install (Windows)

See [START-HERE.txt](START-HERE.txt). In short: quit Claude, open AutoCAD 2024 with a drawing, run `Install-Villaro-Claude.cmd`, then restart Claude.

### Alternative: Claude Code plugin

This repository is also a Claude Code plugin marketplace. Inside Claude Code on Windows:

```
/plugin marketplace add segysoldier/2d_draft_autocad_with_claude
/plugin install villaro-autocad-2d@villaro
```

The plugin brings the skill and starts the connector from the plugin folder. Use either the plugin or the installer, not both, so that only one copy of the connector runs.

## Where it works

- **Claude Code** (Code tab in the Claude desktop app, or the `claude` CLI on Windows): full workflow.
- **Claude desktop chat**: brief, reviews and connector tools. It cannot run the PowerShell helpers.
- **claude.ai web or mobile**: cannot reach AutoCAD on your PC.

## Layout

```
Install-Villaro-Claude.cmd / .ps1   Windows installer
payload-sha256.json                 checksums checked by the installer
.claude-plugin/marketplace.json     plugin marketplace
plugins/villaro-autocad-2d/
  .claude-plugin/plugin.json
  .mcp.json                         starts the connector (plugin route)
  skills/villaro-autocad-2d/        the skill (SKILL.md, references, assets, scripts)
  connector/AutoCAD2024/            VillaroAutoCAD.exe + template.dxf
```

After you edit any file under `plugins/villaro-autocad-2d/skills` or `connector`, regenerate `payload-sha256.json`; otherwise the installer refuses the package.
