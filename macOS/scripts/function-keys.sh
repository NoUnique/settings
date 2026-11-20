#!/usr/bin/env bash
# F1~F12를 표준 기능 키로 — fn 없이 누르면 F1~F12, fn과 함께 누르면 밝기·볼륨 등 특수 기능
#
# GUI: 시스템 설정 > 키보드 > 키보드 단축키… > 기능 키 >
#      "F1, F2 등의 키를 표준 기능 키로 사용" 켜기
#
# 기본값(꺼짐)은 반대라서 fn 없이 누르면 화면 밝기 등이 바뀐다. 개발 도구(F5 디버그 등)에 F키를 바로 쓰려고 켠다.
#
# defaults만 쓰면 다음 로그인까지 반영되지 않는다 → activateSettings -u로 즉시 적용.

set -euo pipefail

defaults write -g com.apple.keyboard.fnState -bool true
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || true

echo "    표준 기능 키: $(defaults read -g com.apple.keyboard.fnState) (1 = fn 없이 F1~F12, fn+F키 = 밝기·볼륨 등)"
