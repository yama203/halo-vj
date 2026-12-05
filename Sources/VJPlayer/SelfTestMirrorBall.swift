import Foundation
import Metal
import simd

// ミラーボール向けのジェネレーター 5 つ・エフェクト 2 つのテスト（docs/mirrorball-design.md の「試す」）

extension SelfTest {
    static func testMirrorBall(check: (Bool, String) -> Void) {
        let gens = EffectKind.mirrorBallGenerators
        let fxs = EffectKind.mirrorBallEffects
        let all = gens + fxs

        // 定義：名前・印・説明・分類・値がそろい、一覧（ジェネレーターの分類・エフェクトの追加）に並ぶ。保存で戻る
        do {
            var bad: [String] = []
            let menu = Set(AddEffectMenuItems.groups.flatMap(\.1))
            for k in all {
                let e = Effect(kind: k)
                var changed = e
                for i in changed.values.indices where k.params[i].choices == nil && !k.params[i].isToggle {
                    let p = k.params[i]
                    changed.values[i] = p.range.lowerBound + (p.range.upperBound - p.range.lowerBound) * 0.37
                    if p.step > 0 { changed.values[i] = changed.values[i].rounded() }
                }
                let back = (try? JSONEncoder().encode(changed)).flatMap { try? JSONDecoder().decode(Effect.self, from: $0) }
                if k.moreLabel == nil || k.moreHelp == nil || k.moreIcon == nil || k.label.isEmpty || k.help.isEmpty
                    || e.values.count != k.params.count || !k.isMore || k.shaderIndex != -1 || !k.hasDice || k.isBlend {
                    bad.append("\(k.rawValue)・定義")
                }
                if back?.kind != k || back?.values != changed.values { bad.append("\(k.rawValue)・保存") }
                for p in k.params where p.animatable && p.animRange == nil { bad.append("\(k.rawValue)・\(p.label)") }
                // 玉に合わせた大きさ・中心はサイコロで変えない
                for (i, p) in k.params.enumerated() where [L("円の大きさ"), L("中心の左右"), L("中心の上下")].contains(p.label) && k.diceable(i) {
                    bad.append("\(k.rawValue)・サイコロ（\(p.label)）")
                }
                if k.params.filter({ [L("円の大きさ"), L("中心の左右"), L("中心の上下")].contains($0.label) }).count != 3 {
                    bad.append("\(k.rawValue)・円の値")
                }
            }
            for k in gens {
                let e = Effect(kind: k)
                if !k.isGenerator || !EffectKind.generators.contains(k) || k.generatorCategory != .shape
                    || !GeneratorCategory.shape.kinds.contains(k) || k.params.count != 13 || !e.hasQuality || e.quality != 0
                    || KindPreview.isLive(k) || k.inEffectList {
                    bad.append("\(k.rawValue)・ジェネレーター")
                }
                // 色は 1 色から、パレットを選ぶとパレット
                var p = e; p.values[12] = 1
                if !k.moreShowsColor(e) || k.moreShowsPalette(e) || !k.moreShowsPalette(p) || k.moreDefaultColor == nil { bad.append("\(k.rawValue)・色") }
            }
            for k in fxs where k.isGenerator || k.category != .shape || !k.inEffectList || !menu.contains(k) {
                bad.append("\(k.rawValue)・エフェクト")
            }
            // 保存の値を変えない：最後に足した 7 つ。前からある種類は名前で読める
            if Array(EffectKind.allCases.suffix(7)) != [.globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings, .sphereWrap, .sectorWindow]
                || EffectKind(rawValue: "ringEmitter") != .ringEmitter || EffectKind(rawValue: "blendDissolve") != .blendDissolve {
                bad.append("並び")
            }
            check(bad.isEmpty, "ミラーボール向け 7 つ：名前・印・値・説明・分類がそろい、一覧に並び、保存で戻る（大きさ・中心はサイコロの外）"
                  + (bad.isEmpty ? "" : "（だめ：\(bad.joined(separator: "、"))）"))
        }

        // 拍でランダムに点く扇：毎拍選び直し、同じ扇が続かない
        do {
            var same = 0, seen = Set<Int>()
            var prev = MirrorBallRenderer.randomSector(beat: -1, count: 12, seed: 1)
            for b in Int64(0)..<2000 {
                let p = MirrorBallRenderer.randomSector(beat: b, count: 12, seed: 1)
                if p == prev { same += 1 }
                seen.insert(p); prev = p
            }
            let big = MirrorBallRenderer.randomSector(beat: 9_000_000_000, count: 7, seed: 3)
            check(same == 0 && seen.count == 12 && (0..<7).contains(big), "扇のチェイス：拍でランダムは、毎拍ほかの扇へ跳ぶ（\(seen.count) 枚とも使う）")
        }

        let ctx = MetalContext.shared
        let W = 640, H = 360
        let td = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .bgra8Unorm, width: W, height: H, mipmapped: false)
        td.usage = [.shaderRead]
        td.storageMode = .shared
        let blank = ctx.device.makeTexture(descriptor: td)!
        // エフェクトの下地：明るい色の帯（不透明）
        let picture = ctx.device.makeTexture(descriptor: td)!
        do {
            var px = [UInt8](repeating: 255, count: W * H * 4)
            for y in 0..<H { for x in 0..<W {
                let c = RGB.hsb(Double(x) / Double(W) * 3 + Double(y / 40) * 0.17, 0.7, 1)
                let i = (y * W + x) * 4
                px[i] = UInt8(c.b * 255); px[i + 1] = UInt8(c.g * 255); px[i + 2] = UInt8(c.r * 255); px[i + 3] = 255
            } }
            picture.replace(region: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0, withBytes: px, bytesPerRow: W * 4)
        }
        func draw(_ e: Effect, at t: Double, bpm: Double = 120) -> [UInt8] {
            let fxp = EffectProcessor(); fxp.storageMode = .shared
            let cb = ctx.queue.makeCommandBuffer()!
            let clock = BeatClock(bpm: bpm, anchorHost: 0, anchorBeat: bpm == 0 ? 7.3 : 0)
            let out = fxp.apply(EffectStack(effects: [e], beat: clock, origin: 0), to: e.kind.isGenerator ? blank : picture,
                                key: "mb", cb: cb, now: t)
            cb.commit(); cb.waitUntilCompleted()
            var q = [UInt8](repeating: 0, count: W * H * 4)
            out.getBytes(&q, bytesPerRow: W * 4, from: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0)
            return q
        }
        func diff(_ a: [UInt8], _ b: [UInt8]) -> Double {
            var s = 0
            for i in stride(from: 0, to: a.count, by: 4) { s += abs(Int(a[i]) - Int(b[i])) + abs(Int(a[i + 1]) - Int(b[i + 1])) + abs(Int(a[i + 2]) - Int(b[i + 2])) }
            return Double(s) / Double(W * H * 3)
        }
        /// 円（大きさ・中心）の中の明るい画素の数と、円の外（縁から 3 画素より外）の透明でない画素の数
        func inside(_ q: [UInt8], size: Double, cx: Double, cy: Double) -> (bright: Int, outside: Int) {
            let R = size * Double(H), x0 = cx * Double(W), y0 = cy * Double(H)
            var bright = 0, outside = 0
            for y in 0..<H { for x in 0..<W {
                let i = (y * W + x) * 4
                let d = hypot(Double(x) + 0.5 - x0, Double(y) + 0.5 - y0)
                if d > R + 3 {
                    if q[i + 3] > 1 { outside += 1 }
                } else if max(q[i], q[i + 1], q[i + 2]) >= 170 {
                    bright += 1
                }
            } }
            return (bright, outside)
        }
        /// 円の大きさ・中心の番号
        func placeIndex(_ k: EffectKind) -> Int { k.params.firstIndex { $0.label == L("円の大きさ") }! }

        // 初期値で 1 コマ：円の中に明るい画素があり、円の外は透明（エフェクトは「外側：透明」のとき）
        do {
            var bad: [String] = []
            for k in all {
                let a = draw(Effect(kind: k), at: 8.2)
                let r = inside(a, size: 0.45, cx: 0.5, cy: 0.5)
                if r.bright < 400 || r.outside > 0 { bad.append("\(k.rawValue)（明るい \(r.bright)・外 \(r.outside)）") }
            }
            check(bad.isEmpty, "ミラーボール向け 7 つ：初期値で、円の中に明るい絵が出て、円の外は透明" + (bad.isEmpty ? "" : "（だめ：\(bad.joined(separator: "、"))）"))
        }

        // 時間・拍を進めると絵が変わる。速さ 0（拍で動くものは拍を止めて）なら変わらない
        do {
            // 止めるための値（番号, 値）：回る速さ・またたき・点線の回り
            let still: [EffectKind: [Int: Double]] = [.globeLines: [3: 0], .sphereDots: [2: 0, 4: 0], .sectorChase: [3: 0],
                                                      .beatRings: [7: 0], .dotRings: [4: 0], .sphereWrap: [0: 0], .sectorWindow: [3: 0]]
            var bad: [String] = []
            for k in all {
                let e = Effect(kind: k)
                let moved = diff(draw(e, at: 8.2), draw(e, at: 8.55))
                var s = e
                for (i, v) in still[k] ?? [:] { s.values[i] = v }
                let stopped = diff(draw(s, at: 8.2, bpm: 0), draw(s, at: 8.55, bpm: 0))
                if moved < 0.5 || stopped > 0.001 { bad.append(String(format: "%@（動く %.2f・止める %.3f）", k.rawValue, moved, stopped)) }
            }
            // 拍で動くもの：拍で 1 つずつ・全部点滅・拍で光る・拍でランダムに点く も、拍で変わる
            var beatOnly: [(EffectKind, [Int: Double])] = [(.sectorChase, [2: 1, 3: 0]), (.sectorChase, [2: 2, 3: 0]), (.sectorChase, [2: 3, 3: 0]),
                                                          (.globeLines, [3: 0, 7: 1]), (.sphereDots, [2: 0, 4: 0, 6: 0.5]),
                                                          (.dotRings, [4: 0, 7: 1]), (.sectorWindow, [2: 1])]
            beatOnly.append((.beatRings, [:]))
            for (k, vals) in beatOnly {
                var e = Effect(kind: k)
                for (i, v) in vals { e.values[i] = v }
                // 120 BPM で 16.4 拍目と、拍の頭をまたいだ 17.0 拍目・半拍の 16.9 拍目（全部点滅は拍の後半で消える）
                let a0 = draw(e, at: 8.2)
                if max(diff(a0, draw(e, at: 8.5)), diff(a0, draw(e, at: 8.45))) < 0.3 { bad.append("\(k.rawValue)・拍 \(vals)") }
            }
            check(bad.isEmpty, "ミラーボール向け 7 つ：時間・拍で絵が動き、速さ 0（拍を止める）なら止まる" + (bad.isEmpty ? "" : "（だめ：\(bad.joined(separator: "、"))）"))
        }

        // 大きさ・中心を変えると、明るい所がその円の中に収まる
        do {
            var bad: [String] = []
            for k in all {
                var e = Effect(kind: k)
                let i = placeIndex(k)
                e.values[i] = 0.25; e.values[i + 1] = 0.3; e.values[i + 2] = 0.62
                let r = inside(draw(e, at: 8.2), size: 0.25, cx: 0.3, cy: 0.62)
                if r.bright < 100 || r.outside > 0 { bad.append("\(k.rawValue)（明るい \(r.bright)・外 \(r.outside)）") }
            }
            check(bad.isEmpty, "ミラーボール向け 7 つ：大きさ・中心を変えると、絵がその円の中に収まる" + (bad.isEmpty ? "" : "（だめ：\(bad.joined(separator: "、"))）"))
        }

        // 長い時間（10 万秒。拍の時計も同じだけ進む）でも崩れない（真っ黒・NaN にならない、明るさは最初と同じくらい）
        do {
            var bad: [String] = []
            for k in all {
                let e = Effect(kind: k)
                let a = inside(draw(e, at: 8.2), size: 0.45, cx: 0.5, cy: 0.5)
                let far = draw(e, at: 100_000.2)
                let b = inside(far, size: 0.45, cx: 0.5, cy: 0.5)
                let far2 = draw(e, at: 100_000.55)
                if b.bright < max(a.bright / 3, 300) || b.outside > 0 || diff(far, far2) < 0.3 {
                    bad.append("\(k.rawValue)（明るい \(a.bright) → \(b.bright)）")
                }
            }
            check(bad.isEmpty, "ミラーボール向け 7 つ：10 万秒たっても絵が崩れず、動き続ける" + (bad.isEmpty ? "" : "（だめ：\(bad.joined(separator: "、"))）"))
        }

        // 球に巻く：外側を「元の絵」にすると、円の外は元の絵のまま。扇の窓：幅 1 で全部見える
        do {
            var w = Effect(kind: .sphereWrap); w.values[4] = 1
            let a = draw(w, at: 8.2)
            var orig = [UInt8](repeating: 0, count: W * H * 4)
            picture.getBytes(&orig, bytesPerRow: W * 4, from: MTLRegionMake2D(0, 0, W, H), mipmapLevel: 0)
            var same = true
            for (x, y) in [(5, 5), (W - 6, H - 6), (20, H / 2), (W - 20, 30)] {
                let i = (y * W + x) * 4
                if abs(Int(a[i]) - Int(orig[i])) > 2 || abs(Int(a[i + 2]) - Int(orig[i + 2])) > 2 || a[i + 3] < 250 { same = false }
            }
            var s = Effect(kind: .sectorWindow); s.values[1] = 1; s.values[6] = 1.5
            let b = draw(s, at: 8.2)
            let x = W / 2 + 40, y = H / 2 - 30, i = (y * W + x) * 4
            let full = abs(Int(b[i]) - Int(orig[i])) <= 2 && b[i + 3] > 250
            check(same && full, "球に巻く：外側を元の絵にできる／扇の窓：幅 1 で、その範囲が全部見える")
        }
    }
}

extension SelfTest {
    /// 通常の重ね方のレイヤーで、ジェネレーターどうしを切り替えるフェード：前の絵も薄くなっていき、終わりにぷつっと消えない
    static func testGeneratorCrossfade(check: (Bool, String) -> Void) {
        func wait(_ s: Double) { RunLoop.main.run(until: Date().addingTimeInterval(s)) }
        let e = Engine(persistent: false)
        let a = e.slotIndex(deck: 0, layer: 0, column: 0), b = e.slotIndex(deck: 0, layer: 0, column: 1)
        e.setSlot(a, ClipSlot(generator: Effect(kind: .sphereDots)))
        e.setSlot(b, ClipSlot(generator: Effect(kind: .globeLines)))
        e.layers[0].blend = .normal
        e.layers[0].opacity = 1
        e.trigger(a, fadeTime: 0)
        for _ in 0..<5 { e.updateFrame(); wait(1.0 / 60.0) }
        e.trigger(b, fadeTime: 1.0)
        wait(0.5)
        e.updateFrame()
        let mid = e.layerDraws()
        let outOp = mid.count == 2 ? mid[0].opacity : -1, inOp = mid.count == 2 ? mid[1].opacity : -1
        check(mid.count == 2 && outOp > 0.55 && outOp < 0.9 && inOp > 0.35 && inOp < 0.65,
              String(format: "ジェネレーターの切り替えフェード：途中で前の絵も薄くなる（前 %.2f / 後 %.2f）", outOp, inOp))
        wait(0.45)
        e.updateFrame()
        let late = e.layerDraws()
        let lateOut = late.count == 2 ? late[0].opacity : 0
        check(lateOut < 0.15, String(format: "ジェネレーターの切り替えフェード：終わり際には前の絵はほぼ消えている（%.2f）", lateOut))
        wait(0.2)
        e.updateFrame()
        check(e.layerDraws().count == 1, "ジェネレーターの切り替えフェード：終わると新しい絵だけ")
        e.stopAll()
    }
}
