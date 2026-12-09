# DGHarness

Ubuntu 22.04 머신의 Claude Code 하네스(훅, 플러그인, 설정)를 다른 컴퓨터에 그대로 설치하는 저장소다. 2026-12-09 기준.

## 설치

```bash
git clone https://github.com/Donggil-You/DGHarness.git
cd DGHarness
./install.sh --dry-run   # 무엇을 하는지 먼저 확인
./install.sh
```

설치가 끝나면 Claude Code를 열고 `/oh-my-claudecode:omc-setup`을 한 번 실행해 HUD 설치를 마친다(설치기가 안내한다).

## install.sh가 하는 일

1. `~/claudebase`가 없으면 [luckkim123/claudebase](https://github.com/luckkim123/claudebase)를 clone해 이 머신과 같은 커밋(`f6ba1729f0d2`)에 맞춘다. 이미 있으면 건드리지 않고, 커밋이 다르면 경고만 한다.
2. `~/.claude/settings.local.json`이 **없을 때만** 이 저장소의 `settings.local.json`을 복사하고 `env.PATH`에 그 컴퓨터의 node 경로를 채운다. 이미 있으면 그대로 두므로, 그때는 이 저장소의 플러그인 목록이 반영되지 않는다. 내용을 직접 합칠 것.
3. 기존 `~/.claude/settings.json`을 `settings.json.bak-dgharness`로 백업한다(claudebase 설치기는 백업을 만들지 않는다).
4. claudebase의 `installer/install.sh`를 실행한다. 공통 `config/settings.json`과 `settings.local.json`을 합쳐 `~/.claude/settings.json`을 만들고, CLAUDE.md·스킬·에이전트를 링크하고, 플러그인을 설치한다.

`--dry-run`, `--copy`, `--verbose`는 claudebase 설치기로 그대로 넘어간다.

## 미리 필요한 것

git, python3, Claude Code(`claude`), node, jq, uv. 없으면 설치기가 경고하고 계속 진행하지만, `claude`가 없으면 플러그인 설치는 통째로 건너뛴다.

## 직접 채워야 하는 것

- Claude Code 로그인.
- `~/claudebase/secrets/secrets.env`의 키(예: gen-image 스킬의 `GEMINI_API_KEY`). 설치기가 없으면 경고한다.
- `omx` CLI. 설치기가 oh-my-experiments 플러그인 캐시에서 `omx-core`를 찾아 설치하므로(`installer/lib/omx.sh`), 플러그인이 설치된 뒤 `./install.sh`를 한 번 더 실행한다.

## 들어 있는 것

`settings.local.json`은 이 머신의 개별 설정이다. 플러그인 14개, 마켓플레이스 4개, `model: sonnet`, `effortLevel: xhigh` 등이 있다. 나머지(훅 20개, 기본 플러그인, 마켓플레이스)는 claudebase의 `config/settings.json`에서 온다. 둘을 합친 결과가 이 머신의 `~/.claude/settings.json`이다.

## 일부러 뺀 것

`text-to-cad`(이 머신의 로컬 폴더를 가리키는 마켓플레이스), nvm node 경로(설치할 때 그 컴퓨터의 node로 채운다), 로그인 정보, 대화 기록과 메모리, Orca 앱이 주입한 훅.

## 검증 상태

임시 HOME에서 `install.sh`를 실제로 실행해 확인했다. 종료 코드 0이고, 만들어진 settings.json이 이 머신의 것과 비교해 훅 20개가 모두 같았다. 플러그인과 마켓플레이스는 `text-to-cad`만 달랐다.

확인하지 않은 것: `claude`가 있는 환경에서의 플러그인 설치, 실제 다른 컴퓨터에서의 설치, `omx` CLI 설치, macOS.
