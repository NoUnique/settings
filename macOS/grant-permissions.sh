#!/usr/bin/env bash
# 앱 권한 켜기 — NoUnique-KeyMap(입력 모니터링 + 손쉬운 사용), Ghostty·Rectangle(손쉬운 사용)
#
# setup.sh가 마지막에 실행한다. 시스템 설정을 열어 위 세 앱의 스위치만 켠다(다른 앱은 건드리지 않는다).
# 사람이 할 일은 "개인정보 보호 및 보안" 확인 창에서 Touch ID나 암호를 넣는 것뿐이다. 이건 대신할 수 없다.
#
# 필요: 이 스크립트를 실행하는 쪽(소문자 claude 또는 터미널)의 손쉬운 사용 권한
# 이미 동작하는 앱은 건너뛴다. NoUnique-KeyMap을 다시 빌드해서 권한이 안 먹을 때는 먼저 항목을 지운다:
#   tccutil reset ListenEvent com.nounique.keymap; tccutil reset Accessibility com.nounique.keymap
#   launchctl kickstart -k gui/$(id -u)/com.nounique.keymap     (목록에 다시 나타나게)

set -uo pipefail

LABEL="com.nounique.keymap"
WAIT=60   # Touch ID/암호를 기다리는 시간(초), 권한 하나당
FAIL=0
CHANGED=0   # 마지막 grant가 스위치를 새로 켰으면 1

if ! osascript -e 'tell application "System Events" to get UI elements enabled' 2>/dev/null | grep -q true; then
  echo "    손쉬운 사용 권한이 없어 스위치를 켤 수 없다 (SETUP-LOG 0번). 직접 켤 것: NoUnique-KeyMap(입력 모니터링, 손쉬운 사용), Ghostty·Rectangle(손쉬운 사용)"
  exit 1
fi

# switch <목록의 앱 이름> <press|read> → 출력: 0 | 1 | none
switch() {
  osascript - "$1" "$2" <<'EOF' 2>/dev/null || echo none
on run argv
  set want to item 1 of argv
  tell application "System Events" to tell process "System Settings"
    set els to entire contents of (group 3 of splitter group 1 of group 1 of front window)
    repeat with i from 1 to count of els
      set e to item i of els
      set hit to false
      try
        if (role of e) is "AXCheckBox" and ((name of e) as string) is want then set hit to true
      end try
      if hit then
        if (item 2 of argv) is "press" and ((value of e) as string) is "0" then perform action "AXPress" of e
        return (value of e) as string
      end if
    end repeat
  end tell
  return "none"
end run
EOF
}

open_pane() {
  open "x-apple.systempreferences:com.apple.preference.security?$1"
  sleep 3
}

# 확인 창이 떠 있으면 시스템 설정 창의 닫기 버튼이 비활성(회색)이 된다.
auth_open() {
  osascript -e 'tell application "System Events" to tell process "System Settings" to return enabled of (first button of front window whose subrole is "AXCloseButton")' 2>/dev/null | grep -q false
}

grant() {  # grant <설정 화면 ID> <목록의 앱 이름> <표시 이름>
  local v
  CHANGED=0
  open_pane "$1"
  v=$(switch "$2" read)
  case "$v" in
    1) echo "    ${2%.app} $3: 이미 켜짐"; return 0 ;;
    none) echo "    ${2%.app} $3: 목록에 없음 → 직접 켤 것"; return 1 ;;
  esac
  echo "    ${2%.app} $3: 스위치를 켠다 → 확인 창이 뜨면 Touch ID 또는 암호 (사람)"
  switch "$2" press >/dev/null
  # 확인 창이 떠 있는 동안에도 스위치는 1로 보인다. 취소하면 0으로 돌아간다.
  # 그래서 확인 창이 사라진 뒤의 값으로 판정한다.
  sleep 2
  for _ in $(seq 1 "$WAIT"); do
    auth_open || break
    sleep 1
  done
  sleep 1
  v=$(switch "$2" read)
  [ "$v" = 1 ] && { CHANGED=1; echo "    ${2%.app} $3: 켜짐"; return 0; }
  echo "    ${2%.app} $3: 켜지지 않음 (확인 창 취소 또는 시간 초과)"; return 1
}

# 권한이 실제로 먹었는지는 스위치가 아니라 이벤트 탭(키를 받는 통로)으로 본다.
#   NoUnique-KeyMap  1c00 = 정상(keyDown+keyUp+flagsChanged). 1000이면 수식키만 받는 상태(예전 빌드의 권한)
#   Ghostty          400  = 정상(keyDown). 전역 단축키 ⌥⌘T가 다른 앱에서도 동작한다
tap_ok() {  # tap_ok <프로세스 이름> <마스크>
  local pid; pid=$(pgrep -x "$1" | head -1)
  [ -n "$pid" ] || return 1
  swift - "$pid" 2>/dev/null <<'EOF' | grep -qx "$2"
import CoreGraphics
let pid = Int32(CommandLine.arguments.last!)!
var n: UInt32 = 0
CGGetEventTapList(0, nil, &n)
var taps = [CGEventTapInformation](repeating: CGEventTapInformation(), count: Int(n))
CGGetEventTapList(n, &taps, &n)
for t in taps.prefix(Int(n)) where t.tappingProcess == pid && t.enabled { print(String(t.eventsOfInterest, radix: 16)) }
EOF
}

# ── NoUnique-KeyMap ─────────────────────────────────────────────
if tap_ok NoUnique-KeyMap 1c00; then
  echo "    NoUnique-KeyMap: 이미 동작 중, 바꿀 것 없음"
else
  grant Privacy_ListenEvent   NoUnique-KeyMap.app "입력 모니터링"
  grant Privacy_Accessibility NoUnique-KeyMap.app "손쉬운 사용"
  # 실행 중인 프로세스는 권한이 바뀐 것을 알아채지 못하므로 다시 띄운다
  launchctl kickstart -k "gui/$(id -u)/$LABEL" 2>/dev/null
  sleep 3
  if tap_ok NoUnique-KeyMap 1c00; then
    echo "    NoUnique-KeyMap: 동작 확인 (우측 ⌘를 누르는 순간 한/영 전환)"
  else
    echo "    ⚠️ NoUnique-KeyMap: 아직 키를 받지 못한다"; FAIL=1
  fi
fi

# ── Ghostty ─────────────────────────────────────────────────────
if [ ! -d /Applications/Ghostty.app ]; then
  echo "    Ghostty: 설치 안 됨 — 건너뜀"
else
  # 한 번 실행돼야 손쉬운 사용 목록에 나타난다 (-g -j: 뒤에서 숨긴 채 실행)
  pgrep -x ghostty >/dev/null || { open -g -j -a Ghostty; sleep 4; }
  if tap_ok ghostty 400; then
    echo "    Ghostty: 이미 동작 중, 바꿀 것 없음"
  else
    grant Privacy_Accessibility Ghostty.app "손쉬운 사용"
    sleep 2
    # 보통은 재시작 없이 바로 먹는다. 안 먹었으면 열린 창이 없을 때만 다시 띄운다(작업 중인 창을 닫지 않게).
    if ! tap_ok ghostty 400; then
      W=$(osascript -e 'tell application "System Events" to count windows of process "ghostty"' 2>/dev/null)
      if [ "$W" = 0 ]; then
        killall ghostty; sleep 1; open -g -j -a Ghostty; sleep 4
      else
        echo "    Ghostty: 창이 열려 있어 다시 띄우지 않았다. 직접 재시작할 것"
      fi
    fi
    if tap_ok ghostty 400; then
      echo "    Ghostty: 동작 확인 (⌥⌘T가 다른 앱에서도 동작)"
    else
      echo "    ⚠️ Ghostty: 전역 단축키가 아직 동작하지 않는다"; FAIL=1
    fi
  fi
fi

# ── Rectangle ───────────────────────────────────────────────────
# 단축키를 이벤트 탭 없이 등록하는 앱이라 탭으로는 판정할 수 없다. 스위치 값으로 판정한다.
if [ ! -d /Applications/Rectangle.app ]; then
  echo "    Rectangle: 설치 안 됨 — 건너뜀"
else
  # 한 번 실행돼야 손쉬운 사용 목록에 나타난다
  pgrep -x Rectangle >/dev/null || { open -g -a Rectangle; sleep 4; }
  if grant Privacy_Accessibility Rectangle.app "손쉬운 사용"; then
    if [ $CHANGED = 1 ]; then
      killall Rectangle 2>/dev/null; sleep 1; open -g -a Rectangle
      echo "    Rectangle: 다시 띄움 (⌃⌥← 로 창이 왼쪽 절반으로 가면 정상)"
    fi
  else
    echo "    ⚠️ Rectangle: 단축키가 아직 동작하지 않는다"; FAIL=1
  fi
fi

[ $FAIL = 0 ] || echo "    확인 창에서 인증한 뒤 다시 실행: bash grant-permissions.sh"
exit $FAIL
