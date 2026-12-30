#!/usr/bin/env bash
# Dock 구성
#
# ⚠️ Finder와 휴지통은 여기서 다루지 않는다.
#    Finder는 `persistent-apps`에 들어 있지 않고 Dock이 항상 맨 왼쪽에 고정으로 그린다.
#    휴지통은 `persistent-others` 소속이라 별개다.
#
# 아이콘 하나는 아래 구조의 dict다:
#   tile-data.file-data._CFURLString      file:// URL (공백은 %20으로 인코딩)
#   tile-data.file-data._CFURLStringType  15 (= file URL)
#   tile-type                             "file-tile"
#
# 경로에 공백이 있는 앱("Google Chrome.app", "App Store.app")은 반드시 %20 인코딩할 것.
# 인코딩하지 않으면 Dock이 물음표 아이콘으로 표시한다.

set -euo pipefail

# ── 이 맥에서 고른 Dock 옵션 ────────────────────────────────────
# setup.sh가 처음에 묻고 이 파일에 저장한다. 나중에 dock.sh만 다시 돌려도 선택이 유지된다.
# 바꾸려면 파일의 값을 0/1로 고치고 이 스크립트를 다시 실행한다. 파일이 없으면 둘 다 0.
#   DOCK_WORK_PC=1        업무용 PC: 범용 그룹 오른쪽에 빈 칸을 하나 더 넣어, 회사 앱을 끌어다 놓을 자리를 만든다
#   DOCK_HIDE_TV_MUSIC=1  Apple TV·음악 아이콘을 뺀다
DOCK_CONF="$HOME/.config/nounique-settings/dock.conf"
DOCK_WORK_PC=0
DOCK_HIDE_TV_MUSIC=0
[ -f "$DOCK_CONF" ] && . "$DOCK_CONF"

# Fusion 경로: ~/Applications/Autodesk Fusion.app 은 실행기(셸 스크립트)일 뿐이고 실제 앱은
#   ~/Library/Application Support/Autodesk/webdeploy/production/<해시>/Autodesk Fusion.app 이다.
#   실행기를 고정하면 Fusion을 켰을 때 실제 앱 아이콘이 Dock에 하나 더 생긴다(같은 앱으로 안 묶임).
#   그래서 지금 설치된 실제 앱(가장 최근 것)을 고정한다. 해시는 Fusion 업데이트 때 바뀌므로
#   업데이트 뒤 Dock 아이콘이 이상하면 이 스크립트를 다시 실행한다. 실제 앱이 없으면 실행기로 대신한다.
FUSION_APP="$HOME/Applications/Autodesk Fusion.app"
_fusion_real=$(ls -dt "$HOME/Library/Application Support/Autodesk/webdeploy/production/"*/"Autodesk Fusion.app" 2>/dev/null | head -1 || true)
[ -n "$_fusion_real" ] && FUSION_APP="$_fusion_real"

# 순서대로. 왼쪽부터 이 순서로 놓인다. (Finder는 이 앞에 자동으로 붙는다)
# "--" 는 그룹 구분: 그 자리에 빈 칸(spacer-tile) 하나를 넣는다.
#   범용 | 코딩 | 코딩 외
# "--work--" 는 업무용 PC 자리: DOCK_WORK_PC=1일 때만 빈 칸을 하나 더 넣는다.
# 그룹에 설치된 앱이 하나도 없으면 그 그룹과 구분 칸은 건너뛴다 (빈 칸이 겹치지 않게).
APPS=(
  # ── 범용 (기본 앱 + 카카오톡 + Chrome) ──
  "/System/Applications/Apps.app"
  "/System/Applications/App Store.app"
  "/System/Applications/System Settings.app"
  "/System/Applications/iPhone Mirroring.app"
  "/System/Applications/Notes.app"
  "/System/Applications/TV.app"
  "/System/Applications/Music.app"
  "/Applications/KakaoTalk.app"
  "/Applications/Google Chrome.app"
  --work--
  --
  # ── 코딩 (설치한 앱, 사용자가 정한 순서 그대로) ──
  "/Applications/Ghostty.app"
  "/Applications/Orca.app"
  "/Applications/Visual Studio Code.app"
  "/Applications/Claude.app"
  "/Applications/ChatGPT.app"
  "/Applications/Slack.app"
  "/Applications/Notion.app"
  "/Applications/Figma.app"
  --
  # ── 코딩 외 (선택 앱, Brewfile.optional) ──
  "$FUSION_APP"
  "/Applications/BambuStudio.app"
)

if [ "$DOCK_HIDE_TV_MUSIC" = 1 ]; then
  KEEP=()
  for p in "${APPS[@]}"; do
    case "$p" in */TV.app|*/Music.app) ;; *) KEEP+=("$p") ;; esac
  done
  APPS=("${KEEP[@]}")
fi

# 존재하지 않는 앱은 건너뛴다 (설치 순서·선택 앱 여부에 따라 없을 수 있다)
MISSING=()
for p in "${APPS[@]}"; do
  case "$p" in --|--work--) continue ;; esac
  [ -d "$p" ] || MISSING+=("$p")
done
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "    없는 앱은 건너뜀:"
  printf '      %s\n' "${MISSING[@]}"
fi

# 공백 → %20 (그 외 특수문자는 이 목록에 없다)
urlencode() { printf '%s' "${1// /%20}"; }

add_url() {
  defaults write com.apple.dock persistent-apps -array-add "
    <dict>
      <key>tile-data</key>
      <dict>
        <key>file-data</key>
        <dict>
          <key>_CFURLString</key><string>$1</string>
          <key>_CFURLStringType</key><integer>15</integer>
        </dict>
      </dict>
      <key>tile-type</key><string>file-tile</string>
    </dict>"
}
add_app() { add_url "file://$(urlencode "$1")/"; }
# 빈 칸. 앱 아이콘 한 칸 너비. 더 좁게 하려면 small-spacer-tile.
add_spacer() {
  defaults write com.apple.dock persistent-apps -array-add \
    '<dict><key>tile-data</key><dict/><key>tile-type</key><string>spacer-tile</string></dict>'
}

# 업무용 PC 자리에 사용자가 끌어다 놓은 앱은 다시 만들 때도 유지한다 (DOCK_WORK_PC=1일 때만).
# 첫 번째와 두 번째 빈 칸 사이에 있는 앱이 그것이다. 위 목록에 있는 앱(예: Slack)을 옮겨 둔 경우에는
# 업무용 자리에 두고 원래 그룹에서는 뺀다. 개인용 맥에서는 이 부분이 돌지 않아 위 목록 순서 그대로다.
WORK_URLS=()
if [ "$DOCK_WORK_PC" = 1 ]; then
  known=" "; coding=" "; g=0
  for p in "${APPS[@]}"; do
    [ "$p" = "--" ] && { g=$((g + 1)); continue; }
    known="$known$(urlencode "file://$p/") "
    [ $g -eq 1 ] && coding="$coding$(urlencode "file://$p/") "
  done
  cur=$(mktemp -t dock)
  defaults export com.apple.dock "$cur"
  i=0; gaps=0; has_work=0; FOUND=()
  while t=$(/usr/libexec/PlistBuddy -c "Print :persistent-apps:$i:tile-type" "$cur" 2>/dev/null); do
    if [ "$t" = "spacer-tile" ]; then
      gaps=$((gaps + 1))
    else
      u=$(/usr/libexec/PlistBuddy -c "Print :persistent-apps:$i:tile-data:file-data:_CFURLString" "$cur" 2>/dev/null || true)
      if [ $gaps -eq 1 ]; then
        [ -n "$u" ] && FOUND+=("$u")
      elif [ $gaps -ge 2 ]; then
        # 두 번째 빈 칸 뒤에 코딩 그룹 앱이 있어야 업무용 자리가 이미 있는 Dock이다.
        # 없으면 첫 빈 칸 뒤가 코딩 그룹이므로(옵션을 처음 켠 경우) 목록에 있는 앱을 업무용으로 오해하지 않는다.
        case "$coding" in *" $u "*) has_work=1 ;; esac
      fi
    fi
    i=$((i + 1))
  done
  rm -f "$cur"
  if [ ${#FOUND[@]} -gt 0 ]; then
    for u in "${FOUND[@]}"; do
      case "$known" in *" $u "*) [ $has_work = 1 ] || continue ;; esac
      WORK_URLS+=("$u")
    done
  fi
  if [ ${#WORK_URLS[@]} -gt 0 ]; then
    moved=" ${WORK_URLS[*]} "
    KEEP=()
    for p in "${APPS[@]}"; do
      case "$moved" in *" $(urlencode "file://$p/") "*) ;; *) KEEP+=("$p") ;; esac
    done
    APPS=("${KEEP[@]}")
  fi
fi

defaults write com.apple.dock persistent-apps -array

placed=0        # 지금까지 놓은 앱 수
pending_gap=0   # 다음 앱 앞에 빈 칸을 넣어야 하는지
for p in "${APPS[@]}"; do
  if [ "$p" = "--work--" ]; then
    if [ "$DOCK_WORK_PC" = 1 ]; then
      add_spacer
      # macOS 기본 bash 3.2는 set -u에서 빈 배열을 펼치면 오류가 나므로 개수를 먼저 본다
      if [ ${#WORK_URLS[@]} -gt 0 ]; then for u in "${WORK_URLS[@]}"; do add_url "$u"; done; fi
    fi
    continue
  fi
  if [ "$p" = "--" ]; then
    [ $placed -gt 0 ] && pending_gap=1
    continue
  fi
  [ -d "$p" ] || continue
  if [ $pending_gap -eq 1 ]; then add_spacer; pending_gap=0; fi
  add_app "$p"
  placed=$((placed + 1))
done

# 고정 앱 끝에도 빈 칸 하나. show-recents를 끄면 고정하지 않은 채 켜져 있는 앱(미리보기,
# 퀵타임 등)이 구분선 없이 고정 앱 바로 뒤에 붙는다. 이 빈 칸으로 둘을 띄워 놓는다.
[ $placed -gt 0 ] && add_spacer

# 아이콘 크기. 기본 48, 범위 16~128.
#
# 처음엔 화면이 좁아 36까지 줄였는데 너무 작았다. 자동 숨김을 켜면 평소 자리를
# 차지하지 않으므로 크기를 줄일 이유가 사라진다 → 기본 48로 복귀.
defaults write com.apple.dock tilesize -int 48

# 자동 숨김. 커서를 화면 맨 아래로 내리면 올라온다.
defaults write com.apple.dock autohide -bool true
# 커서가 가장자리에 닿고 나서 올라오기까지의 지연(초). 기본 약 0.5로 굼뜨다.
# 0으로 두면 스치기만 해도 튀어나와 거슬리므로 작은 값을 준다.
defaults write com.apple.dock autohide-delay -float 0.15
# 올라오고 내려가는 애니메이션 속도 배수. 1보다 작을수록 빠르다.
defaults write com.apple.dock autohide-time-modifier -float 0.5

# 커서를 올렸을 때 확대하는 효과. 켜려면 아래 두 줄의 주석을 풀 것.
# defaults write com.apple.dock magnification -bool true
# defaults write com.apple.dock largesize -int 64

# "최근 사용한 응용 프로그램" 영역 끄기.
# 켜져 있으면 구분선 오른쪽에 최근 실행한 앱이 자동으로 붙는다. 고정해둔 앱과
# 중복돼 보이고, 고정 목록만 두려는 의도와 어긋난다.
# 되돌리려면: defaults write com.apple.dock show-recents -bool true && killall Dock
defaults write com.apple.dock show-recents -bool false

# 데스크탑(Spaces) 자동 재정렬 끄기.
# 기본값은 켜짐 — 앱을 전환할 때마다 macOS가 데스크탑 순서를 최근 사용 순으로 섞는다.
# 앱을 특정 데스크탑에 고정해도 그 데스크탑의 "순번"이 계속 바뀌는 원인.
defaults write com.apple.dock mru-spaces -bool false

killall Dock 2>/dev/null || true
sleep 3

# grep 패턴 주의: `_CFURLString` 은 `_CFURLStringType` 에도 걸려 두 배로 세어진다.
N=$(defaults read com.apple.dock persistent-apps 2>/dev/null | grep -c '_CFURLString"')
G=$(defaults read com.apple.dock persistent-apps 2>/dev/null | grep -c 'spacer-tile')
[ "$DOCK_WORK_PC" = 1 ] && echo "    업무용 PC 자리: 첫 번째와 두 번째 빈 칸 사이 (끌어다 놓은 앱 ${#WORK_URLS[@]}개 유지)"
echo "    Dock 재구성 완료 (앱 ${N}개 + Finder, 구분 칸 ${G}개)"
