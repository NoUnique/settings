// HanYeong — F18(= 우측 ⌘, hidutil로 치환)을 누르는 "순간" 한글 ↔ ABC 전환
//
// 왜 필요한가:
//   macOS 입력 소스 단축키("이전 입력 소스 선택")는 키를 "뗄 때" 전환한다(길게 누르기와 구분하려고).
//   그래서 우측 ⌘를 누르고 있는 시간만큼 늦다. Shift를 누른 채 누르면 단축키와 맞지 않아 아예 무시된다.
//   한/A(Caps Lock) 전환도 Shift와 함께 누르면 씹힌다.
//   이 프로그램은 키보드 이벤트를 듣다가 F18 keyDown이 오면 수식키(Shift 등)와 상관없이 바로 전환한다.
//
// 권한: 입력 모니터링(listen-only 이벤트 탭). 이벤트를 바꾸거나 막지 않는다.
// 빌드·설치·자동 실행은 scripts/key-remap.sh 가 한다.

import Carbon
import Cocoa

let F18: Int64 = 79
let KOREAN = "com.apple.inputmethod.Korean.2SetKorean"
let ROMAN  = "com.apple.keylayout.ABC"

func source(_ id: String) -> TISInputSource? {
  let props = [kTISPropertyInputSourceID as String: id] as CFDictionary
  guard let list = TISCreateInputSourceList(props, false)?.takeRetainedValue() as? [TISInputSource] else { return nil }
  return list.first
}

func currentID() -> String {
  let s = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
  guard let p = TISGetInputSourceProperty(s, kTISPropertyInputSourceID) else { return "" }
  return Unmanaged<CFString>.fromOpaque(p).takeUnretainedValue() as String
}

let korean = source(KOREAN)
let roman  = source(ROMAN)
if korean == nil || roman == nil {
  FileHandle.standardError.write("입력 소스를 찾을 수 없음: \(KOREAN) / \(ROMAN)\n".data(using: .utf8)!)
  exit(1)
}

// macOS 26에서 측정해 보니 TISSelectInputSource가 가끔 무시되거나, 바뀐 뒤 수십 ms~1초 사이에
// 혼자 이전 입력 소스로 되돌아갔다(6번 중 2번꼴, 앱과 무관). Control+Space 같은 시스템 단축키에서도
// 같은 증상이 보고돼 있다. 그래서 전환 뒤 1.5초 동안 30ms마다 확인하고 목표와 다르면 다시 고른다.
// 그 사이 F18을 다시 누르면 목표가 바뀌고 확인 기간도 새로 시작한다.
var wantKorean = false
var holdUntil = Date.distantPast

func isKorean() -> Bool { currentID().hasPrefix("com.apple.inputmethod.Korean") }

func toggle() {
  // 확인 기간 중이면 "지금 보이는 상태"가 아니라 "마지막으로 원한 상태"를 기준으로 뒤집는다.
  // (되돌아간 상태에서 누르면 원하는 쪽으로 가는 대신 되돌아간 쪽을 다시 뒤집는 것을 막는다)
  let base = Date() < holdUntil ? wantKorean : isKorean()
  wantKorean = !base
  holdUntil = Date().addingTimeInterval(1.5)
  TISSelectInputSource(wantKorean ? korean! : roman!)
}

Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { _ in
  guard Date() < holdUntil else { return }
  if isKorean() != wantKorean { TISSelectInputSource(wantKorean ? korean! : roman!) }
}

// 권한이 없으면 시스템 권한 요청 창을 띄운다(처음 한 번).
_ = IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)

let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
var tapRef: CFMachPort?
let callback: CGEventTapCallBack = { _, type, event, _ in
  if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
    if let t = tapRef { CGEvent.tapEnable(tap: t, enable: true) }
    return Unmanaged.passUnretained(event)
  }
  // 키 반복(누르고 있을 때 반복되는 keyDown)은 무시: 한 번 누름 = 한 번 전환
  if type == .keyDown,
     event.getIntegerValueField(.keyboardEventKeycode) == F18,
     event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
    toggle()
  }
  return Unmanaged.passUnretained(event)
}

// 권한이 아직 없으면 탭 생성이 실패한다 → 권한이 켜질 때까지 재시도
while tapRef == nil {
  tapRef = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                             options: .listenOnly, eventsOfInterest: mask,
                             callback: callback, userInfo: nil)
  if tapRef == nil { Thread.sleep(forTimeInterval: 2) }
}
let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tapRef, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), src, .commonModes)
CGEvent.tapEnable(tap: tapRef!, enable: true)
print("HanYeong 실행 중 (F18 → 한글/ABC 전환)")
CFRunLoopRun()
