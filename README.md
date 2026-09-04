# Robotics Claude Code Skill Pack

Reusable Claude AI skills for robotics, ROS, computer vision, and edge AI repositories. Built on the [Anthropic Agent Skills standard](https://docs.anthropic.com), adapted from the Codex skill pack, with caveman mode always-on by default.

## Comparison with Codex version

| | Codex | Claude Code (this pack) |
|---|---|---|
| Global instructions | `AGENTS.md` | `CLAUDE.md` |
| Install target | `.agents/skills/` | `.claude/skills/` |
| Description format | Basic | Trigger conditions (PDF guideline) |
| Examples section | No | Yes |
| Troubleshooting section | No | Yes |
| Caveman always-on | In AGENTS.md | In CLAUDE.md |
| Caveman commands | Text-based | `/caveman [mode]` slash commands |

## Structure

```
agent_skills_claude_code/
├── CLAUDE.template.md          # Copied as CLAUDE.md — caveman always on
├── install.sh
├── README.md
├── hooks/
│   ├── block-build.sh          # PreToolUse hook — blocks build/run commands
│   └── settings.hook.json      # hook registration merged into .claude/settings.json
├── skills/
│   ├── [15 robotics skills]/SKILL.md
│   ├── [7 caveman skills]/SKILL.md
│   └── humanizer/SKILL.md      # vendored from blader/humanizer (MIT)
└── templates/
    ├── PROJECT_CONTEXT.template.md
    ├── ROS_TOPIC_MAP.template.md
    ├── TF_FRAME_MAP.template.md
    └── MODEL_DEPLOYMENT_CONTEXT.template.md
```

## Install

```sh
cd /path/to/target-repo
/path/to/agent_skills_claude_code/install.sh
```

The installer will:
- Copy `skills/` into `.claude/skills/` (native Claude Code skill directory — auto-discovered, invocable as `/<skill-name>`)
- Copy `CLAUDE.template.md` as `CLAUDE.md` (caveman always on, full mode)
- Copy `templates/PROJECT_CONTEXT.template.md` as `PROJECT_CONTEXT.md`
- Install the build-handoff hook into `.claude/hooks/` and register it in `.claude/settings.json`

## Build Handoff (Hook-Enforced)

Claude never runs `colcon build`, `make`, `pip install`, `ros2 launch`, `docker build`, training scripts, or firmware flashing on its own — foreground or backgrounded. It prints the exact command for you to run in your own terminal, then stops and waits for you to report the result.

Enforced at the harness level by a `PreToolUse` hook, not just by instructions:

```
.claude/hooks/block-build.sh   # exit 2 = tool call cancelled
.claude/settings.json          # registers the hook for Bash
```

Restart Claude Code after install to load the hook. It parses `tool_input.command` with `python3` (falling back to `jq`), so it matches real commands only — `cat /tmp/build.log` stays allowed.

An existing `.claude/settings.json` is merged, not overwritten; a `.bak` is written first, and re-running the installer is idempotent.

**Override:** when you explicitly ask Claude to run a build command, it appends `# user-approved` to bypass the hook — visible in the command so you always see it happen.

See the `manual-build-handoff` skill for the handoff format and examples.

## Caveman Mode (Always On)

`CLAUDE.md` is generated from `CLAUDE.template.md` which embeds caveman rules at the top level — loaded into the system prompt every session, no manual trigger needed.

**Default:** `full` (~60% token savings)

**Override:**
```
/caveman lite     # lighter (~30%)
/caveman ultra    # stronger (~75%)
normal mode       # off
```

Auto-reverts to normal for: security warnings, irreversible actions, complex multi-step sequences.

## Skill List (23 skills)

### Robotics & CV (15 skills)

| Skill | Trigger phrases |
|---|---|
| `project-onboarding` | "onboard new repo", "explore project", "PROJECT_CONTEXT.md missing" |
| `read-source-code` | "explain this code", "trace logic of node X", "find bug" |
| `patch-preview-before-edit` | "preview changes", "show diff before editing", sensitive files |
| `manual-build-handoff` | "don't run it yourself", "give me the command", any build/launch/install command |
| `ros-package-analysis` | "analyze package", "check dependencies" |
| `ros-topic-debugging` | "topic has no data", "QoS incompatible", "low rate" |
| `tf-frame-debugging` | "missing transform", "extrapolation error", "TF broken" |
| `rosbag-analysis` | "analyze bag", "debug from recording", "check topic rate" |
| `cv-pipeline-analysis` | "debug perception node", "image encoding", "CV pipeline" |
| `edge-ai-deployment` | "deploy model to edge", "TensorRT deployment" |
| `model-conversion-debugging` | "ONNX export failed", "accuracy drop after conversion" |
| `robotics-code-review` | "review code", "check PR", "inspect launch file" |
| `real-time-performance-profiling` | "low frame rate", "callback backlog", "CPU overloaded" |
| `repo-context-maintainer` | "update context", "refresh project map" |
| `technical-document-reader` | "read this document", "extract specs from PDF" |

### Caveman — Token Compression (7 skills)

| Skill | Trigger | Description |
|---|---|---|
| `caveman` | `/caveman [mode]` | Always on. Change compression level or turn off |
| `caveman-commit` | `/caveman-commit` | Terse conventional commits <50 chars |
| `caveman-review` | `/caveman-review` | Compressed code review `L<line>: problem. fix.` |
| `caveman-stats` | `/caveman-stats` | Estimated token savings this session |
| `caveman-compress` | `/caveman-compress <file>` | Compress markdown memory files ~46% |
| `cavecrew` | "use cavecrew" | 3-subagent delegation with ~60% compressed output |
| `caveman-help` | `/caveman-help` | Quick reference card for all modes and commands |

### Writing (1 skill)

| Skill | Trigger | Description |
|---|---|---|
| `humanizer` | `/humanizer`, "viết lại cho tự nhiên", "bỏ giọng AI", "humanize this" | Rewrite AI-sounding prose (README, docs, commit/PR text) without changing what it says |

Vendored from [blader/humanizer](https://github.com/blader/humanizer) v2.11.2 (MIT), body verbatim; the description adds Vietnamese trigger phrases. Its 35 patterns come from Wikipedia's ["Signs of AI writing"](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing).

Caveman mode does not compress humanizer output — the rewritten text is the deliverable and is returned as full prose. To pull upstream updates:

```sh
git clone --depth 1 https://github.com/blader/humanizer.git /tmp/humanizer
cp /tmp/humanizer/SKILL.md skills/humanizer/SKILL.md   # then re-apply the description block
```

## Context Files

The installer automatically copies `PROJECT_CONTEXT.md` because it is required — every skill reads this file first. The other three are **optional**: only copy them when the project actually uses those systems.

| File | When to use |
|---|---|
| `ROS_TOPIC_MAP.md` | Project has many ROS topics that need to be documented |
| `TF_FRAME_MAP.md` | Project uses a TF/TF2 frame tree |
| `MODEL_DEPLOYMENT_CONTEXT.md` | Project deploys AI models to edge/device |

`CLAUDE.md` reads these files only *if they exist* — skipping them has no downside other than less context available when debugging TF, topics, or model issues.

```sh
# Copy only the files your project needs:
cp templates/ROS_TOPIC_MAP.template.md ROS_TOPIC_MAP.md
cp templates/TF_FRAME_MAP.template.md TF_FRAME_MAP.md
cp templates/MODEL_DEPLOYMENT_CONTEXT.template.md MODEL_DEPLOYMENT_CONTEXT.md
```

Then: *"Use the project-onboarding skill to inspect this repo and populate PROJECT_CONTEXT.md"*
