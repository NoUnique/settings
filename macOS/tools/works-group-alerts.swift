// WORKS(네이버웍스) 단체방 알림을 기준대로 맞춘다. 앱에 전체 설정이 없어 방마다 바꿔야 해서 만들었다.
//
//   swiftc -O tools/works-group-alerts.swift -o /tmp/works-group-alerts
//   /tmp/works-group-alerts plan          바꿀 방 수만 본다 (바꾸지 않음)
//   /tmp/works-group-alerts set 50        50초 동안 바꾼다. 남으면 다시 실행
//
// 기준: 고정(핀)한 방과 SMALL명 이하 방은 "모든 메시지", 나머지 단체방은 "멘션된 메시지".
//   1:1 대화는 "여러 명" 탭에 없으므로 건드리지 않는다.
// 준비: WORKS를 앞에 두고 메시지 목록에서 "여러 명" 탭을 연다. macOS에서 WORKS 알림이 켜져 있어야 설정 창이 뜬다.
// 마우스를 움직이므로 도는 동안 맥을 쓰지 말 것. WORKS가 앞에서 벗어나면 멈춘다.
// 필요: 손쉬운 사용 권한 (27.3부터 "시스템 및 앱 보호 기능 오버라이드"). WORKS 4.7.1에서 확인 (2026-12-30).
import Cocoa
let SMALL = 5
func a(_ e:AXUIElement,_ k:String)->AnyObject?{var v:AnyObject?;AXUIElementCopyAttributeValue(e,k as CFString,&v);return v}
func kids(_ e:AXUIElement)->[AXUIElement]{a(e,"AXChildren") as? [AXUIElement] ?? []}
func role(_ e:AXUIElement)->String{a(e,"AXRole") as? String ?? ""}
func pos(_ e:AXUIElement)->CGRect{var p=CGPoint.zero,s=CGSize.zero;if let v=a(e,"AXPosition"){AXValueGetValue(v as! AXValue,.cgPoint,&p)};if let v=a(e,"AXSize"){AXValueGetValue(v as! AXValue,.cgSize,&s)};return CGRect(origin:p,size:s)}
func texts(_ e:AXUIElement,_ d:Int=0)->[String]{ if d>8 {return []}; var r:[String]=[]; let k=role(e)
 if k=="AXStaticText"||k=="AXImage"||k=="AXButton"{ let v=(a(e,"AXValue") as? String) ?? (a(e,"AXTitle") as? String) ?? ""; let ds=(a(e,"AXDescription") as? String) ?? ""; r.append("\(k.dropFirst(2)):\(v)\(ds.isEmpty ? "":"[\(ds)]")@\(Int(pos(e).minX))w\(Int(pos(e).width))") }
 for c in kids(e){r+=texts(c,d+1)}; return r}
func find(_ e:AXUIElement,_ roles:Set<String>,_ d:Int=0)->[AXUIElement]{ if d>9 {return []}; var r:[AXUIElement]=[]; for c in kids(e){ if roles.contains(role(c)){r.append(c)} else if role(c) != "AXRow" {r+=find(c,roles,d+1)}}; return r}
guard let app=NSWorkspace.shared.runningApplications.first(where:{$0.bundleURL?.lastPathComponent=="WORKS.app"}) else {print("WORKS가 꺼져 있음");exit(1)}
let ax=AXUIElementCreateApplication(app.processIdentifier); AXUIElementSetMessagingTimeout(ax,2)

func act(_ e:AXUIElement,_ n:String){AXUIElementPerformAction(e,n as CFString)}
func val(_ e:AXUIElement)->String{(a(e,"AXValue") as? String) ?? (a(e,"AXTitle") as? String) ?? ""}
func deep(_ e:AXUIElement,_ d:Int=0,_ f:(AXUIElement)->Bool)->AXUIElement?{ if f(e){return e}; if d>9||role(e)=="AXOutline"{return nil}; for c in kids(e){ if let r=deep(c,d+1,f){return r}}; return nil}
func front()->Bool{NSWorkspace.shared.frontmostApplication?.processIdentifier==app.processIdentifier}
func mouse(_ p:CGPoint,_ right:Bool){ let b:CGMouseButton=right ? .right:.left
 CGEvent(mouseEventSource:nil,mouseType:.mouseMoved,mouseCursorPosition:p,mouseButton:b)!.post(tap:.cghidEventTap); usleep(80000)
 for k in (right ? [CGEventType.rightMouseDown,.rightMouseUp]:[.leftMouseDown,.leftMouseUp]){CGEvent(mouseEventSource:nil,mouseType:k,mouseCursorPosition:p,mouseButton:b)!.post(tap:.cghidEventTap);usleep(50000)}}
guard let w=(a(ax,"AXWindows") as? [AXUIElement] ?? []).first(where:{!find($0,["AXOutline"]).isEmpty}) else {print("WORKS 목록 창 없음");exit(1)}
func table()->AXUIElement{find(w,["AXOutline"])[0]}
func rows()->[AXUIElement]{a(table(),"AXRows") as? [AXUIElement] ?? []}
let mode=CommandLine.arguments.count>1 ? CommandLine.arguments[1]:"plan"

struct Room{let i:Int;let title:String;let n:Int;let pin:Bool;let icon:String?;var want:String{ pin||n<=SMALL ? "모든 메시지":"멘션된 메시지"};var now:String{icon=="icon push mention" ? "멘션된 메시지":(icon ?? "모든 메시지")}}
func read(_ i:Int,_ r:AXUIElement)->Room{ let x=texts(r); let st=x.filter{$0.hasPrefix("StaticText:")}.map{String($0.dropFirst(11).split(separator:"@",omittingEmptySubsequences:false).dropLast().joined(separator:"@"))}
 return Room(i:i,title:st.first ?? "",n:Int(st.count>1 ? st[1].trimmingCharacters(in:.whitespaces):"") ?? -1,pin:x.contains{$0.hasPrefix("Image:[icon pin]")},icon:x.first{$0.hasPrefix("Image:[icon push")||$0.contains("icon mute")}.map{String($0.split(separator:"]")[0].dropFirst(7))})}
let t0=Date()
let all=rows().enumerated().map{read($0.offset,$0.element)}
print("방",all.count,"| 고정",all.filter{$0.pin}.count,"| \(SMALL)명 이하(고정 제외)",all.filter{!$0.pin&&$0.n<=SMALL}.count,"| 그보다 큰 방",all.filter{!$0.pin&&$0.n>SMALL}.count,"| 인원 못 읽음",all.filter{$0.n<0}.count,"| 상태",Dictionary(grouping:all,by:{$0.now}).mapValues{$0.count},String(format:"%.1f초",Date().timeIntervalSince(t0)))
var todo=all.filter{$0.want != $0.now && $0.n>=0}
print("바꿀 방",todo.count,"(→모든",todo.filter{$0.want=="모든 메시지"}.count,"→멘션",todo.filter{$0.want != "모든 메시지"}.count,")")
if mode=="plan"{exit(0)}
todo.sort{ ($0.want=="모든 메시지" ? 0:1,$0.i) < ($1.want=="모든 메시지" ? 0:1,$1.i) }
let secs=Double(CommandLine.arguments.count>2 ? CommandLine.arguments[2]:"50") ?? 50; var done=0,fails=0
func esc(){for k in [true,false]{CGEvent(keyboardEventSource:nil,virtualKey:53,keyDown:k)!.post(tap:.cghidEventTap)};usleep(300000)}
let limitY:CGFloat = 1155
func setRoom(_ m:Room)->String{
 let r=rows()[m.i]; let c=read(m.i,r); guard c.title==m.title&&c.n==m.n else {return "순서가 바뀜"}
 var p=pos(r); var n=0
 if p.minY<190||p.maxY>limitY { while (p.minY<190||p.maxY>limitY)&&n<80 { CGEvent(mouseEventSource:nil,mouseType:.mouseMoved,mouseCursorPosition:CGPoint(x:250,y:600),mouseButton:.left)!.post(tap:.cghidEventTap)
   CGEvent(scrollWheelEvent2Source:nil,units:.pixel,wheelCount:1,wheel1:Int32(max(-600,min(600,Int(450-p.midY)))),wheel2:0,wheel3:0)!.post(tap:.cghidEventTap); usleep(60000); p=pos(r); n+=1 }
   var q=pos(r); repeat {p=q;usleep(120000);q=pos(r)} while q != p }
 guard p.minY>=184&&p.maxY<=1160 else {return "보이게 못 함"}
 mouse(CGPoint(x:250,y:p.midY),true)
 var it:AXUIElement?
 for _ in 0..<10 { usleep(80000); for mw in (a(ax,"AXWindows") as? [AXUIElement] ?? []) where find(mw,["AXOutline"]).isEmpty { it=deepAll(mw,"알림 설정"); if it != nil {break} }; if it != nil {break} }
 guard let item=it else {esc();return "메뉴 못 찾음"}
 let q=pos(item); mouse(CGPoint(x:q.midX,y:q.midY),false)
 var sh:AXUIElement?; for _ in 0..<25 {usleep(80000); if let s=find(w,["AXSheet"]).first, deepAll(s,m.want) != nil {sh=s;break}}
 guard let s=sh else {esc();return "설정 창 안 뜸"}
 func press(_ n:String){if let b=deep(s,0,{role($0)=="AXButton"&&(a($0,"AXTitle") as? String)==n}){act(b,"AXPress")};for _ in 0..<20{usleep(80000);if find(w,["AXSheet"]).isEmpty{break}}}
 let lab=deepAll(s,m.want)!; guard let cb=find(s,["AXCheckBox"]).first(where:{abs(pos($0).midY-pos(lab).midY)<8}) else {press("취소");return "선택지 없음"}
 if (a(cb,"AXValue") as? Int) != 1 {act(cb,"AXPress");usleep(120000)}
 guard (a(cb,"AXValue") as? Int)==1 else {press("취소");return "선택 안 됨"}
 press("확인");usleep(200000); return read(m.i,rows()[m.i]).now==m.want ? "ok":"표시 확인 안 됨" }
func deepAll(_ e:AXUIElement,_ v:String)->AXUIElement?{deep(e,0){role($0)=="AXStaticText"&&val($0)==v}}
for m in todo { guard Date().timeIntervalSince(t0)<secs else {break}; guard front() else {print("WORKS가 앞에 없음 — 멈춤");break}
 var x=setRoom(m); if x=="메뉴 못 찾음"||x=="설정 창 안 뜸" {x=setRoom(m)}
 if x=="ok"{done+=1}else{fails+=1;print("  방",m.i,"\(m.n)명",x); if fails>=4 {break}} }
print("바꾼 방",done,"실패",fails,String(format:"%.0f초",Date().timeIntervalSince(t0)))
