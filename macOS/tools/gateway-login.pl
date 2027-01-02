#!/usr/bin/perl
# 게이트웨이 새 로그인 문지기 (scripts/ssh-gateway.sh가 ~/.ssh/config.d에 복사하고, ssh의 ProxyCommand가 부른다)
#  1. 터미널에서 사람이 친 ssh만 통과 (Orca 같은 앱이 뒤에서 거는 접속은 거절)
#  2. 로그인은 한 번에 하나만 (2단계 인증 승인 중에 다른 요청이 끼어들지 못한다)
# 거절할 때는 게이트웨이에 접속하지 않는다. 잠금은 연결이 끝나면 저절로 풀린다.
use strict; use warnings; use Fcntl qw(:flock);
my ($host, $port) = @ARGV;
# 안내는 터미널에 직접 쓴다. ControlPersist가 켜져 있으면 ssh가 stderr를 버린다.
open(my $tty, '>', '/dev/tty')
  or do { print STDERR "gateway login blocked: not from a terminal\n"; exit 1 };
$^F = 255;    # 잠금을 nc까지 이어 준다
open(my $lock, '>', "$ENV{HOME}/.ssh/gateway.lock") or die "gateway lock: $!\n";
flock($lock, LOCK_EX | LOCK_NB)
  or do { print $tty "gateway login blocked: another login is in progress\n"; exit 1 };
exec '/usr/bin/nc', $host, $port or die "nc: $!\n";
