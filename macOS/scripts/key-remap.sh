#!/usr/bin/env bash
# 키 리매핑 — Caps Lock → Esc, 우측 Command → 한/영
#
# ── 구성 (2026-11-20~) ───────────────────────────────────────────
#   1) hidutil   물리 키 치환. Caps Lock → Esc, 우측 ⌘ → F18. (처음부터 쓰던 매핑)
#   2) macOS "이전 입력 소스 선택" 단축키(id 60) = F18, 켜짐.
#   3) NoUnique-KeyMap  실제 F18 keyDown을 삼키고 그 순간 수식키 없는 F18 down+up을 보내 단축키가 바로 전환하게 한다.
#                Shift 등 수식키를 누르고 있어도 전환하고, 전환이 끝날 때까지 뒤따라 친 글자를 잠깐 붙잡는다.
#                (config/nounique-keymap/NoUnique-KeyMap.swift)
#                입력 모니터링 + 손쉬운 사용 권한 필요(grant-permissions.sh가 켠다). 로그인 시 LaunchAgent로 자동 실행.
#                꺼져 있으면 2)의 단축키가 그대로 동작한다(키를 뗄 때 전환하는 예전 방식).
#
# ── 왜 이렇게 됐나 (시행착오) ──────────────────────────────────────
#   a) 우측 ⌘ → LANG1(한/영 키 코드): macOS가 입력 소스 전환으로 받아주지 않음.
#   b) 우측 ⌘ → F18 + "이전 입력 소스 선택" = F18: 동작은 하지만 macOS가 단축키를 **키를 뗄 때**
#      처리해서 누르고 있는 시간만큼 늦다(측정: 누른 채 300ms면 떼는 순간 +13~21ms에 전환).
#      Shift를 누른 채 누르면 단축키와 안 맞아 무시된다.
#   c) 우측 ⌘ → Caps Lock(한/A) + "한/A 키로 ABC 전환": Shift를 누른 채 누르면 씹힌다
#      (빠르게 칠 때 대문자 직전에 Shift를 먼저 누르는 경우).
#   d) NoUnique-KeyMap이 TISSelectInputSource로 직접 전환: 메뉴 막대는 한글로 바뀌는데 한글 입력기가 앱에 붙지 않아
#      영문이 찍히는 경우가 한글 전환 8번 중 2~5번. 단축키 경로로 바꾸면 0번.
#   → 키를 누르는 순간 프로그램이 단축키를 대신 눌러 주는 구조(NoUnique-KeyMap).
#
# ── HID usage 코드 (0x7000000xx = Keyboard/Keypad page) ─────────
#   0x39 Caps Lock   0x29 Escape   0xE7 Right GUI(⌘)   0x6D F18
#   (참고: 0x90 LANG1, 0x91 LANG2, 0xE3 Left GUI)
#
# ⚠️ 우측 Command는 더 이상 수식키가 아니다. ⌘C 등은 좌측 Command만 동작한다.
#
# hidutil 설정은 메모리에만 남아 재부팅하면 사라진다 → LaunchAgent로 로그인 시 재적용.

set -euo pipefail

LABEL="com.nounique.keyremap"
PLIST="$HOME/Library/LaunchAgents/${LABEL}.plist"
# Caps Lock(0x39) → Esc(0x29), 우측 ⌘(0xE7) → F18(0x6D). (처음부터 쓰던 매핑 그대로)
MAPPING='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029},{"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x70000006D}]}'

# NoUnique-KeyMap (F18을 누르는 순간 한/영 전환하는 프로그램)
KM_LABEL="com.nounique.keymap"
KM_PLIST="$HOME/Library/LaunchAgents/${KM_LABEL}.plist"
KM_SRC="$(cd "$(dirname "$0")/.." && pwd)/config/nounique-keymap/NoUnique-KeyMap.swift"
KM_APP="$HOME/Library/Application Support/NoUnique-KeyMap/NoUnique-KeyMap.app"
KM_BIN="$KM_APP/Contents/MacOS/NoUnique-KeyMap"

# "이전 입력 소스 선택" 단축키(id 60) = F18 켜기
#   NoUnique-KeyMap이 이 단축키를 대신 눌러 전환한다. 수식키 값 8388608은 fn 플래그(F키 이벤트에 붙음).
set_hotkey() {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '
    <dict>
      <key>enabled</key><true/>
      <key>value</key><dict>
        <key>parameters</key><array>
          <integer>65535</integer><integer>79</integer><integer>8388608</integer>
        </array>
        <key>type</key><string>standard</string>
      </dict>
    </dict>'
}

# NoUnique-KeyMap 빌드 + 앱 번들 + 자동 실행
#   소스가 바뀌었을 때만 다시 빌드한다. 다시 빌드하면 서명(ad-hoc)이 바뀌어
#   입력 모니터링 권한을 다시 켜야 할 수 있기 때문이다.
install_keymap() {
  local stamp="$(dirname "$KM_APP")/source.sha256"   # 번들 밖에 둔다(안에 두면 다음 재서명이 실패)
  local want; want=$(shasum -a 256 "$KM_SRC" | cut -d' ' -f1)
  if [ ! -x "$KM_BIN" ] || [ "$(cat "$stamp" 2>/dev/null)" != "$want" ]; then
    mkdir -p "$KM_APP/Contents/MacOS"
    swiftc -O "$KM_SRC" -o "$KM_BIN"
    cat > "$KM_APP/Contents/Info.plist" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>${KM_LABEL}</string>
  <key>CFBundleName</key><string>NoUnique-KeyMap</string>
  <key>CFBundleExecutable</key><string>NoUnique-KeyMap</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST_END
    codesign --force --sign - --identifier "$KM_LABEL" "$KM_APP" >/dev/null 2>&1
    echo "$want" > "$stamp"
    echo "    NoUnique-KeyMap 빌드 완료"
  fi
  cat > "$KM_PLIST" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>${KM_LABEL}</string>
  <key>ProgramArguments</key><array><string>${KM_BIN}</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST_END
  launchctl bootout "gui/$(id -u)/${KM_LABEL}" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$KM_PLIST"
}

# 한글 입력기 App Nap 끄기
#   한동안 한/영을 안 바꾸면 macOS가 한글 입력기를 App Nap으로 재운다. 그러면 다음 전환 때
#   입력기가 깨어나는 동안 반응이 늦다. 입력기만 대상으로 하므로 다른 앱에는 영향이 없다.
#   macOS 26에서 앱 이름은 KoreanIM.app이지만 실제로 도는 입력기(KIM_Extension)의 ID는
#   여전히 com.apple.inputmethod.Korean이다. 새 값은 입력기를 다시 띄워야 읽는다.
#   일반 종료 신호(TERM)는 무시해서 -9로 끈다. 다음에 한/영을 누르면 macOS가 다시 띄운다.
set_ime_nosleep() {
  defaults write com.apple.inputmethod.Korean NSAppSleepDisabled -bool true
  pkill -9 -x KIM_Extension 2>/dev/null || true
}

# 입력 소스 표시(커서 옆 팝업) 끄기
#   macOS 14(Sonoma)부터 한/영을 바꿀 때마다 커서 옆에 입력 소스 표시가 애니메이션으로 뜬다.
#   한/영 전환이 굼뜨게 느껴지는 원인 중 하나라 끈다. 메뉴 막대의 입력 메뉴 아이콘은 그대로 남는다.
#   완전한 반영은 재부팅 후. 되돌리려면: defaults delete kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled
set_indicator_off() {
  defaults write kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled -bool false
  killall TextInputMenuAgent 2>/dev/null || true
}

case "${1:-on}" in
  on)
    hidutil property --set "$MAPPING" >/dev/null
    set_hotkey
    set_ime_nosleep
    set_indicator_off

    mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$PLIST" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>${MAPPING}</string>
  </array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
PLIST_END
    launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "$PLIST"
    # symbolichotkeys 변경을 로그아웃 없이 즉시 반영
    /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true
    install_keymap
    echo "    적용 완료 (로그인 시 자동 재적용)"
    echo "    ※ 처음 한 번: bash grant-permissions.sh (setup.sh는 끝에서 자동 실행)"
    echo "      입력 모니터링, 손쉬운 사용 > NoUnique-KeyMap 스위치를 켠다. 사람은 확인 창에 Touch ID/암호만."
    echo "      다시 빌드되면 서명이 바뀌어 두 권한을 다시 줘야 한다: 두 목록에서 NoUnique-KeyMap을 −로 지우고 다시 켜기."
    echo "      (토글이 켜져 있어도 예전 빌드에 준 권한이면 적용되지 않는다. 그동안 한/영은 예전 방식으로 동작)"
    echo "      이 앱 항목만 지우기: tccutil reset ListenEvent ${KM_LABEL}; tccutil reset Accessibility ${KM_LABEL}"
    echo "      권한을 켠 뒤 다시 띄우기: launchctl kickstart -k gui/\$(id -u)/${KM_LABEL}"
    ;;
  off)
    hidutil property --set '{"UserKeyMapping":[]}' >/dev/null
    launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
    launchctl bootout "gui/$(id -u)/${KM_LABEL}" 2>/dev/null || true
    rm -f "$PLIST" "$KM_PLIST"
    echo "    리매핑·NoUnique-KeyMap 해제 (단축키 설정은 그대로 둠, 앱 번들은 남겨 둠)"
    ;;
  status) ;;
  *) echo "사용법: $0 [on|off|status]"; exit 1 ;;
esac

echo "    hidutil 매핑:"
hidutil property --get "UserKeyMapping" | tr -d '\n ' | sed 's/},{/}\n/g' | sed 's/^/      /'
echo
echo "    macOS F18 단축키(id 60): $(defaults read com.apple.symbolichotkeys AppleSymbolicHotKeys 2>/dev/null | awk '/^    60 =/,/^    };/' | grep -o 'enabled = [01]' || echo 미설정) (1 = 켜짐, NoUnique-KeyMap이 사용)"
echo "    입력 소스 표시(커서 옆 팝업): $(defaults read kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled 2>/dev/null || echo 미설정) (0 = 끔)"
echo "    한글 입력기 App Nap: $(defaults read com.apple.inputmethod.Korean NSAppSleepDisabled 2>/dev/null || echo 미설정) (1 = 끔)"
launchctl print "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 \
  && echo "    LaunchAgent: 등록됨" || echo "    LaunchAgent: 없음"
launchctl print "gui/$(id -u)/${KM_LABEL}" 2>/dev/null | grep -q "state = running" \
  && echo "    NoUnique-KeyMap: 실행 중" || echo "    NoUnique-KeyMap: 실행 안 됨"
