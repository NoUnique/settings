#!/usr/bin/env bash
# 다크 모드
#
# GUI: 시스템 설정 > 화면 모드 > 다크
#
# defaults(AppleInterfaceStyle)만 쓰면 다음 로그인까지 반영되지 않는다.
# System Events로 바꾸면 켜져 있는 앱까지 바로 바뀐다. 자동화 권한이 없어 실패하면 defaults로 대신한다.
# 되돌리려면: osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to false'

set -euo pipefail

# "자동"(낮에는 라이트, 밤에는 다크)이 켜져 있으면 낮에 라이트로 돌아가므로 끈다
defaults delete -g AppleInterfaceStyleSwitchesAutomatically 2>/dev/null || true

if osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true' 2>/dev/null; then
  echo "    화면 모드: $(defaults read -g AppleInterfaceStyle 2>/dev/null || echo 라이트)"
else
  defaults write -g AppleInterfaceStyle -string Dark
  echo "    화면 모드: Dark (로그아웃 후 다시 로그인하면 반영)"
fi
