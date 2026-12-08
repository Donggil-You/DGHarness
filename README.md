# DGHarness

2026-12-08 시점에 Ubuntu 22.04 머신의 Claude Code에 걸려 있던 하네스의 스냅샷이다. 설치 스크립트가 아니라 **참고용 기록**이므로 `settings.sanitized.json`을 `~/.claude/settings.json`에 그대로 덮어쓰지 말 것.

## 구성

| 경로 | 내용 | 출처 |
|:---|:---|:---|
| `settings.sanitized.json` | 실제 settings.json에서 홈 경로를 `~`로 바꾸고 Orca 앱이 주입한 훅을 뺀 것 | 이 머신 |
| `claudebase/runtime/` | 훅 스크립트, 에이전트 정의, output-style, 스킬 | luckkim123/claudebase, 수정 없이 복사 |
| `claudebase/config/CLAUDE.md` | 사용자 범위 CLAUDE.md (`~/.claude/CLAUDE.md`가 이 파일로 심볼릭 링크됨) | 같은 저장소 |
| `claudebase/LICENSE`, `claudebase/UPSTREAM.txt` | MIT 라이선스 원문과 복사 기준 커밋 | 같은 저장소 |

`claudebase/`는 [luckkim123/claudebase](https://github.com/luckkim123/claudebase) 커밋 `f6ba1729f0d2`의 사본이며 MIT 라이선스(저작권 luckkim123)를 따른다. 최신 내용은 원본 저장소를 볼 것.

## settings.json에 등록된 훅 (20개)

| 이벤트 | matcher | 이름 | 스크립트 |
|:---|:---|:---|:---|
| PreToolUse | `Edit\|Write\|MultiEdit\|Bash` | GATEGUARD_FACT_FORCE | `~/claudebase/runtime/skills/gateguard/hooks/run.js` |
| PreToolUse | `Edit\|Write` | STRATEGIC_COMPACT_SUGGEST | `~/claudebase/runtime/skills/strategic-compact/hooks/suggest-compact.js` |
| PreToolUse | `Bash\|Read\|Edit\|Write\|MultiEdit` | SESSION_GATE | `~/claudebase/runtime/hooks/session-gate.py` |
| PreToolUse | `AskUserQuestion` | ASKUSERQUESTION_GUARD | `~/claudebase/runtime/hooks/askuserquestion-guard.py` |
| PreToolUse | `SendMessage` | SENDMESSAGE_GUARD | `~/claudebase/runtime/hooks/sendmessage-guard.py` |
| PreToolUse | `Agent\|Task` | AGENT_ROUTING_GUARD | `~/claudebase/runtime/hooks/agent-routing-guard.py` |
| PreToolUse | `Bash\|Grep` | GRAPHIFY_SEARCH_GUARD | `~/claudebase/runtime/hooks/graphify-guard.sh` |
| PreToolUse | `Read\|Glob` | GRAPHIFY_READ_GUARD | `~/claudebase/runtime/hooks/graphify-guard.sh` |
| UserPromptSubmit | `-` | SESSION_TITLE_3WORDS | `~/claudebase/runtime/hooks/session-title-3words.py` |
| PreCompact | `-` | COMPACT_GUARD_HUB_SURVIVE | `~/claudebase/runtime/hooks/compact-guard.py` |
| Stop | `-` | SURROGATE_AUTO_REPAIR | `~/claudebase/runtime/hooks/fix_surrogate.py` |
| Stop | `-` | MALFORMED_TOOLCALL_GUARD | `~/claudebase/runtime/hooks/detect_malformed_toolcall.py` |
| Stop | `-` | ASKUSERQUESTION_RETRY_GUARD | `~/claudebase/runtime/hooks/askuserquestion_retry.py` |
| Stop | `-` | GRAPH_REFRESH | `~/claudebase/runtime/hooks/graph-refresh.sh` |
| Stop | `-` | USAGE_TRACKER | `~/claudebase/runtime/hooks/usage_tracker.py` |
| Stop | `-` | DELIVERY_GATE | `~/claudebase/runtime/skills/delivery-gate/hooks/quality-gate.py` |
| SessionStart | `-` | SURROGATE_AUTO_REPAIR_ON_START | `~/claudebase/runtime/hooks/fix_surrogate.py` |
| SessionStart | `-` | HUD_ENSURE_ON_START | `~/claudebase/runtime/hooks/hud-ensure.sh` |
| SessionStart | `-` | GRAPH_OFFER | `~/claudebase/runtime/hooks/graph-offer.sh` |
| SessionStart | `-` | GRAPHIFY_DEBT | `~/claudebase/runtime/hooks/graphify-debt.sh` |

이 표에 없는 훅도 있다. 라우팅(`omha`), 실험(`omx`), 문서(`omd`) 등은 아래 플러그인이 자기 훅을 직접 들고 오므로 settings.json에 나타나지 않고, 이 저장소에도 코드가 없다.

## 활성 플러그인 (27개)

| 마켓플레이스 | 플러그인 |
|:---|:---|
| claude-plugins-official | clangd-lsp, pyright-lsp, superpowers, commit-commands, code-review, feature-dev, learning-output-style, context7, claude-code-setup, claude-md-management, code-simplifier, pr-review-toolkit |
| omc | oh-my-claudecode |
| heroacademia | oh-my-experiments, oh-my-docs, oh-my-scholar, oh-my-project, oh-my-orchestrator, oh-my-heroacademia |
| ponytail | ponytail |
| thedotmack | claude-mem |
| axlabs | axlabs-mckinsey-pptx |
| remotion | remotion |
| ui-ux-pro-max-skill | ui-ux-pro-max |
| marketingskills | marketing-skills |
| elementalsouls | claude-bughunter |
| text-to-cad | text-to-cad |

## 마켓플레이스

| 이름 | 출처 | 자동 업데이트 |
|:---|:---|:---|
| thedotmack | https://github.com/thedotmack/claude-mem | - |
| ponytail | https://github.com/DietrichGebert/ponytail.git | auto |
| omc | https://github.com/Yeachan-Heo/oh-my-claudecode.git | auto |
| heroacademia | https://github.com/luckkim123/oh-my-heroacademia.git | auto |
| claude-plugins-official | https://github.com/anthropics/claude-plugins-official.git | auto |
| remotion | https://github.com/remotion-dev/claude-code-plugin | - |
| ui-ux-pro-max-skill | https://github.com/nextlevelbuilder/ui-ux-pro-max-skill | - |
| marketingskills | https://github.com/coreyhaines31/marketingskills | - |
| elementalsouls | https://github.com/elementalsouls/Claude-BugHunter | - |
| text-to-cad | (local directory) | - |

`text-to-cad`는 이 머신의 로컬 디렉터리를 가리키므로 다른 머신에서는 재현되지 않는다.

## 일부러 뺀 것

로그인 정보(`.credentials.json`), `.claude.json`, `settings.local.json`, `mcp.json`, 대화 기록과 메모리, 플러그인 캐시, Orca 앱이 주입한 훅.

## 재현 순서(검증하지 않음)

1. claudebase 원본 저장소를 받아 설치한다.
2. 위 마켓플레이스를 `/plugin marketplace add`로 등록하고 플러그인을 켠다.
3. `settings.sanitized.json`을 보고 필요한 항목만 옮긴다.

이 순서를 다른 머신에서 실제로 돌려 본 적은 없다.
