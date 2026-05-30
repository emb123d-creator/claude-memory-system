# Claude Memory System

Persistent memory for Claude Code. Claude forgets everything when you close it. This fixes that.

## The Problem

Every Claude Code session starts cold. Claude has no memory of previous conversations, projects, or preferences. You repeat yourself constantly, re-explain context, and lose continuity.

## The Solution

A file-based memory system that automatically loads on session start. Claude reads your memory files at startup and picks up where you left off. You build memory over time — the more sessions, the richer the context.

## How It Works

- **SessionStart hook** loads all memory files into Claude's context automatically
- **Stop hook** timestamps active sessions so you have a breadcrumb trail
- **Memory files** are plain markdown — human readable, easy to edit
- **Priority loading** — user profile and feedback load first (always critical), then projects
- **Age warnings** — files older than 90 days get flagged as potentially stale
- **Contradiction checker** — groups files by topic so you can spot conflicts

## Install

### 1. Copy hook scripts

Copy the `hooks/` folder contents into `~/.claude/hooks/`:

```
~/.claude/hooks/session-start-memory.ps1
~/.claude/hooks/save-session-memory.ps1
~/.claude/hooks/contradiction-check.ps1
```

### 2. Create your memory directory

Create a folder for your project memory. Replace `YOUR-PROJECT` with your project name:

```
~/.claude/projects/YOUR-PROJECT/memory/
```

Copy the `templates/` folder contents into that memory directory.

### 3. Update the hook scripts

Open `session-start-memory.ps1` and `save-session-memory.ps1` and update the `$memDir` path to match your memory directory.

### 4. Wire up settings.json

Add these hooks to `~/.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\Users\\YOU\\.claude\\hooks\\session-start-memory.ps1\"",
            "timeout": 15,
            "statusMessage": "Loading memory..."
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "powershell -NoProfile -ExecutionPolicy Bypass -File \"C:\\Users\\YOU\\.claude\\hooks\\save-session-memory.ps1\"",
            "timeout": 10,
            "statusMessage": "Saving session log..."
          }
        ]
      }
    ]
  }
}
```

### 5. Restart Claude Code

Memory loads automatically on next session start.

## Memory File Format

All memory files use this frontmatter:

```markdown
---
name: short-kebab-case-slug
description: One line summary of what this memory contains
metadata:
  type: user | feedback | project | reference
  date_written: "2026-01-15"
---

Memory content here.
```

**Types:**
- `user` — who you are, your preferences, your expertise level
- `feedback` — corrections and guidance for Claude's behavior
- `project` — ongoing work, goals, context
- `reference` — pointers to external resources

## Writing Memories

Ask Claude to write a memory during any session:

> "Save this to memory: [thing you want remembered]"

Claude will create a properly formatted file and add it to `MEMORY.md`.

## Running the Contradiction Checker

```powershell
powershell -File "~/.claude/hooks/contradiction-check.ps1"
```

Groups your memory files by topic. Review files in the same group for conflicting facts.

## Tips

- Update stale memories when things change — old memories can mislead
- Keep memory files focused — one topic per file
- The `MEMORY.md` index is what gets loaded as the summary — keep entries under 150 chars
- Delete memories that no longer apply

## License

MIT
