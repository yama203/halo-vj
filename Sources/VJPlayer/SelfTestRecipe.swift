import AppKit
import Foundation

// レシピからプロジェクトを組み立てる入口（ProjectRecipe.swift・docs/project-recipe.md）のテスト

extension SelfTest {
    static func testRecipe(check: (Bool, String) -> Void) {
        func parse(_ s: String) -> Any { try! JSONSerialization.jsonObject(with: Data(s.utf8)) }
        let small = """
        { "layers": 2, "bpm": 140,
          "layerBlend": { "1": "加算" },
          "clips": [
            { "id": "dots", "layer": 2, "column": 1, "name": "光点", "generator": "sphereDots",
              "params": { "点の大きさ": 0.6, "またたき": 1.7, "色の付け方": "虹色" }, "color": "#FF8000" },
            { "id": "chase", "layer": 1, "column": 3, "generator": "sectorChase",
              "params": { "動き方": 1, "扇の数": 8 }, "palette": "海", "opacity": 0.8,
              "effects": [ { "kind": "sectorWindow", "params": { "扇の数": 3 }, "mix": 0.5 } ] }
          ],
          "layerEffects": { "2": [ { "kind": "invert" } ] },
          "scenes": [
            { "name": "両方", "fade": 2, "play": { "1": "chase", "2": "dots" }, "layerOpacity": { "2": 0.5 } },
            { "name": "点だけ", "fade": 0, "play": [ "dots" ] },
            { "name": "暗転", "play": {} }
          ],
          "cues": [
            { "scene": "両方", "fade": null, "note": "はじめ" },
            { "scene": "点だけ", "followBars": 2, "fade": 1 },
            { "id": "end", "stopAll": true, "follow": 3, "jumpTo": "両方" },
            { "scene": "暗転", "fade": 0.5, "follow": 2, "jumpTo": 2 }
          ] }
        """

        // 組み立て：値は名前で入り、選択肢は文字でも番号でも、範囲の外は収めて警告。シーンは本物の仕組みで記録される
        do {
            let b = try ProjectRecipe.build(parse(small))
            let e = b.engine
            let di = b.clipIndex["dots"]!, ci = b.clipIndex["chase"]!
            let dots = e.slots[di]!, chase = e.slots[ci]!
            let g = dots.generator!, cg = chase.generator!
            let okClips = e.layers.count == 2 && e.layerOf(di) == 1 && e.columnOf(di) == 0 && e.layerOf(ci) == 0 && e.columnOf(ci) == 2
                && g.values[1] == 0.6 && g.values[4] == 1 && g.values[12] == 2 && g.color == RGB(hex: "#FF8000")
                && cg.values[2] == 1 && cg.values[0] == 8 && cg.palette == PalettePreset.all[4].colors
                && chase.opacity == 0.8 && chase.effects.map(\.kind) == [.sectorWindow] && chase.effects[0].values[0] == 3
                && chase.effects[0].mix == 0.5 && dots.title == "光点" && abs(e.bpm - 140) < 0.001
                && b.warnings.contains { $0.contains("またたき") }
            let s = e.scenes
            let okScenes = s.map(\.name) == ["両方", "点だけ", "暗転"] && s.map(\.fade) == [2, 0, 1]
                && s[0].playingIDs == [chase.id, dots.id] && s[1].playingIDs == [nil, dots.id] && s[2].playingIDs == [nil, nil]
                && s[0].layers[1].opacity == 0.5 && s[1].layers[1].opacity == 1 && s[0].layers[0].blend == BlendMode.add.rawValue
                && s[0].layers[1].effects?.map(\.kind) == [.invert] && s.allSatisfy { $0.thumbnail == nil }
                && e.activeByLayer.allSatisfy { $0 == nil }
            check(okClips && okScenes, "レシピ：値は名前で、選択肢は文字か番号で入り、範囲の外は収めて警告。シーンは並べて流して記録する")
            let q = e.cues
            let okCues = q.count == 4 && q[0].kind == .scene(s[0].id) && q[1].kind == .scene(s[1].id) && q[2].kind == .stopAll
                && q[0].fade == nil && q[1].fade == 1 && q[3].fade == 0.5 && q[0].note == "はじめ" && q[0].follow == nil
                && abs((q[1].follow?.after ?? 0) - 2 * 4 * 60 / 140) < 1e-9 && q[1].follow?.jumpTo == nil
                && q[2].follow == Cue.Follow(after: 3, jumpTo: q[0].id) && q[3].follow?.jumpTo == q[1].id
            check(okCues, "レシピ：キューはシーン・全停止を並べ、フェード・自動で次へ（秒・小節は bpm で秒に）・戻り先（シーン名・番号）が入る")

            // 保存 → 別のエンジンで開き直すと同じ中身。呼び出すと、その組み合わせが流れる
            let dir = FileManager.default.temporaryDirectory.appendingPathComponent("vj-recipe-test-\(UUID().uuidString)", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: dir) }
            let url = dir.appendingPathComponent("t.halovj")
            try e.saveProject(to: url)
            let bad = ProjectRecipe.verify(url, against: b)
            let e2 = Engine(persistent: false)
            try e2.openProject(url)
            e2.recallScene(e2.scenes[0].id, fade: 0)
            let playing = e2.activeByLayer.map { $0.flatMap { e2.slots[$0]?.generator?.kind } }
            e2.fireCue(2)
            let loopNext = e2.nextCue
            check(bad.isEmpty && playing == [.sectorChase, .sphereDots] && e2.layers[1].opacity == 0.5
                  && e2.cues == e.cues && loopNext == 0,
                  "レシピ：保存したファイルを開き直すと、クリップ・シーン・種類・キュー（戻り先も）が合い、シーンを呼ぶと同じものが流れる"
                  + (bad.isEmpty ? "" : "（\(bad.joined(separator: "、"))）"))

            // 絵：シーンを呼んだ出力は、円の中が明るく、円の外は黒。暗転は真っ黒
            e.recallScene(s[1].id, fade: 0)
            let img = ProjectRecipe.renderOutput(e, seconds: 0.2, width: 320, height: 180)
            e.recallScene(s[2].id, fade: 0)
            let dark = ProjectRecipe.renderOutput(e, seconds: 0.05, width: 320, height: 180)
            func stats(_ im: CGImage?) -> (inside: Int, outside: Int) {
                guard let im, let rep = Optional(NSBitmapImageRep(cgImage: im)) else { return (-1, -1) }
                var inside = 0, outside = 0
                for y in 0..<180 { for x in 0..<320 {
                    let c = rep.colorAt(x: x, y: y)!
                    let v = max(c.redComponent, c.greenComponent, c.blueComponent)
                    let d = hypot(Double(x) + 0.5 - 160, Double(y) + 0.5 - 90)
                    if d < 0.45 * 180 - 2 { if v > 0.5 { inside += 1 } } else if d > 0.45 * 180 + 3, v > 0.02 { outside += 1 }
                } }
                return (inside, outside)
            }
            let a = stats(img), z = stats(dark)
            let sheet = img.flatMap { ProjectRecipe.sheet([("a", $0), ("b", $0), ("c", $0)], columns: 2) }
            check(a.inside > 200 && a.outside == 0 && z.inside == 0 && z.outside == 0 && sheet != nil && (sheet?.width ?? 0) > 900,
                  "レシピ：シーンの絵は黒地に円がくっきり出て、暗転は真っ黒。一覧を作れる（明るい \(a.inside)・外 \(a.outside)）")
        } catch {
            check(false, "レシピ：小さなレシピを組み立てられない（\(error)）")
        }

        // 誤り：どこが悪いかを出して失敗する
        let cases: [(String, String)] = [
            (#"{ "clips": [ { "id": "a", "layer": 1, "generator": "noSuchKind" } ] }"#, "noSuchKind"),
            (#"{ "clips": [ { "id": "a", "layer": 1, "generator": "sphereDots", "params": { "無い値": 1 } } ] }"#, "無い値"),
            (#"{ "clips": [ { "id": "a", "layer": 1, "generator": "sectorChase", "params": { "動き方": "跳ねる" } } ] }"#, "跳ねる"),
            (#"{ "layers": 2, "clips": [ { "id": "a", "layer": 3, "generator": "sphereDots" } ] }"#, "レイヤーの番号 3"),
            (#"{ "clips": [ { "id": "a", "layer": 1, "generator": "sphereDots" } ], "scenes": [ { "name": "s", "play": { "1": "b" } } ] }"#, "「b」"),
            (#"{ "clips": [ { "id": "a", "layer": 1, "generator": "sphereDots", "effects": [ { "kind": "synthwave" } ] } ] }"#, "synthwave"),
            (#"{ "clips": [ { "id": "a", "layer": 2, "generator": "sphereDots" } ], "scenes": [ { "play": { "1": "a" } } ] }"#, "L2"),
            (#"{ "scenes": [ { "name": "s" } ], "cues": [ { "scene": "s", "followBars": 8 } ] }"#, "bpm"),
            (#"{ "scenes": [ { "name": "s" } ], "cues": [ { "scene": "無いシーン" } ] }"#, "無いシーン"),
            (#"{ "scenes": [ { "name": "s" } ], "cues": [ { "scene": "s", "follow": 4, "jumpTo": "zz" } ] }"#, "zz"),
            (#"{ "scenes": [ { "name": "s" } ], "cues": [ { "scene": "s", "jumpTo": 1 }, { "scene": "s" } ] }"#, "jumpTo"),
            (#"{ "scenes": [ { "name": "s" } ], "cues": [ { "scene": "s", "follow": 4, "jumpTo": 5 } ] }"#, "番号 5"),
        ]
        var missed: [String] = []
        for (json, word) in cases {
            do {
                _ = try ProjectRecipe.build(parse(json))
                missed.append("\(word)（通った）")
            } catch let e as RecipeError {
                if !e.messages.contains(where: { $0.contains(word) }) { missed.append("\(word)（\(e.messages)）") }
            } catch {
                missed.append("\(word)（\(error)）")
            }
        }
        check(missed.isEmpty, "レシピ：無い種類・無い値・無い選択肢・範囲外のレイヤー・無いクリップ・違う段のクリップ・キューの誤り（bpm の無い小節・無いシーン・無い戻り先）は、場所を出して失敗する"
              + (missed.isEmpty ? "" : "（だめ：\(missed.joined(separator: "、"))）"))

        // 値の一覧（--kind-params）：名前・範囲・選択肢が出る
        let text = ProjectRecipe.kindParamsText("sectorChase") ?? ""
        check(text.contains("動き方") && text.contains("拍で 1 つずつ") && text.contains("円の大きさ") && ProjectRecipe.kindParamsText("nope") == nil
              && (ProjectRecipe.kindParamsText("all") ?? "").contains("globeLines"),
              "レシピ：--kind-params で値の名前・範囲・選択肢が出る")
    }
}
