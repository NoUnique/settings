#!/usr/bin/env bash
# Tailscale (VPN) 설정 — Dock에는 안 넣고, 메뉴 막대에는 Hidden Bar를 접어도 보이게 한다.
#
#   접힘:  ‹  [Tailscale]  [Stats]  Wi-Fi  한  배터리
#
# 설치는 Brewfile의 cask "tailscale-app" (pkg라서 관리자 암호가 필요하다).
# 시스템 확장·VPN 구성 허용은 defaults로 할 수 없다 → grant-permissions.sh. 로그인은 사람이.
# 키 출처: https://tailscale.com/kb/1315/mdm-keys

set -euo pipefail

D="io.tailscale.ipn.macsys"
APP="/Applications/Tailscale.app"
[ -d "$APP" ] || { echo "    Tailscale 없음 — 건너뜀"; exit 0; }

# 메뉴 막대 앱만 끈다. 이미 연결돼 있으면 VPN 연결 자체는 유지된다.
pkill -x Tailscale 2>/dev/null || true
sleep 1

# 위치: 오른쪽 끝에서 잰 거리(scripts/menubar.sh 참고). 값이 작을수록 오른쪽.
#   Stats(359) < Tailscale(362) < Hidden Bar 화살표(700). 접어도 보이게 고정하는 것은 scripts/hiddenbar.sh
#   → 구분선 오른쪽이라 접어도 숨지 않는다
defaults write "$D" "NSStatusItem Preferred Position Item-0" -float 362

# Dock 아이콘 숨기기. 창이 모두 닫혔을 때만 숨는다 → 첫 안내 창이 떠 있는 동안은 Dock에 보이는 게 정상.
defaults write "$D" HideDockIcon -bool true
defaults write "$D" TailscaleStartOnLogin -bool true   # 로그인 시 시작
defaults write "$D" AppIntroShown -bool true           # 새 기능 소개 창 끄기 (로그인 안내 "Welcome to Tailscale"은 그대로 뜬다)

open -g -a "$APP"
echo "    Tailscale 실행 — 메뉴 막대 Stats 왼쪽. 접어도 보인다"
