#!/usr/bin/env bash
# SSH 게이트웨이(점프 호스트) 자동 재연결 막기
#
# Orca는 연결이 끊기면 호스트마다 끝없이 SSH를 다시 건다(1.4.329, 끄는 설정 없음).
# 여러 서버가 같은 게이트웨이를 쓰면 로그인 요청이 몰려 계정이 일시 정지된다. 그래서
#   - 서버 접속: 이미 열려 있는 게이트웨이 연결로만 지나간다. 없으면 맥 안에서 바로 실패
#   - 게이트웨이 로그인: 터미널에서 친 것만, 한 번에 하나만 (tools/gateway-login.pl)
#
# 서버 이름은 공개 레포에 넣지 않는다. 이 맥의 ~/.config/nounique-settings/ssh-gateway.conf에 적는다.
# 파일이 없으면 건너뛴다.
#   GATEWAY="gateway"                            ~/.ssh/config의 게이트웨이 이름 (ControlMaster·ControlPath 필요)
#   GATEWAY_ALIASES="gateway.example.com"        같은 게이트웨이의 다른 이름 (없으면 비움)
#   GATEWAY_SERVERS="web0? db01"                 게이트웨이를 거치는 서버 (?와 * 사용 가능)
#
# 되돌리기: rm ~/.ssh/config.d/00-gateway-guard.conf ~/.ssh/config.d/gateway-login.pl

set -euo pipefail
set -f   # 서버 이름의 ?와 *를 파일 이름으로 풀지 않는다
cd "$(dirname "$0")/.."

CONF="$HOME/.config/nounique-settings/ssh-gateway.conf"
DIR="$HOME/.ssh/config.d"
OUT="$DIR/00-gateway-guard.conf"   # 00: ProxyCommand와 ProxyJump는 먼저 읽힌 쪽이 이긴다

[ -f "$CONF" ] || { echo "  - 건너뜀: $CONF 없음"; exit 0; }
GATEWAY=""; GATEWAY_ALIASES=""; GATEWAY_SERVERS=""
# shellcheck disable=SC1090
. "$CONF"
[ -n "$GATEWAY" ] && [ -n "$GATEWAY_SERVERS" ] || { echo "  ! $CONF: GATEWAY와 GATEWAY_SERVERS를 적는다" >&2; exit 1; }
case "$GATEWAY$GATEWAY_ALIASES$GATEWAY_SERVERS" in
  *[!A-Za-z0-9._?*\ -]*) echo "  ! $CONF: 이름에 쓸 수 없는 글자가 있다" >&2; exit 1 ;;
esac

mkdir -p "$DIR"; chmod 700 "$HOME/.ssh" "$DIR"
install -m 700 tools/gateway-login.pl "$DIR/gateway-login.pl"
umask 077
cat > "$OUT" <<EOF
# settings 레포의 macOS/scripts/ssh-gateway.sh가 만든 파일. 직접 고치지 말고 아래를 고친 뒤 다시 실행한다
#   $CONF
# 끊겼을 때: 터미널에서 ssh $GATEWAY 로 한 번 로그인 → 앱에서 연결
# 이 차단을 건너뛰고 로그인: ssh -o ProxyCommand=none $GATEWAY
Host $GATEWAY_SERVERS
    ProxyCommand /bin/sh -c '/usr/bin/ssh -O check $GATEWAY >/dev/null 2>&1 </dev/null || { m="gateway not connected. run: ssh $GATEWAY"; (echo "\$m" >/dev/tty) 2>/dev/null || echo "\$m" >&2; exit 1; }; exec /usr/bin/ssh -o ControlMaster=no -o ProxyCommand=/usr/bin/false -W %h:%p $GATEWAY'

Host $GATEWAY${GATEWAY_ALIASES:+ $GATEWAY_ALIASES}
    ProxyCommand /usr/bin/perl ~/.ssh/config.d/gateway-login.pl %h %p
EOF

# --- 확인 (접속하지 않고 설정만 읽는다) ---
G=$(/usr/bin/ssh -G "$GATEWAY" 2>/dev/null)
grep -q '^proxycommand .*gateway-login.pl' <<<"$G" \
  || { echo "  ! 적용 안 됨: ~/.ssh/config 맨 위에 Include ~/.ssh/config.d/*.conf 가 있어야 한다" >&2; exit 1; }
grep -q '^controlpath /' <<<"$G" && grep -q '^controlmaster auto' <<<"$G" \
  || { echo "  ! $GATEWAY에 ControlMaster auto, ControlPath, ControlPersist yes가 있어야 한다. 없으면 서버 접속이 모두 막힌다" >&2; exit 1; }
echo "  ✓ 게이트웨이 자동 재연결 차단: $GATEWAY"
