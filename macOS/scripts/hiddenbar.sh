#!/usr/bin/env bash
# Hidden Bar 설치 + 메뉴 막대 접기 설정
#
# Stats 왼쪽의 메뉴 막대 아이콘을 전부 접었다 폈다 한다.
#
# macOS 27부터는 자리가 아니라 "앱별 보임/숨김 표"로 숨긴다(아래 --- 앱별 --- 참고).
# 27.3부터는 "시스템 및 앱 보호 기능 오버라이드" 권한이 있어야 숨겨진다 (SETUP-LOG 24번).
#
#   접힘:  ‹  [Tailscale]  [Stats]  Wi-Fi  한  배터리
#   펼침:  … Claude  ChatGPT  Notion  |  ›  [Tailscale]  [Stats]  Wi-Fi  한  배터리
#
# Hidden Bar는 아이콘 두 개를 띄운다.
#   화살표(hiddenbar_expandcollapse) — 누르면 접기/펴기
#   구분선(hiddenbar_separate)       — 이 왼쪽에 있는 아이콘이 접힌다
# 접을 때는 구분선 길이를 화면보다 길게 늘려서 왼쪽 아이콘들을 화면 밖으로 밀어낸다.

set -euo pipefail
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

D="com.dwarvesv.minimalbar"
APP="/Applications/Hidden Bar.app"

brew list --cask hiddenbar >/dev/null 2>&1 || brew install --cask hiddenbar

killall "Hidden Bar" 2>/dev/null || true
sleep 1

# --- 위치 ---
# 메뉴 막대 위치는 오른쪽 끝에서 잰 거리(scripts/menubar.sh 참고). 값이 작을수록 오른쪽.
#   Stats(359) < Tailscale(362, scripts/tailscale.sh) < 화살표(700) < 구분선(707)
#   365로 두면 27.3에서 화살표가 Stats 오른쪽으로 갔다. 넉넉히 큰 값이라야 Tailscale 왼쪽에 놓인다.
# 다른 앱 아이콘은 이보다 큰 값이라 구분선 왼쪽에 놓이고, 접으면 숨겨진다.
# macOS 26 이하는 자리로 숨기므로 365/372를 쓴다. 700이면 그보다 값이 작은 앱 아이콘이 화살표 오른쪽에 남아 안 숨는다.
ARROW=365; SEP=372
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 27 ]; then ARROW=700; SEP=707; fi
defaults write "$D" "NSStatusItem Preferred Position hiddenbar_expandcollapse" -float "$ARROW"
defaults write "$D" "NSStatusItem Preferred Position hiddenbar_separate"       -float "$SEP"

# --- 옵션 ---
# 로그인 시 시작. 앱이 시작할 때 이 값을 보고 SMAppService로 스스로 등록한다.
defaults write "$D" isAutoStart -bool true
# 실행할 때마다 설정 창 띄우기(기본 켬) → 끔. 로그인할 때마다 창이 뜨지 않게.
defaults write "$D" isShowPreferences -bool false
# 나머지는 앱 기본값 그대로: 펼친 뒤 10초 지나면 자동으로 접힘, 클릭해야 펼침.

# 처음 보는 앱의 아이콘은 숨김(2)으로. 0=물어보기, 1=보임(기본값).
defaults write "$D" newAppDefaultSection -int 2

# --- 로그인 항목 ---
# isAutoStart만 믿었더니 macOS 업데이트 재시동 뒤 안 켜졌다(2026-12-30). 로그인 항목에도 넣는다.
if osascript -e 'tell application "System Events" to get name of every login item' 2>/dev/null | grep -q "Hidden Bar"; then
  echo "    로그인 항목: 이미 등록됨"
elif osascript -e 'tell application "System Events" to make login item at end with properties {path:"/Applications/Hidden Bar.app", hidden:true}' >/dev/null 2>&1; then
  echo "    로그인 항목: 등록 완료"
else
  echo "    로그인 항목: 등록 실패 — 시스템 설정 > 일반 > 로그인 항목에서 직접 추가"
fi

open -g -a "$APP"

# --- 앱별 보임/숨김 (macOS 27 이상) ---
# 앱은 화살표 오른쪽에 있는 아이콘을 "보임"으로 되돌린다. pinnedDragLocks(설정의 "드래그 무시")에
# 넣어야 고정된다. SHOW만 보이고, 앱이 한 번이라도 본 나머지 타사 앱은 전부 숨긴다. Apple 항목은 건드리지 않는다.
SHOW=(eu.exelban.Stats io.tailscale.ipn.macsys)
if [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 27 ]; then
  sleep 6   # 첫 목록을 읽을 시간
  killall "Hidden Bar" 2>/dev/null || true
  sleep 2
  LOCKS=("${SHOW[@]}")
  for b in "${SHOW[@]}"; do defaults write "$D" pinnedSections -dict-add "$b" -int 0; done
  while IFS= read -r b; do
    case "$b" in ''|com.apple.*|eu.exelban.Stats|io.tailscale.ipn.macsys) continue ;; esac
    defaults write "$D" pinnedSections -dict-add "$b" -int 1
    LOCKS+=("$b")
  done < <(defaults export "$D" - | plutil -extract pinnedSections xml1 -o - - 2>/dev/null | sed -n 's/.*<key>\(.*\)<\/key>.*/\1/p')
  defaults write "$D" pinnedDragLocks -array "${LOCKS[@]}"
  open -g -a "$APP"
  echo "    보임: Stats, Tailscale / 숨김: 나머지 타사 앱 $((${#LOCKS[@]} - ${#SHOW[@]}))개"
fi
echo "    Hidden Bar 실행 — ‹ 를 누르면 접힌 아이콘이 펼쳐진다 (10초 뒤 자동으로 접힘)"
