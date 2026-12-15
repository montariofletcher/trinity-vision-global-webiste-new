# Trinity Vision Global website

A static, single-page site for Trinity Vision Global, Inc., a 501(c)(3) nonprofit serving Middle Georgia and metro Atlanta.

## Quick start (Windows)

```powershell
.\scripts\serve.ps1
```

Then open http://localhost:8080. On macOS/Linux, run `./scripts/serve.sh`.

## Working with Claude Code

Open this folder in Claude Code. `CLAUDE.md` gives Claude the project context, brand, live payment links and rules.

- `/launch-check` audits the site against `docs/launch-checklist.md` and reports what's left.

## Structure

```
site/                       the deployable website
  index.html                the whole site (HTML, CSS, JS)
  img/                      photos and logo
  staticwebapp.config.json  Azure Static Web Apps config
docs/
  forms.md                  form → n8n webhook contract
  launch-checklist.md       go-live checklist
scripts/
  serve.ps1 / serve.sh      local preview server
.claude/commands/           Claude Code slash commands
```

## Deploy

Create an Azure Static Web App pointing at this repo, with app location `site`, API location empty and output location empty. Or upload the contents of `site/` to any static host.
