#!/usr/bin/env bash
# fleet 설치 — herdr 위의 Supervisor / Advisor / Worker 팀 (구성원마다 하네스 claude 또는 opencode)
#
# setup.sh가 자동으로 돌리지 않는다(선택 설치). 필요한 컴퓨터에서만 직접 실행한다(macOS, Linux):
#   bash ~/_GIT_REPO/settings/macOS/fleet/install.sh
#
# 하는 일
#   1) fleet 실행 파일·설정을 제자리에 심볼릭 링크로 연결
#      - 대상이 없으면 링크를 만든다
#      - 대상이 같은 내용이면 링크로 바꾼다 (원본은 백업)
#      - 대상이 다른 내용이면 덮어쓰지 않고 건너뛴다 (직접 비교 후 처리)
#   2) 설정(~/.config/fleet/config.json, 없으면 내장 기본값)에 나오는 하네스만 골라서
#      - 프로그램 설치: brew가 있으면 설치, 없으면 빠진 프로그램 이름만 알려준다
#      - opencode를 쓰면: OpenCode 설정 링크, ~/.config/opencode/cli.json에 session 설정과 단축키(Ctrl+X v·h)만 병합
#      - herdr 연동 설치 (OpenCode 플러그인 / Claude SessionStart 훅)
#   3) ~/.local/bin을 로그인 셸의 PATH에 추가 (zsh: ~/.zprofile, bash: ~/.bashrc, 그 밖: ~/.profile)
# 실행 중인 것은 건드리지 않는다. 사용법: ~/.config/fleet/README.md
#
# ⚠️ config/opencode/opencode.jsonc의 vLLM 주소(baseURL)는 이 저장소를 만든 네트워크 기준이다.
#    다른 서버를 쓰면 설치 후 그 파일의 baseURL만 고친다.

set -euo pipefail
for b in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [ -x "$b" ] && { eval "$("$b" shellenv)"; break; }
done

SRC="$(cd "$(dirname "$0")" && pwd)"
BK="${FLEET_DATA_DIR:-${XDG_DATA_HOME:+$XDG_DATA_HOME/fleet}}"
BK="${BK:-$HOME/.local/share/fleet}/backups/$(date +%Y%m%d-%H%M%S)"
CONF="${FLEET_CONFIG_DIR:-${XDG_CONFIG_HOME:+$XDG_CONFIG_HOME/fleet}}"
CONF="${CONF:-$HOME/.config/fleet}"
OC_CONF="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
MISSING=()

say()  { printf '    %s\n' "$*"; }
need() {  # need <실행 파일> <brew 설치 인자...>
  local bin="$1"; shift
  if command -v "$bin" >/dev/null 2>&1; then say "$bin: 이미 설치됨"; return; fi
  if command -v brew >/dev/null 2>&1 && { [ "$1" != "--cask" ] || [ "$(uname)" = Darwin ]; }; then
    brew install "$@"
  else
    MISSING+=("$bin"); say "$bin: 없음 (직접 설치 필요)"
  fi
}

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

# --- 1) fleet 자체 ---
command -v python3 >/dev/null 2>&1 || { echo "python3가 없다 (fleet은 Python 3.9 이상 필요)"; exit 1; }
link bin/fleet                    "$HOME/.local/bin/fleet"
link config/fleet/config.json     "$CONF/config.json"
link config/fleet/README.md       "$CONF/README.md"
link config/fleet/prompts         "$CONF/prompts"
link config/herdr/config.toml     "${XDG_CONFIG_HOME:-$HOME/.config}/herdr/config.toml"

# --- 2) 설정에 나오는 하네스 ---
USED="$(cd / && FLEET_CONFIG_DIR="$CONF" python3 "$SRC/bin/fleet" _harnesses)"
say "설정에 나오는 하네스: $USED  (나머지는 건너뛴다)"
need herdr herdr

if [[ " $USED " == *" opencode "* ]]; then
  need opencode opencode
  link config/opencode/opencode.jsonc                    "$OC_CONF/opencode.jsonc"
  link config/opencode/agents/fleet-supervisor.md        "$OC_CONF/agents/fleet-supervisor.md"
  link config/opencode/agents/fleet-worker.md            "$OC_CONF/agents/fleet-worker.md"
  link config/opencode/skills/fleet                      "$OC_CONF/skills/fleet"
  # OpenCode 화면 설정 병합 (herdr 연동이 같은 파일에 plugins를 쓰므로 링크하지 않는다)
  python3 - "$SRC/config/opencode/cli.session.json" "$OC_CONF/cli.json" <<'PY'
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
  say "merge $OC_CONF/cli.json (session, keybinds)"
fi
[[ " $USED " == *" claude "* ]] && need claude --cask claude-code

if command -v herdr >/dev/null 2>&1; then
  if [[ " $USED " == *" opencode "* ]] && command -v opencode >/dev/null 2>&1; then
    herdr integration install opencode >/dev/null && say "herdr integration: opencode"
  fi
  if [[ " $USED " == *" claude "* ]] && command -v claude >/dev/null 2>&1; then
    say "알림: herdr의 Claude 연동은 이 계정의 Claude Code 설정 전체(~/.claude/settings.json)에"
    say "      SessionStart 훅을 넣는다. fleet 밖에서 여는 Claude Code 세션에도 적용된다."
    mkdir -p "$HOME/.claude"
    herdr integration install claude >/dev/null && say "herdr integration: claude"
  fi
fi

# --- 3) PATH ---
case "$(basename "${SHELL:-}")" in
  zsh)  RC="$HOME/.zprofile" ;;
  bash) RC="$HOME/.bashrc" ;;
  *)    RC="$HOME/.profile" ;;
esac
grep -q '.local/bin' "$RC" 2>/dev/null || {
  printf '\n# fleet 등 사용자 실행 파일\nexport PATH="$HOME/.local/bin:$PATH"\n' >> "$RC"
  say "PATH: $RC에 ~/.local/bin 추가 (새 터미널부터 적용)"
}

[ ${#MISSING[@]} -gt 0 ] && printf '\n    ⚠️ 직접 설치할 프로그램: %s (설치 후 이 스크립트를 다시 실행하면 연동까지 마친다)\n' "${MISSING[*]}"
cat <<'EOF'

    다음 단계 (사람)
      - Claude Code 구성원을 쓰면 로그인: claude  (처음 실행 마법사·폴더 신뢰 확인은 직접)
      - 점검: fleet doctor
      - 사용: 프로젝트 폴더에서 fleet   (가이드: ~/.config/fleet/README.md)
EOF
