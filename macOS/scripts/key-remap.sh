#!/usr/bin/env bash
# 키 리매핑 — Caps Lock → Esc, 우측 Command → 한/영
#
# ── 구성 (2026-11-20~) ───────────────────────────────────────────
#   1) hidutil   물리 키 치환. Caps Lock → Esc, 우측 ⌘ → F18. (처음부터 쓰던 매핑)
#   2) HanYeong  F18 keyDown을 듣고 그 순간 한글 ↔ ABC 전환 (config/hanyeong/HanYeong.swift)
#                Shift 등 수식키를 누르고 있어도 전환한다.
#                입력 모니터링 권한 1개 필요(사람). 로그인 시 LaunchAgent로 자동 실행.
#   macOS "이전 입력 소스 선택" 단축키(id 60)는 끈다. 켜 두면 누를 때 HanYeong이 한 번,
#   뗄 때 macOS가 한 번 바꿔서 원래대로 돌아간다.
#
# ── 왜 이렇게 됐나 (시행착오) ──────────────────────────────────────
#   a) 우측 ⌘ → LANG1(한/영 키 코드): macOS가 입력 소스 전환으로 받아주지 않음.
#   b) 우측 ⌘ → F18 + "이전 입력 소스 선택" = F18: 동작은 하지만 macOS가 단축키를 **키를 뗄 때**
#      처리해서 누르고 있는 시간만큼 늦다(측정: 누른 채 300ms면 떼는 순간 +13~21ms에 전환).
#      Shift를 누른 채 누르면 단축키와 안 맞아 무시된다.
#   c) 우측 ⌘ → Caps Lock(한/A) + "한/A 키로 ABC 전환": Shift를 누른 채 누르면 씹힌다
#      (빠르게 칠 때 대문자 직전에 Shift를 먼저 누르는 경우).
#   → 단축키를 거치지 않고, 키를 누르는 순간 수식키와 상관없이 직접 전환하는 작은 프로그램(HanYeong).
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

# HanYeong (F18 → 한/영 전환 프로그램)
HY_LABEL="com.nounique.hanyeong"
HY_PLIST="$HOME/Library/LaunchAgents/${HY_LABEL}.plist"
HY_SRC="$(cd "$(dirname "$0")/.." && pwd)/config/hanyeong/HanYeong.swift"
HY_APP="$HOME/Library/Application Support/HanYeong/HanYeong.app"
HY_BIN="$HY_APP/Contents/MacOS/HanYeong"

# "이전 입력 소스 선택" 단축키(id 60 = F18) 끄기
#   HanYeong이 F18 keyDown에서 이미 전환한다. 켜 두면 keyUp에서 macOS가 한 번 더 바꿔 원위치된다.
#   (키 값은 그대로 두고 enabled만 끈다 → HanYeong을 빼고 예전 방식으로 돌아가려면 다시 켜면 된다)
disable_old_hotkey() {
  defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 '
    <dict>
      <key>enabled</key><false/>
      <key>value</key><dict>
        <key>parameters</key><array>
          <integer>65535</integer><integer>79</integer><integer>8388608</integer>
        </array>
        <key>type</key><string>standard</string>
      </dict>
    </dict>'
}

# HanYeong 빌드 + 앱 번들 + 자동 실행
#   소스가 바뀌었을 때만 다시 빌드한다. 다시 빌드하면 서명(ad-hoc)이 바뀌어
#   입력 모니터링 권한을 다시 켜야 할 수 있기 때문이다.
install_hanyeong() {
  local stamp="$(dirname "$HY_APP")/source.sha256"   # 번들 밖에 둔다(안에 두면 다음 재서명이 실패)
  local want; want=$(shasum -a 256 "$HY_SRC" | cut -d' ' -f1)
  if [ ! -x "$HY_BIN" ] || [ "$(cat "$stamp" 2>/dev/null)" != "$want" ]; then
    mkdir -p "$HY_APP/Contents/MacOS"
    swiftc -O "$HY_SRC" -o "$HY_BIN"
    cat > "$HY_APP/Contents/Info.plist" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleIdentifier</key><string>${HY_LABEL}</string>
  <key>CFBundleName</key><string>HanYeong</string>
  <key>CFBundleExecutable</key><string>HanYeong</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
PLIST_END
    codesign --force --sign - --identifier "$HY_LABEL" "$HY_APP" >/dev/null 2>&1
    echo "$want" > "$stamp"
    echo "    HanYeong 빌드 완료"
  fi
  cat > "$HY_PLIST" <<PLIST_END
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>${HY_LABEL}</string>
  <key>ProgramArguments</key><array><string>${HY_BIN}</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST_END
  launchctl bootout "gui/$(id -u)/${HY_LABEL}" 2>/dev/null || true
  launchctl bootstrap "gui/$(id -u)" "$HY_PLIST"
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
    disable_old_hotkey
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
    install_hanyeong
    echo "    적용 완료 (로그인 시 자동 재적용)"
    echo "    ※ 처음 한 번: 시스템 설정 > 개인정보 보호 및 보안 > 입력 모니터링 > HanYeong 켜기 (사람)"
    ;;
  off)
    hidutil property --set '{"UserKeyMapping":[]}' >/dev/null
    launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
    launchctl bootout "gui/$(id -u)/${HY_LABEL}" 2>/dev/null || true
    rm -f "$PLIST" "$HY_PLIST"
    echo "    리매핑·HanYeong 해제 (단축키 설정은 그대로 둠, 앱 번들은 남겨 둠)"
    ;;
  status) ;;
  *) echo "사용법: $0 [on|off|status]"; exit 1 ;;
esac

echo "    hidutil 매핑:"
hidutil property --get "UserKeyMapping" | tr -d '\n ' | sed 's/},{/}\n/g' | sed 's/^/      /'
echo
echo "    macOS F18 단축키(id 60): $(defaults read com.apple.symbolichotkeys AppleSymbolicHotKeys 2>/dev/null | awk '/^    60 =/,/^    };/' | grep -o 'enabled = [01]' || echo 미설정) (0 = 꺼짐)"
echo "    입력 소스 표시(커서 옆 팝업): $(defaults read kCFPreferencesAnyApplication TSMLanguageIndicatorEnabled 2>/dev/null || echo 미설정) (0 = 끔)"
echo "    한글 입력기 App Nap: $(defaults read com.apple.inputmethod.Korean NSAppSleepDisabled 2>/dev/null || echo 미설정) (1 = 끔)"
launchctl print "gui/$(id -u)/${LABEL}" >/dev/null 2>&1 \
  && echo "    LaunchAgent: 등록됨" || echo "    LaunchAgent: 없음"
launchctl print "gui/$(id -u)/${HY_LABEL}" 2>/dev/null | grep -q "state = running" \
  && echo "    HanYeong: 실행 중" || echo "    HanYeong: 실행 안 됨"
