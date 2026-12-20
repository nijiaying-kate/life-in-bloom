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
    guard EKEventStore.authorizationStatus(for: .event) == .fullAccess else {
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
        panel.message = label("选择私人生活记录文件夹，请避开共享或云同步目录。","Choose a private local planner folder outside shared or cloud storage.","共有・クラウド同期されない個人用の記録フォルダを選択してください。")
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
    @objc func refresh(){sync()}
    @objc func stop(){clearCache();app.terminate(nil)}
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
