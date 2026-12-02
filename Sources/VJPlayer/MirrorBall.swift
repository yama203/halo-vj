import Metal
import simd

// ミラーボールに当てる用のジェネレーター（地球儀の線・球の光点・扇のチェイス・拍で広がる輪・回る点の輪）と
// エフェクト（球に巻く・扇の窓）。設計は docs/mirrorball-design.md。
// どれも 1 パスのシェーダーで、前のコマは覚えない（描き方が自前なので isStateful の道を通るが、状態は持たない）。
// 玉に合わせやすいように、全部「円の大きさ（高さに対する半径）」「中心の左右」「中心の上下」を持ち、円の外には描かない。
// 地は透明、描くものは明るく、縁は 1 画素ぶんだけなめらかに（くっきり）。
// 時間・拍は Double のまま周期で折り返してから Float にする（長く動かしても崩れない）。

extension EffectKind {
    /// ミラーボール向けのジェネレーター（描き方は MirrorBallRenderer）
    static let mirrorBallGenerators: [EffectKind] = [.globeLines, .sphereDots, .sectorChase, .beatRings, .dotRings]
    /// ミラーボール向けのエフェクト
    static let mirrorBallEffects: [EffectKind] = [.sphereWrap, .sectorWindow]

    /// ジェネレーター 5 つで同じ値（番号 8〜12）：円の大きさ・中心・縁のやわらかさ・色の付け方
    static func mirrorBallCommon(palette: String) -> [EffectParam] {
        mirrorBallPlace + [
            EffectParam(label: L("縁のやわらかさ"), range: 0...1, defaultValue: 0, format: EffectParam.percent, animRange: 0...0.5),
            EffectParam(label: L("色の付け方"), range: 0...2, defaultValue: 0, choices: [L("1 色"), palette, L("虹色")]),
        ]
    }

    /// 玉に合わせる値：円の大きさ（高さに対する半径）・中心の左右・中心の上下。
    /// 名前は「輪から湧く粒」と同じ。玉に合わせた位置と大きさが崩れないよう、大きさもサイコロで変えない
    static var mirrorBallPlace: [EffectParam] {
        let pc = EffectParam.percent
        return [
            EffectParam(label: L("円の大きさ"), range: 0.05...1.2, defaultValue: 0.45, perPoint: 0.001, format: pc, animRange: 0.3...0.5, noDice: true),
            EffectParam(label: L("中心の左右"), range: 0...1, defaultValue: 0.5, perPoint: 0.001, format: pc, animRange: 0.3...0.7),
            EffectParam(label: L("中心の上下"), range: 0...1, defaultValue: 0.5, perPoint: 0.001, format: pc, animRange: 0.3...0.7),
        ]
    }

    /// 「生まれる間隔」の選択肢（拍）
    static let beatRingIntervals: [Double] = [0.25, 0.5, 1, 2, 4]
}

private let mirrorBallSource = """
#include <metal_stdlib>
using namespace metal;

struct VO { float4 pos [[position]]; float2 uv; };
vertex VO mb_full(uint vid [[vertex_id]]) {
    float2 c = float2(float(vid & 1), float(vid >> 1));
    VO o; o.pos = float4(c.x * 2.0 - 1.0, 1.0 - c.y * 2.0, 0.0, 1.0); o.uv = c; return o;
}
// MoreEffects.swift の MoreFXUniforms と同じ形
struct MU { float4 a, b, c, d; float4 color; float4 pal[8]; float2 size; float time; float mixAmt; int palCount; };

static float3 hue(float h) { float3 k = abs(fract(float3(h) + float3(0.0, 2.0 / 3.0, 1.0 / 3.0)) * 6.0 - 3.0); return saturate(k - 1.0); }
static float3 palAt(constant MU& u, int i) { int n = max(u.palCount, 1); return u.pal[((i % n) + n) % n].rgb; }
static float uhash(uint x) {
    x ^= x >> 16; x *= 0x7feb352dU; x ^= x >> 15; x *= 0x846ca68bU; x ^= x >> 16;
    return float(x) / 4294967295.0;
}
static float wrapf(float x, float m) { return x - m * floor(x / m); }

// 円の中の座標：中心から、円の半径を 1 として（右が +x、上が +y）。R = 円の半径（画素）
struct Disc { float2 p; float r; float R; };
static Disc disc(float2 uv, constant MU& u, float size, float2 c) {
    float H = u.size.y, A = u.size.x / max(H, 1.0);
    float s = max(size, 1e-3);
    Disc d;
    d.R = s * H;
    float2 q = (uv - c) * float2(A, 1.0) / s;
    d.p = float2(q.x, -q.y);
    d.r = length(d.p);
    return d;
}
// 円の内側の覆い（縁の内側 1 画素でなめらかに。円の外は 0）
static float discCov(float r, float R) { return saturate((1.0 - r) * R); }
// 中心からの距離 d（画素）の所に、半分の太さ hw（画素）の線があるときの覆い（1 画素の箱でならす）。
// 1 画素より太い線は真ん中が 1 になる。soft（画素）でやわらかく
static float lineCov(float d, float hw, float soft) {
    float f = 1.0 + 2.0 * soft;
    float ov = max(0.0, min(d + f * 0.5, hw) - max(d - f * 0.5, -hw));
    return saturate(ov / min(f, max(2.0 * hw, 1.0)));
}
// 符号つきの距離 sd（画素。中が負）の形の覆い
static float fillCov(float sd, float soft) { return saturate(0.5 - sd / (1.0 + 2.0 * soft)); }
// 角度（周。上が 0、時計回り）
static float turnOf(float2 p) { return fract(atan2(p.x, p.y) / 6.2831853 + 1.0); }

// 球の画面上の点 p（円の中）・手前か奥か（zs = ±1）から、球の上の点を傾きで戻したもの（回りはまだ）と、
// 画面の x・y に対する傾き（円の半径を 1 とする単位）
struct SP { float3 o, dx, dy; float z; };
static SP spherePoint(float2 p, float zs, float tilt) {
    float z = zs * sqrt(max(1.0 - dot(p, p), 1e-6));
    float zz = zs * max(abs(z), 1e-3);
    float ct = cos(tilt), st = sin(tilt);
    // 傾き（x の軸まわり）を戻す：y = y' cos + z' sin, z = -y' sin + z' cos
    float3 v = float3(p.x, p.y, z), vx = float3(1.0, 0.0, -p.x / zz), vy = float3(0.0, 1.0, -p.y / zz);
    SP s;
    s.o = float3(v.x, v.y * ct + v.z * st, -v.y * st + v.z * ct);
    s.dx = float3(vx.x, vx.y * ct + vx.z * st, -vx.y * st + vx.z * ct);
    s.dy = float3(vy.x, vy.y * ct + vy.z * st, -vy.y * st + vy.z * ct);
    s.z = z;
    return s;
}
// 経度（回りを足す）・緯度と、その画面での傾き（x, y）
struct LL { float lon, lat; float2 glon, glat; };
static LL lonLat(SP s, float spin) {
    LL l;
    float3 o = s.o;
    float h2 = max(o.x * o.x + o.z * o.z, 1e-8);
    l.lon = atan2(o.z, o.x) + spin;
    l.lat = asin(clamp(o.y, -1.0, 1.0));
    l.glon = float2(o.x * s.dx.z - o.z * s.dx.x, o.x * s.dy.z - o.z * s.dy.x) / h2;
    float hs = sqrt(h2);
    l.glat = float2(s.dx.y, s.dy.y) / hs;
    return l;
}

// ===== 地球儀の線 =====
// a = 経線, 緯線, 線の半分の太さ(px), 回り(rad) / b = 傾き(rad), 奥の線, 縁の線, 拍で光る(今の強さ)
// c = 大きさ, 中心xy, やわらかさ(px) / d = 色の付け方
static float2 globeSide(float2 p, float zs, constant MU& u, float R, float hw, float soft, float spin) {
    SP s = spherePoint(p, zs, u.b.x);
    LL l = lonLat(s, spin);
    float M = floor(u.a.x + 0.5), N = floor(u.a.y + 0.5);
    float cm = 0.0, cp = 0.0, im = 0.0, ip = 0.0;
    if (M > 0.5) {
        float ph = l.lon * M / 6.2831853;
        float k = floor(ph + 0.5);
        float da = abs(ph - k) * 6.2831853 / M;
        cm = lineCov(da * R / max(length(l.glon), 1e-6), hw, soft);
        im = wrapf(k, M);
    }
    if (N > 0.5) {
        float ph = (l.lat / 3.14159265 + 0.5) * (N + 1.0);
        float k = clamp(floor(ph + 0.5), 1.0, N);
        float da = abs(ph - k) * 3.14159265 / (N + 1.0);
        cp = lineCov(da * R / max(length(l.glat), 1e-6), hw, soft);
        ip = k;
    }
    // 近い方の線の色（経線は 0〜、緯線は 100〜 の番号で返す）
    return cm >= cp ? float2(cm, im) : float2(cp, 100.0 + ip);
}
static float3 globeColor(constant MU& u, float id) {
    int cmode = int(u.d.x + 0.5);
    if (cmode == 0) return u.color.rgb;
    bool par = id >= 99.5;
    float k = par ? id - 100.0 : id;
    if (cmode == 1) return par ? palAt(u, int(k) - 1) : palAt(u, int(k));
    float M = max(floor(u.a.x + 0.5), 1.0), N = max(floor(u.a.y + 0.5), 1.0);
    return hue((par ? k / (N + 1.0) + 0.5 : k / M) + u.time * 0.03);
}
fragment float4 mb_globe(VO in [[stage_in]], constant MU& u [[buffer(0)]]) {
    Disc D = disc(in.uv, u, u.c.x, u.c.yz);
    if (D.r >= 1.0) return float4(0.0);
    float fl = u.b.w;
    float hw = max(u.a.z * (1.0 + fl * 1.2), 0.05);
    float soft = u.c.w;
    float2 f = globeSide(D.p, 1.0, u, D.R, hw, soft, u.a.w);
    float3 col = globeColor(u, f.y) * f.x;
    float a = f.x;
    float back = saturate(u.b.y + fl * 0.5);
    if (u.b.y > 0.001) {
        float2 b = globeSide(D.p, -1.0, u, D.R, hw, soft, u.a.w);
        float k = b.x * back;
        col += globeColor(u, b.y) * k * (1.0 - a);
        a += k * (1.0 - a);
    }
    if (u.b.z > 0.001) {
        // 縁の線：円の内側に、線の太さぶん入った所
        float k = lineCov(abs((1.0 - D.r) * D.R - hw), hw, soft) * u.b.z;
        int cmode = int(u.d.x + 0.5);
        float3 rc = cmode == 0 ? u.color.rgb : (cmode == 1 ? palAt(u, 0) : hue(u.time * 0.03));
        col = col * (1.0 - k) + rc * k;
        a = a * (1.0 - k) + k;
    }
    // 拍の頭で白っぽく明るく
    col = mix(col, float3(a), fl * 0.5);
    float m = discCov(D.r, D.R);
    return float4(col * m, a * m);
}

// ===== 球の光点 =====
// a = 段数, 点の大きさ, 回り(rad), 傾き(rad) / b = またたき, 拍で光る(今の強さ), 拍でランダムに点く割合, 拍の番号
// c = 大きさ, 中心xy, やわらかさ(px) / d = 色の付け方, 奥の点
// 返す：x = 符号つきの距離（球の上の弦の長さ。中が負）, y = 点の番号（段 × 4096 + 番号）, z = 点の経度（周）
static float3 nearestDot(float3 q, float N, float size, float spin) {
    // 回りを足した球の上の点
    float cs = cos(spin), sn = sin(spin);
    float3 qq = normalize(float3(q.x * cs - q.z * sn, q.y, q.x * sn + q.z * cs));
    float lat = asin(clamp(qq.y, -1.0, 1.0));
    float lon = atan2(qq.z, qq.x);
    float dl = 3.14159265 / N;
    float fb = (lat + 1.5707963) / dl;
    float i0 = clamp(floor(fb), 0.0, N - 1.0);
    // 自分の段と、近い方の隣の段だけを見る（段の境目で点が切れないように）
    float i1 = fract(fb) > 0.5 ? i0 + 1.0 : i0 - 1.0;
    float best = 1e9, bid = 0.0, blon = 0.0;
    for (int t = 0; t < 2; t++) {
        float i = t == 0 ? i0 : i1;
        if (i < 0.0 || i > N - 1.0) continue;
        float la = -1.5707963 + (i + 0.5) * dl;
        float cl, sl = sincos(la, cl);
        // 段ごとの点の数は cos(緯度) に合わせる（間隔がそろう）
        float n = max(floor(2.0 * N * cl + 0.5), 1.0);
        float off = 0.5 * fmod(i, 2.0);
        float j = floor(lon / 6.2831853 * n - off + 0.5);
        float lo = (j + off) * 6.2831853 / n;
        float co, so = sincos(lo, co);
        float3 pd = float3(cl * co, sl, cl * so);
        float d = length(qq - pd);
        if (d < best) { best = d; bid = i * 4096.0 + wrapf(j, n); blon = fract(lo / 6.2831853); }
    }
    return float3(best - size * dl * 0.5, bid, blon);
}
static float4 dotsSide(float2 p, float zs, constant MU& u, float R, float fl) {
    SP s = spherePoint(p, zs, u.a.w);
    float N = max(floor(u.a.x + 0.5), 1.0);
    float3 nd = nearestDot(s.o, N, u.a.y * (1.0 + fl * 0.3), u.a.z);
    uint id = uint(nd.y);
    float h = uhash(id * 747796405u + 12345u);
    // 画面での縁のなめらかさ（距離の変わり方から。縁に近いほど横につぶれた楕円になる）
    float w = max(fwidth(nd.x), 1e-5);
    float cov = saturate(0.5 - nd.x / (w * (1.0 + 2.0 * u.c.w)));
    // またたき（点ごとにばらばら）
    float tw = 1.0 - u.b.x * (0.5 + 0.5 * sin(u.time * (1.5 + 2.5 * h) + h * 40.0));
    // 拍ごとに、その割合の点だけ点ける（毎拍選び直す）
    if (u.b.z > 0.001) cov *= step(uhash(id * 2654435761u ^ (uint(u.b.w) * 2246822519u + 7u)), u.b.z);
    int cmode = int(u.d.x + 0.5);
    float3 col = cmode == 0 ? u.color.rgb
               : (cmode == 1 ? palAt(u, int(uhash(id * 3266489917u + 99u) * 8.0)) : hue(nd.z + u.time * 0.03));
    return float4(col, cov * tw);
}
fragment float4 mb_dots(VO in [[stage_in]], constant MU& u [[buffer(0)]]) {
    // 点の縁は fwidth で決めるので、円の縁のすぐ外では途中で抜けない（隣の画素との差がとれなくなるので）。
    // 縁から 3 画素より外は、2×2 の組ごと全部が外なので抜けてよい
    Disc D = disc(in.uv, u, u.c.x, u.c.yz);
    if (D.r > 1.0 + 3.0 / max(D.R, 1.0)) return float4(0.0);
    float fl = u.b.y;
    float4 f = dotsSide(D.p, 1.0, u, D.R, fl);
    float a = f.w;
    float3 col = f.rgb * a;
    if (u.d.y > 0.001) {
        float4 b = dotsSide(D.p, -1.0, u, D.R, fl);
        float k = b.w * saturate(u.d.y + fl * 0.3);
        col += b.rgb * k * (1.0 - a);
        a += k * (1.0 - a);
    }
    col = mix(col, float3(a), fl * 0.5);
    float m = discCov(D.r, D.R);
    return float4(col * m, a * m);
}

// ===== 扇のチェイス =====
// a = 扇の数, 点く数, 動き方, 尾(扇の数) / b = すき間, 内側の半径, 輪の数, 全部点滅(0/1)
// c = 大きさ, 中心xy, やわらかさ(px) / d = 色の付け方
// h[0..1] = 輪 k の先頭の位置（扇の単位）, h[2..3] = 輪 k の進む向き（±1）
fragment float4 mb_chase(VO in [[stage_in]], constant MU& u [[buffer(0)]], constant float4* h [[buffer(1)]]) {
    Disc D = disc(in.uv, u, u.c.x, u.c.yz);
    if (D.r >= 1.0) return float4(0.0);
    float n = max(floor(u.a.x + 0.5), 1.0);
    float L = clamp(floor(u.a.y + 0.5), 1.0, n);
    int mode = int(u.a.z + 0.5);
    float inner = u.b.y;
    if (D.r < inner) return float4(0.0);
    float rings = max(floor(u.b.z + 0.5), 1.0);
    float rr = (D.r - inner) / max(1.0 - inner, 1e-3) * rings;
    float k = min(floor(rr), rings - 1.0);
    float rl = rr - k;
    // 奇数の輪は半区切りずらす
    float s = turnOf(D.p) * n + 0.5 * fmod(k, 2.0);
    float idx = wrapf(floor(s), n);
    float fr = fract(s);
    int ki = int(k);
    float head = h[ki / 4][ki % 4], sg = h[2 + ki / 4][ki % 4];
    float period = n / L;
    float x = sg > 0.0 ? head - idx : idx + 1.0 - head;
    x = wrapf(x, period);
    // x：先頭から後ろへ何枚目か（0〜1 が先頭の扇）
    float lit;
    if (mode == 3) {
        lit = u.b.w;
    } else if (x < 1.0) {
        lit = 1.0;
    } else if (mode == 0 && u.a.w > 0.0) {
        float tl = min(u.a.w, period - 1.0);
        lit = tl > 0.0 ? saturate(1.0 - (x - 1.0) / tl) : 0.0;
        lit *= lit;
    } else {
        lit = 0.0;
    }
    if (lit <= 0.0) return float4(0.0);
    // すき間：扇の間（角度）と、輪の間（半径）
    float g = u.b.x;
    float spx = 6.2831853 * D.r * D.R / n;
    float dA = min(fr - g * 0.5, 1.0 - g * 0.5 - fr) * spx;
    float thick = (1.0 - inner) / rings * D.R;
    float gr = g * 0.5;
    float lo = k > 0.5 ? gr * 0.5 : 0.0, hi = k < rings - 1.5 ? 1.0 - gr * 0.5 : 2.0;
    float dR = min(rl - lo, hi - rl) * thick;
    float cov = fillCov(-min(dA, dR), u.c.w) * lit;
    int cmode = int(u.d.x + 0.5);
    float3 col = cmode == 0 ? u.color.rgb : (cmode == 1 ? palAt(u, int(idx)) : hue(idx / n + u.time * 0.03));
    float m = discCov(D.r, D.R) * cov;
    return float4(col * m, m);
}

// ===== 拍で広がる輪 =====
// a = 間隔(拍), 広がる時間(拍), 輪の半分の太さ(px), 広がり方 / b = 向き, 消え方, 点線, 点線の回り(周)
// c = 大きさ, 中心xy, やわらかさ(px) / d = 色の付け方, 拍の端数(間隔の単位), いちばん新しい輪の番号(840 で折り返し)
fragment float4 mb_rings(VO in [[stage_in]], constant MU& u [[buffer(0)]]) {
    Disc D = disc(in.uv, u, u.c.x, u.c.yz);
    if (D.r >= 1.0) return float4(0.0);
    float iv = max(u.a.x, 0.01), life = max(u.a.y, 0.01);
    float hw = max(u.a.z, 0.05);
    int ease = int(u.a.w + 0.5);
    bool inward = u.b.x > 0.5;
    float rpx = D.r * D.R;
    float span = max(D.R - hw, 0.0);
    // 点線（輪どうし同じ模様。少しずつ回る）
    float dash = 1.0;
    float nd = floor(u.b.z + 0.5);
    if (nd > 0.5) {
        float t = (turnOf(D.p) + u.b.w) * nd;
        float dd = (0.25 - abs(fract(t) - 0.5)) * 6.2831853 * max(rpx, 1.0) / nd;
        dash = saturate(dd + 0.5);
    }
    int cmode = int(u.d.x + 0.5);
    float best = 0.0; float3 bcol = float3(0.0);
    for (int k = 0; k < 64; k++) {
        float age = (u.d.y + float(k)) * iv;
        if (age > life) break;
        float p = age / life;
        float e = ease == 1 ? 1.0 - (1.0 - p) * (1.0 - p) : (ease == 2 ? p * p : p);
        float rad = inward ? 1.0 - e : e;
        float c = lineCov(abs(rpx - rad * span), hw, u.c.w);
        // 縁に近いほど薄く。最後の少しで消える（縁でぷつっと切れないように）
        c *= (1.0 - u.b.y * rad * rad) * saturate((1.0 - p) / 0.06);
        if (c > best) {
            best = c;
            float id = u.d.z - float(k);
            bcol = cmode == 0 ? u.color.rgb : (cmode == 1 ? palAt(u, int(wrapf(id, 840.0))) : hue(id * 0.13));
        }
    }
    float m = discCov(D.r, D.R) * best * dash;
    return float4(bcol * m, m);
}

// ===== 回る点の輪 =====
// a = 輪の数, 点の数(いちばん外), 点の大きさ, 点の形 / b = 拍で光る(今の強さ), 外から順に光る量, その位置(輪の単位), -
// c = 大きさ, 中心xy, やわらかさ(px) / d = 色の付け方
// h[0..3] = 輪 k の回り（周）
fragment float4 mb_dotRings(VO in [[stage_in]], constant MU& u [[buffer(0)]], constant float4* h [[buffer(1)]]) {
    Disc D = disc(in.uv, u, u.c.x, u.c.yz);
    if (D.r >= 1.0) return float4(0.0);
    float N = max(floor(u.a.x + 0.5), 1.0);
    float M = max(floor(u.a.y + 0.5), 3.0);
    float dl = 1.0 / N;
    float k = clamp(floor((1.0 - D.r) / dl), 0.0, N - 1.0);
    int ki = int(k);
    float rho = 1.0 - (k + 0.5) * dl, rho0 = 1.0 - 0.5 * dl;
    // 内の輪は円周に合わせて点を減らす（間隔がそろう）
    float n = max(floor(M * rho / rho0 + 0.5), 3.0);
    float ph = h[ki / 4][ki % 4];
    float j = floor((turnOf(D.p) - ph) * n + 0.5);
    float th = (j / n + ph) * 6.2831853;
    float2 er = float2(sin(th), cos(th));
    float2 et = float2(er.y, -er.x);
    float2 q = D.p - er * rho;
    float uu = dot(q, er), vv = dot(q, et);
    // 光る量（拍の頭で全部・外の輪から順に）
    float sw = u.b.y * exp(-(k - u.b.z) * (k - u.b.z) * 1.5);
    float gl = max(u.b.x, sw);
    float spacing = min(6.2831853 * rho / n, dl);
    float rad = u.a.z * spacing * 0.5 * (1.0 + gl * 0.25);
    int shape = int(u.a.w + 0.5);
    float sd;
    if (shape == 1) sd = max(abs(uu), abs(vv)) - rad * 0.88;
    else if (shape == 2) sd = (abs(uu) + abs(vv)) * 0.7071 - rad * 0.88;
    else if (shape == 3) sd = max(abs(vv) - rad * 0.3, abs(uu) - min(dl * 0.47, rad * 2.2));
    else sd = length(float2(uu, vv)) - rad;
    float cov = fillCov(sd * D.R, u.c.w);
    int cmode = int(u.d.x + 0.5);
    float3 col = cmode == 0 ? u.color.rgb : (cmode == 1 ? palAt(u, ki) : hue(k / N + u.time * 0.03));
    col = mix(col, float3(1.0), gl * 0.5);
    float m = discCov(D.r, D.R) * cov;
    return float4(col * m, m);
}

// ===== 球に巻く（エフェクト） =====
// a = 回り(rad), 傾き(rad), 巻く回数, 陰 / b = 外側(0 透明 1 元の絵), 大きさ, 中心xy
static float4 finish(float4 orig, float4 col, float m) { return mix(orig, col, saturate(m)); }
fragment float4 mb_wrap(VO in [[stage_in]], constant MU& u [[buffer(0)]], texture2d<float> t [[texture(0)]],
                        texture2d<float> mt [[texture(1)]]) {
    constexpr sampler sn(filter::nearest, address::clamp_to_edge);
    float4 o = t.sample(sn, in.uv);
    Disc D = disc(in.uv, u, u.b.y, u.b.zw);
    float4 outside = u.b.x > 0.5 ? o : float4(0.0);
    if (D.r >= 1.0) return finish(o, outside, u.mixAmt);
    SP s = spherePoint(D.p, 1.0, u.a.y);
    LL l = lonLat(s, u.a.x);
    float w = max(floor(u.a.z + 0.5), 1.0);
    // 横 = 経度（右が絵の右。真正面が絵の真ん中）、縦 = 緯度（上が絵の上）
    float U = -(l.lon - 1.5707963) / 6.2831853 * w + 0.5;
    float V = 0.5 - l.lat / 3.14159265;
    // 画面の 1 画素あたりの絵の座標の変わり方（経度の境目でも続くように、式で出す）
    float2 gx = float2(-l.glon.x / 6.2831853 * w, -l.glat.x / 3.14159265) / D.R;
    float2 gy = float2(-l.glon.y / 6.2831853 * w, -l.glat.y / 3.14159265) / D.R;
    gy = -gy;   // 画面の下が +y の uv に合わせる
    constexpr sampler sm(filter::linear, mip_filter::linear, s_address::repeat, t_address::clamp_to_edge, max_anisotropy(8));
    float4 c = mt.sample(sm, float2(fract(U), V), gradient2d(gx, gy));
    float shade = mix(1.0, sqrt(max(s.z, 0.0)), u.a.w);
    c.rgb *= shade;
    float m = discCov(D.r, D.R);
    return finish(o, c * m + outside * (1.0 - m), u.mixAmt);
}

// ===== 扇の窓（エフェクト） =====
// a = 扇の数, 扇の幅, 回り(周), 縁のやわらかさ / b = 内側の半径, 外側の半径, 大きさ, - / c = 中心xy
fragment float4 mb_window(VO in [[stage_in]], constant MU& u [[buffer(0)]], texture2d<float> t [[texture(0)]]) {
    constexpr sampler sn(filter::nearest, address::clamp_to_edge);
    float4 o = t.sample(sn, in.uv);
    Disc D = disc(in.uv, u, u.b.z, u.c.xy);
    float n = max(floor(u.a.x + 0.5), 1.0);
    float w = u.a.y, soft = u.a.w;
    float ca = 1.0;
    if (w < 0.999) {
        float s = (turnOf(D.p) - u.a.z) * n;
        float dc = abs(fract(s) - 0.5);
        float spx = 6.2831853 * max(D.r, 1e-4) * D.R / n;
        float dpx = (w * 0.5 - dc) * spx;
        // やわらかさは扇の幅に対して（0.5 で、扇の真ん中まで）
        float e = 0.5 + soft * w * spx;
        ca = smoothstep(-e, e, dpx);
    }
    float rpx = D.r * D.R;
    float e2 = 0.5 + soft * D.R * 0.25;
    float cr = smoothstep(-e2, e2, u.b.y * D.R - rpx);
    if (u.b.x > 0.0) cr *= smoothstep(-e2, e2, rpx - u.b.x * D.R);
    return finish(o, o * (ca * cr), u.mixAmt);
}
"""

/// ミラーボール向けの種類を描く道具
final class MirrorBallRenderer {
    static let shared = MirrorBallRenderer()
    let device = MetalContext.shared.device
    private var pipes: [String: MTLRenderPipelineState] = [:]
    /// 球に巻くの、ミップマップ付きの写し（大きさ・形式ごと）。GPU が使い終わったら戻して使い回す
    /// render は描画スレッドからもメインスレッドからも呼ばれるので、ロックで守る
    private var mipPool: [String: [MTLTexture]] = [:]
    private let mipLock = NSLock()

    private init() {
        let lib = try! device.makeLibrary(source: mirrorBallSource, options: nil)
        for f in ["mb_globe", "mb_dots", "mb_chase", "mb_rings", "mb_dotRings", "mb_wrap", "mb_window"] {
            let d = MTLRenderPipelineDescriptor()
            d.vertexFunction = lib.makeFunction(name: "mb_full")
            d.fragmentFunction = lib.makeFunction(name: f)
            d.colorAttachments[0].pixelFormat = .bgra8Unorm
            pipes[f] = try! device.makeRenderPipelineState(descriptor: d)
        }
    }

    private func full(_ dst: MTLTexture, _ name: String, _ u: inout MoreFXUniforms, h: [Float]? = nil, cb: MTLCommandBuffer,
                      textures: [MTLTexture] = []) {
        let rpd = MTLRenderPassDescriptor()
        rpd.colorAttachments[0].texture = dst
        rpd.colorAttachments[0].loadAction = .dontCare
        rpd.colorAttachments[0].storeAction = .store
        guard let e = cb.makeRenderCommandEncoder(descriptor: rpd), let p = pipes[name] else { return }
        e.setRenderPipelineState(p)
        e.setFragmentBytes(&u, length: MemoryLayout<MoreFXUniforms>.stride, index: 0)
        var hh = (h ?? []) + [Float](repeating: 0, count: max(16 - (h?.count ?? 0), 0))
        e.setFragmentBytes(&hh, length: 16 * MemoryLayout<Float>.stride, index: 1)
        for (i, t) in textures.enumerated() { e.setFragmentTexture(t, index: i) }
        e.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        e.endEncoding()
    }

    /// 拍でランダムに点く扇の位置：拍ごとに選び直し、前の拍と同じ扇は続けない。
    /// 前の拍の位置から順にたどる（16 拍前から。たどり始めが違っても、すぐに同じ並びに落ち着く）
    static func randomSector(beat: Int64, count n: Int, seed: UInt64) -> Int {
        guard n > 1 else { return 0 }
        func raw(_ b: Int64) -> Int {
            var x = UInt64(bitPattern: b) &* 0x9E3779B97F4A7C15 ^ seed &* 0xBF58476D1CE4E5B9
            x ^= x >> 31; x &*= 0x94D049BB133111EB; x ^= x >> 29
            return Int(x % UInt64(n))
        }
        var p = raw(beat - 16)
        for b in (beat - 15)...beat {
            let r = raw(b)
            p = r == p ? (r + 1) % n : r
        }
        return p
    }

    /// 回りの量（周、0〜1）。Double のまま折り返す
    private static func turns(_ perSec: Double, _ secs: Double) -> Double {
        let x = (perSec * secs).truncatingRemainder(dividingBy: 1)
        return x < 0 ? x + 1 : x
    }

    /// ジェネレーター
    func render(_ e: Effect, into dst: MTLTexture, now: Double, stack: EffectStack, cb: MTLCommandBuffer) {
        func v(_ i: Int) -> Double { e.value(i, at: now, beat: stack.beat, origin: stack.origin) }
        func f(_ i: Int) -> Float { Float(v(i)) }
        var u = MoreFXRenderer.shared.uniforms(e, dst: dst, now: now, stack: stack, mixAmt: 1)
        let elapsed = max(now - stack.origin, 0)
        let beat = stack.beat.beat(at: now)
        let bFrac = beat - floor(beat)
        let deg = Double.pi / 180
        let k = Float(dst.height) / 1080
        /// 拍の頭で 1、すっと戻る
        let flashEnv = exp(-bFrac * 5)
        // 8〜12：円の大きさ・中心・縁のやわらかさ（px）・色の付け方
        u.c = SIMD4(f(8), f(9), f(10), f(11) * 6 * k)
        u.d = SIMD4(Float(v(12).rounded()), 0, 0, 0)
        let H = Float(dst.height)
        switch e.kind {
        case .globeLines:
            let spin = Self.turns(v(3) / 360, elapsed) * 2 * .pi
            u.a = SIMD4(f(0).rounded(), f(1).rounded(), f(2) * H * 0.5, Float(spin))
            u.b = SIMD4(Float(v(4) * deg), f(5), f(6), Float(v(7) * flashEnv))
            full(dst, "mb_globe", &u, cb: cb)
        case .sphereDots:
            let spin = Self.turns(v(2) / 360, elapsed) * 2 * .pi
            let bi = Double(Int64(floor(beat)) & 0xFFFFF)
            u.a = SIMD4(f(0).rounded(), f(1), Float(spin), Float(v(3) * deg))
            u.b = SIMD4(f(4), Float(v(5) * flashEnv), f(6), Float(bi))
            u.d.y = f(7)
            full(dst, "mb_dots", &u, cb: cb)
        case .sectorChase:
            let n = max(Int(v(0).rounded()), 1)
            let mode = Int(v(2).rounded())
            let rings = min(max(Int(v(7).rounded()), 1), 8)
            let speed = v(3)
            let sgn: Double = speed < 0 ? -1 : 1
            var h = [Float](repeating: 0, count: 16)
            let bi = Int64(floor(beat))
            for r in 0..<rings {
                // 輪ごとに逆向き
                let dir: Double = r % 2 == 0 ? 1 : -1
                var head: Double
                switch mode {
                case 0: head = Self.turns(speed * dir, elapsed) * Double(n)
                case 1:
                    let m = (bi % Int64(n) + Int64(n)) % Int64(n)
                    head = Double(sgn * dir > 0 ? m : (Int64(n) - m) % Int64(n)) + 0.5
                case 2: head = Double(Self.randomSector(beat: bi, count: n, seed: UInt64(r + 1))) + 0.5
                default: head = 0
                }
                h[r] = Float(head)
                h[8 + r] = Float(mode == 0 ? sgn * dir : 1)
            }
            u.a = SIMD4(Float(n), f(1).rounded(), Float(mode), f(4) * Float(n))
            u.b = SIMD4(f(5), f(6), Float(rings), bFrac < 0.5 ? 1 : 0)
            full(dst, "mb_chase", &u, h: h, cb: cb)
        case .beatRings:
            let iv = EffectKind.beatRingIntervals[min(max(Int(v(0).rounded()), 0), EffectKind.beatRingIntervals.count - 1)]
            let q = beat / iv
            let fq = q - floor(q)
            var nq = floor(q).truncatingRemainder(dividingBy: 840)
            if nq < 0 { nq += 840 }
            let dashTurn = Self.turns(v(7) / 360, elapsed)
            u.a = SIMD4(Float(iv), f(1), f(2) * H * 0.5, f(3).rounded())
            u.b = SIMD4(f(4).rounded(), f(5), f(6).rounded(), Float(dashTurn))
            u.d.y = Float(fq); u.d.z = Float(nq)
            full(dst, "mb_rings", &u, cb: cb)
        case .dotRings:
            let N = min(max(Int(v(0).rounded()), 1), 16)
            var h = [Float](repeating: 0, count: 16)
            for r in 0..<N {
                // 外の輪が「回る速さ」。内の輪は交互に逆向きで、速さの差だけ速く
                let frac = N > 1 ? Double(r) / Double(N - 1) : 0
                let sp = v(4) * (1 + v(5) * 2 * frac) * (r % 2 == 0 ? 1 : -1)
                h[r] = Float(Self.turns(sp / 360, elapsed))
            }
            // 外の輪 → 内の輪へ、拍の頭から 1 拍で流れる
            let pos = bFrac * Double(N + 1) - 0.5
            u.a = SIMD4(Float(N), f(1).rounded(), f(2), f(3).rounded())
            u.b = SIMD4(Float(v(6) * flashEnv), f(7), Float(pos), 0)
            full(dst, "mb_dotRings", &u, h: h, cb: cb)
        default:
            return
        }
    }

    /// エフェクト
    func renderFX(_ e: Effect, input: MTLTexture, into dst: MTLTexture, now: Double, stack: EffectStack, mixAmt: Float, cb: MTLCommandBuffer) {
        func v(_ i: Int) -> Double { e.value(i, at: now, beat: stack.beat, origin: stack.origin) }
        func f(_ i: Int) -> Float { Float(v(i)) }
        var u = MoreFXRenderer.shared.uniforms(e, dst: dst, now: now, stack: stack, mixAmt: mixAmt)
        let elapsed = max(now - stack.origin, 0)
        let deg = Double.pi / 180
        switch e.kind {
        case .sphereWrap:
            guard let m = mipCopy(input, cb: cb) else { return }
            let spin = Self.turns(v(0) / 360, elapsed) * 2 * .pi
            u.a = SIMD4(Float(spin), Float(v(1) * deg), f(2).rounded(), f(3))
            u.b = SIMD4(f(4).rounded(), f(5), f(6), f(7))
            full(dst, "mb_wrap", &u, cb: cb, textures: [input, m])
        case .sectorWindow:
            let n = max(v(0).rounded(), 1)
            let speed = v(3)
            var rot: Double
            if Int(v(2).rounded()) == 1 {
                // 拍で跳ぶ：拍の頭で、扇 1 枚の幅ぶん（速さの向きへ）跳ぶ
                let b = floor(stack.beat.beat(at: now))
                let step = (speed == 0 ? 0 : (speed < 0 ? -1.0 : 1.0)) * max(v(1), 0.02) / n
                rot = (b.truncatingRemainder(dividingBy: 1_000_000) * step).truncatingRemainder(dividingBy: 1)
            } else {
                rot = Self.turns(speed, elapsed)
            }
            if rot < 0 { rot += 1 }
            u.a = SIMD4(Float(n), f(1), Float(rot), f(4))
            u.b = SIMD4(f(5), f(6), f(7), 0)
            u.c = SIMD4(f(8), f(9), 0, 0)
            full(dst, "mb_window", &u, cb: cb, textures: [input])
        default:
            return
        }
    }

    /// 元の絵の、ミップマップ付きの写し（縁に近い所や両極で、絵を縮めて読むときのちらつきを防ぐ）
    private func mipCopy(_ input: MTLTexture, cb: MTLCommandBuffer) -> MTLTexture? {
        let key = "\(input.width)x\(input.height)-\(input.pixelFormat.rawValue)"
        mipLock.lock()
        let reused = mipPool[key]?.popLast()
        mipLock.unlock()
        var tex = reused
        if tex == nil {
            let td = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: input.pixelFormat, width: input.width, height: input.height, mipmapped: true)
            td.usage = [.shaderRead]
            td.storageMode = .private
            tex = device.makeTexture(descriptor: td)
        }
        guard let m = tex, let blit = cb.makeBlitCommandEncoder() else { return nil }
        blit.copy(from: input, sourceSlice: 0, sourceLevel: 0, sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                  sourceSize: MTLSize(width: input.width, height: input.height, depth: 1),
                  to: m, destinationSlice: 0, destinationLevel: 0, destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        blit.generateMipmaps(for: m)
        blit.endEncoding()
        cb.addCompletedHandler { [weak self] _ in
            guard let self else { return }
            self.mipLock.lock()
            // 1 つの大きさにつき 3 枚まで取っておく
            if self.mipPool[key, default: []].count < 3 { self.mipPool[key, default: []].append(m) }
            self.mipLock.unlock()
        }
        return m
    }
}
