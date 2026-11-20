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

func toggle() {
  let target = currentID().hasPrefix("com.apple.inputmethod.Korean") ? roman! : korean!
  TISSelectInputSource(target)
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
