# Antigravity Skills Sync

This repository syncs global Google Antigravity skills (`~/.gemini/config/skills`) across multiple PCs.

## Setup on a New PC

### Windows (PowerShell)
```powershell
$dest = Join-Path $HOME ".gemini\config\skills"
git clone https://github.com/Prathwalker/Google-Antigravity-Skill.git $dest
```
*(If `skills` already exists on the new PC, rename or merge it first, then run `.\sync.ps1`.)*

### macOS / Linux
```bash
git clone https://github.com/Prathwalker/Google-Antigravity-Skill.git ~/.gemini/config/skills
```

## Syncing Current & Future Skills

Whenever you add, install, or update a skill in `~/.gemini/config/skills`, run:

- **Windows (PowerShell):**
  ```powershell
  & "$HOME\.gemini\config\skills\sync.ps1"
  ```
- **macOS / Linux:**
  ```bash
  bash ~/.gemini/config/skills/sync.sh
  ```

This pulls any new skills from your other PCs and commits & pushes any new or updated skills from this PC.
