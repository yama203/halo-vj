import AppKit
import SwiftUI

@main
enum Main {
    static func main() {
        let args = CommandLine.arguments
        if let i = args.firstIndex(of: "--od-preview"), args.count > i + 1 {
            // 開発用：オーバードライブ加算の見え方を、決まった絵で 1 枚書き出す
            //   VJPlayer --od-preview out.png [にじみ 広がり 色相 波紋 細かさ 抑え 速さ 波紋の広がり] [時刻]
            let vals = args.dropFirst(i + 2).compactMap(Double.init)
            SelfTest.odPreview(path: args[i + 1], values: Array(vals.prefix(8)), time: vals.count > 8 ? vals[8] : 10)
            exit(0)
        }
        if let i = args.firstIndex(of: "--text-preview"), args.count > i + 1 {
            // 開発用：テキストのジェネレーターの見た目を 1 枚に並べて書き出す  VJPlayer --text-preview out.png [時刻]
            let t = args.count > i + 2 ? Double(args[i + 2]) ?? 1.3 : 1.3
            SelfTest.textPreview(path: args[i + 1], time: t)
            exit(0)
        }
        if let i = args.firstIndex(of: "--kind-sheet"), args.count > i + 1 {
            // 開発用：カーソルを合わせたときの見本を全部並べて書き出す  VJPlayer --kind-sheet out.png [秒] [effects|generators|all|名前,…]
            let secs = args.count > i + 2 ? Double(args[i + 2]) ?? 2 : 2
            SelfTest.kindSheet(path: args[i + 1], secs: secs, which: args.count > i + 3 ? args[i + 3] : "all")
            exit(0)
        }
        if let i = args.firstIndex(of: "--build-project"), args.count > i + 2 {
            // 開発用：レシピ（JSON）からプロジェクトファイルを組み立てる（docs/project-recipe.md）
            //   VJPlayer --build-project レシピ.json 出力.halovj [絵の出力フォルダ]
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            exit(ProjectRecipe.runBuild(recipe: args[i + 1], out: args[i + 2], previewDir: args.count > i + 3 ? args[i + 3] : nil))
        }
        if let i = args.firstIndex(of: "--kind-params") {
            // 開発用：種類の値の名前・範囲・初期値・選択肢を出す（レシピを書くとき用）  VJPlayer --kind-params sphereDots|all
            let name = args.count > i + 1 ? args[i + 1] : "all"
            guard let text = ProjectRecipe.kindParamsText(name) else {
                FileHandle.standardError.write("種類「\(name)」はありません（--kind-params all で一覧）\n".data(using: .utf8)!)
                exit(1)
            }
            print(text, terminator: "")
            exit(0)
        }
        if let i = args.firstIndex(of: "--gen-preview"), args.count > i + 2, let k = EffectKind(rawValue: args[i + 1]) {
            // 開発用：ジェネレーターを 1 枚書き出す  VJPlayer --gen-preview phyllotaxis out.png [秒] [値 値 …] [--random 0.8]
            let rest = Array(args.dropFirst(i + 3))
            let nums = rest.prefix { $0 != "--random" }.compactMap(Double.init)
            let rnd = rest.firstIndex(of: "--random").flatMap { rest.count > $0 + 1 ? Double(rest[$0 + 1]) : nil }
            SelfTest.genPreview(kind: k, path: args[i + 2], time: nums.first ?? 8, values: Array(nums.dropFirst()), random: rnd)
            exit(0)
        }
        if let i = args.firstIndex(of: "--clock-preview"), args.count > i + 1 {
            // 開発用：時計・カウントダウンを、残り時間を決め打ちで書き出す（背景のジェネレーターに重ねられる）
            //   VJPlayer --clock-preview out.png 背景（synthwave など。none = 無し） 残り秒 [0 になったときの文字] [番号=値 …]
            //     [bg.番号=値 …] [bgt=背景の秒] [color=#RRGGBB] [palette=番号] [fx=エフェクト fx.番号=値 …]
            SelfTest.clockPreview(path: args[i + 1], args: Array(args.dropFirst(i + 2)))
            exit(0)
        }
        if let i = args.firstIndex(of: "--blend-preview"), args.count > i + 3, let m = Int(args[i + 1]).flatMap(BlendMode.init) {
            // 開発用：重ね方を 1 枚書き出す  VJPlayer --blend-preview 番号 out.png 上のジェネレーター [下の画像] [値 値 …]
            let rest = Array(args.dropFirst(i + 4))
            let img = rest.first.flatMap { Double($0) == nil ? $0 : nil }
            let nums = rest.compactMap(Double.init)
            SelfTest.blendPreview(mode: m, path: args[i + 2], top: EffectKind(rawValue: args[i + 3]) ?? .text, below: img,
                                  values: nums)
            exit(0)
        }
        if let i = args.firstIndex(of: "--od-bench") {
            // 開発用：オーバードライブ加算の GPU 時間を測る  VJPlayer --od-bench [幅 高さ]
            let n = args.dropFirst(i + 1).compactMap(Int.init)
            SelfTest.odBench(width: n.count > 1 ? n[0] : 1920, height: n.count > 1 ? n[1] : 1080)
            exit(0)
        }
        if let i = args.firstIndex(of: "--panel-preview"), args.count > i + 3,
           let w = Double(args[i + 1]), let clip = Int(args[i + 2]) {
            // 開発用：下のパラメーターパネルを、幅 w で画像に書き出す（レイアウトの確認。プレビューの中身は出ない）
            //   VJPlayer --panel-preview 1500 クリップ番号 out.png
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            //   クリップ番号が負なら、その番目（-1 = 1 番目）のシーンを編集している所
            if clip < 0 {
                let sc = Engine.shared.scenes
                if sc.indices.contains(-clip - 1) { Engine.shared.editScene(sc[-clip - 1].id) }
            } else {
                Engine.shared.selectClip(clip)
            }
            CardPreview.writePanel(width: w, path: args[i + 3])
            exit(0)
        }
        if let i = args.firstIndex(of: "--picker-preview"), args.count > i + 2 {
            // 開発用：エフェクトを探す窓を書き出す  VJPlayer --picker-preview 検索の文字 out.png [gen]
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            CardPreview.writePicker(query: args[i + 1], generators: args.count > i + 3 && args[i + 3] == "gen", path: args[i + 2])
            exit(0)
        }
        if let i = args.firstIndex(of: "--browser-preview"), args.count > i + 1 {
            // 開発用：「エフェクト」「ジェネレーター」パネルを書き出す  VJPlayer --browser-preview out.png [gen] [幅 高さ]
            //   お気に入り・最近使ったは VJ_FAVORITES・VJ_RECENTS（カンマ区切りの名前）で入れられる（保存はしない）
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            let rest = Array(args.dropFirst(i + 2))
            let nums = rest.compactMap(Double.init)
            CardPreview.writeBrowser(generators: rest.contains("gen"), width: nums.first ?? 420,
                                     height: nums.count > 1 ? nums[1] : 640, path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--dock-tabs-preview"), args.count > i + 1 {
            // 開発用：区画（タブ）とシーンの一覧を書き出す  VJPlayer --dock-tabs-preview out.png [grid] [drag 幅]
            //   保存はしない（見せ方は使い捨ての設定で一覧にする）
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            let rest = Array(args.dropFirst(i + 2))
            CardPreview.writeDockTabs(list: !rest.contains("grid"), dragDX: rest.compactMap(Double.init).first, path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--cue-preview"), args.count > i + 1 {
            // 開発用：「キュー」パネルを、見本のキュー（ライブイベントの例）で書き出す  VJPlayer --cue-preview out.png [幅 高さ]
            //   保存しない別のエンジンで作る（利用者のキューには触らない）
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            // 暗い見た目で描く（このプロセスの中だけ）
            NSApp.appearance = NSAppearance(named: .darkAqua)
            //   続けて rehearsal（時計をずらした見た目）・follower（予備機）・off（自動を止めた見た目）・loop（戻るキュー）も書ける
            let rest = Array(args.dropFirst(i + 2))
            let n = rest.compactMap(Double.init)
            CardPreview.writeCues(width: n.first ?? 440, height: n.count > 1 ? n[1] : 520, path: args[i + 1], options: Set(rest))
            exit(0)
        }
        if let i = args.firstIndex(of: "--workspace-preview"), args.count > i + 1 {
            // 開発用：おすすめの並べ方を書き出す  VJPlayer --workspace-preview out.png [Show|VJ|Standard] [幅 高さ] [names]
            //   決まった木と、見本のキューを入れた別のエンジンで描く（利用者のレイアウト・設定には触らない）。names = パネルの名前だけ
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            // 暗い見た目で描く（このプロセスの中だけ）
            NSApp.appearance = NSAppearance(named: .darkAqua)
            let rest = Array(args.dropFirst(i + 2))
            let tree: DockNode = rest.contains("VJ") ? .clubVJ : rest.contains("Standard") ? .standard : .cuePlayback
            let n = rest.compactMap(Double.init)
            CardPreview.writeWorkspace(tree, width: n.first ?? 1280, height: n.count > 1 ? n[1] : 720,
                                       placeholders: rest.contains("names"), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--dock-drag-preview"), args.count > i + 3,
           let x = Double(args[i + 2]), let y = Double(args[i + 3]) {
            // 開発用：自由レイアウト（VJ の並べ方）で、パネルを (x, y) までドラッグしている途中を書き出す
            //   VJPlayer --dock-drag-preview out.png x y [パネル名（なければ scenes）]
            //   決まった木を使い、利用者のレイアウトには触らない。画面の外（1200×760 の外）は「別ウィンドウに出す」
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            let p = args.count > i + 4 ? DockPanel(rawValue: args[i + 4]) ?? .scenes : .scenes
            CardPreview.writeDockDrag(panel: p, at: CGPoint(x: x, y: y), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--monitor-preview"), args.count > i + 1 {
            // 開発用：出力モニターとプレビューの枠・札を並べて書き出す（映像は代わりの黒）  VJPlayer --monitor-preview out.png
            //   絵を渡すと、その絵を映像の代わりに入れる（枠も大きく）  VJPlayer --monitor-preview out.png 出力の絵 [プレビューの絵]
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            let pics = args.dropFirst(i + 2).prefix(2).compactMap { NSImage(contentsOfFile: $0) }
            let (sw, sh): (CGFloat, CGFloat) = pics.isEmpty ? (320, 180) : (480, 270)
            func screen(_ role: MonitorBadge.Role, active: Bool = true) -> some View {
                let pic = role == .live ? pics.first : (pics.count > 1 ? pics[1] : nil)
                return ZStack {
                    LinearGradient(colors: [Color(white: 0.02), Color(red: 0.3, green: 0.1, blue: 0.4)], startPoint: .top, endPoint: .bottom)
                    if let pic { Image(nsImage: pic).resizable().aspectRatio(contentMode: .fill) }
                }
                    .frame(width: sw, height: sh)
                    .clipped()
                    .overlay(alignment: .topLeading) { MonitorBadge(role: role, active: active).padding(5) }
                    .overlay(Rectangle().strokeBorder((role == .live ? UI.liveTint : UI.previewTint).opacity(0.85), lineWidth: 2))
            }
            let v = HStack(alignment: .top, spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    SectionTitle(L("出力"), icon: "display", tint: UI.liveTint)
                    screen(.live)
                    // 絵を入れるときは、並べて見比べるだけ（出していないときの札は省く）
                    if pics.isEmpty { screen(.live, active: false) }
                }
                VStack(alignment: .leading, spacing: 6) {
                    SectionTitle(L("プレビュー"), icon: "eye", tint: UI.previewTint)
                    screen(.preview)
                }
            }.padding(12)
            CardPreview.writeView(AnyView(v), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--fold-preview"), args.count > i + 1 {
            // 開発用：畳める節（開いたもの・畳んだもの）を並べて書き出す  VJPlayer --fold-preview out.png
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            SectionFold.shared.toggle("音・再生")
            SectionFold.shared.toggle("generator")
            let pct: (Double) -> String = { String(format: "%+.1f%%", $0 * 100) }
            let v = VStack(alignment: .leading, spacing: 14) {
                ParamColumn(title: L("トランスフォーム")) {
                    ValueDrag(label: L("位置 X"), value: .constant(0), range: -2...2, perPoint: 0.01, defaultValue: 0, format: pct)
                        .frame(height: UI.rowHeight)
                    ValueDrag(label: L("位置 Y"), value: .constant(0.25), range: -2...2, perPoint: 0.01, defaultValue: 0, format: pct)
                        .frame(height: UI.rowHeight)
                }
                ParamColumn(title: "音・再生") { Text("x") }
                FoldTitle(key: "generator", L("ジェネレーター：") + EffectKind.solid.label, icon: "sparkles", tint: UI.generatorTint)
                FoldTitle(key: "effects", L("エフェクト") + "（3）", icon: "camera.filters", tint: UI.effectTint)
            }.padding(12).frame(width: 320, alignment: .leading)
            CardPreview.writeView(AnyView(v), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--valuefield-preview"), args.count > i + 1 {
            // 開発用：位置・大きさ・角度・不透明度の数値欄を並べて書き出す  VJPlayer --valuefield-preview out.png
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            func row(_ l: String, _ v: Double, _ r: ClosedRange<Double>, _ st: ValueStyle, _ f: @escaping (Double) -> String,
                     bar: Bool = false) -> some View {
                HStack(spacing: 4) {
                    Image(systemName: "waveform.path").frame(width: 30, height: UI.rowHeight)
                        .background(RoundedRectangle(cornerRadius: 5).fill(Color.white.opacity(0.04)))
                    ValueDrag(label: l, value: .constant(v), range: r, perPoint: 0.01, defaultValue: 0, showsBar: bar,
                              format: f, style: st).frame(height: UI.rowHeight)
                }
            }
            let pct: (Double) -> String = { String(format: "%+.1f%%", $0 * 100) }
            let v = VStack(spacing: 8) {
                row(L("位置 X"), 0, -2...2, .position(horizontal: true), pct)
                row(L("位置 Y"), 0.25, -2...2, .position(horizontal: false), pct)
                row(L("スケール"), 1, 0...4, .scale, { String(format: "%.1f%%", $0 * 100) })
                row(L("角度"), 30, -360...360, .angle, { String(format: "%.1f°", $0) })
                row(L("不透明度"), 1, 0...1, .plain, { String(format: "%.0f%%", $0 * 100) }, bar: true)
            }.padding(12).frame(width: 300)
            CardPreview.writeView(AnyView(v), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--colorpad-preview"), args.count > i + 1 {
            // 開発用：色を選ぶ窓を書き出す  VJPlayer --colorpad-preview out.png [#RRGGBB]
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            let c = args.count > i + 2 ? RGB(hex: args[i + 2]) ?? .white : RGB.hsb(0.62, 0.7, 1)
            CardPreview.writeView(AnyView(ColorPadPreview(color: c)), path: args[i + 1])
            exit(0)
        }
        if let i = args.firstIndex(of: "--map-editor-preview"), args.count > i + 1 {
            // 開発用：出力のマッピングの窓を、見本のマッピングで書き出す（画面には出さない。Metal の絵は出ない）
            //   VJPlayer --map-editor-preview out.png [input|output] [corners|mesh|crop|mask]
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            MapEditorPreview.write(path: args[i + 1], tab: args.count > i + 2 ? args[i + 2] : "output",
                                   mode: args.count > i + 3 ? args[i + 3] : "corners")
            exit(0)
        }
        if let i = args.firstIndex(of: "--dice-panel-preview"), args.count > i + 2 {
            // 開発用：サイコロのパネルを書き出す  VJPlayer --dice-panel-preview off|beats|attack|audiooff out.png
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            CardPreview.writeDicePanel(state: args[i + 1], path: args[i + 2])
            exit(0)
        }
        if let i = args.firstIndex(of: "--card-preview"), args.count > i + 2, let k = EffectKind(rawValue: args[i + 1]) {
            // 開発用：エフェクトの設定パネルを 1 枚の画像に書き出す（画面には出さない）
            //   VJPlayer --card-preview strobe out.png
            _ = NSApplication.shared
            NSApp.setActivationPolicy(.prohibited)
            CardPreview.write(kind: k, path: args[i + 2])
            exit(0)
        }
        if let i = args.firstIndex(of: "--selftest") {
            // 画面を出さずにエンジンだけ検証する
            let app = NSApplication.shared
            app.setActivationPolicy(.prohibited)
            Timer.scheduledTimer(withTimeInterval: 0, repeats: false) { _ in SelfTest.run(paths: Array(args[(i + 1)...])) }
            app.run()
        } else {
            VJPlayerApp.main()
        }
    }
}

struct VJPlayerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var engine = Engine.shared

    var body: some Scene {
        WindowGroup(AppInfo.name) {
            ContentView()
                .environmentObject(engine)
                // ファイルを開いても新しいウィンドウを作らず、今のウィンドウで開く
                .handlesExternalEvents(preferring: ["*"], allowing: ["*"])
        }
        .handlesExternalEvents(matching: ["*"])
        .defaultSize(width: 1440, height: 820)
        .windowResizability(.contentMinSize)
        Settings {
            SettingsView()
                .environmentObject(engine)
        }
        .commands {
            CommandGroup(after: .appInfo) {
                UpdateMenuItems()
            }
            CommandGroup(replacing: .newItem) {
                Button(L("新規プロジェクト")) { ProjectMenu.new() }
                    .keyboardShortcut("n", modifiers: .command)
                Button(L("プロジェクトを開く…")) { ProjectMenu.open() }
                    .keyboardShortcut("o", modifiers: .command)
                RecentProjectsMenu(engine: engine)
                Divider()
                Button(L("見つからない動画を探す…")) { ProjectMenu.findMissing() }
            }
            CommandGroup(replacing: .undoRedo) {
                UndoMenuItems(history: Engine.shared.undoHistory)
            }
            CommandGroup(replacing: .saveItem) {
                Button(L("保存")) { ProjectMenu.save() }
                    .keyboardShortcut("s", modifiers: .command)
                Button(L("別名で保存…")) { ProjectMenu.saveAs() }
                    .keyboardShortcut("s", modifiers: [.command, .shift])
                Button(L("素材をまとめて保存…")) { CollectMenu.run() }
            }
            // 使わない標準の項目（英語の「Toggle Sidebar」・空の「表示」の中身）は出さない
            CommandGroup(replacing: .sidebar) {}
            CommandGroup(replacing: .toolbar) {
                Button(L("全画面表示にする／戻す")) { NSApp.keyWindow?.toggleFullScreen(nil) }
                    .keyboardShortcut("f", modifiers: [.command, .control])
            }
            // 中身の無い「Halo VJヘルプ」は出さない（ヘルプのメニューは検索だけ）
            CommandGroup(replacing: .help) {}
            CommandMenu(L("レイアウト")) {
                LayoutMenu(layout: LayoutManager.shared)
            }
            CommandMenu(L("エフェクト")) {
                Button(L("エフェクト・ジェネレーターを探して追加…")) { EffectSearchPanel.shared.toggle() }
                    .keyboardShortcut("e", modifiers: .command)
            }
            CommandMenu(L("出力")) {
                Button(L("出力を閉じる／元に戻す")) { OutputController.shared.toggle() }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
                Button(L("ブラックアウト／解除")) { Engine.shared.toggleBlackout() }
                    .keyboardShortcut(.escape, modifiers: [])
                Button(L("全レイヤーを停止")) { Engine.shared.stopAll() }
                    .keyboardShortcut(.escape, modifiers: [.shift])
                Divider()
                Button(L("出力のマッピング…")) { OutputMapWindow.shared.show() }
                    .keyboardShortcut("m", modifiers: [.command, .shift])
                Button(L("照明（Art-Net / DMX）…")) { DMXWindow.shared.show() }
                Divider()
                Button(L("録画を始める／止める")) { Recorder.shared.toggle() }
                    .keyboardShortcut("r", modifiers: .command)
                Button(L("今の絵を静止画で保存")) { Engine.shared.takeSnapshot() }
                    .keyboardShortcut("p", modifiers: [.command, .shift])
                Button(L("今の絵をクリップにする")) { Engine.shared.takeSnapshot(asClip: true) }
            }
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var keyMonitor: Any?
    private var activity: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        // 音に反応させる：前に選んでいた音（アプリの音・入力デバイス）を聞き始める
        // 画面確認用：VJ_AUDIO_SOURCE=app|off で、設定を書き換えずに音の入力を決める
        if let v = ProcessInfo.processInfo.environment["VJ_AUDIO_SOURCE"], let src = AudioReactive.Source(rawValue: v) {
            AudioReactive.shared.forTests = true
            AudioReactive.shared.source = src
        } else {
            AudioReactive.shared.startIfNeeded()
        }
        // アップデートの確かめ用（ふだんは何もしない）
        _ = AppUpdater.startTestIfRequested()
        // ほかのアプリとのやりとり（Syphon・OSC）：前の設定で始める（画面確認用の別の起動では始めない）
        if ProcessInfo.processInfo.environment["VJ_STATE_PATH"] == nil {
            SyphonOutput.shared.startIfNeeded()
            OSCHub.shared.startIfNeeded()
            ControlHub.shared.startIfNeeded()
            BeatDetector.shared.startIfNeeded()
            ArtNetOutput.shared.startIfNeeded()
            NDIOutput.shared.startIfNeeded()
            AppUpdater.shared.startIfNeeded()
        }

        // 本番中にスリープ・App Nap で止まらないようにする
        activity = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiated, .idleDisplaySleepDisabled, .latencyCritical],
            reason: L("VJ 出力中"))

        // 画面確認用：VJ_AUTOPILOT_ON で起動時に自動操縦をオンにする
        if ProcessInfo.processInfo.environment["VJ_AUTOPILOT_ON"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { Engine.shared.setAutopilot(true) }
        }
        // 画面確認用：VJ_TRIGGER=番号,番号 で起動時にそのクリップを再生する
        if let v = ProcessInfo.processInfo.environment["VJ_TRIGGER"] {
            let list = v.split(separator: ",").compactMap { Int($0) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { list.forEach { Engine.shared.trigger($0) } }
        }
        // 画面確認用：VJ_OUTPUT=window で出力ウィンドウ（テスト用）を開く。VJ_FORMAT=幅x高さ[@fps][:fit|fill|stretch] で
        // 2.5 秒後に解像度を変える（開いたウィンドウと縦横比が違うときの見え方の確認）
        let env = ProcessInfo.processInfo.environment
        // 画面確認用：VJ_EFFECT_SEARCH=1 で ⌘E の「探して追加」の窓を開く
        if env["VJ_EFFECT_SEARCH"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { EffectSearchPanel.shared.show() }
        }
        if env["VJ_OUTPUT"] == "window" {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { OutputController.shared.target = .window }
        }
        if let v = env["VJ_FORMAT"] {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                var f = OutputFormat()
                let parts = v.split(separator: ":")
                let head = parts.first.map(String.init) ?? ""
                let sizeFps = head.split(separator: "@")
                let wh = sizeFps.first?.split(separator: "x").compactMap { Int($0) } ?? []
                if wh.count == 2 { f.width = wh[0]; f.height = wh[1] }
                if sizeFps.count > 1 { f.fps = Double(sizeFps[1]) ?? 0 }
                if parts.count > 1 { f.fit = ["fit": .fit, "fill": .fill, "stretch": .stretch][String(parts[1])] ?? .fit }
                Engine.shared.outputFormat = f
            }
        }
        // 画面確認用：VJ_RECORD=保存するファイル:秒 で、3 秒後（VJ_RECORD_DELAY=秒 で変えられる。育つジェネレーターを待つとき）から
        // その秒数だけ録画する（録画の設定は書き換えない）
        if let v = env["VJ_RECORD"], let i = v.lastIndex(of: ":"), let secs = Double(v[v.index(after: i)...]) {
            let url = URL(fileURLWithPath: String(v[..<i]))
            let delay = env["VJ_RECORD_DELAY"].flatMap(Double.init) ?? 3
            Recorder.shared.forTests = true
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let ok = Recorder.shared.start(to: url)
                FileHandle.standardError.write("RECORD start \(ok) \(Recorder.shared.lastError ?? "")\n".data(using: .utf8)!)
                DispatchQueue.main.asyncAfter(deadline: .now() + secs) {
                    let c = Recorder.shared.counts()
                    Recorder.shared.stop { u in
                        FileHandle.standardError.write("RECORD done \(u?.path ?? "nil") frames=\(c.frames) dropped=\(c.dropped)\n".data(using: .utf8)!)
                    }
                }
            }
        }
        // 画面確認用：VJ_OUTPUT_MAP=ひな形の数 で、出力のマッピングの窓を開く（その数の横並びを入れて）
        if let v = env["VJ_OUTPUT_MAP"], let n = Int(v) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                Engine.shared.outputMap.slices = OutputMap.preset(count: n, overlap: 0.15)
                Engine.shared.outputMap.enabled = true
                OutputMapWindow.shared.show()
            }
        }
        // 画面確認用：VJ_PRINT_MENUS=1 で、メニューバーの項目の名前を書き出す（日本語になっているかの確認）
        if ProcessInfo.processInfo.environment["VJ_PRINT_MENUS"] != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                for m in NSApp.mainMenu?.items ?? [] {
                    let sub = (m.submenu?.items ?? []).filter { !$0.isSeparatorItem && !$0.isHidden && !$0.isAlternate }.map(\.title)
                    FileHandle.standardError.write("MENU \(m.title): \(sub.joined(separator: " | "))\n".data(using: .utf8)!)
                }
            }
        }
        // 画面確認用：VJ_MULTI_SELECT=番号,番号 で起動時にそのクリップを複数選択しておく
        if let v = ProcessInfo.processInfo.environment["VJ_MULTI_SELECT"] {
            let list = v.split(separator: ",").compactMap { Int($0) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { list.forEach { Engine.shared.toggleMultiSelect($0) } }
        }
        // 画面確認用：VJ_DOCK_DRAG=パネル名,x,y（grid,400,300 など）で、自由レイアウトのタブをそこまでドラッグ中の見た目にしておく
        if let v = ProcessInfo.processInfo.environment["VJ_DOCK_DRAG"] {
            let parts = v.split(separator: ",").map(String.init)
            if let p = parts.first.flatMap(DockPanel.init(rawValue:)) {
                let n = parts.dropFirst().compactMap(Double.init)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    DockDragState.shared.preview(p, at: CGPoint(x: n.first ?? 400, y: n.count > 1 ? n[1] : 300), insideWindow: true)
                }
            }
        }
        // 画面確認用：VJ_HOLD_PAD=番号（1 から）で起動時にそのパッドを押したままにしておく
        if let v = ProcessInfo.processInfo.environment["VJ_HOLD_PAD"], let n = Int(v) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                let ps = Engine.shared.pads
                if ps.indices.contains(n - 1) { Engine.shared.padDown(ps[n - 1].id) }
            }
        }
        // 画面確認用：VJ_EDIT_SCENE=番号（1 から）で起動時にそのシーンを編集中にしておく
        if let v = ProcessInfo.processInfo.environment["VJ_EDIT_SCENE"], let n = Int(v) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                let sc = Engine.shared.scenes
                if sc.indices.contains(n - 1) { Engine.shared.editScene(sc[n - 1].id) }
            }
        }
        // 画面確認用：VJ_KIND_PREVIEW=種類 で、カーソルを合わせたときの見本の窓を出しておく（アプリが前に無くても消さない）
        if let v = ProcessInfo.processInfo.environment["VJ_KIND_PREVIEW"], let k = EffectKind(rawValue: v) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                KindPreviewPanel.shared.keepWhenInactive = true
                KindPreviewPanel.shared.hover(k)
            }
        }
        // 画面確認用：VJ_SELECT_CLIP=番号 で起動時にそのクリップを選んでおく
        if let v = ProcessInfo.processInfo.environment["VJ_SELECT_CLIP"], let i = Int(v) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                Engine.shared.selectClip(i)
                // VJ_EDIT_POLY=1 なら、そのクリップの「自由な形のマスク」を開いて点の編集を始める
                if ProcessInfo.processInfo.environment["VJ_EDIT_POLY"] != nil,
                   let e = Engine.shared.slots[i]?.effects.first(where: { $0.kind == .polyMask }) {
                    EffectUIState.shared.expanded.insert(e.id)
                    EffectUIState.shared.editingPoly = e.id
                }
            }
        }

        // 前回別ウィンドウにしていたパネルを開く（メインのウィンドウができてから）
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { LayoutManager.shared.syncWindows() }

        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp]) { event in
            Self.handleKey(event) ? nil : event
        }
        // アプリから離れるとキーを離したのが届かないので、FX パッドは全部離す
        NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification, object: nil,
                                               queue: .main) { _ in Engine.shared.releaseAllPads() }
    }

    /// Finder でプロジェクトファイルをダブルクリック／アイコンにドロップしたとき
    func application(_ application: NSApplication, open urls: [URL]) {
        guard let url = urls.first(where: { ["halovj", "vjproj"].contains($0.pathExtension.lowercased()) }) else { return }
        // 起動直後でも画面ができてから開く
        DispatchQueue.main.async { ProjectMenu.open(url) }
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // プロジェクトを開いていて未保存の変更があれば聞く（今の状態は自動保存にも残る）
        if Engine.shared.projectURL != nil && Engine.shared.isDirty {
            return ProjectMenu.confirmDiscard(L("終了する")) ? .terminateNow : .terminateCancel
        }
        return .terminateNow
    }

    func applicationWillTerminate(_ notification: Notification) {
        Engine.shared.saveNow()
        if AppRelaunch.requested { AppRelaunch.openAfterExit() }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    /// 今キーを受けている窓が、ポップオーバー・シート・確認ダイアログ（モーダル）か
    private static var isTransientKeyWindow: Bool {
        if NSApp.modalWindow != nil { return true }
        guard let w = NSApp.keyWindow else { return false }
        return w.sheetParent != nil || w.className.contains("Popover")
    }

    /// Esc でブラックアウト切り替え、⇧Esc で全レイヤー停止。
    /// （クリップのキー割り当ては、あとで手動で決められるようにする予定。今は割り当てなし）
    private static func handleKey(_ event: NSEvent) -> Bool {
        // FX パッド：キーを離したら（修飾キーに関係なく）離す
        if event.type == .keyUp {
            if ControlHub.shared.key(event, down: false) { return true }
            return Engine.shared.padKeyUp(event.keyCode)
        }
        let mods = event.modifierFlags.intersection([.command, .control, .option])
        guard mods.isEmpty else { return false }
        let shift = event.modifierFlags.contains(.shift)
        // テキスト入力中は横取りしない
        if NSApp.keyWindow?.firstResponder is NSTextView { return false }
        // 出力のマッピングの舞台：矢印・Delete はそこで使う（クリップの削除・キーの割り当てに回さない）
        if [51, 117, 123, 124, 125, 126].contains(event.keyCode), NSApp.keyWindow?.firstResponder is MapStageNSView { return false }
        // キーの割り当て（覚えている途中は、どのキーも覚える）
        if ControlHub.shared.key(event, down: true) { return true }
        // ポップオーバー・シート・確認ダイアログの中では横取りしない（Esc で閉じる・スペースで押す、など そちらで使う）
        if Self.isTransientKeyWindow { return false }

        if event.keyCode == 53 { // Esc
            if event.isARepeat { return true }
            if shift { Engine.shared.stopAll() } else { Engine.shared.toggleBlackout() }
            return true
        }
        // スペース：キューの GO、⇧スペース：1 つ戻る（キューがあるときだけ）
        if event.keyCode == 49 && !Engine.shared.cues.isEmpty {
            if !event.isARepeat { if shift { Engine.shared.backCue() } else { Engine.shared.goCue() } }
            return true
        }
        // Delete：⇧クリックで選んだクリップをまとめて削除
        if (event.keyCode == 51 || event.keyCode == 117) && !Engine.shared.multiSelection.isEmpty {
            if !event.isARepeat { SelectionMenu.delete(Engine.shared) }
            return true
        }
        // FX パッド：押している間だけ（押しっぱなしの繰り返しは無視）
        if Engine.padKeyCodes.contains(where: { $0.1 == event.keyCode }) {
            if event.isARepeat { return Engine.shared.pads.contains { p in p.key != nil && Engine.padKeyCodes.first { $0.0 == p.key }?.1 == event.keyCode } }
            return Engine.shared.padKeyDown(event.keyCode)
        }
        return false
    }
}

/// 開発用：エフェクトの設定パネルを画像にする
enum CardPreview {
    struct Host: View {
        static let cardWidth = ProcessInfo.processInfo.environment["VJ_CARD_WIDTH"].flatMap(Double.init).map { CGFloat($0) } ?? UI.paramsWidth
        @State var effect: Effect
        @State var blend = BlendMode.normal
        @State var other = Effect(kind: .mirror)
        @State var anim: ParamAnim = { var a = ParamAnim(range: 0...1); a.mode = .beat; return a }()
        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                EffectCard(effect: $other, isFirst: true, isLast: false, move: { _ in }, remove: {})
                if effect.kind.isGenerator {
                    // クリップのジェネレーターと同じ形（見出しが無く、説明文の行に 元に戻す・サイコロ・プリセット）
                    EffectCard(effect: $effect, isFirst: true, isLast: true, move: { _ in }, remove: {},
                               isBlendSettings: true, showsCardButtons: true)
                } else {
                    EffectCard(effect: $effect, isFirst: false, isLast: true, move: { _ in }, remove: {})
                        .onAppear { EffectUIState.shared.expanded.insert(effect.id) }
                }
                ParamColumns {
                    BlendChoice(blend: $blend)
                        .frame(width: min(UI.paramColumnWidth, Self.cardWidth))
                    AnimEditor(anim: $anim, defaultRange: 0...1, format: EffectParam.percent, range: 0...1, perPoint: 0.003)
                        .frame(width: min(UI.paramColumnWidth, Self.cardWidth))
                }
            }
                // VJ_CARD_WIDTH で細い幅のときの見た目も確かめられる
                .environment(\.paramsWidth, Self.cardWidth)
                .frame(width: Self.cardWidth + 20)
                .padding(12)
                .background(Color(white: 0.16))
                .environment(\.colorScheme, .dark)
                .environmentObject(Engine.shared)
        }
    }

    static func writePanel(width: Double, path: String) {
        // VJ_INSPECTOR_TAB=composition|layer|clip でタブを選ぶ。VJ_PANEL_HEIGHT を付けると設定部分だけをその高さで
        let env = ProcessInfo.processInfo.environment
        if let t = env["VJ_INSPECTOR_TAB"].flatMap(Engine.InspectorTab.init(rawValue:)) { Engine.shared.inspectorTab = t }
        let height = env["VJ_PANEL_HEIGHT"].flatMap(Double.init) ?? 420
        let root = Group {
            if env["VJ_PANEL_HEIGHT"] != nil { ParameterPanel(part: .settings) } else { ParameterPanel(previewHeight: 300) }
        }
            .frame(width: width, height: height)
            .background(Color(white: 0.12))
            .environment(\.colorScheme, .dark)
            .environmentObject(Engine.shared)
        snapshot(NSHostingView(rootView: root), size: NSSize(width: width, height: height), path: path)
    }

    /// prepare：1 回描いて形が決まったあとに呼ぶ（ドラッグの途中にするなど）
    private static func snapshot(_ view: NSView, size: NSSize, path: String, prepare: (() -> Void)? = nil) {
        let win = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: size.width, height: size.height),
                           styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        view.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.4))
        if let prepare {
            prepare()
            view.layoutSubtreeIfNeeded()
            RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        }
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }

    /// 開発用：好きな画面を 1 枚の画像に（暗い見た目）
    static func writeView(_ v: AnyView, path: String) {
        let view = NSHostingView(rootView: v.background(Color(white: 0.16)).environment(\.colorScheme, .dark))
        let size = view.fittingSize
        let win = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: size.width, height: size.height),
                           styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        view.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }

    /// 開発用：ポン出しの見本のキューを並べた、保存しない別のエンジン（ライブイベントの例。2 番目のキューを出しているところ）
    static func demoCueEngine() -> Engine {
        let engine = Engine(persistent: false)
        // 書き出しの間に、自動の発火で見本が動かないように
        engine.showTimerEnabled = false
        func thumb(_ g: Effect) -> Data? {
            GeneratorThumbnail.image(g)?.tiffRepresentation.flatMap { NSBitmapImageRep(data: $0)?.representation(using: .png, properties: [:]) }
        }
        // クリップ：（段, 列, ジェネレーター, 名前）
        func clip(_ layer: Int, _ col: Int, _ g: Effect, _ title: String) -> Int {
            let i = engine.slotIndex(deck: 0, layer: layer, column: col)
            let s = ClipSlot(generator: g)
            s.title = title
            engine.setSlot(i, s)
            return i
        }
        var cd = Effect(kind: .clock)
        cd.values[15] = 19
        cd.values[21] = 1   // 0 になったら次のキューへ
        let loop = clip(0, 0, Effect(kind: .aurora), "開場ループ")
        let count = clip(1, 0, cd, "開演までのカウントダウン")
        let open = clip(0, 1, Effect(kind: .synthwave), "オープニング映像")
        let ending = clip(0, 2, Effect(kind: .nebula), "エンディング映像")
        func scene(_ name: String, _ g: Effect, fade: Double) -> UUID {
            var sc = engine.captureScene(name: name, fade: fade)
            sc.thumbnail = thumb(g)
            engine.scenes.append(sc)
            return sc.id
        }
        var logo = Effect(kind: .text); logo.text = "HALO"
        let band1 = scene("1 組目", Effect(kind: .tunnel), fade: 1)
        let change = scene("転換（ロゴ＋タイマー 10 分）", logo, fade: 2)
        let band2 = scene("2 組目", Effect(kind: .bokeh), fade: 1)
        func clipCue(_ i: Int, fade: Double?, end: EndAction?, keep: Bool = false, note: String) -> Cue {
            var c = Cue(kind: .clip(deck: engine.decks[0].id, layer: engine.layerOf(i), column: engine.columnOf(i)), fade: fade, note: note)
            c.clipID = engine.slots[i]?.id
            c.endAction = end
            c.keepOthers = keep ? true : nil
            return c
        }
        engine.cues = [
            clipCue(loop, fade: 2, end: .loop, note: "開場から"),
            clipCue(count, fade: 1, end: nil, keep: true, note: "開演 5 分前・19:00 まで"),
            clipCue(open, fade: 0, end: .blackout, note: "MC の「それではどうぞ」で"),
            Cue(kind: .scene(band1), note: "ここからは VJ"),
            Cue(kind: .scene(change), fade: 2, note: "1 組目の最後の曲が終わったら"),
            Cue(kind: .scene(band2), note: "暗転のあと"),
            clipCue(ending, fade: 2, end: .hold, note: "アンコールのあと"),
            Cue(kind: .stopAll, fade: 3, note: "終演"),
        ]
        // 自動で進める：開場は 18:30 に、オープニングは開演の時刻（見本では今から 12 分半後）に出す。
        // カウントダウンは 0 で次へ（上の時計）。転換は 3 秒後に次へ、エンディングは 30 秒後に終演へ
        engine.cues[0].at = TimeOfDay(h: 18, m: 30, s: 0)
        engine.cues[1].follow = Cue.Follow(after: 15)
        engine.cues[2].at = TimeOfDay(Date().addingTimeInterval(750))
        engine.cues[4].follow = Cue.Follow(after: 3)
        engine.cues[6].follow = Cue.Follow(after: 30)
        engine.currentCue = 1
        // 「今」の自動送りの残り（見本：あと 12 秒）
        engine.cueFollow = CueFollowPending(cueID: engine.cues[1].id, fireAt: CACurrentMediaTime() + 12, clipID: nil, endCount: 0)
        return engine
    }

    /// 開発用：「キュー」パネルを、見本のキューで画像に（保存しない別のエンジンで）
    static func writeCues(width: Double, height: Double, path: String, options: Set<String> = []) {
        let engine = demoCueEngine()
        if options.contains("rehearsal") { engine.setShowClockOffset(3 * 3600 + 12 * 60 + 5) }
        if options.contains("follower") { engine.cueFollower = true }
        if options.contains("off") { engine.cueAutoEnabled = false }
        if options.contains("loop") {
            // ループ：2 組目は 15 秒後に 1 組目へ戻る（今は 2 組目。次は 1 組目）
            engine.cues[5].follow = Cue.Follow(after: 15, jumpTo: engine.cues[3].id)
            engine.currentCue = 5
            engine.cueFollow = CueFollowPending(cueID: engine.cues[5].id, fireAt: CACurrentMediaTime() + 9, clipID: nil, endCount: 0)
        }
        let root = CuePanel()
            .padding(10)
            .frame(width: width, height: height, alignment: .top)
            .background(UI.panelBackground)
            .background(Color(white: 0.11))
            .environment(\.colorScheme, .dark)
            .environmentObject(engine)
        let view = NSHostingView(rootView: root)
        view.appearance = NSAppearance(named: .darkAqua)
        snapshot(view, size: NSSize(width: width, height: height), path: path)
    }

    /// 開発用：決まった並べ方（ワークスペース）を、本物のパネルで画像に（見本のキューを入れた別のエンジン。利用者の設定には触らない）
    static func writeWorkspace(_ tree: DockNode, width: Double, height: Double, placeholders: Bool, path: String) {
        let engine = demoCueEngine()
        // パネルの見せ方の設定は、使い捨ての置き場に（利用者の設定に書かない）
        let store = UserDefaults(suiteName: "halovj.devpreview")!
        let root = DockRootView(previewTree: tree, drag: DockDragState.preview(tree: tree), placeholders: placeholders)
            .frame(width: width, height: height)
            .background(Color(white: 0.08))
            .environment(\.colorScheme, .dark)
            .defaultAppStorage(store)
            .environmentObject(engine)
        let view = NSHostingView(rootView: root)
        view.appearance = NSAppearance(named: .darkAqua)
        snapshot(view, size: NSSize(width: width, height: height), path: path)
        store.removePersistentDomain(forName: "halovj.devpreview")
    }

    /// 開発用：区画のタブとシーンの一覧を画像に（保存しない別のエンジン・使い捨ての設定で）
    static func writeDockTabs(list: Bool, dragDX: Double?, path: String) {
        let engine = Engine(persistent: false)
        let colors: [(String, NSColor)] = [("Intro", .systemPurple), ("Drop", .systemRed), ("Breakdown", .systemBlue),
                                           ("Build up", .systemOrange), ("Outro", .systemTeal), ("Strobe", .white)]
        for (k, (name, c)) in colors.enumerated() {
            var sc = engine.captureScene(name: name, fade: [0, 1, 2, 0.5, 4, 0][k])
            let img = NSImage(size: NSSize(width: 192, height: 108), flipped: false) { r in
                NSGradient(starting: c, ending: .black)?.draw(in: r, angle: Double(k * 50))
                return true
            }
            if let t = img.tiffRepresentation, let rep = NSBitmapImageRep(data: t) { sc.thumbnail = rep.representation(using: .png, properties: [:]) }
            engine.scenes.append(sc)
        }
        engine.activeSceneID = engine.scenes[1].id
        let store = UserDefaults(suiteName: "halovj.devpreview")!
        store.set(list, forKey: "sceneListMode")
        store.set(3, forKey: "sceneColumns")
        // 決まった木で描く（利用者のレイアウトには触らない）
        let tree = DockNode.tabs(id: UUID(), panels: [.live, .scenes, .cues, .effects], selected: 1)
        let drag = DockDragState.preview(tree: tree)
        let root = DockRootView(previewTree: tree, drag: drag, placeholders: false)
            .frame(width: 476, height: 436)
            .background(Color(white: 0.08))
            .environment(\.colorScheme, .dark)
            .defaultAppStorage(store)
            .environmentObject(engine)
        snapshot(NSHostingView(rootView: root), size: NSSize(width: 476, height: 436), path: path) {
            // 並べ替えの途中：「シーン」のタブを横に dragDX だけ動かしたところ
            guard let dx = dragDX, let id = tree.tabsID(containing: .scenes),
                  let f = drag.geometry.areas[id]?.tabs[.scenes] else { return }
            drag.preview(.scenes, at: CGPoint(x: f.midX + dx, y: f.midY), insideWindow: true)
        }
        store.removePersistentDomain(forName: "halovj.devpreview")
    }

    /// 開発用：自由レイアウトでパネルをドラッグしている途中を画像に（決まった木。パネルの中身は名前だけ）
    static func writeDockDrag(panel: DockPanel, at point: CGPoint, path: String) {
        let size = NSSize(width: 1200, height: 760)
        let tree = DockNode.clubVJ
        let drag = DockDragState.preview(tree: tree)
        let root = DockRootView(previewTree: tree, drag: drag, placeholders: true)
            .frame(width: size.width, height: size.height)
            .background(Color(white: 0.08))
            .environment(\.colorScheme, .dark)
            .environmentObject(Engine(persistent: false))
        let inside = CGRect(origin: .zero, size: size).contains(point)
        snapshot(NSHostingView(rootView: root), size: size, path: path) {
            drag.preview(panel, at: point, insideWindow: inside)
        }
        print("dock-drag-preview: \(panel.rawValue) at \(point) → \(drag.reordering ? "並べ替え" : drag.target.map { "\($0)" } ?? "置けない")")
    }

    /// 開発用：「エフェクト」「ジェネレーター」パネルを画像に（保存しない別のエンジンで）
    static func writeBrowser(generators: Bool, width: Double, height: Double, path: String) {
        let root = EffectBrowser(generators: generators)
            .padding(10)
            .frame(width: width, height: height, alignment: .top)
            .background(Color(white: 0.12))
            .environment(\.colorScheme, .dark)
            .environmentObject(Engine(persistent: false))
        snapshot(NSHostingView(rootView: root), size: NSSize(width: width, height: height), path: path)
    }

    /// 開発用：エフェクトを探す窓を画像に（query で絞り込んだところ。gen = ジェネレーターも）
    static func writePicker(query: String, generators: Bool, path: String) {
        // 見本の絵を先に描いておく（描画ループは動いていないので、ここで進める）
        let fav = EffectFavorites.shared
        if let k = EffectPicker.results(query, includeGenerators: generators, favorites: fav.favorites, recents: fav.recents).first {
            KindPreview.shared.adoptForSheet(k, KindPreview.shared.renderForSheet(k, secs: 2))
        }
        let root = EffectPickerPreview(query: query, generators: generators)
            .background(Color(white: 0.16))
            .environment(\.colorScheme, .dark)
        let view = NSHostingView(rootView: root)
        let size = view.fittingSize
        let win = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: size.width, height: size.height),
                           styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        view.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }

    static func write(kind: EffectKind, path: String) {
        var e = Effect(kind: kind)
        // 動かす値があれば 1 つ目を BPM で動かしておく（動きの設定の見た目も確かめる）
        if let i = kind.params.firstIndex(where: { $0.animatable }) {
            var a = e.anim(i); a.mode = .beat; e.setAnim(i, a)
        }
        // VJ_CARD_AUTODICE=1：サイコロを自動で振っている所（4 拍ごと・少しだけ）。上の見本のカードも
        var other = Effect(kind: .mirror)
        if ProcessInfo.processInfo.environment["VJ_CARD_AUTODICE"] == "1" {
            e.autoDice = AutoDice(mode: .beats, every: 4, slight: true)
            other.autoDice = AutoDice(mode: .attack)
        }
        let view = NSHostingView(rootView: Host(effect: e, other: other))
        let size = view.fittingSize
        let win = NSWindow(contentRect: NSRect(x: -10000, y: -10000, width: size.width, height: size.height),
                           styleMask: [.borderless], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.contentView = view
        view.frame = NSRect(origin: .zero, size: size)
        view.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.3))
        guard let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        view.cacheDisplay(in: view.bounds, to: rep)
        try? rep.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
    }
}
