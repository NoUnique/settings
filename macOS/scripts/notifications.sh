#!/usr/bin/env bash
# 앱별 알림 허용 조정 (시스템 설정 > 알림 > 응용 프로그램 알림)
#
#   scripts/notifications.sh                 기준대로 맞춤: 전부 끄고, 받을 앱만 켬
#   scripts/notifications.sh list            지금 상태만 보기 (바꾸지 않음)
#   scripts/notifications.sh on  Slack LINE  이 앱만 켬 (나머지는 그대로)
#   scripts/notifications.sh off Notion      이 앱만 끔 (나머지는 그대로)
#   scripts/notifications.sh iphone          iPhone 미러링 알림만 끔 (기준대로 맞출 때도 같이 끈다)
#
# 받을 앱: ~/.config/nounique-settings/notifications.conf 의 NOTIFY_ON="앱,앱"
#   NOTIFY_LEAVE="앱,앱" 은 기준대로 맞출 때도 건드리지 않을 앱 (회사 보안 프로그램 등).
#   파일이 없으면 Claude,Orca,ChatGPT(데스크탑 앱). 업무용 PC(dock.conf의 DOCK_WORK_PC=1)는 여기에 Slack,WORKS,LINE을 더한다.
# iPhone 미러링 알림: 휴대폰 알림이 맥에도 뜨는 기능("iPhone으로부터의 알림 허용")을 끈다.
#   iPhone 미러링을 연결한 맥에만 나오는 항목이다. 없으면 건너뛰므로, 연결한 뒤 iphone 으로 다시 실행한다.
# 여기서 다루는 것은 macOS의 "알림 허용"뿐이다. "멘션만" 같은 기준은 각 앱 안의 설정이다 (SETUP-LOG 11번).
#
# 왜 GUI 자동화인가: 알림 설정은 CLI가 없고, 저장 파일은 macOS가 읽기를 막는다.
#   목록 버튼에는 이름이 없어서 하나씩 열어 봐야 한다. 앱 하나에 2초쯤 걸리고, 그동안 화면을 쓴다.
#
# 필요 권한: 손쉬운 사용 (SETUP-LOG.md 0번 항목)
# 멱등하다. 새 앱을 설치하면 알림이 켜진 채로 추가되므로 그때 다시 실행하면 된다.
# 하위 설정(배지/사운드 등)은 건드리지 않는다. "알림 허용"을 끄면 전부 비활성화된다(확인함).

set -euo pipefail

CONF="$HOME/.config/nounique-settings"
NOTIFY_LEAVE=""
MODE="${1:-policy}"; [ $# -gt 0 ] && shift
case "$MODE" in
  policy)
    DOCK_WORK_PC=0; NOTIFY_ON="Claude,Orca,ChatGPT"; NOTIFY_LEAVE=""
    # shellcheck disable=SC1091
    [ -f "$CONF/dock.conf" ] && . "$CONF/dock.conf"
    [ "${DOCK_WORK_PC:-0}" = 1 ] && NOTIFY_ON="$NOTIFY_ON,Slack,WORKS,LINE"
    # shellcheck disable=SC1091
    [ -f "$CONF/notifications.conf" ] && . "$CONF/notifications.conf"
    NAMES="$NOTIFY_ON" ;;
  list|iphone) NAMES="" ;;
  on|off)
    [ $# -gt 0 ] || { echo "앱 이름이 필요하다. 예: $0 $MODE Slack"; exit 2; }
    NAMES=$(IFS=,; echo "$*") ;;
  *) echo "사용법: $0 [list | on 앱... | off 앱... | iphone]"; exit 2 ;;
esac

open "x-apple.systempreferences:com.apple.Notifications-Settings.extension"
sleep 3

# iPhone 미러링 알림 끄기 (list에서는 상태만 본다)
iphone_notifications() {
  osascript - "$MODE" <<'APPLESCRIPT'
on findToggle()
  tell application "System Events" to tell process "System Settings"
    set p to scroll area 1 of group 1 of group 3 of splitter group 1 of group 1 of front window
    repeat with g in (groups of p)
      repeat with c in (checkboxes of g)
        try
          if (name of c) is in {"iPhone으로부터의 알림 허용", "Allow notifications from iPhone"} then return contents of c
        end try
      end repeat
    end repeat
  end tell
  return missing value
end findToggle

on run {mode}
  set cb to my findToggle()
  if cb is missing value then return "    iPhone 미러링 알림 : 항목 없음 (iPhone 미러링을 연결한 뒤 다시 실행: scripts/notifications.sh iphone)"
  tell application "System Events" to set v0 to value of cb
  if v0 is 0 then return "    iPhone 미러링 알림 : 꺼짐"
  if mode is "list" then return "    iPhone 미러링 알림 : 켜짐"
  tell application "System Events" to click cb
  delay 0.5
  set cb to my findToggle()
  tell application "System Events" to set v1 to value of cb
  if v1 is 0 then return "    iPhone 미러링 알림 : 켜짐 → 끔"
  return "    iPhone 미러링 알림 : 켜짐 (바꾸지 못함)"
end run
APPLESCRIPT
}
case "$MODE" in policy|list|iphone) iphone_notifications || true ;; esac
[ "$MODE" = iphone ] && exit 0

osascript - "$MODE" "$NAMES" "$NOTIFY_LEAVE" <<'APPLESCRIPT'
on pane()
  tell application "System Events" to tell process "System Settings"
    return scroll area 1 of group 1 of group 3 of splitter group 1 of group 1 of front window
  end tell
end pane

on appListGroup()
  -- 앱 목록은 이름이 없는 버튼들의 그룹이다. "버튼이 5개 넘게 들어 있는 그룹"으로 찾는다.
  tell application "System Events"
    repeat with e in (UI elements of my pane())
      try
        if (count of buttons of e) > 5 then return contents of e
      end try
    end repeat
  end tell
  return missing value
end appListGroup

on toList()
  -- 상세 → 목록. 툴바의 "뒤로" 버튼만 안정적이다 (사이드바 재선택, ⌘[ 는 불안정).
  repeat 20 times
    tell application "System Events" to tell process "System Settings"
      if name of front window is "알림" then return true
      try
        click button 1 of group 1 of group 1 of toolbar 1 of front window
      end try
    end tell
    delay 0.4
  end repeat
  return false
end toList

on run {mode, namesCsv, leaveCsv}
  set AppleScript's text item delimiters to ","
  set targets to text items of namesCsv
  set leaves to text items of leaveCsv
  set AppleScript's text item delimiters to ""
  my toList()
  delay 0.3
  set gl to my appListGroup()
  if gl is missing value then return "앱 목록을 찾지 못했다. 손쉬운 사용 권한을 확인할 것."
  tell application "System Events" to set n to count of buttons of gl
  set out to ""
  set seen to {}
  set hits to 0
  repeat with i from 1 to n
    try
      set gl to my appListGroup()
      tell application "System Events" to click button i of gl
      -- 상세 화면: group 1 에 [static text "알림 허용", static text 앱이름, checkbox]
      set nm to missing value
      repeat 15 times
        delay 0.2
        try
          tell application "System Events"
            set g1 to group 1 of my pane()
            set cb to checkbox "알림 허용" of g1
            set nm to value of static text 2 of g1
            set v0 to value of cb
          end tell
          exit repeat
        end try
      end repeat
      if nm is missing value then error "상세 화면 없음"
      set end of seen to nm
      set want to v0
      if mode is "policy" then
        set want to 0
        if nm is in targets then set want to 1
        if nm is in leaves then set want to v0
      else if mode is "on" and nm is in targets then
        set want to 1
      else if mode is "off" and nm is in targets then
        set want to 0
      end if
      set lbl to "꺼짐"
      if v0 is 1 then set lbl to "켜짐"
      if want is not v0 then
        tell application "System Events" to click cb
        delay 0.5
        tell application "System Events" to set v1 to value of cb
        if v1 is want then
          if want is 1 then
            set lbl to "꺼짐 → 켬"
          else
            set lbl to "켜짐 → 끔"
          end if
        else
          set lbl to lbl & " (바꾸지 못함)"
        end if
      end if
      if (mode is "policy" or mode is "list") or nm is in targets then
        set out to out & "    " & nm & " : " & lbl & linefeed
        set hits to hits + 1
      end if
    on error m
      set out to out & "    [" & i & "] 실패: " & m & linefeed
    end try
    my toList()
    delay 0.3
    -- 앱을 지정했으면 다 처리한 순간 끝낸다
    if (mode is "on" or mode is "off") and hits is (count of targets) then exit repeat
  end repeat
  repeat with t in targets
    if (contents of t) is not "" and (contents of t) is not in seen then set out to out & "    " & t & " : 목록에 없음 (앱을 한 번 실행해야 나타난다)" & linefeed
  end repeat
  return out
end run
APPLESCRIPT
