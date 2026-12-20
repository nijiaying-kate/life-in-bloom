import AppKit
import EventKit
let app = NSApplication.shared
let store = EKEventStore()
let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
let directory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Riye")
let file = directory.appendingPathComponent("events.js")
func sync() {
    guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else {
        try? FileManager.default.removeItem(at:file)
        status.button?.title = "日页 · 未授权"
        return
    }
    let cal = Calendar.current
    let today = cal.startOfDay(for: Date())
    let start = cal.date(byAdding:.day,value:-30,to:today)!
    let end = cal.date(byAdding:.day,value:91,to:today)!
    let events = store.events(matching:store.predicateForEvents(withStart:start,end:end,calendars:nil))
    var rows = [[String:Any]]()
    for e in events {
        guard let a = e.startDate, let b = e.endDate else {continue}
        rows.append(["title":e.title ?? "日程","start":a.timeIntervalSince1970*1000,"end":b.timeIntervalSince1970*1000,"all":e.isAllDay])
    }
    do {
        try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        let json = try JSONSerialization.data(withJSONObject:["events":rows,"updated":Date().timeIntervalSince1970*1000])
        try (Data("receiveCalendar(".utf8)+json+Data(");".utf8)).write(to:file,options:.atomic)
        status.button?.title = "日页 ✓"
    } catch {status.button?.title = "日页 · 写入失败"}
}
class Actions:NSObject {
    @objc func refresh(){sync()}
    @objc func stop(){try? FileManager.default.removeItem(at:file);app.terminate(nil)}
}
let actions = Actions()
let menu = NSMenu()
for (name,action) in [("立即同步",#selector(Actions.refresh)),("停止并清除日历缓存",#selector(Actions.stop))] {
    menu.addItem(withTitle:name,action:action,keyEquivalent:"").target = actions
}
status.menu = menu
status.button?.title = "日页"
store.requestFullAccessToEvents { granted,_ in
    DispatchQueue.main.async {
        sync()
        if !granted {
            let alert = NSAlert()
            alert.messageText = "请在系统设置 → 隐私与安全性 → 日历中允许日页同步访问日历，然后点菜单栏的立即同步。"
            alert.runModal()
        }
    }
}
Timer.scheduledTimer(withTimeInterval:60,repeats:true){_ in sync()}
app.run()
