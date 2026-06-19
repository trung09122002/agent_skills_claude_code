# Robotics Claude Code Skill Pack

Reusable Claude AI skills cho robotics, ROS, computer vision, và edge AI repositories. Xây dựng theo [Anthropic Agent Skills standard](https://docs.anthropic.com), adapted từ Codex skill pack, với caveman mode mặc định always-on.

## So sánh với Codex version

| | Codex | Claude Code (this pack) |
|---|---|---|
| Global instructions | `AGENTS.md` | `CLAUDE.md` |
| Install target | `.agents/skills/` | `.agents/skills/` |
| Description format | Basic | Trigger conditions (PDF guideline) |
| Examples section | Không có | Có (Ví dụ minh hoạ) |
| Troubleshooting | Không có | Có (Khắc phục sự cố) |
| Caveman always-on | Trong AGENTS.md | Trong CLAUDE.md |
| Caveman commands | Text-based | `/caveman [mode]` slash commands |

## Cấu trúc

```
agent_skills_claude_code/
├── CLAUDE.template.md          # Copy thành CLAUDE.md — caveman always on
├── install.sh
├── README.md
├── skills/
│   ├── [14 robotics skills]/SKILL.md
│   └── [7 caveman skills]/SKILL.md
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

Installer sẽ:
- Copy `skills/` vào `.agents/skills/`
- Copy `CLAUDE.template.md` thành `CLAUDE.md` (caveman always on, full mode)
- Copy `templates/PROJECT_CONTEXT.template.md` thành `PROJECT_CONTEXT.md`

## Caveman Mode (Always On)

`CLAUDE.md` được tạo từ `CLAUDE.template.md` đã bao gồm caveman rules ở Cấp 1 — nạp vào system prompt mỗi session, không cần trigger thủ công.

**Default:** `full` (~60% token savings)

**Override:**
```
/caveman lite     # nhẹ hơn (~30%)
/caveman ultra    # mạnh hơn (~75%)
normal mode       # tắt
```

Auto-revert về normal cho: security warnings, irreversible actions, multi-step sequences phức tạp.

## Skill List (21 skills)

### Robotics & CV (14 skills)

| Skill | Trigger phrases |
|---|---|
| `project-onboarding` | "onboard repo mới", "tìm hiểu project", "PROJECT_CONTEXT.md chưa có" |
| `read-source-code` | "giải thích code này", "trace logic node X", "tìm bug" |
| `patch-preview-before-edit` | "xem trước thay đổi", "preview diff", code nhạy cảm |
| `ros-package-analysis` | "phân tích package", "kiểm tra dependencies" |
| `ros-topic-debugging` | "topic không có data", "QoS incompatible", "rate thấp" |
| `tf-frame-debugging` | "missing transform", "extrapolation error", "TF broken" |
| `rosbag-analysis` | "phân tích bag", "debug từ recording", "xem topic rate" |
| `cv-pipeline-analysis` | "debug perception node", "image encoding", "CV pipeline" |
| `edge-ai-deployment` | "deploy model lên edge", "TensorRT deployment" |
| `model-conversion-debugging` | "ONNX export thất bại", "accuracy giảm sau conversion" |
| `robotics-code-review` | "review code", "check PR", "kiểm tra launch file" |
| `real-time-performance-profiling` | "frame rate thấp", "callback backlog", "CPU quá tải" |
| `repo-context-maintainer` | "cập nhật context", "refresh project map" |
| `technical-document-reader` | "đọc tài liệu này", "extract specs từ PDF" |

### Caveman — Token Compression (7 skills)

| Skill | Trigger | Mô tả |
|---|---|---|
| `caveman` | `/caveman [mode]` | Always on. Đổi mức nén hoặc tắt |
| `caveman-commit` | `/caveman-commit` | Terse conventional commits <50 chars |
| `caveman-review` | `/caveman-review` | Code review nén `L<line>: problem. fix.` |
| `caveman-stats` | `/caveman-stats` | Ước tính token savings session này |
| `caveman-compress` | `/caveman-compress <file>` | Nén markdown memory files ~46% |
| `cavecrew` | "dùng cavecrew" | 3 subagents với output nén ~60% |
| `caveman-help` | `/caveman-help` | Bảng tham chiếu tất cả modes và lệnh |

## Context Files

```sh
# Tạo thêm sau install:
cp templates/ROS_TOPIC_MAP.template.md ROS_TOPIC_MAP.md
cp templates/TF_FRAME_MAP.template.md TF_FRAME_MAP.md
cp templates/MODEL_DEPLOYMENT_CONTEXT.template.md MODEL_DEPLOYMENT_CONTEXT.md
```

Sau đó: *"Dùng project-onboarding skill để inspect repo và cập nhật PROJECT_CONTEXT.md"*
