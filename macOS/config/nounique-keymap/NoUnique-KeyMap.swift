// NoUnique-KeyMap — F18(= 우측 ⌘, hidutil로 치환)을 누르는 "순간" 한글 ↔ ABC 전환
//
// 왜 필요한가:
//   macOS 입력 소스 단축키("이전 입력 소스 선택" = F18)는 키를 "뗄 때" 전환한다(길게 누르기와 구분하려고).
//   그래서 우측 ⌘를 누르고 있는 동안 친 글자는 이전 언어로 찍힌다. Shift를 누른 채 누르면 단축키와 맞지 않아 아예 무시된다.
//
// 동작:
//   1) 실제 F18 keyDown이 오면 그 키는 삼키고, 수식키 없는 F18 down+up을 바로 만들어 보낸다.
//      → macOS 단축키가 "지금" 전환한다(키를 뗄 때까지 기다리지 않음). Shift를 누르고 있어도 단축키와 맞는다.
//   2) 전환이 끝날 때까지(최대 HOLD_MS) 그 뒤에 들어온 키를 붙잡았다가 순서대로 다시 보낸다.
//      → 우측 ⌘와 거의 동시에 친 글자도 바뀐 언어로 찍힌다.
//   실제 F18 keyUp과 키 반복은 삼킨다(한 번 누름 = 한 번 전환).
//
// 왜 TISSelectInputSource로 직접 바꾸지 않나 (2026-11-20 측정):
//   직접 바꾸면 메뉴 막대와 앱의 입력 소스는 한글로 바뀌지만, 한글 입력기가 앱에 붙지 않아
//   영문이 그대로 찍히는 경우가 한글 전환 8번 중 2~5번 나왔다. macOS 단축키 경로로 바꾸면 16번 모두 정상이었다.
//
// 필요한 설정: "이전 입력 소스 선택" 단축키(id 60) = F18, 켜짐. (scripts/key-remap.sh가 맞춘다)
//   이 프로그램이 꺼져 있으면 그 단축키가 그대로 동작한다(키를 뗄 때 전환하는 예전 방식).
// 권한: 입력 모니터링 + 손쉬운 사용(키를 삼키고 다시 보내야 해서).
// 빌드·설치·자동 실행은 scripts/key-remap.sh 가 한다.

import Carbon
import Cocoa

let F18: CGKeyCode = 79
let HOLD_MS = 150.0
let MARK: Int64 = 0x4E554B4D   // 이 프로그램이 보낸 이벤트 표시 ("NUKM")

func isKorean() -> Bool {
  let s = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
  guard let p = TISGetInputSourceProperty(s, kTISPropertyInputSourceID) else { return false }
  return (Unmanaged<CFString>.fromOpaque(p).takeUnretainedValue() as String).hasPrefix("com.apple.inputmethod.Korean")
}

let src = CGEventSource(stateID: .privateState)
func post(_ e: CGEvent) {
  e.setIntegerValueField(.eventSourceUserData, value: MARK)
  e.post(tap: .cghidEventTap)
}

var target = false            // 전환 목표 (true = 한글)
var buffering = false         // 전환 중: 들어오는 키를 붙잡는 중
var deadline = Date.distantPast
var held: [CGEvent] = []
var inFlight = 0              // 다시 보냈지만 아직 탭을 다시 지나지 않은 키 수. 0이 될 때까지 새 키도 붙잡아 순서를 지킨다.
var lastFlush = Date.distantPast
var timer: Timer?

func flush() {
  timer?.invalidate(); timer = nil
  buffering = false
  let evs = held; held = []
  inFlight += evs.count
  lastFlush = Date()
  for e in evs { post(e) }
}

func switchNow() {
  target = !(buffering ? target : isKorean())
  buffering = true
  deadline = Date().addingTimeInterval(HOLD_MS / 1000)
  for down in [true, false] {
    let e = CGEvent(keyboardEventSource: src, virtualKey: F18, keyDown: down)!
    e.flags = .maskSecondaryFn   // 단축키(id 60)의 수식키 값 8388608 = fn. F키 이벤트에는 원래 fn 플래그가 붙는다.
    post(e)
  }
  if timer == nil {
    timer = Timer.scheduledTimer(withTimeInterval: 0.002, repeats: true) { _ in
      if isKorean() == target || Date() > deadline { flush() }
    }
    RunLoop.current.add(timer!, forMode: .common)
  }
}

// 권한이 없으면 시스템 권한 요청 창을 띄운다(처음 한 번).
_ = IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
_ = AXIsProcessTrustedWithOptions([kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary)

let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
         | CGEventMask(1 << CGEventType.keyUp.rawValue)
         | CGEventMask(1 << CGEventType.flagsChanged.rawValue)
var tapRef: CFMachPort?
let callback: CGEventTapCallBack = { _, type, event, _ in
  if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
    if let t = tapRef { CGEvent.tapEnable(tap: t, enable: true) }
    return Unmanaged.passUnretained(event)
  }
  if event.getIntegerValueField(.eventSourceUserData) == MARK {
    let kc = event.getIntegerValueField(.keyboardEventKeycode)
    if type == .flagsChanged || kc != Int64(F18) {
      inFlight = max(0, inFlight - 1)
      if inFlight == 0 && !buffering && !held.isEmpty { flush() }   // 그 사이 붙잡힌 키를 이어서 보낸다
    }
    return Unmanaged.passUnretained(event)
  }
  if type != .flagsChanged && event.getIntegerValueField(.keyboardEventKeycode) == Int64(F18) {
    if type == .keyDown && event.getIntegerValueField(.keyboardEventAutorepeat) == 0 { switchNow() }
    return nil
  }
  // 안전장치: 다시 보낸 키가 0.3초 안에 돌아오지 않으면(유실 등) 기다림을 풀어 키보드가 멈추지 않게 한다.
  if inFlight > 0 && Date().timeIntervalSince(lastFlush) > 0.3 {
    inFlight = 0
    if !buffering && !held.isEmpty { flush() }
  }
  if buffering || inFlight > 0 || !held.isEmpty, let copy = event.copy() {
    held.append(copy)
    return nil
  }
  return Unmanaged.passUnretained(event)
}

// 두 권한이 모두 확인될 때까지 탭을 만들지 않는다.
// 손쉬운 사용만 있고 입력 모니터링이 없을 때 탭을 만들면 생성은 되지만 일반 키가 빠진 채(수식키만) 만들어지고,
// 나중에 권한을 켜도 그 탭은 그대로라 아무 일도 하지 않는다 (2026-11-20 실제로 겪음).
// 설정 화면에 켜져 있어도 다시 빌드하기 전 빌드에 준 권한이면 여기서 false가 나온다 → 항목을 −로 지우고 다시 켜야 한다.
func permitted() -> Bool {
  IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeGranted && AXIsProcessTrusted()
}
var warned = false
while !permitted() {
  if !warned { print("권한 대기 중: 입력 모니터링 + 손쉬운 사용"); warned = true }
  Thread.sleep(forTimeInterval: 2)
}
while tapRef == nil {
  tapRef = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                             options: .defaultTap, eventsOfInterest: mask,
                             callback: callback, userInfo: nil)
  if tapRef == nil { Thread.sleep(forTimeInterval: 2) }
}
CFRunLoopAddSource(CFRunLoopGetCurrent(), CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tapRef, 0), .commonModes)
CGEvent.tapEnable(tap: tapRef!, enable: true)
print("NoUnique-KeyMap 실행 중 (F18 → 한글/ABC 전환)")
CFRunLoopRun()
