import Foundation

// 追加のエフェクト・ジェネレーターの名前・印・値・説明・分類（Effects.swift の switch から呼ぶ）

extension EffectKind {
    static let moreEffects: [EffectKind] = [.bloom, .kaleidoscope, .rgbSplit, .pixelate, .edgeNeon, .zoomBlur,
                                            .pixelSort, .datamosh, .ascii, .dither, .voronoiGlass,
                                            .blur, .lens, .polar, .tile, .keyer, .ledWall, .slices, .shake,
                                            .film, .tiltShift, .emboss, .stretch, .displace, .droste,
                                            .sphereWrap, .sectorWindow]
    static let moreGenerators: [EffectKind] = [.reactionDiffusion, .laser, .synthwave, .logoParticles, .metaballs,
                                               .starfield, .fractal, .ripples, .lightning, .growth,
                                               .plasma, .aurora, .nebula, .truchet, .hexGrid, .codeRain, .wireframe, .moire,
                                               .sunburst, .ridgeLines, .bokeh, .spiral, .voronoi, .lissajous, .fireworks, .fire,
                                               .ringEmitter,
                                               .globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings]
    var isMore: Bool { Self.moreEffects.contains(self) || Self.moreGenerators.contains(self) }

    var moreLabel: String? {
        switch self {
        case .bloom: L("光のにじみ（ブルーム）")
        case .kaleidoscope: L("万華鏡")
        case .rgbSplit: L("色ずれ（RGB ずらし）")
        case .pixelate: L("モザイク・網点")
        case .edgeNeon: L("輪郭ネオン")
        case .zoomBlur: L("ズームぼかし")
        case .pixelSort: L("ピクセルソート")
        case .datamosh: L("データモッシュ風")
        case .ascii: L("文字モザイク（ASCII）")
        case .dither: L("ディザ（1 ビット・ゲーム機風）")
        case .voronoiGlass: L("ガラス片")
        case .blur: L("ぼかし")
        case .lens: L("レンズ（魚眼・渦・ふくらみ）")
        case .polar: L("極座標（輪にする・ほどく）")
        case .tile: L("タイル（並べる・流す）")
        case .keyer: L("キー抜き（明るさ・色で透明に）")
        case .ledWall: L("LED パネル")
        case .slices: L("スライス（帯ごとにずらす）")
        case .shake: L("ゆれ（カメラの揺れ・ズームの脈）")
        case .film: L("フィルム（粒子・周辺減光・傷）")
        case .tiltShift: L("ミニチュア風（上下をぼかす）")
        case .emboss: L("浮き彫り")
        case .stretch: L("引き伸ばし")
        case .displace: L("明るさでずらす")
        case .droste: L("入れ子（絵の中に同じ絵）")
        case .reactionDiffusion: L("反応拡散（育つ模様）")
        case .laser: L("レーザーショー")
        case .synthwave: L("シンセウェイブの地形")
        case .logoParticles: L("ロゴを粒に")
        case .metaballs: L("メタボール（ラバランプ）")
        case .starfield: L("星空ワープ")
        case .fractal: L("フラクタル")
        case .ripples: L("水面の波紋")
        case .lightning: L("稲妻・放電")
        case .growth: L("育つ線（回路・枝）")
        case .plasma: L("プラズマ")
        case .aurora: L("オーロラ")
        case .nebula: L("星雲・煙")
        case .truchet: L("トルシェ模様（つながる曲線）")
        case .hexGrid: L("六角のタイル")
        case .codeRain: L("文字の雨")
        case .wireframe: L("回るワイヤーフレーム")
        case .moire: L("モアレ（干渉する輪）")
        case .sunburst: L("放射の光（サンバースト）")
        case .ridgeLines: L("波打つ稜線")
        case .bokeh: L("玉ぼけ")
        case .spiral: L("うず巻き")
        case .voronoi: L("細胞（ボロノイ）")
        case .lissajous: L("リサージュ（オシロの図形）")
        case .fireworks: L("花火")
        case .fire: L("炎")
        case .ringEmitter: L("輪から湧く粒")
        case .globeLines: L("地球儀の線")
        case .sphereDots: L("球の光点")
        case .sectorChase: L("扇のチェイス")
        case .beatRings: L("拍で広がる輪")
        case .dotRings: L("回る点の輪")
        case .sphereWrap: L("球に巻く")
        case .sectorWindow: L("扇の窓")
        default: nil
        }
    }

    var moreIcon: String? {
        switch self {
        case .bloom: "sun.max.fill"
        case .kaleidoscope: "hexagon"
        case .rgbSplit: "square.3.layers.3d.down.right"
        case .pixelate: "square.grid.4x3.fill"
        case .edgeNeon: "scribble.variable"
        case .zoomBlur: "scope"
        case .pixelSort: "arrow.down.right.and.arrow.up.left.rectangle"
        case .datamosh: "rectangle.dashed.and.paperclip"
        case .ascii: "character"
        case .dither: "circle.grid.cross"
        case .voronoiGlass: "seal"
        case .blur: "drop.halffull"
        case .lens: "camera.aperture"
        case .polar: "circle.dashed"
        case .tile: "square.grid.2x2"
        case .keyer: "wand.and.stars.inverse"
        case .ledWall: "lightbulb.led.wide"
        case .slices: "rectangle.split.1x2"
        case .shake: "iphone.radiowaves.left.and.right"
        case .film: "film"
        case .tiltShift: "camera.filters"
        case .emboss: "square.on.square.intersection.dashed"
        case .stretch: "arrow.left.and.right.square"
        case .displace: "square.stack.3d.up"
        case .droste: "rectangle.inset.filled"
        case .reactionDiffusion: "allergens"
        case .laser: "rays"
        case .synthwave: "mountain.2"
        case .logoParticles: "sparkles.rectangle.stack"
        case .metaballs: "drop.circle"
        case .starfield: "star.circle"
        case .fractal: "snowflake"
        case .ripples: "water.waves.and.arrow.down"
        case .lightning: "bolt.horizontal"
        case .growth: "point.3.connected.trianglepath.dotted"
        case .plasma: "waveform.circle"
        case .aurora: "wind"
        case .nebula: "cloud"
        case .truchet: "square.grid.3x3.topleft.filled"
        case .hexGrid: "hexagon.fill"
        case .codeRain: "text.line.first.and.arrowtriangle.forward"
        case .wireframe: "cube.transparent"
        case .moire: "circle.hexagongrid"
        case .sunburst: "sun.max"
        case .ridgeLines: "chart.line.uptrend.xyaxis"
        case .bokeh: "circle.hexagonpath"
        case .spiral: "hurricane"
        case .voronoi: "circle.grid.cross.fill"
        case .lissajous: "infinity"
        case .fireworks: "fireworks"
        case .fire: "flame.fill"
        case .ringEmitter: "circle.dotted.circle"
        case .globeLines: "globe"
        case .sphereDots: "circle.grid.3x3.circle"
        case .sectorChase: "chart.pie.fill"
        case .beatRings: "target"
        case .dotRings: "circle.dotted"
        case .sphereWrap: "globe.americas.fill"
        case .sectorWindow: "chart.pie"
        default: nil
        }
    }

    var moreCategory: EffectCategory? {
        switch self {
        case .bloom, .edgeNeon, .zoomBlur: .light
        case .kaleidoscope, .voronoiGlass: .shape
        case .rgbSplit, .pixelate, .pixelSort, .datamosh, .ascii, .dither: .glitch
        case .blur: .light
        case .lens, .polar, .tile, .shake: .shape
        case .keyer: .color
        case .ledWall, .slices: .glitch
        case .film: .retro
        case .tiltShift, .emboss: .light
        case .stretch: .glitch
        case .displace, .droste: .shape
        case .sphereWrap, .sectorWindow: .shape
        case _ where Self.moreGenerators.contains(self): .generator
        default: nil
        }
    }

    var moreGeneratorCategory: GeneratorCategory? {
        switch self {
        case .reactionDiffusion, .fractal, .growth: .pattern
        case .metaballs: .shape
        case .laser, .synthwave, .starfield, .ripples, .lightning: .space
        case .logoParticles: .text
        case .plasma, .truchet, .hexGrid, .moire: .pattern
        case .aurora, .nebula: .space
        case .codeRain: .text
        case .wireframe: .shape
        case .sunburst, .lissajous: .shape
        case .ridgeLines, .spiral, .voronoi: .pattern
        case .bokeh, .fireworks, .fire: .space
        case .ringEmitter: .space
        case .globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings: .shape
        default: nil
        }
    }

    /// 前のコマを覚える・自分で描くもの（描き方は drawLife）
    var isMoreDrawn: Bool { isMore }

    var moreParams: [EffectParam]? {
        let pc = EffectParam.percent
        func px(_ v: Double) -> String { String(format: L("%.1f px（1080p）"), v) }
        func deg(_ v: Double) -> String { String(format: "%.0f°", v) }
        func degs(_ v: Double) -> String { String(format: L("%+.0f°/秒"), v) }
        switch self {
        // ===== エフェクト =====
        case .bloom:
            return [
                EffectParam(label: L("しきい値"), range: 0...1, defaultValue: 0.6, format: pc, animRange: 0.3...0.9),
                EffectParam(label: L("やわらかさ"), range: 0...0.5, defaultValue: 0.2, format: pc),
                EffectParam(label: L("強さ"), range: 0...4, defaultValue: 1.2, perPoint: 0.005, format: pc, animRange: 0.5...2.5),
                EffectParam(label: L("色み（下の色）"), range: 0...1, defaultValue: 0, format: pc),
                EffectParam(label: L("元の絵"), range: 0...1.5, defaultValue: 1, format: pc),
                EffectParam(label: L("広がり"), range: 0...1, defaultValue: 0.5, format: pc),
            ]
        case .kaleidoscope:
            return [
                EffectParam(label: L("枚数"), range: 2...16, defaultValue: 6, perPoint: 0.03, step: 1, format: { String(format: L("%.0f 枚"), $0) }),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 12, perPoint: 0.5, format: degs, animRange: -45...45),
                EffectParam(label: L("角度"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("ズーム"), range: 0.2...4, defaultValue: 1, perPoint: 0.004, format: { String(format: "%.2fx", $0) }, animRange: 0.7...1.6),
                EffectParam(label: L("取る所のずれ"), range: -1...1, defaultValue: 0.15, perPoint: 0.003, format: { String(format: "%+.2f", $0) }),
                EffectParam(label: L("鏡にする（つなぎ目を消す）"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("取る所の角度"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg),
                EffectParam(label: L("取る所が回る速さ"), range: -90...90, defaultValue: 0, perPoint: 0.3, format: degs),
            ]
        case .rgbSplit:
            return [
                EffectParam(label: L("ずれ"), range: 0...120, defaultValue: 14, perPoint: 0.1, format: px, animRange: 0...40),
                EffectParam(label: L("角度"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg),
                EffectParam(label: L("形"), range: 0...2, defaultValue: 0, choices: [L("まっすぐ"), L("放射"), L("揺れる")]),
                EffectParam(label: L("揺れ"), range: 0...1, defaultValue: 0.3, format: pc),
                EffectParam(label: L("揺れる速さ"), range: 0...4, defaultValue: 1, perPoint: 0.005),
            ]
        case .pixelate:
            return [
                EffectParam(label: L("形"), range: 0...3, defaultValue: 0, choices: [L("四角"), L("丸い点"), L("網点"), L("横線")]),
                EffectParam(label: L("大きさ"), range: 2...160, defaultValue: 18, perPoint: 0.15, format: px, animRange: 6...60),
                EffectParam(label: L("角度"), range: 0...90, defaultValue: 0, perPoint: 0.3, format: deg),
                EffectParam(label: L("点の大きさ"), range: 0.1...1.5, defaultValue: 0.9, format: pc),
                EffectParam(label: L("すき間を透明に"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .edgeNeon:
            return [
                EffectParam(label: L("強さ"), range: 0...4, defaultValue: 1.5, perPoint: 0.005, format: pc, animRange: 0.5...3),
                EffectParam(label: L("太さ"), range: 0.5...8, defaultValue: 1.5, perPoint: 0.02, format: px),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("元の色"), L("1 色"), L("虹色")]),
                EffectParam(label: L("元の絵"), range: 0...1, defaultValue: 0.15, format: pc),
                EffectParam(label: L("光の広がり"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("しきい値"), range: 0...1, defaultValue: 0.1, format: pc),
            ]
        case .zoomBlur:
            return [
                EffectParam(label: L("強さ"), range: 0...1, defaultValue: 0.35, format: pc, animRange: 0...0.7),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("回るぼかし"), range: -1...1, defaultValue: 0, perPoint: 0.003, format: { String(format: "%+.2f", $0) }),
                EffectParam(label: L("なめらかさ"), range: 8...48, defaultValue: 24, perPoint: 0.1, step: 1, format: { String(format: "%.0f", $0) }),
            ]
        case .pixelSort:
            return [
                EffectParam(label: L("下のしきい値（明るさ）"), range: 0...1, defaultValue: 0.25, format: pc),
                EffectParam(label: L("上のしきい値（明るさ）"), range: 0...1, defaultValue: 0.85, format: pc),
                EffectParam(label: L("流れる長さ"), range: 4...800, defaultValue: 300, perPoint: 1, step: 1,
                            format: { String(format: L("%.0f px（1080p）"), $0) }, animRange: 60...600),
                EffectParam(label: L("向き"), range: 0...1, defaultValue: 1, choices: [L("横"), L("縦")]),
                EffectParam(label: L("逆（明るい方が先）"), range: 0...1, defaultValue: 0, isToggle: true),
                EffectParam(label: L("細かさ"), range: 0...2, defaultValue: 1, choices: [L("細かい"), L("ふつう"), L("粗い（軽い）")]),
            ]
        case .datamosh:
            return [
                EffectParam(label: L("かたまり"), range: 8...64, defaultValue: 16, perPoint: 0.1, step: 1, format: { String(format: "%.0f px", $0) }),
                EffectParam(label: L("動きの強さ"), range: 0...4, defaultValue: 1.5, perPoint: 0.005, format: pc),
                EffectParam(label: L("今の絵を混ぜる"), range: 0...1, defaultValue: 0.06, format: pc),
                EffectParam(label: L("色にじみ"), range: 0...1, defaultValue: 0.3, format: pc),
                EffectParam(label: L("拍で元に戻す"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("何拍ごと"), range: 1...32, defaultValue: 8, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 拍"), $0) }),
            ]
        case .ascii:
            return [
                EffectParam(label: L("字の大きさ"), range: 6...60, defaultValue: 16, perPoint: 0.05, format: px, animRange: 10...30),
                EffectParam(label: L("字"), range: 0...3, defaultValue: 0, choices: [L("記号"), L("ブロック"), L("0 と 1"), L("カタカナ")]),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("元の色"), L("1 色"), L("緑の画面")]),
                EffectParam(label: L("コントラスト"), range: 0.2...3, defaultValue: 1.3, perPoint: 0.005, format: pc),
                EffectParam(label: L("背景"), range: 0...1, defaultValue: 0, format: pc),
            ]
        case .dither:
            return [
                EffectParam(label: L("色の数"), range: 2...8, defaultValue: 2, perPoint: 0.03, step: 1, format: { String(format: L("%.0f 色"), $0) }),
                EffectParam(label: L("色の組"), range: 0...4, defaultValue: 0, choices: [L("白黒"), L("ゲーム機の緑"), L("4 色の昔のパソコン"), L("元の色を減らす"), L("パレット")]),
                EffectParam(label: L("点の大きさ"), range: 1...12, defaultValue: 3, perPoint: 0.03, format: px),
                EffectParam(label: L("並び"), range: 0...1, defaultValue: 0, choices: [L("規則正しく"), L("ざらざら")]),
                EffectParam(label: L("コントラスト"), range: 0.3...3, defaultValue: 1.2, perPoint: 0.005, format: pc),
            ]
        case .voronoiGlass:
            return [
                EffectParam(label: L("片の数"), range: 4...400, defaultValue: 40, perPoint: 0.3, format: { String(format: "%.0f", $0) }),
                EffectParam(label: L("ずれ"), range: 0...1, defaultValue: 0.35, format: pc, animRange: 0...0.8),
                EffectParam(label: L("動く速さ"), range: 0...3, defaultValue: 0.4, perPoint: 0.004),
                EffectParam(label: L("縁の線"), range: 0...1, defaultValue: 0.3, format: pc),
                EffectParam(label: L("屈折"), range: 0...1, defaultValue: 0.4, format: pc),
                EffectParam(label: L("色ずれ"), range: 0...1, defaultValue: 0.3, format: pc),
                EffectParam(label: L("縁の明るさ"), range: 0...1, defaultValue: 0.9, format: pc),
            ]
        case .blur:
            return [
                EffectParam(label: L("量"), range: 0...200, defaultValue: 12, perPoint: 0.2, format: px, animRange: 0...40),
                EffectParam(label: L("種類"), range: 0...2, defaultValue: 0, choices: [L("ふつう"), L("横だけ"), L("縦だけ")]),
                EffectParam(label: L("明るい所を残す"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.8),
                EffectParam(label: L("端"), range: 0...1, defaultValue: 0, choices: [L("のばす"), L("透明")]),
            ]
        case .lens:
            return [
                EffectParam(label: L("種類"), range: 0...4, defaultValue: 0,
                            choices: [L("魚眼（ふくらむ）"), L("へこむ（糸巻き）"), L("渦"), L("虫めがね"), L("波打つレンズ")]),
                EffectParam(label: L("強さ"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...0.8),
                EffectParam(label: L("大きさ"), range: 0.1...1.5, defaultValue: 0.6, format: pc, animRange: 0.3...1),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("色のにじみ"), range: 0...1, defaultValue: 0.2, format: pc, animRange: 0...0.6),
                EffectParam(label: L("端"), range: 0...2, defaultValue: 0, choices: [L("のばす"), L("折り返す"), L("透明")]),
            ]
        case .polar:
            return [
                EffectParam(label: L("向き"), range: 0...1, defaultValue: 0, choices: [L("輪にする"), L("ほどく")]),
                EffectParam(label: L("回す"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 0, perPoint: 0.5, format: degs, animRange: -45...45),
                EffectParam(label: L("巻く回数"), range: 1...8, defaultValue: 1, perPoint: 0.03, step: 1, format: { String(format: L("%.0f 回"), $0) }, animRange: 1...4),
                EffectParam(label: L("半径のずれ"), range: -1...1, defaultValue: 0, perPoint: 0.003, format: { String(format: "%+.2f", $0) }, animRange: -0.5...0.5),
                EffectParam(label: L("半径の流れる速さ"), range: -2...2, defaultValue: 0, perPoint: 0.004,
                            format: { String(format: "%+.2f", $0) }, animRange: -0.5...0.5),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("つなぎ目を鏡に"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("内と外を入れ替える"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .tile:
            let n: (Double) -> String = { String(format: "%.2f", $0) }
            return [
                EffectParam(label: L("横の数"), range: 1...16, defaultValue: 3, perPoint: 0.01, format: n, animRange: 1...6),
                EffectParam(label: L("縦の数"), range: 1...16, defaultValue: 3, perPoint: 0.01, format: n, animRange: 1...6),
                EffectParam(label: L("そろえる（縦の数＝横の数）"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("鏡にする"), range: 0...3, defaultValue: 0, choices: [L("しない"), L("横"), L("縦"), L("両方")]),
                EffectParam(label: L("段のずれ"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.5),
                EffectParam(label: L("流れる速さ（横）"), range: -2...2, defaultValue: 0, perPoint: 0.004, format: { String(format: L("%+.2f 枚/秒"), $0) }, animRange: -0.5...0.5),
                EffectParam(label: L("流れる速さ（縦）"), range: -2...2, defaultValue: 0, perPoint: 0.004, format: { String(format: L("%+.2f 枚/秒"), $0) }, animRange: -0.5...0.5),
                EffectParam(label: L("すき間"), range: 0...0.3, defaultValue: 0, format: pc, animRange: 0...0.15),
                EffectParam(label: L("1 枚ずつ回す"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg, animRange: 0...360),
            ]
        case .keyer:
            return [
                EffectParam(label: L("何で抜く"), range: 0...2, defaultValue: 0, choices: [L("暗い所"), L("明るい所"), L("色")]),
                EffectParam(label: L("しきい値"), range: 0...1, defaultValue: 0.25, format: pc, animRange: 0...0.6),
                EffectParam(label: L("やわらかさ"), range: 0...0.5, defaultValue: 0.1, format: pc, animRange: 0.02...0.3),
                EffectParam(label: L("色の広さ"), range: 0...1, defaultValue: 0.35, format: pc, animRange: 0.15...0.6),
                EffectParam(label: L("色かぶりを取る"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("逆にする"), range: 0...1, defaultValue: 0, isToggle: true),
                EffectParam(label: L("抜いた形を見る"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .ledWall:
            return [
                EffectParam(label: L("マスの大きさ"), range: 4...80, defaultValue: 14, perPoint: 0.1, format: px, animRange: 8...40),
                EffectParam(label: L("形"), range: 0...2, defaultValue: 0, choices: [L("丸い粒"), L("RGB の縦 3 本"), L("四角")]),
                EffectParam(label: L("粒の大きさ"), range: 0.3...1, defaultValue: 0.8, format: pc, animRange: 0.5...1),
                EffectParam(label: L("明るさ"), range: 0.5...4, defaultValue: 1.6, perPoint: 0.005, format: pc, animRange: 1...2.5),
                EffectParam(label: L("にじみ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("パネルの継ぎ目"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.6),
                EffectParam(label: L("すき間を透明に"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .slices:
            return [
                EffectParam(label: L("向き"), range: 0...1, defaultValue: 0, choices: [L("横の帯"), L("縦の帯")]),
                EffectParam(label: L("帯の数"), range: 2...80, defaultValue: 12, perPoint: 0.05, step: 1, format: { String(format: "%.0f", $0) }, animRange: 4...40),
                EffectParam(label: L("ずれ"), range: 0...1, defaultValue: 0.15, format: pc, animRange: 0...0.4),
                EffectParam(label: L("ずらす形"), range: 0...3, defaultValue: 0, choices: [L("ランダム"), L("互い違い"), L("波"), L("階段")]),
                EffectParam(label: L("変わる速さ"), range: 0...8, defaultValue: 2, perPoint: 0.01, format: { String(format: L("%.1f 回/秒"), $0) }, animRange: 0...6),
                EffectParam(label: L("なめらかに"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
                EffectParam(label: L("帯の幅をばらばらに"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("色もずらす"), range: 0...1, defaultValue: 0.2, format: pc, animRange: 0...0.6),
                EffectParam(label: L("端"), range: 0...2, defaultValue: 0, choices: [L("折り返す"), L("のばす"), L("透明")]),
            ]
        case .shake:
            return [
                EffectParam(label: L("ゆれ"), range: 0...200, defaultValue: 20, perPoint: 0.2, format: px, animRange: 0...60),
                EffectParam(label: L("速さ"), range: 0.2...30, defaultValue: 6, perPoint: 0.03, format: { String(format: L("%.1f 回/秒"), $0) }, animRange: 2...12),
                EffectParam(label: L("種類"), range: 0...3, defaultValue: 0, choices: [L("なめらか"), L("がたがた"), L("横だけ"), L("縦だけ")]),
                EffectParam(label: L("回る"), range: 0...20, defaultValue: 1, perPoint: 0.05, format: { String(format: "%.1f°", $0) }, animRange: 0...5),
                EffectParam(label: L("ズームの脈"), range: 0...0.5, defaultValue: 0, format: pc, animRange: 0...0.15),
                EffectParam(label: L("ぶれ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("端"), range: 0...3, defaultValue: 3, choices: [L("のばす"), L("折り返す"), L("透明"), L("少し拡大して隠す")]),
            ]
        case .film:
            return [
                EffectParam(label: L("粒子"), range: 0...1, defaultValue: 0.35, format: pc, animRange: 0...0.8),
                EffectParam(label: L("粒の大きさ"), range: 1...6, defaultValue: 1.5, perPoint: 0.01, format: px, animRange: 1...3),
                EffectParam(label: L("周辺を暗く"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...0.8),
                EffectParam(label: L("周辺の広さ"), range: 0.2...1.5, defaultValue: 0.9, format: pc, animRange: 0.5...1.2),
                EffectParam(label: L("傷"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("ごみ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("ちらつき"), range: 0...1, defaultValue: 0.25, format: pc, animRange: 0...0.6),
                EffectParam(label: L("ゆれ"), range: 0...1, defaultValue: 0.15, format: pc, animRange: 0...0.5),
                EffectParam(label: L("色あせ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("コマ数"), range: 6...60, defaultValue: 24, perPoint: 0.05, step: 1,
                            format: { String(format: "%.0f fps", $0) }, animRange: 12...24),
            ]
        case .tiltShift:
            return [
                EffectParam(label: L("ぼかし"), range: 0...80, defaultValue: 18, perPoint: 0.1, format: px, animRange: 6...40),
                EffectParam(label: L("帯の位置"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("帯の幅"), range: 0...1, defaultValue: 0.25, format: pc, animRange: 0.1...0.4),
                EffectParam(label: L("ぼけ始めのやわらかさ"), range: 0.01...1, defaultValue: 0.4, format: pc, animRange: 0.2...0.7),
                EffectParam(label: L("角度"), range: -90...90, defaultValue: 0, perPoint: 0.3, format: deg, animRange: -20...20),
                EffectParam(label: L("形"), range: 0...1, defaultValue: 0, choices: [L("帯"), L("丸")]),
                EffectParam(label: L("彩度"), range: 0...2, defaultValue: 1.3, format: pc, animRange: 1...1.6),
                EffectParam(label: L("コントラスト"), range: 0...2, defaultValue: 1.1, format: pc, animRange: 1...1.3),
            ]
        case .emboss:
            return [
                EffectParam(label: L("強さ"), range: 0...8, defaultValue: 2, perPoint: 0.01, format: pc, animRange: 1...4),
                EffectParam(label: L("光の向き"), range: 0...360, defaultValue: 135, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("光の回る速さ"), range: -180...180, defaultValue: 0, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("太さ"), range: 0.5...8, defaultValue: 2, perPoint: 0.02, format: px, animRange: 1...4),
                EffectParam(label: L("色の残し方"), range: 0...2, defaultValue: 0, choices: [L("灰色の浮き彫り"), L("元の色に重ねる"), L("金属")]),
                EffectParam(label: L("元の絵"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.5),
                EffectParam(label: L("なめらかに"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
            ]
        case .stretch:
            return [
                EffectParam(label: L("向き"), range: 0...4, defaultValue: 0, choices: [L("右へ"), L("左へ"), L("下へ"), L("上へ"), L("両側へ")]),
                EffectParam(label: L("位置"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("位置の揺れ"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.5),
                EffectParam(label: L("揺れの細かさ"), range: 1...60, defaultValue: 8, perPoint: 0.05, format: { String(format: "%.1f", $0) }, animRange: 3...20),
                EffectParam(label: L("揺れの流れる速さ"), range: -4...4, defaultValue: 0.5, perPoint: 0.005,
                            format: { String(format: "%+.2f", $0) }, animRange: -1...1),
                EffectParam(label: L("なじませ"), range: 0...0.5, defaultValue: 0, format: pc, animRange: 0...0.2),
                EffectParam(label: L("筋を足す"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
            ]
        case .displace:
            return [
                EffectParam(label: L("ずれ"), range: 0...300, defaultValue: 40, perPoint: 0.3, format: px, animRange: 0...120),
                EffectParam(label: L("角度"), range: 0...360, defaultValue: 45, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("何でずらす"), range: 0...2, defaultValue: 0, choices: [L("明るさ"), L("赤と緑"), L("輪郭")]),
                EffectParam(label: L("ぼかしてから"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
                EffectParam(label: L("真ん中の明るさ"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("色のずれ"), range: 0...1, defaultValue: 0.2, format: pc, animRange: 0...0.6),
                EffectParam(label: L("端"), range: 0...2, defaultValue: 1, choices: [L("のばす"), L("折り返す"), L("透明")]),
            ]
        case .droste:
            return [
                EffectParam(label: L("縮む割合"), range: 0.3...0.95, defaultValue: 0.7, format: pc, animRange: 0.5...0.85),
                EffectParam(label: L("数"), range: 1...12, defaultValue: 6, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 2...8),
                EffectParam(label: L("回す"), range: -45...45, defaultValue: 0, perPoint: 0.2, format: deg, animRange: -15...15),
                EffectParam(label: L("回る速さ"), range: -90...90, defaultValue: 0, perPoint: 0.3, format: degs, animRange: -20...20),
                EffectParam(label: L("寄っていく速さ"), range: -2...2, defaultValue: 0.25, perPoint: 0.004,
                            format: { String(format: L("%+.2f 段/秒"), $0) }, animRange: -0.6...0.6),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("枠"), range: 0...0.1, defaultValue: 0.004, perPoint: 0.0003, format: pc, animRange: 0...0.02),
                EffectParam(label: L("形"), range: 0...1, defaultValue: 0, choices: [L("四角"), L("丸")]),
                EffectParam(label: L("外も埋める"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        // ===== ジェネレーター =====
        case .reactionDiffusion:
            return [
                // 模様を途中で変えると、育った模様がいったん消えて、しばらく真っ暗になる。サイコロでは変えない
                EffectParam(label: L("模様"), range: 0...4, defaultValue: 0, choices: [L("珊瑚"), L("迷路"), L("斑点"), L("指紋"), L("分裂")],
                            noDice: true),
                EffectParam(label: L("育つ速さ"), range: 1...40, defaultValue: 12, perPoint: 0.1, step: 1, format: { String(format: "%.0f", $0) },
                            animRange: 8...28),
                // 大きい模様はなかなか育たない（サイコロ直後に暗いまま）
                EffectParam(label: L("模様の大きさ"), range: 1...6, defaultValue: 2.5, perPoint: 0.01, format: { String(format: "%.1f", $0) },
                            animRange: 1.5...4),
                EffectParam(label: L("音で乱す（アタック・低音）"), range: 0...1, defaultValue: 0.6, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...1, defaultValue: 1, choices: [L("1 色"), L("パレット")]),
                EffectParam(label: L("明るさ"), range: 0...2, defaultValue: 1, format: pc, animRange: 0.7...1.5),
                // 種のまき方はやり直したときだけ効く（サイコロでは変えない）
                EffectParam(label: L("種のまき方"), range: 0...2, defaultValue: 1, choices: [L("真ん中"), L("ばらばら"), L("帯")], noDice: true),
                EffectParam(label: L("変わり続ける"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("音で光る"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("流れ（渦に乗って動く）"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.9),
                // 枯れるが強く寿命が短いと、育つ前に消えて真っ暗になる
                EffectParam(label: L("枯れる（育っては死ぬ）"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...0.6),
                EffectParam(label: L("寿命"), range: 1...30, defaultValue: 6, perPoint: 0.05, format: { String(format: L("%.1f 秒"), $0) },
                            animRange: 4...20),
                EffectParam(label: L("穴が開く速さ（変わり続ける）"), range: 0.3...10, defaultValue: 3, perPoint: 0.02, format: { String(format: L("%.1f 秒かけて"), $0) }),
            ]
        case .laser:
            return [
                EffectParam(label: L("本数"), range: 1...32, defaultValue: 8, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 本"), $0) }),
                EffectParam(label: L("扇の広がり"), range: 0...180, defaultValue: 90, perPoint: 0.3, format: deg, animRange: 20...140),
                EffectParam(label: L("振れる速さ"), range: 0...4, defaultValue: 0.6, perPoint: 0.004),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 0, perPoint: 0.5, format: degs),
                EffectParam(label: L("出る所"), range: 0...3, defaultValue: 0, choices: [L("下"), L("上"), L("真ん中"), L("左右")]),
                EffectParam(label: L("太さ"), range: 0.5...12, defaultValue: 2.5, perPoint: 0.02, format: px),
                EffectParam(label: L("もや"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("拍で点滅"), range: 0...1, defaultValue: 0, isToggle: true),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), L("虹色"), L("パレット")]),
                EffectParam(label: L("明るさ"), range: 0...3, defaultValue: 1.2, perPoint: 0.005, format: pc),
                EffectParam(label: L("長さ"), range: 0.1...1.5, defaultValue: 1.2, perPoint: 0.003, format: pc),
            ]
        case .synthwave:
            return [
                EffectParam(label: L("速さ"), range: -4...4, defaultValue: 1, perPoint: 0.005, format: { String(format: "%+.2f", $0) }),
                EffectParam(label: L("山の高さ"), range: 0...1.5, defaultValue: 0.6, format: pc, animRange: 0.2...1),
                EffectParam(label: L("格子の細かさ"), range: 2...40, defaultValue: 12, perPoint: 0.05, format: { String(format: "%.0f", $0) }),
                EffectParam(label: L("線の太さ"), range: 0.5...6, defaultValue: 1.5, perPoint: 0.02, format: px),
                EffectParam(label: L("太陽"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("視点の高さ"), range: 0.1...2, defaultValue: 0.6, perPoint: 0.003, format: pc),
                EffectParam(label: L("霧"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("うねり"), range: 0...1, defaultValue: 0.2, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...1, defaultValue: 0, choices: [L("パレット"), L("1 色")]),
            ]
        case .logoParticles:
            return [
                EffectParam(label: L("粒の数"), range: 500...30000, defaultValue: 8000, perPoint: 20, step: 1, format: { String(format: "%.0f", $0) }),
                EffectParam(label: L("粒の大きさ"), range: 0.5...10, defaultValue: 2.5, perPoint: 0.02, format: px),
                EffectParam(label: L("散らす"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.8),
                EffectParam(label: L("戻る速さ"), range: 0...4, defaultValue: 1.5, perPoint: 0.005),
                EffectParam(label: L("ゆらぎ"), range: 0...1, defaultValue: 0.15, format: pc),
                EffectParam(label: L("大きさ"), range: 0.2...1.5, defaultValue: 1.0, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("元の色"), L("1 色"), L("パレット")]),
                EffectParam(label: L("光"), range: 0...1, defaultValue: 0.4, format: pc),
                EffectParam(label: L("散り方"), range: 0...2, defaultValue: 0, choices: [L("爆発"), L("風"), L("渦")]),
            ]
        case .metaballs:
            return [
                EffectParam(label: L("数"), range: 2...16, defaultValue: 7, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }),
                EffectParam(label: L("大きさ"), range: 0.05...0.5, defaultValue: 0.18, format: pc),
                EffectParam(label: L("速さ"), range: 0...3, defaultValue: 0.5, perPoint: 0.004),
                EffectParam(label: L("くっつき"), range: 0.2...3, defaultValue: 1, perPoint: 0.005, format: pc),
                EffectParam(label: L("縁の光"), range: 0...1, defaultValue: 0.6, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット"), L("虹色")]),
                EffectParam(label: L("中の明るさ"), range: 0...1, defaultValue: 0.6, format: pc),
                EffectParam(label: L("ぼかし"), range: 0...1, defaultValue: 0.1, format: pc),
            ]
        case .starfield:
            return [
                EffectParam(label: L("星の数"), range: 0.2...4, defaultValue: 1, perPoint: 0.005, format: pc),
                EffectParam(label: L("速さ"), range: -4...8, defaultValue: 1.5, perPoint: 0.005, format: { String(format: "%+.2f", $0) }, animRange: 0.5...4),
                EffectParam(label: L("筋の長さ"), range: 0...1, defaultValue: 0.4, format: pc),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("回る速さ"), range: -90...90, defaultValue: 0, perPoint: 0.3, format: degs),
                EffectParam(label: L("色の付け方"), range: 0...3, defaultValue: 0, choices: [L("白"), L("虹色"), L("パレット"), L("1 色")]),
                EffectParam(label: L("星の大きさ"), range: 0.5...4, defaultValue: 1.2, perPoint: 0.005, format: pc),
                EffectParam(label: L("奥の暗さ"), range: 0...1, defaultValue: 0.5, format: pc),
            ]
        case .fractal:
            return [
                EffectParam(label: L("種類"), range: 0...2, defaultValue: 0, choices: [L("マンデルブロ"), L("ジュリア"), L("バーニングシップ")]),
                EffectParam(label: L("潜る速さ"), range: 0...1, defaultValue: 0.25, format: pc),
                EffectParam(label: L("回る速さ"), range: -45...45, defaultValue: 3, perPoint: 0.2, format: degs),
                // 細かさはくり返しの回数（重さに効く）
                EffectParam(label: L("細かさ"), range: 32...512, defaultValue: 160, perPoint: 0.5, step: 1, format: { String(format: "%.0f", $0) },
                            animRange: 96...256),
                EffectParam(label: L("色の回り"), range: 0...4, defaultValue: 1, perPoint: 0.005, format: pc, animRange: 0.5...2.5),
                EffectParam(label: L("色の流れ"), range: -2...2, defaultValue: 0.2, perPoint: 0.005, format: { String(format: "%+.2f", $0) }),
                EffectParam(label: L("ジュリアの形"), range: 0...1, defaultValue: 0.35, format: pc),
                EffectParam(label: L("ジュリアが変わる速さ"), range: 0...1, defaultValue: 0.05, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...1, defaultValue: 0, choices: [L("パレット"), L("虹色")]),
                EffectParam(label: L("潜る場所"), range: 0...2, defaultValue: 0, choices: [L("渦"), L("谷"), L("螺旋")]),
            ]
        case .ripples:
            return [
                EffectParam(label: L("落ちる数"), range: 0...8, defaultValue: 0.6, perPoint: 0.01, format: { String(format: L("%.1f /秒"), $0) }),
                EffectParam(label: L("拍で落とす"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("波の速さ"), range: 0.05...1, defaultValue: 0.25, format: pc),
                EffectParam(label: L("波の細かさ"), range: 4...80, defaultValue: 30, perPoint: 0.1, format: { String(format: "%.0f", $0) }),
                EffectParam(label: L("消えていく速さ"), range: 0.2...4, defaultValue: 1.2, perPoint: 0.005),
                EffectParam(label: L("光"), range: 0...2, defaultValue: 1, format: pc),
                EffectParam(label: L("色の付け方"), range: 0...1, defaultValue: 0, choices: [L("1 色"), L("パレット")]),
                EffectParam(label: L("水の濃さ"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("音（アタック）で落とす"), range: 0...1, defaultValue: 0, format: pc),
            ]
        case .lightning:
            return [
                // 頻度と残る時間で、同時に描く稲妻の数（重さ）が決まる
                EffectParam(label: L("頻度"), range: 0...10, defaultValue: 1, perPoint: 0.01, format: { String(format: L("%.1f /秒"), $0) },
                            animRange: 0.5...2.5),
                EffectParam(label: L("拍で走らせる"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("枝分かれ"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("ぎざぎざ"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("太さ"), range: 0.5...8, defaultValue: 2, perPoint: 0.02, format: px),
                EffectParam(label: L("光の広がり"), range: 0...1, defaultValue: 0.6, format: pc),
                EffectParam(label: L("向き"), range: 0...3, defaultValue: 0, choices: [L("上から下"), L("横"), L("真ん中から外"), L("どこでも")]),
                EffectParam(label: L("残る時間"), range: 0.05...1.5, defaultValue: 0.5, perPoint: 0.002, format: { String(format: L("%.2f 秒"), $0) },
                            animRange: 0.15...0.8),
                EffectParam(label: L("色の付け方"), range: 0...1, defaultValue: 0, choices: [L("1 色"), L("パレット")]),
                EffectParam(label: L("音（アタック）で走らせる"), range: 0...1, defaultValue: 0, format: pc),
            ]
        case .growth:
            return [
                // 種類を変えると、描いた線が消えて最初から育て直しになる（菌糸は枝分かれが 3 倍で重い）。サイコロでは変えない
                EffectParam(label: L("種類"), range: 0...2, defaultValue: 0, choices: [L("回路"), L("枝"), L("菌糸")], noDice: true),
                // 数は重さに効く（60 で 5 倍）
                EffectParam(label: L("数"), range: 1...60, defaultValue: 12, perPoint: 0.05, step: 1, format: { String(format: "%.0f", $0) },
                            animRange: 6...24),
                EffectParam(label: L("伸びる速さ"), range: 0.1...4, defaultValue: 1, perPoint: 0.004),
                // 枝分かれが多い・太いと線の数と塗る量が増えて重くなる
                EffectParam(label: L("枝分かれ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0.1...0.6),
                EffectParam(label: L("消えていく速さ"), range: 0...1, defaultValue: 0.15, format: pc),
                EffectParam(label: L("太さ"), range: 0.5...6, defaultValue: 1.5, perPoint: 0.02, format: px, animRange: 0.8...3),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット"), L("虹色")]),
                EffectParam(label: L("光"), range: 0...1, defaultValue: 0.5, format: pc),
                EffectParam(label: L("曲がり"), range: 0...1, defaultValue: 0.5, format: pc),
            ]
        // ===== ジェネレーター（第 2 弾） =====
        case .plasma:
            return [
                EffectParam(label: L("大きさ"), range: 0.3...6, defaultValue: 1.5, perPoint: 0.01, format: { String(format: "%.2f", $0) }, animRange: 0.8...3),
                EffectParam(label: L("速さ"), range: 0...4, defaultValue: 1, perPoint: 0.005, animRange: 0.3...2),
                EffectParam(label: L("ゆがみ"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...0.8),
                EffectParam(label: L("色の付け方"), range: 0...3, defaultValue: 0, choices: [L("虹色"), L("パレット"), L("パレットの帯"), L("白黒")]),
                EffectParam(label: L("色の回る速さ"), range: -2...2, defaultValue: 0.2, perPoint: 0.005, format: { String(format: "%+.2f", $0) }, animRange: -0.5...0.5),
                EffectParam(label: L("帯にする（段の数）"), range: 0...12, defaultValue: 0, perPoint: 0.05, step: 1,
                            format: { $0 < 0.5 ? L("なめらか") : String(format: L("%.0f 段"), $0) }, animRange: 0...8),
                EffectParam(label: L("コントラスト"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
            ]
        case .aurora:
            return [
                EffectParam(label: L("速さ"), range: 0...4, defaultValue: 0.6, perPoint: 0.005, animRange: 0.2...1.5),
                EffectParam(label: L("高さ（カーテンの長さ）"), range: 0.2...1, defaultValue: 0.6, format: pc, animRange: 0.3...0.9),
                EffectParam(label: L("うねり"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.1...0.9),
                EffectParam(label: L("すじの細かさ"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("カーテンの枚数"), range: 1...4, defaultValue: 3, perPoint: 0.03, step: 1, format: { String(format: L("%.0f 枚"), $0) }, animRange: 1...4),
                EffectParam(label: L("明るさ"), range: 0...3, defaultValue: 1.2, perPoint: 0.005, format: pc, animRange: 0.5...2, noDice: true),
                EffectParam(label: L("星を出す"), range: 0...1, defaultValue: 1, isToggle: true),
            ]
        case .nebula:
            return [
                EffectParam(label: L("大きさ"), range: 0.2...4, defaultValue: 1, perPoint: 0.005, format: { String(format: "%.2f", $0) }, animRange: 0.6...2),
                EffectParam(label: L("速さ"), range: 0...2, defaultValue: 0.3, perPoint: 0.003, animRange: 0.1...1),
                EffectParam(label: L("渦の強さ"), range: 0...2, defaultValue: 1, perPoint: 0.005, format: pc, animRange: 0.3...1.6),
                EffectParam(label: L("流れる向き"), range: 0...360, defaultValue: 90, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("流れる速さ"), range: 0...1, defaultValue: 0.08, format: pc, animRange: 0...0.4),
                EffectParam(label: L("濃さ（煙の量）"), range: 0...1, defaultValue: 0.45, format: pc, animRange: 0.3...0.8, noDice: true),
                EffectParam(label: L("コントラスト"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.9),
                EffectParam(label: L("色の付け方"), range: 0...3, defaultValue: 0, choices: [L("パレット"), L("虹色"), L("炎"), L("氷")]),
                EffectParam(label: L("星を出す"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .truchet:
            return [
                EffectParam(label: L("マスの数（縦）"), range: 2...40, defaultValue: 10, perPoint: 0.05, step: 1, format: { String(format: "%.0f", $0) }, animRange: 4...20),
                EffectParam(label: L("形"), range: 0...2, defaultValue: 0, choices: [L("曲線"), L("斜め線"), L("三角")]),
                EffectParam(label: L("線の太さ"), range: 0.02...0.5, defaultValue: 0.12, format: pc, animRange: 0.04...0.3),
                EffectParam(label: L("向きを変える速さ"), range: 0...4, defaultValue: 0.3, perPoint: 0.005, animRange: 0...2),
                EffectParam(label: L("流れる向き"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("流れる速さ"), range: 0...2, defaultValue: 0.1, perPoint: 0.003, format: { String(format: L("%.2f マス/秒"), $0) }, animRange: 0...0.8),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("塗り分ける"), range: 0...1, defaultValue: 0, isToggle: true),
            ]
        case .hexGrid:
            return [
                EffectParam(label: L("大きさ（縦に入る数）"), range: 3...60, defaultValue: 12, perPoint: 0.05, format: { String(format: "%.0f", $0) }, animRange: 6...24),
                EffectParam(label: L("すき間"), range: 0...0.5, defaultValue: 0.08, format: pc, animRange: 0.02...0.3),
                EffectParam(label: L("角の丸み"), range: 0...1, defaultValue: 0.15, format: pc, animRange: 0...1),
                EffectParam(label: L("光り方"), range: 0...3, defaultValue: 0, choices: [L("波"), L("ノイズ"), L("ランダム"), L("流れる")]),
                EffectParam(label: L("速さ"), range: 0...4, defaultValue: 1, perPoint: 0.005, animRange: 0.3...2.5),
                EffectParam(label: L("光る量"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.9, noDice: true),
                EffectParam(label: L("ふち取りだけ"), range: 0...1, defaultValue: 0, isToggle: true),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット（明るさで混ぜる）"), L("虹色（マスごと）")]),
                EffectParam(label: L("回転"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg, animRange: 0...60),
            ]
        case .codeRain:
            return [
                EffectParam(label: L("文字の大きさ（縦に入る行数）"), range: 10...120, defaultValue: 40, perPoint: 0.1, step: 1, format: { String(format: L("%.0f 行"), $0) }, animRange: 20...70),
                EffectParam(label: L("落ちる速さ"), range: 0...4, defaultValue: 1, perPoint: 0.005, animRange: 0.4...2.5),
                EffectParam(label: L("尾の長さ"), range: 0.05...1, defaultValue: 0.4, format: pc, animRange: 0.15...0.8),
                EffectParam(label: L("列の濃さ"), range: 0...1, defaultValue: 0.6, format: pc, animRange: 0.2...1, noDice: true),
                EffectParam(label: L("文字の変わる速さ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0.1...0.8),
                EffectParam(label: L("先頭の白さ"), range: 0...1, defaultValue: 0.85, format: pc, animRange: 0.3...1),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("向き"), range: 0...3, defaultValue: 0, choices: [L("下へ流れる"), L("上へ流れる"), L("右へ流れる"), L("左へ流れる")]),
            ]
        case .wireframe:
            return [
                EffectParam(label: L("形"), range: 0...6, defaultValue: 0,
                            choices: [L("立方体"), L("正四面体"), L("正八面体"), L("正二十面体"), L("球"), L("トーラス"), L("ピラミッド")]),
                EffectParam(label: L("大きさ"), range: 0.1...1.5, defaultValue: 0.8, format: pc, animRange: 0.5...1.2),
                EffectParam(label: L("回る速さ X"), range: -180...180, defaultValue: 20, perPoint: 0.5, format: degs, animRange: -90...90),
                EffectParam(label: L("回る速さ Y"), range: -180...180, defaultValue: 35, perPoint: 0.5, format: degs, animRange: -90...90),
                EffectParam(label: L("回る速さ Z"), range: -180...180, defaultValue: 0, perPoint: 0.5, format: degs, animRange: -90...90),
                EffectParam(label: L("線の太さ"), range: 0.5...12, defaultValue: 2.5, perPoint: 0.02, format: px, animRange: 1...6),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("奥を暗く"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("遠近"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), L("虹色（辺ごと）"), L("奥行きでパレット")]),
                EffectParam(label: L("数（入れ子）"), range: 1...5, defaultValue: 1, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...4),
            ]
        case .moire:
            return [
                EffectParam(label: L("形"), range: 0...3, defaultValue: 0, choices: [L("輪と輪"), L("線と線"), L("輪と線"), L("放射と放射")]),
                EffectParam(label: L("細かさ"), range: 5...200, defaultValue: 40, perPoint: 0.2, format: { String(format: "%.0f", $0) }, animRange: 30...120),
                EffectParam(label: L("中心の離れ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0.05...0.6),
                EffectParam(label: L("回る速さ"), range: -90...90, defaultValue: 15, perPoint: 0.3, format: degs, animRange: -45...45),
                EffectParam(label: L("太さ（線と地の割合）"), range: 0.1...0.9, defaultValue: 0.5, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("組の数"), range: 2...3, defaultValue: 2, perPoint: 0.02, step: 1, format: { String(format: "%.0f", $0) }, animRange: 2...3),
                EffectParam(label: L("ふくらむ速さ"), range: -4...4, defaultValue: 0.5, perPoint: 0.005, format: { String(format: "%+.2f", $0) }, animRange: -2...2),
                EffectParam(label: L("重ね方"), range: 0...1, defaultValue: 0, choices: [L("重なりを消す（XOR）"), L("足す")]),
                EffectParam(label: L("やわらかさ"), range: 0...1, defaultValue: 0.2, format: pc, animRange: 0...0.8),
            ]
        // ===== ジェネレーター（第 3 弾） =====
        case .sunburst:
            return [
                EffectParam(label: L("本数"), range: 2...64, defaultValue: 16, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 本"), $0) }, animRange: 6...32),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 15, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("帯の太さ"), range: 0.05...0.95, defaultValue: 0.5, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("ねじれ"), range: -2...2, defaultValue: 0, perPoint: 0.005, format: { String(format: "%+.2f", $0) }, animRange: -1...1),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の穴"), range: 0...0.8, defaultValue: 0, format: pc, animRange: 0...0.4),
                EffectParam(label: L("外へ消える"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("やわらかさ"), range: 0...1, defaultValue: 0.1, format: pc, animRange: 0...0.6),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット（帯ごと）"), L("虹色")]),
                EffectParam(label: L("脈打つ"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.8),
                EffectParam(label: L("脈打つ速さ"), range: 0...4, defaultValue: 1, perPoint: 0.005, animRange: 0.3...2),
            ]
        case .ridgeLines:
            return [
                EffectParam(label: L("線の数"), range: 8...80, defaultValue: 32, perPoint: 0.1, step: 1, format: { String(format: "%.0f", $0) }, animRange: 16...60),
                EffectParam(label: L("山の高さ"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.2...0.9),
                EffectParam(label: L("山の細かさ"), range: 0.5...8, defaultValue: 2.5, perPoint: 0.01, format: { String(format: "%.1f", $0) }, animRange: 1...5),
                EffectParam(label: L("流れる速さ"), range: -2...2, defaultValue: 0.3, perPoint: 0.004, format: { String(format: "%+.2f", $0) }, animRange: -1...1),
                EffectParam(label: L("真ん中に寄せる"), range: 0...1, defaultValue: 0.7, format: pc, animRange: 0.3...1),
                EffectParam(label: L("線の太さ"), range: 0.5...8, defaultValue: 2, perPoint: 0.02, format: px, animRange: 1...4),
                EffectParam(label: L("隠す（手前の山で奥を隠す）"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("遠近"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), L("パレット（奥行き）"), L("虹色")]),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
            ]
        case .bokeh:
            return [
                EffectParam(label: L("数"), range: 3...120, defaultValue: 40, perPoint: 0.1, step: 1, format: { String(format: "%.0f", $0) }, animRange: 10...80),
                EffectParam(label: L("大きさ"), range: 0.01...0.3, defaultValue: 0.08, format: pc, animRange: 0.04...0.15),
                EffectParam(label: L("大きさのばらつき"), range: 0...1, defaultValue: 0.6, format: pc, animRange: 0...1),
                EffectParam(label: L("漂う速さ"), range: 0...2, defaultValue: 0.3, perPoint: 0.003, animRange: 0.1...1),
                EffectParam(label: L("またたき"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("ふちの強さ"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("形"), range: 0...2, defaultValue: 0, choices: [L("丸"), L("六角"), L("八角")]),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット"), L("虹色")]),
                EffectParam(label: L("明るさ"), range: 0...3, defaultValue: 1, perPoint: 0.005, format: pc, animRange: 0.5...2, noDice: true),
                EffectParam(label: L("奥行き"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
            ]
        case .spiral:
            return [
                EffectParam(label: L("腕の数"), range: 1...12, defaultValue: 2, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...6),
                EffectParam(label: L("巻きの強さ"), range: 0.5...20, defaultValue: 6, perPoint: 0.03, format: { String(format: "%.1f", $0) }, animRange: 2...12),
                EffectParam(label: L("回る速さ"), range: -360...360, defaultValue: 60, perPoint: 1, format: degs, animRange: -180...180),
                EffectParam(label: L("太さ"), range: 0.1...0.9, defaultValue: 0.5, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("形"), range: 0...2, defaultValue: 0, choices: [L("対数らせん"), L("等間隔のらせん"), L("輪（同心円が流れる）")]),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("やわらかさ"), range: 0...1, defaultValue: 0.1, format: pc, animRange: 0...0.6),
                EffectParam(label: L("色の付け方"), range: 0...3, defaultValue: 0,
                            choices: [L("2 色（パレットの最初と最後）"), L("パレット（腕ごと）"), L("虹色（角度）"), L("虹色（半径）")]),
                EffectParam(label: L("ゆがみ"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.6),
                EffectParam(label: L("トンネル"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
            ]
        case .voronoi:
            return [
                EffectParam(label: L("細胞の大きさ（縦に入る数）"), range: 2...40, defaultValue: 8, perPoint: 0.05, format: { String(format: "%.0f", $0) }, animRange: 4...16),
                EffectParam(label: L("動く速さ"), range: 0...2, defaultValue: 0.4, perPoint: 0.003, animRange: 0.1...1),
                EffectParam(label: L("描き方"), range: 0...3, defaultValue: 0, choices: [L("ふち取り（光る境目）"), L("塗り（細胞ごとの色）"), L("距離（中心が明るい玉）"), L("ひび割れ（細い黒い線）")]),
                EffectParam(label: L("ふちの太さ"), range: 0.01...0.5, defaultValue: 0.06, format: pc, animRange: 0.02...0.2),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("ばらつき"), range: 0...1, defaultValue: 1, format: pc, animRange: 0...1),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 1, choices: [L("1 色"), L("パレット（細胞ごと）"), L("虹色")]),
                EffectParam(label: L("脈打つ"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...1),
            ]
        case .lissajous:
            return [
                EffectParam(label: L("横の周波数"), range: 1...12, defaultValue: 3, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...6),
                EffectParam(label: L("縦の周波数"), range: 1...12, defaultValue: 2, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...6),
                EffectParam(label: L("位相の回る速さ"), range: -360...360, defaultValue: 30, perPoint: 1, format: degs, animRange: -120...120),
                EffectParam(label: L("ずれ（形がゆっくり変わる）"), range: -0.2...0.2, defaultValue: 0, perPoint: 0.0005, format: { String(format: "%+.3f", $0) }, animRange: -0.05...0.05),
                EffectParam(label: L("線の太さ"), range: 0.5...12, defaultValue: 2.5, perPoint: 0.02, format: px, animRange: 1...6),
                EffectParam(label: L("光る"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("残像の長さ"), range: 0.05...1, defaultValue: 1, format: pc, animRange: 0.2...1),
                EffectParam(label: L("大きさ"), range: 0.1...1.2, defaultValue: 0.8, format: pc, animRange: 0.5...1),
                EffectParam(label: L("奥行きで回す"), range: 0...1, defaultValue: 0, isToggle: true),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), L("虹色（曲線に沿って）"), L("パレット")]),
                EffectParam(label: L("本数"), range: 1...4, defaultValue: 1, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...4),
            ]
        case .fireworks:
            return [
                EffectParam(label: L("上がる数"), range: 0.2...6, defaultValue: 2.5, perPoint: 0.01, format: { String(format: L("%.1f 発/秒"), $0) }, animRange: 0.8...3),
                EffectParam(label: L("大きさ"), range: 0.1...0.8, defaultValue: 0.4, format: pc, animRange: 0.2...0.6),
                EffectParam(label: L("粒の数"), range: 16...120, defaultValue: 60, perPoint: 0.2, step: 1, format: { String(format: "%.0f", $0) }, animRange: 30...100),
                EffectParam(label: L("重さ"), range: 0...2, defaultValue: 0.6, perPoint: 0.004, format: pc, animRange: 0.2...1.2),
                EffectParam(label: L("尾の長さ"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("きらめき"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...1),
                EffectParam(label: L("上がる筋を出す"), range: 0...1, defaultValue: 1, isToggle: true),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("虹色（発ごと）"), L("パレット（発ごと）"), L("1 色")]),
                EffectParam(label: L("光る"), range: 0...2, defaultValue: 1, perPoint: 0.004, format: pc, animRange: 0.6...1.5),
                EffectParam(label: L("形"), range: 0...3, defaultValue: 0, choices: [L("丸"), L("輪"), L("しだれ"), L("二重")]),
            ]
        case .fire:
            return [
                EffectParam(label: L("高さ"), range: 0.1...1.2, defaultValue: 0.6, format: pc, animRange: 0.3...0.9),
                EffectParam(label: L("速さ"), range: 0...4, defaultValue: 1.5, perPoint: 0.005, animRange: 0.5...3),
                EffectParam(label: L("細かさ"), range: 0.5...6, defaultValue: 2, perPoint: 0.01, format: { String(format: "%.1f", $0) }, animRange: 1...4),
                EffectParam(label: L("ゆらぎ"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("幅"), range: 0.1...1, defaultValue: 1, format: pc, animRange: 0.3...1),
                EffectParam(label: L("色の付け方"), range: 0...3, defaultValue: 0, choices: [L("炎"), L("青い炎"), L("パレット"), L("1 色")]),
                EffectParam(label: L("火の粉"), range: 0...1, defaultValue: 0.4, format: pc, animRange: 0...1),
                EffectParam(label: L("煙"), range: 0...1, defaultValue: 0.2, format: pc, animRange: 0...0.8),
                EffectParam(label: L("向き"), range: 0...3, defaultValue: 0, choices: [L("上へ流れる"), L("下へ流れる"), L("左へ流れる"), L("右へ流れる")]),
            ]
        // ===== ジェネレーター（第 4 弾） =====
        case .ringEmitter:
            // 値の番号は RingEmitterSim.render と合わせる
            return [
                EffectParam(label: L("粒の数"), range: 1000...120_000, defaultValue: 40_000, perPoint: 100, step: 1000,
                            format: { String(format: "%.0f", $0) }, animRange: 10_000...60_000, noDice: true),
                EffectParam(label: L("円の大きさ"), range: 0.05...1.2, defaultValue: 0.42, format: pc, animRange: 0.3...0.5),
                EffectParam(label: L("縁の太さ"), range: 0...0.1, defaultValue: 0.015, perPoint: 0.0002, format: { String(format: "%.1f%%", $0 * 100) },
                            animRange: 0.005...0.04),
                EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.7),
                EffectParam(label: L("出る向き"), range: 0...2, defaultValue: 0, choices: [L("外へ"), L("内へ"), L("両方")]),
                EffectParam(label: L("出る勢い"), range: 0...1, defaultValue: 0.08, perPoint: 0.001, format: pc, animRange: 0...0.3),
                EffectParam(label: L("縁にとどまる"), range: 0...1, defaultValue: 0.6, format: pc, animRange: 0.2...0.9),
                EffectParam(label: L("乱れの強さ"), range: 0...2, defaultValue: 0.35, perPoint: 0.003, format: pc, animRange: 0.1...1),
                EffectParam(label: L("渦の大きさ"), range: 0.02...1, defaultValue: 0.18, perPoint: 0.002, format: pc, animRange: 0.08...0.4),
                EffectParam(label: L("渦の変わる速さ"), range: 0...2, defaultValue: 0.25, perPoint: 0.003, format: pc, animRange: 0.1...0.8),
                EffectParam(label: L("寿命"), range: 0.3...12, defaultValue: 4, perPoint: 0.02, format: { String(format: L("%.1f 秒"), $0) }, animRange: 2...6),
                EffectParam(label: L("空気抵抗"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0.1...0.6),
                EffectParam(label: L("出る範囲"), range: 0...360, defaultValue: 360, perPoint: 0.5, format: deg, animRange: 30...360),
                EffectParam(label: L("出る範囲の向き"), range: 0...360, defaultValue: 0, perPoint: 0.5, format: deg, animRange: 0...360),
                EffectParam(label: L("出る範囲が回る速さ"), range: -180...180, defaultValue: 0, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("粒の大きさ"), range: 0.5...8, defaultValue: 2.4, perPoint: 0.01, format: px, animRange: 1.5...4),
                EffectParam(label: L("明るさ"), range: 0...4, defaultValue: 1.2, perPoint: 0.005, format: pc, animRange: 0.6...2, noDice: true),
                EffectParam(label: L("残像"), range: 0...0.98, defaultValue: 0, format: pc, animRange: 0...0.8),
                EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), L("パレット（寿命に沿って）"), L("虹色（角度）")]),
                EffectParam(label: L("速さ"), range: 0...3, defaultValue: 1, perPoint: 0.005, format: { String(format: "%.2fx", $0) }, animRange: 0.5...1.5),
            ]
        // ===== ミラーボール向け（値の番号は MirrorBallRenderer と合わせる。8〜12 は 5 つで同じ） =====
        case .globeLines:
            return [
                EffectParam(label: L("経線の数"), range: 0...48, defaultValue: 12, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 本"), $0) }, animRange: 4...24),
                EffectParam(label: L("緯線の数"), range: 0...24, defaultValue: 7, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 本"), $0) }, animRange: 3...12),
                EffectParam(label: L("線の太さ"), range: 0.001...0.08, defaultValue: 0.012, perPoint: 0.0002, format: { String(format: "%.1f%%", $0 * 100) },
                            animRange: 0.006...0.03),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 30, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("傾き"), range: -90...90, defaultValue: 20, perPoint: 0.3, format: deg, animRange: -40...40),
                EffectParam(label: L("奥の線"), range: 0...1, defaultValue: 0.25, format: pc, animRange: 0...0.6),
                EffectParam(label: L("縁の線"), range: 0...1, defaultValue: 1, format: pc, animRange: 0...1),
                EffectParam(label: L("拍で光る"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...1),
            ] + Self.mirrorBallCommon(palette: L("パレット（経線ごと）"))
        case .sphereDots:
            return [
                EffectParam(label: L("点の段数"), range: 4...60, defaultValue: 18, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 段"), $0) }, animRange: 10...30),
                EffectParam(label: L("点の大きさ"), range: 0.05...1, defaultValue: 0.45, format: pc, animRange: 0.25...0.7),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 25, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("傾き"), range: -90...90, defaultValue: 15, perPoint: 0.3, format: deg, animRange: -40...40),
                EffectParam(label: L("またたき"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("拍で光る"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...1),
                EffectParam(label: L("拍でランダムに点く"), range: 0...1, defaultValue: 0, format: pc, animRange: 0.2...0.8),
                EffectParam(label: L("奥の点"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...0.5),
            ] + Self.mirrorBallCommon(palette: L("パレット（点ごとにばらばら）"))
        case .sectorChase:
            return [
                EffectParam(label: L("扇の数"), range: 2...64, defaultValue: 12, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 枚"), $0) }, animRange: 6...24),
                EffectParam(label: L("点く数"), range: 1...32, defaultValue: 1, perPoint: 0.05, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...4),
                EffectParam(label: L("動き方"), range: 0...3, defaultValue: 0, choices: [L("回る"), L("拍で 1 つずつ"), L("拍でランダム"), L("全部点滅")]),
                EffectParam(label: L("速さ"), range: -4...4, defaultValue: 0.5, perPoint: 0.005, format: { String(format: L("%+.2f 回転/秒"), $0) }, animRange: -1...1),
                EffectParam(label: L("尾"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...0.8),
                EffectParam(label: L("すき間"), range: 0...0.9, defaultValue: 0.15, format: pc, animRange: 0.05...0.4),
                EffectParam(label: L("内側の半径"), range: 0...0.95, defaultValue: 0, format: pc, animRange: 0...0.5),
                EffectParam(label: L("輪の数"), range: 1...8, defaultValue: 1, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 1...4),
            ] + Self.mirrorBallCommon(palette: L("パレット（扇ごと）"))
        case .beatRings:
            return [
                EffectParam(label: L("生まれる間隔"), range: 0...4, defaultValue: 2, choices: [L("1/4 拍"), L("1/2 拍"), L("1 拍"), L("2 拍"), L("1 小節")]),
                EffectParam(label: L("広がる時間"), range: 0.25...8, defaultValue: 2, perPoint: 0.01, format: { String(format: L("%.2f 拍"), $0) }, animRange: 1...4),
                EffectParam(label: L("輪の太さ"), range: 0.002...0.2, defaultValue: 0.03, perPoint: 0.0003, format: { String(format: "%.1f%%", $0 * 100) },
                            animRange: 0.01...0.06),
                EffectParam(label: L("広がり方"), range: 0...2, defaultValue: 1, choices: [L("等速"), L("はじめ速く"), L("はじめゆっくり")]),
                EffectParam(label: L("向き"), range: 0...1, defaultValue: 0, choices: [L("外へ"), L("内へ")]),
                EffectParam(label: L("消え方"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...0.8),
                EffectParam(label: L("点線"), range: 0...64, defaultValue: 0, perPoint: 0.05, step: 1,
                            format: { $0 < 0.5 ? L("なし") : String(format: "%.0f", $0) }, animRange: 0...24),
                EffectParam(label: L("点線が回る速さ"), range: -180...180, defaultValue: 20, perPoint: 0.5, format: degs, animRange: -60...60),
            ] + Self.mirrorBallCommon(palette: L("パレット（輪ごと）"))
        case .dotRings:
            return [
                EffectParam(label: L("輪の数"), range: 1...16, defaultValue: 5, perPoint: 0.03, step: 1, format: { String(format: "%.0f", $0) }, animRange: 3...8),
                EffectParam(label: L("点の数"), range: 3...96, defaultValue: 16, perPoint: 0.05, step: 1, format: { String(format: "%.0f", $0) }, animRange: 8...32),
                EffectParam(label: L("点の大きさ"), range: 0.05...1, defaultValue: 0.5, format: pc, animRange: 0.3...0.8),
                EffectParam(label: L("点の形"), range: 0...3, defaultValue: 0, choices: [L("丸"), L("四角"), L("ひし形"), L("線（外向き）")]),
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 30, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("速さの差"), range: 0...1, defaultValue: 0.3, format: pc, animRange: 0...0.8),
                EffectParam(label: L("拍で光る"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...1),
                EffectParam(label: L("拍で外から順に光る"), range: 0...1, defaultValue: 0, format: pc, animRange: 0...1),
            ] + Self.mirrorBallCommon(palette: L("パレット（輪ごと）"))
        case .sphereWrap:
            return [
                EffectParam(label: L("回る速さ"), range: -180...180, defaultValue: 20, perPoint: 0.5, format: degs, animRange: -60...60),
                EffectParam(label: L("傾き"), range: -90...90, defaultValue: 15, perPoint: 0.3, format: deg, animRange: -40...40),
                EffectParam(label: L("巻く回数"), range: 1...6, defaultValue: 1, perPoint: 0.03, step: 1, format: { String(format: L("%.0f 回"), $0) }, animRange: 1...3),
                EffectParam(label: L("陰"), range: 0...1, defaultValue: 0.5, format: pc, animRange: 0...0.8),
                EffectParam(label: L("外側"), range: 0...1, defaultValue: 0, choices: [L("透明"), L("元の絵")]),
            ] + Self.mirrorBallPlace
        case .sectorWindow:
            return [
                EffectParam(label: L("扇の数"), range: 1...32, defaultValue: 4, perPoint: 0.05, step: 1, format: { String(format: L("%.0f 枚"), $0) }, animRange: 2...8),
                EffectParam(label: L("扇の幅"), range: 0.02...1, defaultValue: 0.25, format: pc, animRange: 0.1...0.6),
                EffectParam(label: L("動き方"), range: 0...1, defaultValue: 0, choices: [L("回る"), L("拍で跳ぶ")]),
                EffectParam(label: L("速さ"), range: -4...4, defaultValue: 0.25, perPoint: 0.005, format: { String(format: L("%+.2f 回転/秒"), $0) }, animRange: -1...1),
                EffectParam(label: L("縁のやわらかさ"), range: 0...0.5, defaultValue: 0.02, format: pc, animRange: 0...0.3),
                EffectParam(label: L("内側の半径"), range: 0...1.5, defaultValue: 0, format: pc, animRange: 0...0.5),
                EffectParam(label: L("外側の半径"), range: 0...1.5, defaultValue: 1, format: pc, animRange: 0.6...1.2),
            ] + Self.mirrorBallPlace
        default:
            return nil
        }
    }

    var moreHelp: String? {
        switch self {
        case .bloom: L("明るい所だけがふわっと光ってにじむ。しきい値より明るい所を取り出し、広くぼかして重ねる。色みを上げると、下の「色」の光になる")
        case .kaleidoscope: L("絵を扇形に切って、鏡のように並べて回す。枚数・回る速さ・ズーム・取る所のずれで模様が変わる")
        case .rgbSplit: L("赤・緑・青を少しずつずらす。まっすぐ・放射（真ん中から外へ）・揺れる（ときどき帯ごと大きくずれる）。拍や音で動かすと気持ちいい")
        case .pixelate: L("四角いモザイク、丸い点、印刷の網点（明るいほど大きな点）、横線（明るいほど太い線）")
        case .edgeNeon: L("絵の輪郭だけを取り出して、ネオン管のように光らせる。色は元の色・1 色・虹色")
        case .zoomBlur: L("中心から外へ流れるぼかし。スピード感。回るぼかしを足すと、渦を巻くように流れる")
        case .pixelSort: L("明るさがしきい値の間で続いている所（帯）ごとに、画素を明るさの順に並べ替えて、絵が縦や横に溶け流れる。流れる長さは、並べ替える帯のいちばん長いところ")
        case .datamosh: L("動画の圧縮が壊れたときのように、動いた向きに前の絵を引きずって、絵が崩れて混ざる。拍で元に戻すと、崩れてはパッと戻る")
        case .ascii: L("絵を文字に置き換える（明るい所ほど字が詰まる）。記号・ブロック・0 と 1・カタカナ")
        case .dither: L("色を 2〜8 色に減らして、点々で明るさを出す。白黒・昔のゲーム機の緑・4 色の昔のパソコン・元の色・パレット")
        case .voronoiGlass: L("細胞の形のガラス片に割れて、片ごとに少しずつずれる。縁の線を太くするとステンドグラス風")
        case .blur: L("ふつうのぼかし。横だけ・縦だけにもできる。明るい所を残すと、輪郭のやわらかいソフトフォーカスになる")
        case .lens: L("真ん中からの距離で絵をゆがめる。魚眼・へこむ・渦・虫めがね・波打つレンズ。色のにじみで、赤と青が少しずれる")
        case .polar: L("絵を輪に巻いたり（横が角度、縦が半径）、輪をまっすぐにほどいたりする。半径を流すとトンネルになる")
        case .tile: L("絵を小さくして並べる。段ごとにずらしたり、鏡にしたり、流したりできる")
        case .keyer: L("暗い所・明るい所・選んだ色を透明にして、下のレイヤーを見せる。抜いた形を見るで、白（残る）と黒（抜ける）で確かめられる")
        case .ledWall: L("絵を LED の粒の壁にする。近くで見ると粒、離れると絵に見える。丸い粒・RGB の縦 3 本・四角")
        case .slices: L("絵を帯に切って、帯ごとに横（か縦）へずらす。拍で動かすと気持ちいい")
        case .shake: L("絵全体を揺らす。手持ちカメラの揺れ・地震・ズームの脈。ゆれを 0 にすると止まる。ゆれを音や拍で動かすと、キックで画面が揺れる")
        case .film: L("古いフィルムの質感。粒子・周辺を暗く・傷・ごみ・ちらつき・コマのゆれ・色あせ。全部 0 にすると元の絵のまま")
        case .tiltShift: L("ピントの合う帯の外をぼかして、ミニチュア写真のようにする。彩度とコントラストを少し上げると、おもちゃっぽくなる")
        case .emboss: L("明るさの傾きから、光が当たった浮き彫りにする。灰色・元の色に重ねる・金属。光の向きを回すと、光が回り込む")
        case .stretch: L("ある線の所の画素を、そこから端まで引き伸ばす（スキャナーで動かしたような絵）。位置を揺らすと、のこぎりのようになる")
        case .displace: L("自分の絵の明るさ（か色・輪郭）で、絵をずらす。明るい所が飛び出して見える。ぼかしてからにすると、なめらかにゆがむ")
        case .droste: L("絵の中に、縮めた同じ絵が入れ子に続く（合わせ鏡）。寄っていく速さで、入れ子の中へ吸い込まれ続ける")
        case .reactionDiffusion: L("2 つの薬が広がりながら反応して、珊瑚や迷路、斑点、指紋のような模様がじわじわ育つ。流れに乗って模様がずっと渦を巻いて動き、変わり続けるで場所ごとに育ち方が少しずつ変わって、ときどき消えてまた育つ。枯れるを上げると、育ってから寿命ほどたった所が暗くなって枯れ、空いた所へまたまわりから育って入ってくる（生まれては死ぬ波）。音のアタックで大きく乱れ、低音で速く育ち、音の大きさで光る（まわりは透明）")
        case .laser: L("ステージのレーザーのような光の線。扇形に振れたり回ったり。もやで光の筋が見える（まわりは透明）")
        case .synthwave: L("80 年代風。光る格子の地面とワイヤーフレームの山を飛んでいく。夕日付き。色はパレット")
        case .logoParticles: L("画像やロゴ（透明付きの PNG がおすすめ）か文字を、光の粒にする。散らすを上げると粒が散って、下げると元の形に戻る（音で動かすと、音で散る）")
        case .metaballs: L("溶けた球が、くっついたり離れたりしながら浮かぶ（ラバランプ）。まわりは透明")
        case .starfield: L("星が後ろへ流れていく宇宙の旅。速さを上げると筋になる（ハイパースペース）")
        case .fractal: L("マンデルブロ・ジュリア・バーニングシップ集合に、ゆっくり潜り続ける（深くなったら戻ってくり返す）")
        case .ripples: L("滴が落ちて、波紋が広がって重なる。拍で落とす・音で落とす・ときどき落とす")
        case .lightning: L("枝分かれする稲妻が走る。拍や音のアタックで走らせる。まわりは透明")
        case .growth: L("回路図・木の枝・菌糸のような線が、画面いっぱいに伸びていき、古い線はだんだん消える。まわりは透明")
        case .plasma: L("昔のデモのような、なめらかにうねる色の面。ゆがみで形が有機的になり、帯にすると色が段になる")
        case .aurora: L("夜空に垂れる光のカーテン。縦のすじが、ゆっくり横にうねる。色はパレット（下の色 → 上の色）。まわりは透明")
        case .nebula: L("ゆっくり湧いて渦を巻く煙・星雲。濃さで煙の量、渦の強さでうねり方が変わる。薄い所は透明")
        case .truchet: L("マスごとに向きの違う曲線がつながって、迷路のような模様になる。ときどきマスがくるっと回る。まわりは透明")
        case .hexGrid: L("蜂の巣のタイルが、波・ノイズ・ランダム・流れで 1 枚ずつ光る。消えているタイルは透明")
        case .codeRain: L("縦に流れ落ちる文字の列。先頭が明るく、尾が消えていく。まわりは透明")
        case .wireframe: L("立方体や二十面体などの辺だけを光る線で描いて、ゆっくり回す。入れ子にして重ねられる。まわりは透明")
        case .moire: L("少しずつずれた輪や線が重なって、干渉の模様（モアレ）が動く。まわりは透明")
        case .sunburst: L("中心から出る放射の帯が回る。ねじれで渦に、脈打つで帯の太さが波打つ。帯の間は透明")
        case .ridgeLines: L("横の線が何本も並び、それぞれが山のように盛り上がって流れる（電波の図のような稜線）。手前の山が奥の線を隠す")
        case .bokeh: L("ピントの外れた光の玉が、ゆっくり漂ってまたたく。重なると明るくなる。まわりは透明")
        case .spiral: L("ぐるぐる回る催眠のうず巻き。らせん・等間隔のらせん・流れる輪から選べる")
        case .voronoi: L("動く細胞の模様。光る境目・塗り・中心が明るい玉・ひび割れの描き方がある")
        case .lissajous: L("オシロスコープのような、sin を組み合わせた光る曲線。周波数で形が変わり、位相が回って動く。まわりは透明")
        case .fireworks: L("夜空に花火が次々に上がって開き、粒が落ちながら消えていく。まわりは透明")
        case .fire: L("下から立ちのぼる炎。幅を狭くすると真ん中のたき火になる。火の粉と煙も出せる。炎でない所は透明")
        case .ringEmitter: L("円の縁から粒が生まれて、渦を巻くように揺らぎながら流れ出し続ける。縁にとどまる・乱れの強さ・渦の大きさで、煙のようにも、星くずのようにも（まわりは透明）")
        case .globeLines: L("経線と緯線の地球儀が回る。ミラーボールに当てると、部屋の光が横へ流れる。円の大きさと中心で玉に合わせる（円の外は透明）")
        case .sphereDots: L("球の上に光る点をびっしり並べて回す。部屋に散った光の点がそのまま回る。拍で光らせたり、拍ごとにランダムに点けたりできる（円の外は透明）")
        case .sectorChase: L("円を扇に区切り、明るい扇が回る・拍で 1 つずつ跳ぶ・ランダムに点く・全部点滅する。灯台やルーレットの動き（円の外は透明）")
        case .beatRings: L("拍ごとに中心から輪が生まれて外へ広がる（内へも）。部屋の光が、拍のたびに一斉に流れる。点線にもできる（円の外は透明）")
        case .dotRings: L("同心の輪に点を並べ、輪ごとに逆向きに回す。照明のゴボのような模様。拍で光らせたり、外の輪から順に光らせたりできる（円の外は透明）")
        case .sphereWrap: L("下の絵を地図のように玉に巻いて回す。平らな映像が、回る玉になる。円の外は透明か元の絵")
        case .sectorWindow: L("下の絵を、回る扇の形でだけ見せる（ほかは透明）。どの映像でも、ミラーボールの光が回る・跳ぶ動きになる")
        default: nil
        }
    }

    /// 「色」を出すか（値で決まる）
    func moreShowsColor(_ e: Effect) -> Bool {
        func c(_ i: Int) -> Int { Int(e.value(i).rounded()) }
        switch self {
        case .bloom: return e.value(3) > 0.001
        case .edgeNeon: return c(2) == 1
        case .ascii: return c(2) == 1
        case .keyer: return c(0) == 2
        case .droste: return e.value(7) > 0.0001
        case .reactionDiffusion: return c(4) == 0
        case .laser: return c(8) == 0
        case .synthwave: return c(8) == 1
        case .logoParticles: return c(6) == 1
        case .metaballs: return c(5) == 0
        case .starfield: return c(6) == 3
        case .ripples: return c(6) == 0
        case .lightning: return c(8) == 0
        case .growth: return c(6) == 0
        case .truchet: return true
        case .hexGrid: return c(7) == 0
        case .codeRain: return true
        case .wireframe: return c(9) == 0
        case .sunburst, .lissajous: return c(9) == 0
        case .ridgeLines: return c(8) == 0
        case .bokeh: return c(7) == 0
        case .voronoi: return c(6) == 0
        case .fireworks: return c(7) == 2
        case .fire: return c(5) == 3
        case .ringEmitter: return c(19) == 0
        case .globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings: return c(12) == 0
        default: return false
        }
    }

    /// 「パレット」を出すか
    func moreShowsPalette(_ e: Effect) -> Bool {
        func c(_ i: Int) -> Int { Int(e.value(i).rounded()) }
        switch self {
        case .dither: return c(1) == 4
        case .reactionDiffusion: return c(4) == 1
        case .laser: return c(8) == 2
        case .synthwave: return c(8) == 0
        case .logoParticles: return c(6) == 2
        case .metaballs: return c(5) == 1
        case .starfield: return c(6) == 2
        case .fractal: return c(8) == 0
        case .ripples: return c(6) == 1
        case .lightning: return c(8) == 1
        case .growth: return c(6) == 1
        case .plasma: return c(3) == 1 || c(3) == 2
        case .aurora, .moire: return true
        case .nebula: return c(7) == 0
        case .truchet: return c(7) == 1
        case .hexGrid: return c(7) == 1
        case .wireframe: return c(9) == 2
        case .sunburst: return c(9) == 1
        case .ridgeLines: return c(8) == 1
        case .bokeh: return c(7) == 1
        case .spiral: return c(8) <= 1
        case .voronoi: return c(6) == 1
        case .lissajous: return c(9) == 2
        case .fireworks: return c(7) == 1
        case .fire: return c(5) == 2
        case .ringEmitter: return c(19) == 1
        case .globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings: return c(12) == 1
        default: return false
        }
    }

    /// はじめの色・パレット
    var moreDefaultColor: RGB? {
        switch self {
        case .laser: RGB(r: 0.1, g: 1.0, b: 0.35)
        case .lightning: RGB(r: 0.75, g: 0.85, b: 1.0)
        case .ripples: RGB(r: 0.35, g: 0.75, b: 1.0)
        case .edgeNeon: RGB(r: 1.0, g: 0.2, b: 0.8)
        case .keyer: RGB(r: 0, g: 1, b: 0)
        case .droste: RGB(r: 1, g: 1, b: 1)
        case .growth: RGB(r: 0.3, g: 1.0, b: 0.8)
        case .metaballs: RGB(r: 1.0, g: 0.45, b: 0.2)
        case .reactionDiffusion: RGB(r: 0.95, g: 0.95, b: 1.0)
        case .truchet: RGB(r: 0.25, g: 0.95, b: 1.0)
        case .hexGrid: RGB(r: 1.0, g: 0.7, b: 0.2)
        case .codeRain: RGB(r: 0.2, g: 1.0, b: 0.4)
        case .wireframe: RGB(r: 0.3, g: 0.9, b: 1.0)
        case .sunburst: RGB(r: 1.0, g: 0.8, b: 0.3)
        case .ridgeLines: RGB(r: 0.95, g: 0.95, b: 1.0)
        case .bokeh: RGB(r: 1.0, g: 0.75, b: 0.4)
        case .voronoi: RGB(r: 0.3, g: 0.9, b: 1.0)
        case .lissajous: RGB(r: 0.3, g: 1.0, b: 0.5)
        case .fireworks: RGB(r: 1.0, g: 0.8, b: 0.4)
        case .fire: RGB(r: 1.0, g: 0.5, b: 0.15)
        case .ringEmitter: RGB(r: 1.0, g: 0.88, b: 0.94)
        case .globeLines: RGB(r: 0.55, g: 0.92, b: 1.0)
        case .sphereDots: RGB(r: 1.0, g: 0.96, b: 0.88)
        case .sectorChase: RGB(r: 1.0, g: 0.85, b: 0.4)
        case .beatRings: RGB(r: 0.65, g: 0.88, b: 1.0)
        case .dotRings: RGB(r: 1.0, g: 0.6, b: 0.92)
        default: nil
        }
    }

    var moreDefaultPalette: [RGB]? {
        switch self {
        case .synthwave: [PalettePreset.hex(0xFF2BD6), PalettePreset.hex(0x7A2BFF), PalettePreset.hex(0x2BE3FF), PalettePreset.hex(0xFFB02B)]
        case .reactionDiffusion, .growth, .lightning: [PalettePreset.hex(0x0B3DFF), PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFFFFFF)]
        case .fractal: [PalettePreset.hex(0x0A0A2A), PalettePreset.hex(0x6A00FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFD400), PalettePreset.hex(0xFFFFFF)]
        case .metaballs: [PalettePreset.hex(0xFF3D00), PalettePreset.hex(0xFF00A8), PalettePreset.hex(0x7A00FF)]
        case .laser, .starfield, .ripples, .logoParticles, .dither:
            [PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFE600)]
        case .plasma: [PalettePreset.hex(0x0B0033), PalettePreset.hex(0x6A00FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFD400)]
        case .aurora: [PalettePreset.hex(0x1CFF7A), PalettePreset.hex(0x9B30FF)]
        case .nebula: [PalettePreset.hex(0x1B1F8F), PalettePreset.hex(0xC2309A), PalettePreset.hex(0xFF7A9A), PalettePreset.hex(0x9FE8FF)]
        case .truchet: [PalettePreset.hex(0x3A0CA3), PalettePreset.hex(0xF72585)]
        case .hexGrid, .moire: [PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8)]
        case .wireframe: [PalettePreset.hex(0xFF00C8), PalettePreset.hex(0x00F0FF)]
        case .sunburst: [PalettePreset.hex(0xFF2BD6), PalettePreset.hex(0x7A2BFF), PalettePreset.hex(0x2BE3FF), PalettePreset.hex(0xFFB02B)]
        case .ridgeLines: [PalettePreset.hex(0xFFFFFF), PalettePreset.hex(0x7A2BFF)]
        case .bokeh: [PalettePreset.hex(0xFFB02B), PalettePreset.hex(0xFF2BD6), PalettePreset.hex(0x2BE3FF)]
        case .spiral: [PalettePreset.hex(0xFF2BD6), PalettePreset.hex(0x14003A)]
        case .voronoi: [PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFE600)]
        case .lissajous: [PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8)]
        case .fireworks: [PalettePreset.hex(0xFF3D00), PalettePreset.hex(0xFFE600), PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8)]
        case .fire: [PalettePreset.hex(0x000000), PalettePreset.hex(0x7A00FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFFFFF)]
        case .ringEmitter: [PalettePreset.hex(0xFFFFFF), PalettePreset.hex(0xFF9AD0), PalettePreset.hex(0x7A5CFF)]
        case .globeLines, .beatRings: [PalettePreset.hex(0x00F0FF), PalettePreset.hex(0xFF00C8), PalettePreset.hex(0xFFE600), PalettePreset.hex(0x7A2BFF)]
        case .sphereDots: [PalettePreset.hex(0xFFFFFF), PalettePreset.hex(0xFF9AD0), PalettePreset.hex(0x7A5CFF), PalettePreset.hex(0x2BE3FF)]
        case .sectorChase, .dotRings: [PalettePreset.hex(0xFF2BD6), PalettePreset.hex(0x7A2BFF), PalettePreset.hex(0x2BE3FF), PalettePreset.hex(0xFFB02B)]
        default: nil
        }
    }

    /// 「見た目」のひな形（押すと値をまとめてそろえる）
    var moreLooks: [GeneratorLook] {
        switch self {
        case .laser:
            return [
                GeneratorLook(name: L("クラブの緑"), help: L("下から緑の光が扇形にゆっくり振れる。もや多め"),
                              values: [0: 10, 1: 100, 2: 0.5, 3: 0, 4: 0, 5: 2, 6: 0.8, 7: 0, 8: 0], color: RGB(r: 0.1, g: 1, b: 0.35)),
                GeneratorLook(name: L("虹の扇"), help: L("たくさんの虹色の線が、速く振れる"),
                              values: [0: 24, 1: 150, 2: 1.5, 3: 0, 4: 0, 5: 1.5, 6: 0.4, 7: 0, 8: 1]),
                GeneratorLook(name: L("回る光"), help: L("真ん中から全方向に出て回る。拍で点滅"),
                              values: [0: 12, 2: 0.3, 3: 40, 4: 2, 5: 3, 6: 0.6, 7: 1, 8: 2]),
                GeneratorLook(name: L("左右から"), help: L("左右から交差する赤い光"),
                              values: [0: 6, 1: 60, 2: 0.8, 3: 0, 4: 3, 5: 2.5, 6: 0.5, 7: 0, 8: 0], color: RGB(r: 1, g: 0.1, b: 0.2)),
            ]
        case .synthwave:
            return [
                GeneratorLook(name: L("夕日"), help: L("大きな夕日と、ゆっくり進む格子"),
                              values: [0: 1, 1: 0.6, 2: 12, 4: 1, 5: 0.6, 6: 0.5, 7: 0.2]),
                GeneratorLook(name: L("高速"), help: L("低い所を速く飛ぶ。山は高め"),
                              values: [0: 3.5, 1: 1.0, 2: 16, 4: 1, 5: 0.25, 6: 0.35, 7: 0.4]),
                GeneratorLook(name: L("夜の平原"), help: L("太陽なし。平らな格子が遠くまで"),
                              values: [0: 0.6, 1: 0.15, 2: 8, 4: 0, 5: 0.9, 6: 0.7, 7: 0]),
            ]
        case .starfield:
            return [
                GeneratorLook(name: L("ゆっくり"), help: L("星がゆっくり流れる宇宙"),
                              values: [0: 1.2, 1: 0.4, 2: 0.05, 5: 2, 6: 0, 7: 1, 8: 0.6]),
                GeneratorLook(name: L("ハイパースペース"), help: L("長い光の筋になって飛ぶ"),
                              values: [0: 2, 1: 6, 2: 1, 5: 0, 6: 0, 7: 1.4, 8: 0.3]),
                GeneratorLook(name: L("虹のワープ"), help: L("虹色の星が回りながら流れる"),
                              values: [0: 1.5, 1: 2.5, 2: 0.5, 5: 20, 6: 1, 7: 1.5, 8: 0.4]),
            ]
        case .fractal:
            return [
                GeneratorLook(name: L("渦に潜る"), help: L("マンデルブロの渦にゆっくり潜る"),
                              values: [0: 0, 1: 0.25, 2: 3, 3: 200, 4: 1, 5: 0.2, 9: 0]),
                GeneratorLook(name: L("ジュリアの変形"), help: L("ジュリア集合が形を変え続ける"),
                              values: [0: 1, 1: 0.1, 2: 6, 3: 160, 4: 1.5, 5: 0.4, 6: 0.35, 7: 0.3]),
                GeneratorLook(name: L("燃える船"), help: L("バーニングシップ集合の、炎のような形"),
                              values: [0: 2, 1: 0.2, 2: 0, 3: 220, 4: 0.8, 5: 0.15]),
            ]
        case .metaballs:
            return [
                GeneratorLook(name: L("ラバランプ"), help: L("ゆっくり浮かぶ、橙から紫の溶けた球"),
                              values: [0: 6, 1: 0.2, 2: 0.3, 3: 1, 4: 0.5, 5: 1, 6: 0.7, 7: 0.15]),
                GeneratorLook(name: L("ネオンの縁"), help: L("中は暗く、縁だけが光る"),
                              values: [0: 9, 1: 0.15, 2: 0.6, 3: 1.2, 4: 1, 5: 2, 6: 0, 7: 0.05]),
            ]
        case .reactionDiffusion:
            return [
                GeneratorLook(name: L("珊瑚"), help: L("枝のように広がる珊瑚の模様"), values: [0: 0, 1: 12, 2: 2.5, 6: 0]),
                GeneratorLook(name: L("迷路"), help: L("細い迷路が画面を埋める"), values: [0: 1, 1: 20, 2: 2, 6: 1]),
                GeneratorLook(name: L("斑点"), help: L("動物の斑点のような丸"), values: [0: 2, 1: 16, 2: 3, 6: 1]),
            ]
        default:
            return []
        }
    }
}
