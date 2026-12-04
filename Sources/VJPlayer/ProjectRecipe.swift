import AppKit
import Metal
import QuartzCore

// 開発用：短いレシピ（JSON）からプロジェクトファイル（.halovj）を組み立てる（docs/project-recipe.md）
//
//   VJPlayer --build-project レシピ.json 出力.halovj [絵の出力フォルダ]
//   VJPlayer --kind-params 種類（sphereDots など。all で全部）
//
// 保存しない別のエンジンに、アプリの本物の操作（レイヤー・列を足す・クリップを置く・再生する・シーンを記録する）で
// 組み立ててから保存する。JSON を直接書かないので、クリップとシーンの目印の対応が崩れない。
// 保存したファイルは、もう一度別のエンジンで開いて中身を確かめる。

/// レシピの誤り（どこが悪いか）。まとめて出す
struct RecipeError: Error {
    var messages: [String]
    /// 誤りの前までに出た警告
    var warnings: [String] = []
}

/// レシピから組み立てた結果
struct RecipeBuild {
    let engine: Engine
    /// 警告（値を範囲に収めた、など）
    var warnings: [String] = []
    /// クリップの名前（レシピの id）→ スロット番号
    var clipIndex: [String: Int] = [:]
    /// 期待する中身：スロット番号 → （ジェネレーターの種類, エフェクトの種類）
    var expected: [Int: (EffectKind, [EffectKind])] = [:]
}

enum ProjectRecipe {
    // MARK: - 値の名前・選択肢の読み取り

    /// 値の名前が合うか（画面に出る名前。英語の Mac でも日本語の名前で書ける）
    private static func labelMatches(_ label: String, _ name: String) -> Bool {
        let n = name.trimmingCharacters(in: .whitespaces)
        return label == n || L(LocalizedKey(stringLiteral: n)) == label
    }

    /// 種類の値を名前で探す
    static func paramIndex(_ kind: EffectKind, _ name: String) -> Int? {
        kind.params.firstIndex { labelMatches($0.label, name) }
    }

    /// 1 つの値を読む（数・オン/オフ・選択肢の文字か番号）。範囲の外は収めて警告
    private static func readValue(_ raw: Any, param p: EffectParam, at place: String,
                                  errors: inout [String], warnings: inout [String]) -> Double? {
        var v: Double
        if let b = raw as? Bool, (raw as? NSNumber).map({ CFGetTypeID($0) == CFBooleanGetTypeID() }) ?? false {
            v = b ? 1 : 0
        } else if let n = raw as? NSNumber {
            v = n.doubleValue
        } else if let s = raw as? String {
            if let choices = p.choices, let i = choices.firstIndex(where: { labelMatches($0, s) }) {
                v = Double(i)
            } else if let d = Double(s) {
                v = d
            } else if p.isToggle, ["オン", "on", "true"].contains(s.lowercased()) {
                v = 1
            } else if p.isToggle, ["オフ", "off", "false"].contains(s.lowercased()) {
                v = 0
            } else {
                let opts = p.choices.map { "（選択肢：" + $0.enumerated().map { "\($0.offset) \($0.element)" }.joined(separator: " / ") + "）" } ?? ""
                errors.append("\(place)：「\(s)」は読めない値です" + opts)
                return nil
            }
        } else {
            errors.append("\(place)：値は数か文字で書いてください")
            return nil
        }
        if let choices = p.choices, (v.rounded() != v || v < 0 || Int(v) >= choices.count) {
            errors.append("\(place)：選択肢の番号 \(v) はありません（0〜\(choices.count - 1)）")
            return nil
        }
        let lo = p.range.lowerBound, hi = p.range.upperBound
        if v < lo || v > hi {
            let c = min(max(v, lo), hi)
            warnings.append("\(place)：\(v) は範囲（\(lo)〜\(hi)）の外なので \(c) にしました")
            v = c
        }
        if p.step > 0 {
            let r = (v / p.step).rounded() * p.step
            if r != v { warnings.append("\(place)：\(v) は刻み \(p.step) なので \(r) にしました") }
            v = r
        }
        return v
    }

    /// 色（#RRGGBB）
    private static func readColor(_ raw: Any, at place: String, errors: inout [String]) -> RGB? {
        guard let s = raw as? String, let c = RGB(hex: s) else {
            errors.append("\(place)：色は \"#RRGGBB\" で書いてください")
            return nil
        }
        return c
    }

    /// パレット（決まったパレットの名前か、色の並び）
    private static func readPalette(_ raw: Any, at place: String, errors: inout [String]) -> [RGB]? {
        if let s = raw as? String {
            if let p = PalettePreset.all.first(where: { labelMatches($0.name, s) }) { return p.colors }
            errors.append("\(place)：パレット「\(s)」はありません（" + PalettePreset.all.map(\.name).joined(separator: " / ") + "、または色の並び）")
            return nil
        }
        if let a = raw as? [Any], !a.isEmpty {
            let cs = a.enumerated().compactMap { readColor($0.element, at: "\(place)[\($0.offset)]", errors: &errors) }
            guard cs.count == a.count else { return nil }
            if cs.count > Effect.maxPalette {
                errors.append("\(place)：パレットの色は \(Effect.maxPalette) 色まで")
                return nil
            }
            return cs
        }
        errors.append("\(place)：パレットは名前か色の並び（[\"#FF0000\", …]）で書いてください")
        return nil
    }

    /// 値・色・パレットなどを Effect に入れる（ジェネレーターとエフェクトで共通）
    private static func fill(_ e: inout Effect, from d: [String: Any], at place: String,
                             errors: inout [String], warnings: inout [String]) {
        if let ps = d["params"] {
            guard let ps = ps as? [String: Any] else {
                errors.append("\(place).params：{ \"値の名前\": 値 } の形で書いてください")
                return
            }
            for (name, raw) in ps.sorted(by: { $0.key < $1.key }) {
                guard let i = paramIndex(e.kind, name) else {
                    errors.append("\(place)：\(e.kind.rawValue)（\(e.kind.label)）に「\(name)」という値はありません（"
                                  + e.kind.params.map(\.label).joined(separator: " / ") + "）")
                    continue
                }
                if let v = readValue(raw, param: e.kind.params[i], at: "\(place)「\(name)」", errors: &errors, warnings: &warnings) {
                    e.values[i] = v
                }
            }
        }
        if let c = d["color"], let rgb = readColor(c, at: "\(place).color", errors: &errors) { e.color = rgb }
        if let p = d["palette"], let pal = readPalette(p, at: "\(place).palette", errors: &errors) { e.palette = pal }
        if let t = d["text"] {
            if let s = t as? String { e.text = s } else { errors.append("\(place).text：文字で書いてください") }
        }
        if let m = d["mix"] {
            if let n = (m as? NSNumber)?.doubleValue {
                if !e.hasMix { warnings.append("\(place).mix：\(e.kind.rawValue) には不透明度がありません（使いません）") }
                if n < 0 || n > 1 { warnings.append("\(place).mix：\(n) は 0〜1 に収めました") }
                e.mix = min(max(n, 0), 1)
            } else { errors.append("\(place).mix：数で書いてください") }
        }
        if let en = d["enabled"] {
            if let b = en as? Bool { e.enabled = b } else { errors.append("\(place).enabled：true / false で書いてください") }
        }
        if let q = d["quality"] {
            if let n = (q as? NSNumber)?.intValue, (0...2).contains(n), e.hasQuality { e.quality = n }
            else { errors.append("\(place).quality：ジェネレーターの画質は 0（高）・1（中）・2（低）") }
        }
    }

    /// エフェクトの並び（[{ "kind": …, "params": … }]）
    private static func readEffects(_ raw: Any, at place: String, errors: inout [String], warnings: inout [String]) -> [Effect] {
        guard let a = raw as? [Any] else {
            errors.append("\(place)：エフェクトは [ { \"kind\": …, \"params\": { … } } ] の形で書いてください")
            return []
        }
        var out: [Effect] = []
        for (n, item) in a.enumerated() {
            let pl = "\(place)[\(n + 1)]"
            guard let d = item as? [String: Any], let ks = d["kind"] as? String else {
                errors.append("\(pl)：\"kind\"（種類）がありません")
                continue
            }
            guard let k = EffectKind(rawValue: ks) else {
                errors.append("\(pl)：種類「\(ks)」はありません（--kind-params all で一覧）")
                continue
            }
            if k.isGenerator || k.isBlend {
                errors.append("\(pl)：\(ks) はエフェクトではありません（ジェネレーターはクリップの \"generator\" に）")
                continue
            }
            var e = Effect(kind: k)
            fill(&e, from: d, at: "\(pl) \(ks)", errors: &errors, warnings: &warnings)
            out.append(e)
        }
        return out
    }

    /// レイヤーの番号（"1" = L1 = いちばん上の段・いちばん手前）
    private static func layerNumber(_ raw: Any, count: Int, at place: String, errors: inout [String]) -> Int? {
        let n: Int? = (raw as? NSNumber)?.intValue ?? (raw as? String).flatMap { Int($0.replacingOccurrences(of: "L", with: "")) }
        guard let n, n >= 1, n <= count else {
            errors.append("\(place)：レイヤーの番号 \(raw) は範囲の外です（1〜\(count)）")
            return nil
        }
        return n - 1
    }

    /// 重ね方（名前か番号）
    private static func readBlend(_ raw: Any, at place: String, errors: inout [String]) -> BlendMode? {
        if let n = (raw as? NSNumber)?.intValue, let b = BlendMode(rawValue: n) { return b }
        if let s = raw as? String, let b = BlendMode.allCases.first(where: { labelMatches($0.label, s) || labelMatches($0.shortLabel, s) }) {
            return b
        }
        errors.append("\(place)：重ね方「\(raw)」はありません（" + BlendMode.allCases.map(\.label).joined(separator: " / ") + "）")
        return nil
    }

    // MARK: - 組み立て

    /// レシピ（JSON を読んだもの）からエンジンを組み立てる。誤りがあれば RecipeError
    static func build(_ json: Any) throws -> RecipeBuild {
        var errors: [String] = [], warnings: [String] = []
        guard let root = json as? [String: Any] else { throw RecipeError(messages: ["レシピの一番外は { … } にしてください"]) }
        let known: Set<String> = ["layers", "columns", "bpm", "clips", "layerEffects", "layerBlend", "scenes", "cues", "comment", "name"]
        for k in root.keys where !known.contains(k) { warnings.append("「\(k)」は使いません（知らない項目）") }

        let engine = Engine(persistent: false)
        // 書き出しの間に、時計の自動の発火で中身が動かないように
        engine.showTimerEnabled = false
        var result = RecipeBuild(engine: engine)

        // レイヤーの数
        var layerCount = Engine.defaultLayers
        if let l = root["layers"] {
            if let n = (l as? NSNumber)?.intValue, n >= 1, n <= Engine.maxLayers { layerCount = n }
            else { errors.append("layers：レイヤーの数は 1〜\(Engine.maxLayers)") }
        }
        while engine.layers.count < layerCount { engine.insertLayer(at: engine.layers.count) }
        while engine.layers.count > layerCount { engine.removeLayer(engine.layers.count - 1) }

        if let b = root["bpm"] {
            if let n = (b as? NSNumber)?.doubleValue, n >= 20, n <= 300 { engine.bpm = n }
            else { errors.append("bpm：20〜300 の数で書いてください") }
        }

        // クリップ
        let clips = root["clips"] as? [Any] ?? []
        if root["clips"] != nil && !(root["clips"] is [Any]) { errors.append("clips：[ … ] の形で書いてください") }
        // 先に列の数を決める（足りなければ右に足す）
        let maxCol = clips.compactMap { (($0 as? [String: Any])?["column"] as? NSNumber)?.intValue }.max() ?? 1
        if let c = root["columns"] {
            if let n = (c as? NSNumber)?.intValue, n >= 1, n <= Engine.maxColumns {
                while engine.columns < n { engine.insertColumn(at: engine.columns) }
            } else { errors.append("columns：列の数は 1〜\(Engine.maxColumns)") }
        }
        if maxCol > Engine.maxColumns { errors.append("clips：列は \(Engine.maxColumns) まで") }
        while engine.columns < min(maxCol, Engine.maxColumns) { engine.insertColumn(at: engine.columns) }

        var used: [Int: String] = [:]
        for (n, item) in clips.enumerated() {
            guard let d = item as? [String: Any] else { errors.append("clips[\(n + 1)]：{ … } の形で書いてください"); continue }
            let id = (d["id"] as? String) ?? ""
            let pl = "clips[\(n + 1)]" + (id.isEmpty ? "" : "（\(id)）")
            if id.isEmpty { errors.append("\(pl)：\"id\"（シーンから呼ぶ名前）がありません"); continue }
            if result.clipIndex[id] != nil || used.values.contains(id) { errors.append("\(pl)：id「\(id)」が 2 つあります"); continue }
            guard let lraw = d["layer"], let r = layerNumber(lraw, count: layerCount, at: "\(pl).layer", errors: &errors) else {
                if d["layer"] == nil { errors.append("\(pl)：\"layer\" がありません") }
                continue
            }
            let col = (d["column"] as? NSNumber)?.intValue ?? 1
            guard col >= 1, col <= engine.columns else { errors.append("\(pl).column：列の番号 \(col) は範囲の外です（1〜\(Engine.maxColumns)）"); continue }
            let index = engine.slotIndex(deck: 0, layer: r, column: col - 1)
            if let other = used[index] { errors.append("\(pl)：L\(r + 1) の \(col) 列目には「\(other)」が入っています"); continue }
            guard let gs = d["generator"] as? String else { errors.append("\(pl)：\"generator\"（ジェネレーターの種類）がありません"); continue }
            guard let gk = EffectKind(rawValue: gs) else { errors.append("\(pl)：種類「\(gs)」はありません（--kind-params all で一覧）"); continue }
            guard gk.isGenerator else { errors.append("\(pl)：\(gs) はジェネレーターではありません（エフェクトは \"effects\" に）"); continue }
            var g = Effect(kind: gk)
            fill(&g, from: d, at: "\(pl) \(gs)", errors: &errors, warnings: &warnings)
            let fx = d["effects"].map { readEffects($0, at: "\(pl).effects", errors: &errors, warnings: &warnings) } ?? []
            let slot = ClipSlot(generator: g)
            if let name = d["name"] as? String { slot.title = name }
            slot.effects = fx
            if let o = d["opacity"] {
                if let v = (o as? NSNumber)?.doubleValue {
                    if v < 0 || v > 1 { warnings.append("\(pl).opacity：\(v) は 0〜1 に収めました") }
                    slot.opacity = min(max(v, 0), 1)
                } else { errors.append("\(pl).opacity：数で書いてください") }
            }
            engine.setSlot(index, slot)
            used[index] = id
            result.clipIndex[id] = index
            result.expected[index] = (gk, fx.map(\.kind))
        }

        // レイヤーのエフェクト・重ね方（全部のシーンの元。シーンごとに上書きできる）
        func layerMap(_ raw: Any?, _ name: String, _ read: (Any, String) -> Void) {
            guard let raw else { return }
            guard let d = raw as? [String: Any] else { errors.append("\(name)：{ \"レイヤーの番号\": … } の形で書いてください"); return }
            for (k, v) in d.sorted(by: { $0.key < $1.key }) {
                guard let r = layerNumber(k, count: layerCount, at: "\(name)「\(k)」", errors: &errors) else { continue }
                _ = r
                read(v, k)
            }
        }
        var baseLayerFX = Array(repeating: [Effect](), count: layerCount)
        var baseBlend = Array(repeating: BlendMode.normal, count: layerCount)
        layerMap(root["layerEffects"], "layerEffects") { v, k in
            let r = Int(k.replacingOccurrences(of: "L", with: ""))! - 1
            baseLayerFX[r] = readEffects(v, at: "layerEffects「\(k)」", errors: &errors, warnings: &warnings)
        }
        layerMap(root["layerBlend"], "layerBlend") { v, k in
            let r = Int(k.replacingOccurrences(of: "L", with: ""))! - 1
            if let b = readBlend(v, at: "layerBlend「\(k)」", errors: &errors) { baseBlend[r] = b }
        }

        // シーン：レイヤーを決めて → クリップを流して → 今の状態をシーンに記録する、をくり返す
        let scenes = root["scenes"] as? [Any] ?? []
        if root["scenes"] != nil && !(root["scenes"] is [Any]) { errors.append("scenes：[ … ] の形で書いてください") }
        var sceneNames = Set<String>()
        for (n, item) in scenes.enumerated() {
            guard let d = item as? [String: Any] else { errors.append("scenes[\(n + 1)]：{ … } の形で書いてください"); continue }
            let name = (d["name"] as? String) ?? "シーン \(n + 1)"
            let pl = "scenes[\(n + 1)]（\(name)）"
            if !sceneNames.insert(name).inserted { warnings.append("\(pl)：同じ名前のシーンがあります") }
            for k in d.keys where !["name", "fade", "play", "layerOpacity", "layerEffects", "layerBlend", "master", "comment"].contains(k) {
                warnings.append("\(pl)：「\(k)」は使いません（知らない項目）")
            }
            var fade = 1.0
            if let f = d["fade"] {
                if let v = (f as? NSNumber)?.doubleValue, v >= 0 {
                    if v > 60 { warnings.append("\(pl).fade：\(v) 秒は長すぎるので 60 秒にしました") }
                    fade = min(v, 60)
                } else { errors.append("\(pl).fade：0 以上の秒数で書いてください") }
            }
            // 流すクリップ：{ "1": "dots", "2": null } か [ "dots", "rings" ]（レイヤーはクリップの段）
            var play: [Int: Int] = [:]
            func want(_ id: String, layer r: Int?, at place: String) {
                guard let i = result.clipIndex[id] else {
                    errors.append("\(place)：クリップ「\(id)」はありません（clips の id：" + result.clipIndex.keys.sorted().joined(separator: " / ") + "）")
                    return
                }
                let lr = engine.layerOf(i)
                if let r, r != lr { errors.append("\(place)：クリップ「\(id)」は L\(lr + 1) にあるので、L\(r + 1) では流せません"); return }
                if let o = play[lr], o != i { errors.append("\(place)：L\(lr + 1) に 2 つのクリップを流そうとしています"); return }
                play[lr] = i
            }
            if let p = d["play"] as? [String: Any] {
                for (k, v) in p.sorted(by: { $0.key < $1.key }) {
                    guard let r = layerNumber(k, count: layerCount, at: "\(pl).play「\(k)」", errors: &errors) else { continue }
                    if v is NSNull { continue }
                    guard let id = v as? String else { errors.append("\(pl).play「\(k)」：クリップの id（文字）か null で書いてください"); continue }
                    want(id, layer: r, at: "\(pl).play「\(k)」")
                }
            } else if let p = d["play"] as? [Any] {
                for (m, v) in p.enumerated() {
                    guard let id = v as? String else { errors.append("\(pl).play[\(m + 1)]：クリップの id（文字）で書いてください"); continue }
                    want(id, layer: nil, at: "\(pl).play[\(m + 1)]")
                }
            } else if d["play"] != nil {
                errors.append("\(pl).play：{ \"1\": \"id\", \"2\": null } か [ \"id\", … ] の形で書いてください")
            }
            // レイヤーの設定（書いていないものは不透明度 1・元の重ね方・元のエフェクト）
            var opac = Array(repeating: 1.0, count: layerCount)
            var lfx = baseLayerFX, blend = baseBlend
            layerMap(d["layerOpacity"], "\(pl).layerOpacity") { v, k in
                let r = Int(k.replacingOccurrences(of: "L", with: ""))! - 1
                guard let x = (v as? NSNumber)?.doubleValue else { errors.append("\(pl).layerOpacity「\(k)」：数で書いてください"); return }
                if x < 0 || x > 1 { warnings.append("\(pl).layerOpacity「\(k)」：\(x) は 0〜1 に収めました") }
                opac[r] = min(max(x, 0), 1)
            }
            layerMap(d["layerEffects"], "\(pl).layerEffects") { v, k in
                let r = Int(k.replacingOccurrences(of: "L", with: ""))! - 1
                lfx[r] = readEffects(v, at: "\(pl).layerEffects「\(k)」", errors: &errors, warnings: &warnings)
            }
            layerMap(d["layerBlend"], "\(pl).layerBlend") { v, k in
                let r = Int(k.replacingOccurrences(of: "L", with: ""))! - 1
                if let b = readBlend(v, at: "\(pl).layerBlend「\(k)」", errors: &errors) { blend[r] = b }
            }
            var master = 1.0
            if let m = d["master"] {
                if let x = (m as? NSNumber)?.doubleValue { master = min(max(x, 0), 1) } else { errors.append("\(pl).master：数で書いてください") }
            }
            guard errors.isEmpty else { continue }
            // 本物の操作で、その状態を作る
            engine.stopAll()
            for r in 0..<layerCount {
                engine.layers[r].opacity = opac[r]
                engine.layers[r].blend = blend[r]
                engine.layers[r].effects = lfx[r]
            }
            engine.masterOpacity = master
            for (r, i) in play.sorted(by: { $0.key < $1.key }) {
                _ = r
                engine.trigger(i, fadeTime: 0, select: false)
            }
            // 絵は後で描いて入れる（ここでは出力の画面を使わない）
            let sc = engine.captureScene(name: name, fade: fade, thumbnail: nil)
            engine.scenes.append(sc)
        }
        guard errors.isEmpty else { throw RecipeError(messages: errors, warnings: warnings) }
        // キュー（シーンを呼ぶ・全停止。自動で次へ・戻り先）
        if let raw = root["cues"] {
            engine.cues = readCues(raw, engine: engine, bpm: root["bpm"] != nil ? engine.bpm : nil, errors: &errors, warnings: &warnings)
            guard errors.isEmpty else { throw RecipeError(messages: errors, warnings: warnings) }
        }
        // 保存するときは何も流していない状態（開いてからシーンを選ぶ）
        engine.stopAll()
        for l in engine.layers { l.opacity = 1; l.effects = []; l.blend = .normal }
        for r in 0..<layerCount { engine.layers[r].effects = baseLayerFX[r]; engine.layers[r].blend = baseBlend[r] }
        engine.masterOpacity = 1
        engine.activeSceneID = nil
        result.warnings = warnings
        return result
    }

    // MARK: - キュー

    /// キューの並び。[{ "scene": 名前 | "stopAll": true, "fade": 秒 | null, "follow": 秒 | "followBars": 小節, "jumpTo": …, "note": …, "id": … }]
    /// jumpTo は キューの番号（1 から）・キューの id・シーンの名前（そのシーンのキューが 1 つのとき）
    static func readCues(_ raw: Any, engine: Engine, bpm: Double?, errors: inout [String], warnings: inout [String]) -> [Cue] {
        guard let a = raw as? [Any] else {
            errors.append("cues：[ { \"scene\": …, … } ] の形で書いてください")
            return []
        }
        var cues: [Cue] = []
        // 名前（id）と、戻り先（あとで解く）
        var names: [String: Int] = [:]
        var jumps: [(cue: Int, raw: Any, place: String)] = []
        for (n, item) in a.enumerated() {
            guard let d = item as? [String: Any] else { errors.append("cues[\(n + 1)]：{ … } の形で書いてください"); continue }
            let label = (d["id"] as? String) ?? (d["scene"] as? String) ?? ((d["stopAll"] as? Bool) == true ? "全停止" : "")
            let pl = "cues[\(n + 1)]" + (label.isEmpty ? "" : "（\(label)）")
            for k in d.keys where !["scene", "stopAll", "fade", "follow", "followBars", "jumpTo", "note", "id", "comment"].contains(k) {
                warnings.append("\(pl)：「\(k)」は使いません（知らない項目）")
            }
            // 何を出すか
            var kind: Cue.Kind?
            let stop = (d["stopAll"] as? Bool) == true
            if let name = d["scene"] as? String {
                if stop { errors.append("\(pl)：\"scene\" と \"stopAll\" は一緒に書けません") }
                if let sc = engine.scenes.first(where: { $0.name == name }) {
                    kind = .scene(sc.id)
                } else {
                    errors.append("\(pl)：シーン「\(name)」はありません（scenes の name：" + engine.scenes.map(\.name).joined(separator: " / ") + "）")
                }
            } else if stop {
                kind = .stopAll
            } else if d["scene"] != nil {
                errors.append("\(pl).scene：シーンの名前（文字）で書いてください")
            } else {
                errors.append("\(pl)：\"scene\"（シーンの名前）か \"stopAll\": true がありません")
            }
            var c = Cue(kind: kind ?? .stopAll)
            // フェード（書かない・null = シーンの設定のまま。全停止は書かなければカット）
            if let f = d["fade"], !(f is NSNull) {
                if let v = (f as? NSNumber)?.doubleValue, v >= 0, v.isFinite {
                    if v > 60 { warnings.append("\(pl).fade：\(v) 秒は長すぎるので 60 秒にしました") }
                    c.fade = min(v, 60)
                } else { errors.append("\(pl).fade：0 以上の秒数か null で書いてください") }
            }
            // 自動で次へ：秒か小節（小節はレシピの bpm で秒に直す。4 拍 = 1 小節）
            var after: Double?
            let fs = d["follow"].flatMap { $0 is NSNull ? nil : $0 }, fb = d["followBars"].flatMap { $0 is NSNull ? nil : $0 }
            if fs != nil && fb != nil { errors.append("\(pl)：\"follow\"（秒）と \"followBars\"（小節）はどちらか 1 つにしてください") }
            if let fs {
                if let v = (fs as? NSNumber)?.doubleValue, v >= 0.1, v <= 3600 { after = v }
                else { errors.append("\(pl).follow：0.1〜3600 の秒数か null で書いてください") }
            } else if let fb {
                if let v = (fb as? NSNumber)?.doubleValue, v > 0 {
                    if let bpm {
                        let sec = v * 4 * 60 / bpm
                        if sec < 0.1 || sec > 3600 { errors.append("\(pl).followBars：\(v) 小節は \(sec) 秒（0.1〜3600 秒に収まりません）") }
                        else { after = sec }
                    } else { errors.append("\(pl).followBars：小節で書くときは、レシピに \"bpm\" を書いてください") }
                } else { errors.append("\(pl).followBars：0 より大きい小節の数で書いてください") }
            }
            if let after { c.follow = Cue.Follow(after: after) }
            if let j = d["jumpTo"], !(j is NSNull) {
                if after == nil { errors.append("\(pl).jumpTo：戻り先は \"follow\" か \"followBars\"（自動で次へ）と一緒に書いてください") }
                else { jumps.append((cues.count, j, "\(pl).jumpTo")) }
            }
            if let note = d["note"] {
                if let t = note as? String { c.note = t } else { errors.append("\(pl).note：文字で書いてください") }
            }
            if let id = d["id"] {
                if let t = id as? String, !t.isEmpty {
                    if names[t] != nil { errors.append("\(pl).id：「\(t)」が 2 つあります") }
                    names[t] = cues.count
                } else { errors.append("\(pl).id：文字で書いてください") }
            }
            cues.append(c)
        }
        // 戻り先：番号（1 から）→ キューの id → シーンの名前（そのシーンを出すキューが 1 つだけのとき）
        for (i, raw, pl) in jumps {
            var target: Int?
            if let n = (raw as? NSNumber)?.intValue, !(raw is String) {
                if n >= 1 && n <= cues.count { target = n - 1 } else { errors.append("\(pl)：キューの番号 \(n) はありません（1〜\(cues.count)）") }
            } else if let t = raw as? String {
                if let k = names[t] {
                    target = k
                } else if let sc = engine.scenes.first(where: { $0.name == t }) {
                    let hits = cues.indices.filter { cues[$0].kind == .scene(sc.id) }
                    if hits.count == 1 { target = hits[0] }
                    else if hits.isEmpty { errors.append("\(pl)：シーン「\(t)」を出すキューがありません") }
                    else { errors.append("\(pl)：シーン「\(t)」のキューが \(hits.count) つあります（番号かキューの \"id\" で書いてください）") }
                } else if let n = Int(t), n >= 1, n <= cues.count {
                    target = n - 1
                } else {
                    errors.append("\(pl)：「\(t)」はキューの id・シーンの名前・番号のどれでもありません")
                }
            } else { errors.append("\(pl)：キューの番号か名前で書いてください") }
            if let target {
                if target == i { errors.append("\(pl)：自分自身には戻れません") } else { let tid = cues[target].id; cues[i].follow?.jumpTo = tid }
            }
        }
        return cues
    }

    /// キューの一覧の文字（--build-project の出力。「3. シーン：輪 ↳15秒 ↩︎ 2」）
    static func cueListText(_ e: Engine) -> [String] {
        e.cues.enumerated().map { i, c in
            var s = "\(i + 1). " + e.cueTitle(c) + "  フェード " + e.cueFadeText(c)
            if let a = c.follow?.after { s += "  自動 " + String(format: "%.2f", a) + " 秒" }
            if let j = e.cueJumpBadge(c) { s += "  " + j }
            if !c.note.isEmpty { s += "  （\(c.note)）" }
            return s
        }
    }

    // MARK: - 絵

    /// エンジンの今の出力を、時間を進めながら描いて、最後のコマを返す（黒地。CGImage）
    static func renderOutput(_ engine: Engine, seconds: Double, width W: Int = 1280, height H: Int = 720) -> CGImage? {
        let ctx = MetalContext.shared
        let comp = Compositor()
        comp.storageMode = .shared
        var last: MTLTexture?
        let frames = max(Int(seconds * 60), 1)
        let t0 = CACurrentMediaTime()
        for f in 0..<frames {
            autoreleasepool {
                _ = engine.updateFrame()
                let groups = engine.layerGroups()
                guard let cb = ctx.queue.makeCommandBuffer() else { return }
                last = groups.isEmpty ? nil : comp.composite(groups, effects: engine.compEffects(), width: W, height: H, cb: cb)
                cb.commit()
                cb.waitUntilCompleted()
            }
            // 本番と同じ 60 コマ/秒の間隔で（拍・時間で動くものを本物の時刻で進める）
            let next = t0 + Double(f + 1) / 60
            let wait = next - CACurrentMediaTime()
            if wait > 0 { RunLoop.main.run(until: Date().addingTimeInterval(wait)) }
        }
        var px = [UInt8](repeating: 0, count: W * H * 4)
        if let last {
            last.getBytes(&px, bytesPerRow: W * 4, from: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0)
        }
        // 出力と同じく黒地に（合成の絵は透明の所が黒・色は掛け済み）。BGRA → RGBA、マスターの不透明度をかける
        let m = min(max(engine.masterOpacity, 0), 1)
        for i in stride(from: 0, to: px.count, by: 4) {
            let b = px[i], r = px[i + 2]
            px[i] = UInt8(Double(r) * m); px[i + 1] = UInt8(Double(px[i + 1]) * m); px[i + 2] = UInt8(Double(b) * m); px[i + 3] = 255
        }
        let cs = CGColorSpace(name: CGColorSpace.sRGB)!
        guard let provider = CGDataProvider(data: Data(px) as CFData) else { return nil }
        return CGImage(width: W, height: H, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: W * 4, space: cs,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: provider,
                       decode: nil, shouldInterpolate: true, intent: .defaultIntent)
    }

    static func pngData(_ img: CGImage) -> Data? {
        NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])
    }

    /// 縮めた絵（シーンのサムネイル。アプリと同じ 192×108）
    static func scaled(_ img: CGImage, width w: Int, height h: Int) -> CGImage? {
        guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }
        c.interpolationQuality = .high
        c.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
        return c.makeImage()
    }

    /// シーンを並べた一覧（シーン名入り）
    static func sheet(_ items: [(name: String, image: CGImage)], columns: Int = 4) -> CGImage? {
        let tw = 480, th = 270, label = 34, gap = 10
        let cols = max(min(columns, items.count), 1)
        let rows = (items.count + cols - 1) / cols
        let W = gap + cols * (tw + gap), H = gap + rows * (th + label + gap)
        guard let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0,
                                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        c.setFillColor(CGColor(gray: 0.16, alpha: 1))
        c.fill(CGRect(x: 0, y: 0, width: W, height: H))
        let g = NSGraphicsContext(cgContext: c, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = g
        let attrs: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 17, weight: .semibold),
                                                    .foregroundColor: NSColor(white: 0.92, alpha: 1)]
        for (n, it) in items.enumerated() {
            let col = n % cols, row = n / cols
            let x = gap + col * (tw + gap)
            // CGContext は下が 0。上の行から並べる
            let top = H - gap - row * (th + label + gap)
            let imgRect = CGRect(x: x, y: top - label - th, width: tw, height: th)
            c.draw(it.image, in: imgRect)
            c.setStrokeColor(CGColor(gray: 0.4, alpha: 1))
            c.setLineWidth(1)
            c.stroke(imgRect.insetBy(dx: -0.5, dy: -0.5))
            ("\(n + 1). " + it.name as NSString).draw(at: NSPoint(x: x + 4, y: top - label + 8), withAttributes: attrs)
        }
        NSGraphicsContext.restoreGraphicsState()
        return c.makeImage()
    }

    // MARK: - 確かめる

    /// 保存したファイルを別のエンジンで開いて、組み立てたものと中身が合うか。合わなければ違う所の一覧
    static func verify(_ url: URL, against b: RecipeBuild) -> [String] {
        var bad: [String] = []
        let e2 = Engine(persistent: false)
        e2.showTimerEnabled = false
        do { try e2.openProject(url) } catch { return ["開けない：\(error)"] }
        let e = b.engine
        if e2.layers.count != e.layers.count { bad.append("レイヤーの数 \(e2.layers.count)（期待 \(e.layers.count)）") }
        let n2 = e2.slots.compactMap { $0 }.count
        if n2 != b.expected.count { bad.append("クリップの数 \(n2)（期待 \(b.expected.count)）") }
        for (i, want) in b.expected {
            guard e2.slots.indices.contains(i), let s = e2.slots[i] else { bad.append("スロット \(i) が空"); continue }
            if s.generator?.kind != want.0 || s.effects.map(\.kind) != want.1 {
                bad.append("スロット \(i) の種類 \(s.generator?.kind.rawValue ?? "なし")・\(s.effects.map(\.kind.rawValue))")
            }
            if let o = e.slots[i], let g1 = o.generator, let g2 = s.generator, g1.values != g2.values || g1.color != g2.color {
                bad.append("スロット \(i) の値")
            }
        }
        if e2.scenes.count != e.scenes.count { bad.append("シーンの数 \(e2.scenes.count)（期待 \(e.scenes.count)）") }
        for (a, z) in zip(e.scenes, e2.scenes) {
            if a.name != z.name || a.id != z.id { bad.append("シーン「\(a.name)」の名前・目印") }
            // 流すクリップ（段 → 種類）が同じ
            func kinds(_ en: Engine, _ sc: VJScene) -> [Int: EffectKind] {
                en.sceneTargets(sc).compactMapValues { en.slots[$0]?.generator?.kind }
            }
            if kinds(e, a) != kinds(e2, z) { bad.append("シーン「\(a.name)」で流すクリップ") }
            if (a.thumbnail == nil) != (z.thumbnail == nil) { bad.append("シーン「\(a.name)」の絵") }
        }
        if abs(e2.bpm - e.bpm) > 0.001 { bad.append("BPM \(e2.bpm)（期待 \(e.bpm)）") }
        // キュー：数・中身（出すもの・フェード・自動で次へ・戻り先・メモ）
        if e2.cues.count != e.cues.count { bad.append("キューの数 \(e2.cues.count)（期待 \(e.cues.count)）") }
        for (n, (a, z)) in zip(e.cues, e2.cues).enumerated() where a != z {
            bad.append("キュー \(n + 1) の中身（\(e.cueTitle(a))）")
        }
        for (n, c) in e2.cues.enumerated() where c.follow?.jumpTo != nil && e2.cueJumpIndex(c) == nil {
            bad.append("キュー \(n + 1) の戻り先が見つからない")
        }
        return bad
    }

    // MARK: - 入口

    private static func err(_ s: String) { FileHandle.standardError.write((s + "\n").data(using: .utf8)!) }

    /// VJPlayer --build-project レシピ.json 出力.halovj [絵の出力フォルダ]  → 終了コード
    static func runBuild(recipe: String, out: String, previewDir: String?) -> Int32 {
        let rurl = URL(fileURLWithPath: recipe)
        guard let data = try? Data(contentsOf: rurl) else { err("レシピを読めません：\(recipe)"); return 1 }
        let json: Any
        do { json = try JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) } catch {
            err("レシピの JSON が読めません：\((error as NSError).userInfo["NSDebugDescription"] ?? error)")
            return 1
        }
        var b: RecipeBuild
        do { b = try build(json) } catch let e as RecipeError {
            e.warnings.forEach { err("警告：" + $0) }
            err("レシピに誤りがあります（\(e.messages.count) か所）：")
            e.messages.forEach { err("  ・" + $0) }
            return 1
        } catch { err("\(error)"); return 1 }
        b.warnings.forEach { err("警告：" + $0) }
        let engine = b.engine

        // 絵：各シーンを呼び出した状態（フェード無し・時間を少し進めた）を 1280×720 で
        if let dir = previewDir {
            let durl = URL(fileURLWithPath: dir, isDirectory: true)
            try? FileManager.default.createDirectory(at: durl, withIntermediateDirectories: true)
            var items: [(name: String, image: CGImage)] = []
            for (n, sc) in engine.scenes.enumerated() {
                engine.recallScene(sc.id, fade: 0)
                guard let img = renderOutput(engine, seconds: 1.5) else { err("「\(sc.name)」の絵を描けません"); return 1 }
                let file = durl.appendingPathComponent(String(format: "%02d %@.png", n + 1, fileSafe(sc.name)))
                try? pngData(img)?.write(to: file)
                if let th = scaled(img, width: 192, height: 108) { engine.scenes[n].thumbnail = pngData(th) }
                items.append((sc.name, img))
                print("絵：\(file.path)")
            }
            if let s = sheet(items) {
                let file = durl.appendingPathComponent("sheet.png")
                try? pngData(s)?.write(to: file)
                print("一覧：\(file.path)")
            }
            engine.stopAll()
            engine.activeSceneID = nil
            engine.masterOpacity = 1
        }

        let ourl = URL(fileURLWithPath: out)
        do { try engine.saveProject(to: ourl) } catch { err("保存できません：\(error)"); return 1 }
        let bad = verify(ourl, against: b)
        if !bad.isEmpty {
            err("保存したファイルを開き直したら中身が合いません：")
            bad.forEach { err("  ・" + $0) }
            return 1
        }
        cueListText(engine).forEach { print("キュー：" + $0) }
        print("保存：\(ourl.path)（レイヤー \(engine.layers.count)・クリップ \(b.expected.count)・シーン \(engine.scenes.count)・キュー \(engine.cues.count)。開き直して確かめた）")
        return 0
    }

    private static func fileSafe(_ s: String) -> String {
        s.replacingOccurrences(of: "/", with: "／").replacingOccurrences(of: ":", with: "：")
    }

    /// VJPlayer --kind-params 種類：値の名前・範囲・初期値・選択肢
    static func kindParamsText(_ name: String) -> String? {
        if name == "all" || name == "list" {
            var out = "ジェネレーター：\n"
            for k in EffectKind.allCases where k.isGenerator { out += "  \(k.rawValue)\t\(k.label)\n" }
            out += "エフェクト：\n"
            for k in EffectKind.allCases where !k.isGenerator && !k.isBlend { out += "  \(k.rawValue)\t\(k.label)\n" }
            return out
        }
        guard let k = EffectKind(rawValue: name) else { return nil }
        var out = "\(k.rawValue)（\(k.label)）\(k.isGenerator ? "ジェネレーター" : "エフェクト")\n"
        for (i, p) in k.params.enumerated() {
            func num(_ v: Double) -> String { v == v.rounded() ? String(format: "%.0f", v) : String(format: "%g", v) }
            var line = "  [\(i)] \(p.label)\t"
            if let ch = p.choices {
                line += "選択（初期 \(num(p.defaultValue))：\(ch[Int(p.defaultValue)])）"
                    + ch.enumerated().map { "  \($0.offset) \($0.element)" }.joined()
            } else if p.isToggle {
                line += "オン/オフ（初期 \(p.defaultValue >= 0.5 ? "オン" : "オフ")）"
            } else {
                line += "\(num(p.range.lowerBound))〜\(num(p.range.upperBound))\t初期 \(num(p.defaultValue))"
                    + (p.step > 0 ? "\t刻み \(num(p.step))" : "") + "\t（\(p.format(p.defaultValue))）"
            }
            out += line + "\n"
        }
        let e = Effect(kind: k)
        // 色・パレットは、その種類が使う設定（色の付け方など）のときだけ効く
        if k.isGenerator || (k.isMore ? k.moreShowsColor(e) || k.moreShowsPalette(e) : k.usesColor) {
            out += "  色 color：\"#RRGGBB\"（初期 \(e.color.hex)。1 色で描く設定のとき）\n"
            out += "  パレット palette：" + PalettePreset.all.map(\.name).joined(separator: " / ") + "、または [\"#RRGGBB\", …]（パレットの設定のとき）\n"
        }
        if e.hasMix { out += "  不透明度 mix：0〜1（初期 1）\n" }
        if e.hasQuality { out += "  画質 quality：0 高・1 中・2 低（初期 \(e.quality)）\n" }
        return out
    }
}
