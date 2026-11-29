#!/usr/bin/env bash
# fleet 설치 — herdr + OpenCode(Supervisor/Worker) + Claude Code(Advisor) 멀티 에이전트 팀
#
# setup.sh가 자동으로 돌리지 않는다(선택 설치). 필요한 맥에서만 직접 실행한다:
#   bash ~/_GIT_REPO/settings/macOS/fleet/install.sh
#
# 하는 일
#   1) herdr, opencode, claude-code(CLI) 설치 (이미 있으면 건너뜀)
#   2) 이 폴더의 설정을 제자리에 심볼릭 링크로 연결
#      - 대상이 없으면 링크를 만든다
#      - 대상이 같은 내용이면 링크로 바꾼다 (원본은 백업)
#      - 대상이 다른 내용이면 덮어쓰지 않고 건너뛴다 (직접 비교 후 처리)
#   3) ~/.config/opencode/cli.json에 session 설정(thinking·verbosity·tps)과 단축키(Ctrl+X v·h)만 병합
#   4) herdr 연동 설치 (OpenCode 플러그인, Claude SessionStart 훅)
#   5) ~/.local/bin을 PATH에 추가 (~/.zprofile)
# 실행 중인 것은 건드리지 않는다. 사용법: ~/.config/fleet/README.md
#
# ⚠️ config/opencode/opencode.jsonc의 vLLM 주소(baseURL)는 이 저장소를 만든 네트워크 기준이다.
#    다른 서버를 쓰면 설치 후 그 파일의 baseURL만 고친다.

set -euo pipefail
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

SRC="$(cd "$(dirname "$0")" && pwd)"
BK="$HOME/.local/share/fleet/backups/$(date +%Y%m%d-%H%M%S)"

say()  { printf '    %s\n' "$*"; }

# --- 1) 프로그램 ---
for f in herdr opencode; do
  brew list --formula "$f" >/dev/null 2>&1 && say "$f: 이미 설치됨" || brew install "$f"
done
if command -v claude >/dev/null 2>&1; then say "claude: 이미 설치됨"; else brew install --cask claude-code; fi

# --- 2) 설정 링크 ---
link() {  # link <저장소 안 경로> <대상 경로>
  local src="$SRC/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    say "ok   $dst"; return
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if diff -rq "$src" "$dst" >/dev/null 2>&1; then
      mkdir -p "$BK"; mv "$dst" "$BK/"; say "백업 후 링크 $dst"
    else
      say "건너뜀(내용 다름) $dst  ← 비교: diff -r '$src' '$dst'"; return
    fi
  fi
  ln -s "$src" "$dst"; say "link $dst"
}
link bin/fleet                          "$HOME/.local/bin/fleet"
link config/fleet/config.json           "$HOME/.config/fleet/config.json"
link config/fleet/README.md             "$HOME/.config/fleet/README.md"
link config/fleet/prompts               "$HOME/.config/fleet/prompts"
link config/opencode/opencode.jsonc     "$HOME/.config/opencode/opencode.jsonc"
link config/opencode/agents/fleet-supervisor.md "$HOME/.config/opencode/agents/fleet-supervisor.md"
link config/opencode/agents/fleet-worker.md     "$HOME/.config/opencode/agents/fleet-worker.md"
link config/opencode/skills/fleet       "$HOME/.config/opencode/skills/fleet"
link config/herdr/config.toml           "$HOME/.config/herdr/config.toml"
mkdir -p "$HOME/.local/share/fleet/teams"

# --- 3) OpenCode 화면 설정 병합 (herdr 연동이 같은 파일에 plugins를 쓰므로 링크하지 않는다) ---
/usr/bin/python3 - "$SRC/config/opencode/cli.session.json" "$HOME/.config/opencode/cli.json" <<'PY'
import json, sys, os
src, dst = sys.argv[1], sys.argv[2]
cur = json.load(open(dst)) if os.path.exists(dst) else {}
new = json.load(open(src))
cur.setdefault("session", {}).update(new["session"])
kb = cur.setdefault("keybinds", {})
for k, v in new.get("keybinds", {}).items():
    kb.setdefault(k, v)   # 이미 직접 정한 키는 그대로 둔다
json.dump(cur, open(dst, "w"), indent=2); open(dst, "a").write("\n")
PY
say "merge ~/.config/opencode/cli.json (session, keybinds)"

# --- 4) herdr 연동 ---
mkdir -p "$HOME/.claude"
herdr integration install opencode >/dev/null && say "herdr integration: opencode"
herdr integration install claude   >/dev/null && say "herdr integration: claude"

# --- 5) PATH ---
grep -q '.local/bin' "$HOME/.zprofile" 2>/dev/null || {
  printf '\n# fleet 등 사용자 실행 파일\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$HOME/.zprofile"
  say "PATH: ~/.zprofile에 ~/.local/bin 추가 (새 터미널부터 적용)"
}

cat <<'EOF'

    다음 단계 (사람)
      - Advisor를 쓰려면 Claude Code 로그인: claude  (처음 실행 마법사·폴더 신뢰 확인은 직접)
      - 점검: fleet doctor
      - 사용: 프로젝트 폴더에서 fleet   (가이드: ~/.config/fleet/README.md)
EOF
