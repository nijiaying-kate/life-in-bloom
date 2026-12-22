import AppKit
import EventKit
import ServiceManagement
let language = Locale.preferredLanguages.first ?? "en"
func label(_ zh:String,_ en:String,_ ja:String)->String {
    language.hasPrefix("zh") ? zh : (language.hasPrefix("ja") ? ja : en)
}
let loginItem = NSMenuItem()
func updateLogin() {
    let service = SMAppService.mainApp
    loginItem.state = service.status == .enabled ? .on : .off
    loginItem.title = service.status == .requiresApproval
        ? label("在系统设置中批准登录项","Approve in Login Items","ログイン項目で許可")
        : label("登录时启动","Open at login","ログイン時に開く")
}
let app = NSApplication.shared
let store = EKEventStore()
let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
let directory = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/Riye")
let file = directory.appendingPathComponent("events.js")
let folderKey = "BloomPrivateFolder"
var sharedFile: URL? {
    guard let path = UserDefaults.standard.string(forKey:folderKey) else { return nil }
    return URL(fileURLWithPath:path).appendingPathComponent("日历同步/events.js")
}
func clearCache() {
    try? FileManager.default.removeItem(at:file)
    if let target = sharedFile { try? FileManager.default.removeItem(at:target) }
}
func sync() {
    let access = EKEventStore.authorizationStatus(for: .event)
    if access == .notDetermined {return}
    guard access == .fullAccess else {
        clearCache()
        status.button?.title = label("日历 · 未授权","Calendar · No access","未許可")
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
        let payload = Data("receiveCalendar(".utf8)+json+Data(");".utf8)
        try payload.write(to:file,options:.atomic)
        if let target = sharedFile {
            try FileManager.default.createDirectory(at:target.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
            try payload.write(to:target,options:.atomic)
            try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:target.path)
        }
        status.button?.title = "Bloom ✓"
    } catch {status.button?.title = label("日历 · 写入失败","Calendar · Write failed","書き込み失敗")}
}
class Actions:NSObject {
    @objc func chooseFolder(){
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.message = label("选择私人生活记录文件夹。日历和已开启的活动记录会写入此处，请避开共享或云同步目录。","Choose a private local folder for calendars and enabled activity logs. Avoid shared or cloud folders.","共有・クラウド同期されないカレンダーと有効なアクティビティ記録用の個人フォルダを選択してください。")
        NSApp.activate(ignoringOtherApps:true)
        guard panel.runModal() == .OK, let root = panel.url else { return }
        let next = root.appendingPathComponent("日历同步/events.js")
        if next != sharedFile && FileManager.default.fileExists(atPath:next.path) {
            let alert = NSAlert()
            alert.messageText = label("文件已存在，请另选文件夹。","File already exists. Choose another folder.","ファイルが既にあります。別のフォルダを選択してください。")
            alert.runModal()
            return
        }
        let old = sharedFile
        UserDefaults.standard.set(root.path,forKey:folderKey)
        if activityItem.state == .on {publishReview(meter.log)}
        sync()
        if let old, old != next, FileManager.default.fileExists(atPath:next.path) {
            try? FileManager.default.removeItem(at:old)
        }
    }
    @objc func reveal(){
        NSWorkspace.shared.activateFileViewerSelecting([sharedFile ?? file])
    }
    @objc func toggleLogin(){
        let service = SMAppService.mainApp
        defer {updateLogin()}
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            default: try service.register()
            }
        } catch {
            let alert = NSAlert(error:error)
            alert.informativeText += label(" 请在系统设置中手动添加登录项。"," Add this app in System Settings > Login Items."," システム設定でログイン項目に追加してください。")
            alert.runModal()
            SMAppService.openSystemSettingsLoginItems()
        }
    }
    @objc func refresh(){
        if activityItem.state == .on {publishReview(meter.log)}
        sync()
    }
    @objc func stop(){if activityItem.state == .on {try? writeActivity()};clearCache();app.terminate(nil)}
}
// Private, category-only activity intervals in Unix seconds. Never read window titles.
struct BloomLog: Codable {
    let schema: String
    var intervals: [[Int]]
    mutating func append(_ start:Int, _ end:Int, _ kind:Int) {
        let a = max(start, intervals.last?[1] ?? start)
        guard end > a else {return}
        if let last = intervals.last, last[1] == a && last[2] == kind {
            intervals[intervals.count-1][1] = end
        } else { intervals.append([a,end,kind]) }
    }
}
func category(_ id:String) -> Int {
    switch id {
    case "com.apple.Safari","com.google.Chrome","com.microsoft.edgemac","org.mozilla.firefox","company.thebrowser.Browser","com.brave.Browser": return 0
    case "com.apple.dt.Xcode","com.microsoft.VSCode","com.apple.Terminal","com.googlecode.iterm2": return 1
    case "com.microsoft.Word","com.microsoft.Excel","com.microsoft.Powerpoint","com.apple.iWork.Pages","com.apple.iWork.Numbers","com.apple.iWork.Keynote": return 2
    case "org.zotero.zotero","com.apple.iBooksX","com.apple.Preview": return 3
    default: return 4
    }
}
struct Meter {
    var log = BloomLog(schema:"bloom-activity-1", intervals:[])
    var previous:Int?, pending = BloomLog(schema:"pending",intervals:[])
    func isValid() -> Bool {
        var end = 0
        for r in log.intervals {
            guard r.count == 3, r[0] >= end, r[1] > r[0], (0...5).contains(r[2]) else {return false}
            end = r[1]
        }
        return log.schema == "bloom-activity-1"
    }
    mutating func reset() { previous = nil; pending.intervals.removeAll() }
    mutating func sample(_ t:Int, _ age:Double, _ kind:Int) {
        defer {previous = t}
        guard let a = previous, t > a, t-a <= 3 else {reset();return}
        pending.append(a,t,kind)
        let idle = age >= 180
        guard idle || age < Double(t-a) else {return}
        for r in pending.intervals {log.append(r[0],r[1],idle ? 5 : r[2])}
        pending.intervals.removeAll(keepingCapacity:true)
    }
}
// Keep the private log authoritative. Browsers can only read the planner copy.
var reviewFile: URL? {
    guard let root = UserDefaults.standard.string(forKey:folderKey) else {return nil}
    return URL(fileURLWithPath:root).appendingPathComponent("活动记录/bloom-activity.json")
}
func containsHistory(_ current:BloomLog, _ prior:BloomLog) -> Bool {
    guard Meter(log:prior).isValid(), prior.intervals.count <= current.intervals.count else {return false}
    guard let last = prior.intervals.last else {return true}
    let i = prior.intervals.count - 1, row = current.intervals[i]
    return row[0] == last[0] && row[2] == last[2] && row[1] >= last[1]
        && current.intervals.prefix(i).elementsEqual(prior.intervals.dropLast())
}
func exportReview(_ log:BloomLog, to target:URL, remove:Bool = false) throws {
    let fm = FileManager.default, folder = target.deletingLastPathComponent()
    if !remove {
        try fm.createDirectory(at:folder,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
    }
    if fm.fileExists(atPath:folder.path) {
        guard try folder.resourceValues(forKeys:[.isSymbolicLinkKey]).isSymbolicLink != true else {
            throw CocoaError(.fileWriteNoPermission)
        }
    }
    if fm.fileExists(atPath:target.path) {
        let attrs = try target.resourceValues(forKeys:[.isSymbolicLinkKey,.isRegularFileKey])
        guard attrs.isSymbolicLink != true, attrs.isRegularFile == true else {throw CocoaError(.fileWriteNoPermission)}
        let old = try JSONDecoder().decode(BloomLog.self,from:Data(contentsOf:target))
        guard containsHistory(log,old) else {throw CocoaError(.fileWriteFileExists)}
        if remove {try fm.trashItem(at:target,resultingItemURL:nil);return}
        if old.intervals == log.intervals {return}
    }
    if remove {return}
    try JSONEncoder().encode(log).write(to:target,options:.atomic)
    try fm.setAttributes([.posixPermissions:0o600],ofItemAtPath:target.path)
}
let exportQueue = DispatchQueue(label:"local.riye.review")
let revealItem = NSMenuItem()
func publishReview(_ log:BloomLog, remove:Bool = false) {
    guard let target = reviewFile else {return}
    exportQueue.async {
        let ok: Bool
        do {try exportReview(log,to:target,remove:remove);ok = true}
        catch {ok = false}
        DispatchQueue.main.async {
            guard reviewFile == target else {return}
            revealItem.title = ok ? label("显示活动文件","Reveal activity file","記録ファイルを表示")
                : label("回顾同步失败 · 检查文件夹","Review sync failed · Check folder","同期失敗 · フォルダを確認")
        }
    }
}

let activityFile = directory.appendingPathComponent("bloom-activity.json")
let activityItem = NSMenuItem()
var meter = Meter(), lastWrite = 0
var activityBlocked = Set<String>()
let activityKey = "BloomRecordActivity"
func activityState(_ on:Bool) {
    activityItem.state = on ? .on : .off
    activityItem.title = on ? label("暂停活动记录","Pause activity","記録を一時停止") : label("开启活动记录","Record activity","アクティビティを記録")
    UserDefaults.standard.set(on,forKey:activityKey)
    meter.reset()
}
func writeActivity() throws {
    try FileManager.default.createDirectory(at:directory,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
    try JSONEncoder().encode(meter.log).write(to:activityFile,options:.atomic)
    try FileManager.default.setAttributes([.posixPermissions:0o600],ofItemAtPath:activityFile.path)
    publishReview(meter.log)
    lastWrite = Int(Date().timeIntervalSince1970)
}
func activityError(_ error:Error) {
    activityState(false)
    NSAlert(error:error).runModal()
}
func tickActivity() {
    guard activityItem.state == .on, activityBlocked.isEmpty else {return}
    guard let id = NSWorkspace.shared.frontmostApplication?.bundleIdentifier,
          id != "com.apple.loginwindow" else {meter.reset();return}
    let age = CGEventSource.secondsSinceLastEventType(.combinedSessionState,eventType:CGEventType(rawValue:UInt32.max)!)
    guard age.isFinite, age >= 0 else {meter.reset();return}
    let t = Int(Date().timeIntervalSince1970)
    meter.sample(t,age,category(id))
    if t-lastWrite >= 30 {
        guard FileManager.default.fileExists(atPath:activityFile.path) else {activityState(false);return}
        do {try writeActivity()} catch {activityError(error)}
    }
}
extension Actions {
    @objc func toggleActivity() {
        do {
            if activityItem.state == .on {
                try writeActivity()
                activityState(false)
                return
            }
            if FileManager.default.fileExists(atPath:activityFile.path) {
                let saved = try JSONDecoder().decode(BloomLog.self,from:Data(contentsOf:activityFile))
                guard Meter(log:saved).isValid() else {throw CocoaError(.fileReadCorruptFile)}
                meter.log = saved
            } else {meter = Meter()}
            try writeActivity()
            activityState(true)
        } catch {activityError(error)}
    }
    @objc func showActivity() {
        guard let target = reviewFile else {chooseFolder();return}
        NSWorkspace.shared.activateFileViewerSelecting([target])
    }
    @objc func deleteActivity() {
        let alert = NSAlert()
        alert.messageText = label("停止记录并将活动文件移到废纸篓？","Stop recording and move activity to Trash?","記録を停止してファイルをゴミ箱に移動しますか？")
        alert.addButton(withTitle:label("取消","Cancel","キャンセル"))
        alert.addButton(withTitle:label("移到废纸篓","Move to Trash","ゴミ箱に移動"))
        guard alert.runModal() == .alertSecondButtonReturn else {return}
        activityState(false)
        do {
            if FileManager.default.fileExists(atPath:activityFile.path) {
                let previous = try JSONDecoder().decode(BloomLog.self,from:Data(contentsOf:activityFile))
                guard Meter(log:previous).isValid() else {throw CocoaError(.fileReadCorruptFile)}
                try FileManager.default.trashItem(at:activityFile,resultingItemURL:nil)
                publishReview(previous,remove:true)
            }
            meter = Meter()
        } catch {activityError(error)}
    }
}

let actions = Actions()
let menu = NSMenu()
loginItem.target = actions
loginItem.action = #selector(Actions.toggleLogin)
updateLogin()
menu.addItem(loginItem)
for (name,action) in [(label("选择生活记录文件夹…","Choose planner folder…","記録フォルダを選択…"),#selector(Actions.chooseFolder)),(label("立即同步","Refresh","今すぐ更新"),#selector(Actions.refresh)),(label("在 Finder 中显示日历文件","Reveal calendar file in Finder","Finder で表示"),#selector(Actions.reveal)),(label("停止并清除日历缓存","Stop and clear cache","停止してキャッシュを消去"),#selector(Actions.stop))] {
    menu.addItem(withTitle:name,action:action,keyEquivalent:"").target = actions
}
menu.addItem(.separator())
activityItem.target = actions
activityItem.action = #selector(Actions.toggleActivity)
menu.addItem(activityItem)
revealItem.title = label("显示活动文件","Reveal activity file","記録ファイルを表示")
revealItem.target = actions
revealItem.action = #selector(Actions.showActivity)
menu.addItem(revealItem)
menu.addItem(withTitle:label("清除活动记录…","Clear activity…","記録を消去…"),action:#selector(Actions.deleteActivity),keyEquivalent:"").target = actions
// Start after the run loop is ready for macOS permission prompts.
DispatchQueue.main.async {
    if UserDefaults.standard.bool(forKey:activityKey) {actions.toggleActivity()} else {activityState(false)}
}
func observeActivityBoundary(_ center:NotificationCenter, _ off:Notification.Name, _ on:Notification.Name) {
    for event in [off,on] {
        _ = center.addObserver(forName:event,object:nil,queue:.main) { note in
            meter.reset()
            if note.name == off {activityBlocked.insert(off.rawValue)}
            else {activityBlocked.remove(off.rawValue)}
        }
    }
}
let workspaceEvents = NSWorkspace.shared.notificationCenter
observeActivityBoundary(workspaceEvents,NSWorkspace.willSleepNotification,NSWorkspace.didWakeNotification)
observeActivityBoundary(workspaceEvents,NSWorkspace.screensDidSleepNotification,NSWorkspace.screensDidWakeNotification)
observeActivityBoundary(workspaceEvents,NSWorkspace.sessionDidResignActiveNotification,NSWorkspace.sessionDidBecomeActiveNotification)
observeActivityBoundary(DistributedNotificationCenter.default(),Notification.Name("com.apple.screenIsLocked"),Notification.Name("com.apple.screenIsUnlocked"))
Timer.scheduledTimer(withTimeInterval:1,repeats:true){_ in tickActivity()}
status.menu = menu
status.button?.title = "Bloom"
store.requestFullAccessToEvents { granted,_ in
    DispatchQueue.main.async {
        sync()
        if !granted {
            let alert = NSAlert()
            alert.messageText = label("请在系统设置 → 隐私与安全性 → 日历中授权后立即同步。","Allow access in Privacy & Security → Calendars, then refresh.","プライバシーとセキュリティ → カレンダーで許可してから更新してください。")
            alert.runModal()
        }
    }
}
Timer.scheduledTimer(withTimeInterval:60,repeats:true){_ in updateLogin();sync()}
app.run()
