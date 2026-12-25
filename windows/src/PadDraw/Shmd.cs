using PadCore;
using SkiaSharp;
using static PadDraw.Pen;

namespace PadDraw;

/// <summary>The look of Sehrpad: pastel colours, white cards, puffy badges and a smiling star.</summary>
public static class Shmd
{
    public const string Credit = "made by Azizbek for Shmd";
    /// <summary>Seconds the opening scene lasts.</summary>
    public const double IntroLength = 3;

    public static readonly SKColor Ink = Hex(0x3B2A7A), Soft = Hex(0x75659F), Violet = Hex(0x7C5CE6);
    public static readonly SKColor[] Lilac = [Hex(0xBBA8FF), Hex(0x8B6FF0)], Pink = [Hex(0xFFB6D2), Hex(0xF2749F)], Honey = [Hex(0xFFE08A), Hex(0xF5B93F)],
        Mint = [Hex(0xA4E8CB), Hex(0x4FBF93)], Blue = [Hex(0xACD6FF), Hex(0x639FF2)], Dawn = [Hex(0xE3D8FF), Hex(0xF9DDF0), Hex(0xFFEFDB), Hex(0xDBF3EA)];

    internal static double Clamp(double v) => Math.Clamp(v, 0, 1);
    /// <summary>Goes a little too far, then settles.</summary>
    internal static double Pop(double t) { double x = Clamp(t) - 1; return 1 + 2.7 * x * x * x + 1.7 * x * x; }
    internal static SKShader Slant(SKRect r, SKColor[] k) => SKShader.CreateLinearGradient(new(r.Left, r.Top), new(r.Right, r.Bottom), k, SKShaderTileMode.Clamp);
    static SKRect Shift(SKRect r, float x, float y) => new(r.Left + x, r.Top + y, r.Right + x, r.Bottom + y);

    /// <summary>A surface puffed up like modelling clay: light on the upper left edge, shade on the lower right one.</summary>
    internal static void Clay(Pen p, SKRect r, float rad, SKColor[] c, float k = 1)
    {
        var dark = Mix(c[1], SKColors.Black, 0.3);
        p.Fill(Shift(r, 0, 2.5f * k), rad, A(c[1], 0.35), 2.6f * k);
        p.Fill(r, rad, Slant(r, c));
        p.Clip(r, rad, () =>
        {
            var big = Inset(r, -3 * k);
            p.Edge(Shift(big, -2.6f * k, -3 * k), rad + 3 * k, A(dark, 0.45), 4 * k, 1.8f * k);
            p.Edge(Shift(big, 2.6f * k, 3 * k), rad + 3 * k, W(0.8), 4 * k, 1.5f * k);
        });
    }

    /// <summary>A five-pointed star with round tips.</summary>
    internal static SKPoint[] Star(float cx, float cy, float radius)
    {
        float h = radius * 0.22f;
        SKPoint V(int i) { double a = -Math.PI / 2 + i * Math.PI / 5; float d = i % 2 == 0 ? radius - h : radius * 0.42f; return new(cx + d * (float)Math.Cos(a), cy + radius * 0.05f + d * (float)Math.Sin(a)); }
        static (double X, double Y) Out(SKPoint a, SKPoint b) { double x = b.X - a.X, y = b.Y - a.Y, l = Math.Sqrt(x * x + y * y); return (y / l, -x / l); }
        List<SKPoint> o = [];
        for (int i = 0; i < 10; i++)
        {
            var v = V(i);
            var (n, m) = (Out(V(i + 9), v), Out(v, V(i + 1)));
            if (i % 2 == 1) { double q = h / (1 + n.X * m.X + n.Y * m.Y); o.Add(new(v.X + (float)((n.X + m.X) * q), v.Y + (float)((n.Y + m.Y) * q))); continue; }
            double from = Math.Atan2(n.Y, n.X), to = Math.Atan2(m.Y, m.X);
            if (to < from) to += 2 * Math.PI;
            for (int j = 0; j <= 10; j++) { double a = from + (to - from) * j / 10; o.Add(new(v.X + h * (float)Math.Cos(a), v.Y + h * (float)Math.Sin(a))); }
        }
        return [.. o];
    }
    internal static void PuffyStar(Pen p, float cx, float cy, float size, SKColor[] c)
    {
        float k = size / 55, r = size / 2;
        var pts = Star(cx, cy, r);
        p.Path(pts.Select(q => new SKPoint(q.X, q.Y + 2.4f * k)), default, 0, 2.6f * k, true, SKShader.CreateColor(A(c[1], 0.42)));
        p.Path(pts, default, 0, 0, true, Slant(At(cx, cy, size, size), c));
        p.Path(Star(cx + 0.5f * k, cy + 0.9f * k, r * 0.98f), A(Mix(c[1], SKColors.Black, 0.25), 0.30), 1.6f * k, 1.1f * k, true);
        p.Path(Star(cx - 1.1f * k, cy - 1.7f * k, r * 0.74f), default, 0, 2.6f * k, true, SKShader.CreateColor(W(0.42)));
    }

    /// <summary>The star with a face.</summary>
    internal static void Buddy(Pen p, float cx, float cy, float size, double turn = 0)
    {
        p.C.Save(); p.C.Translate(cx, cy); p.C.RotateDegrees((float)turn);
        PuffyStar(p, 0, 0, size, Honey);
        foreach (int s in new[] { -1, 1 })
        {
            float x = s * size * 0.1025f, y = -size * 0.01f;
            p.Fill(At(x, y, size * 0.075f, size * 0.1f), size * 0.0375f, Ink);
            p.Dot(x + size * 0.016f, y - size * 0.024f, size * 0.016f, W(1));
            p.Fill(At(s * size * 0.19f, size * 0.085f, size * 0.1f, size * 0.06f), size * 0.03f, A(Pink[1], 0.55));
        }
        p.Arc(0, size * 0.085f, size * 0.058f, 20, 140, Ink, size * 0.028f);
        p.C.Restore();
    }

    internal static void Cloud(Pen p, float cx, float cy, float w)
    {
        float h = w * 0.56f, l = cx - w / 2, t = cy - h / 2;
        var body = new SKRect(l, t + h * 0.5f, l + w, t + h);
        var k = Hex(0xFCFAFF);
        p.Fill(Shift(body, 0, w * 0.05f), h * 0.25f, A(Violet, 0.16), w * 0.06f);
        p.Fill(body, h * 0.25f, k);
        p.Dot(l + w * 0.29f, t + h * 0.55f, w * 0.188f, k);
        p.Dot(l + w * 0.58f, t + h * 0.44f, w * 0.23f, k);
    }

    /// <summary>
    /// The signature, centred on (x, y). <paramref name="time"/>: a wave keeps running along the letters.
    /// <paramref name="typed"/>: seconds since the letters began to appear one by one.
    /// </summary>
    public static void Signature(SKCanvas canvas, float x, float y, float size, SKColor plain, double? time, double? typed = null)
    {
        var p = new Pen(canvas);
        var letters = Credit.Split(' ').SelectMany((w, i) => (i == 0 ? "" : " ").Concat(w).Select(ch => (Text: ch.ToString(), Colour: ch == ' ' ? plain : w == "Azizbek" ? Violet : w == "Shmd" ? Pink[1] : plain, Face: w is "Azizbek" or "Shmd" ? Face.Bold : Face.Semi))).ToArray();
        var widths = letters.Select(l => { var r = Fonts.Split(l.Text, l.Face)[0]; using var f = Fonts.Make(r.Face, size); return Fonts.Width(r.Text, f); }).ToArray();
        double n = letters.Length, wave = time is { } t ? t % 3.6 / 3.6 * (n + 16) - 8 : -99;
        float at = x - widths.Sum() / 2;
        for (int i = 0; i < letters.Length; i++)
        {
            var (text, colour, face) = letters[i];
            double d = Math.Exp(-(i - wave) * (i - wave) / 5), q = typed is { } e ? (e - i * 0.035) / 0.32 : 1;
            float mid = at + widths[i] / 2;
            at += widths[i];
            if (text == " " || q <= 0) continue;
            canvas.Save();
            canvas.Translate(mid, y - size * 0.32f * (float)d);
            canvas.Scale((float)(typed is null ? 1 + 0.18 * d : Math.Max(0.01, Pop(q))));
            p.Text(text, 0, 0, size, A(Mix(colour, Honey[1], d * 0.75), Clamp(q * 2)), face);
            canvas.Restore();
        }
    }

    /// <summary>The opening scene <paramref name="e"/> seconds after it began.</summary>
    public static void Scene(SKCanvas canvas, SKRect r, double e)
    {
        var p = new Pen(canvas);
        float w = r.Width, h = r.Height, u = Math.Min(w, h) / 100;
        p.Fill(r, 0, Slant(r, Dawn));
        void Puff(double x, double y, float s) => Cloud(p, r.Left + (float)x * w, r.Top + (float)y * h, s * u);
        void Sign(string n, SKColor c, double x, double y, float s) => p.Icon(n, r.Left + (float)x * w, r.Top + (float)y * h, s * u * 1.3f, c);
        Puff(0.13, 0.16, 26); Puff(0.88, 0.27, 20); Puff(0.82, 0.9, 30);
        Sign("sparkle", Honey[1], 0.3, 0.09, 6); Sign("star", Honey[1], 0.93, 0.62, 5); Sign("heart", Pink[1], 0.07, 0.7, 5); Sign("sparkle", Lilac[1], 0.2, 0.92, 5); Sign("heart", Pink[1], 0.7, 0.08, 4);

        double star = Pop(e / 0.55), name = Pop((e - 0.4) / 0.4), bob = Math.Sin(Math.Max(0, e - 0.55) * 4);
        canvas.Save();
        canvas.Translate(r.MidX, r.MidY);
        canvas.Scale(Math.Min(1.5f, h / 560));
        SKColor[] ring = [Pink[1], Lilac[1], Mint[1], Honey[1]];
        if (e >= 0.3) for (int i = 0; i < 8; i++)
        {
            double a = i / 8.0 * 2 * Math.PI + 0.3, q = Clamp((e - 0.3) / 0.7), d = 70 + 75 * q;
            p.Icon(i % 2 == 0 ? "sparkle" : "heart", (float)(d * Math.Cos(a)), -59 + (float)(d * 0.72 * Math.Sin(a)), 21 * (float)Math.Max(0.01, q), A(ring[i % 4], 1 - 0.35 * Clamp((e - 1.4) / 1)));
        }
        canvas.Save();
        canvas.Translate(0, -59 + 4 * (float)bob);
        canvas.Scale((float)Math.Max(0.01, star));
        Buddy(p, 0, 0, 170, (1 - Clamp(e / 0.55)) * -50 + 4 * bob);
        canvas.Restore();
        if (e > 0.4)
        {
            canvas.Save();
            canvas.Translate(0, 112);
            canvas.Scale((float)Math.Max(0.01, name));
            p.Text("Sehrpad", 0, 0, 50, A(Ink, Clamp((e - 0.4) * 5)), Face.Bold);
            canvas.Restore();
        }
        Signature(canvas, 0, 165, 21, Soft, null, e - 0.85);
        canvas.Restore();
    }
}

public sealed partial class PadPainter
{
    void ShmdPanel()
    {
        const PadDraw.Face Bold = PadDraw.Face.Bold;
        bool own = s.Color == PadColor.Asl;
        SKColor ink = Shmd.Ink, soft = Shmd.Soft;
        SKColor[] Tint(int i) => own ? (i % 5) switch { 0 => Shmd.Lilac, 1 => Shmd.Pink, 2 => Shmd.Honey, 3 => Shmd.Mint, _ => Shmd.Blue } : (i % 5) switch { 1 => pal.Bri, 2 => pal.Seek, 3 => pal.Pick, _ => pal.Vol };
        SKColor[] sky = own ? Shmd.Dawn : [.. new[] { pal.Vol[0], pal.Bri[0], pal.Seek[0] }.Select(k => Mix(k, SKColors.White, 0.72))];
        p.Fill(new(pad.Left + 2, pad.Top + 6, pad.Right - 2, pad.Bottom + 4), 40, A(ink, 0.32), 12);
        p.Fill(pad, 40, Shmd.Slant(pad, sky));
        p.Edge(pad, 40, W(0.9), 2.5f);

        // Cards at the rim keep the same distance from it all round.
        SKRect Nook(Zone z)
        {
            var r = s.Layout.Rect(z);
            float x0 = r.X < 0.001 ? 12 : 5, x1 = r.MaxX > 0.999 ? 12 : 5, y0 = r.MaxY > 0.999 ? 12 : 5, y1 = r.Y < 0.001 ? 12 : 5;
            return new((float)r.X * Wide + x0, (float)(1 - r.MaxY) * High + y0, (float)r.MaxX * Wide - x1, (float)(1 - r.Y) * High - y1);
        }
        SKRect Card(Zone z)
        {
            var f = Nook(z);
            p.Fill(new(f.Left, f.Top + 3, f.Right, f.Bottom + 3), 28, A(Shmd.Violet, 0.16), 5);
            p.Fill(f, 28, W(z == Zone.Shape ? 0.55 : 0.88));
            if (On(z) && z != Zone.Shape) p.Edge(f, 28, Down(f, pal.Of(z)), 3); else p.Edge(f, 28, W(1), 1.5f);
            return f;
        }
        void Badge(float x, float y, float d, SKColor[] c, string icon, float k = 1)
        {
            Shmd.Clay(p, At(x, y, d, d), d * 0.32f, c, k);
            p.Icon(icon, x, y + k, d * 0.58f, A(Mix(c[1], SKColors.Black, 0.3), 0.5), 2.2f);
            p.Icon(icon, x, y, d * 0.58f, W(1), 2.2f);
        }
        void Art(int i, float x, float y, float d, float k = 1) { if (Face(i).Image != null) FaceIcon(i, x, y, d, ink); else Badge(x, y, d, Tint(i), Face(i).Icon, k); }

        foreach (var z in new[] { Zone.Brightness, Zone.Volume })
        {
            if (!Has(z)) continue;
            var f = Card(z);
            var c = pal.Of(z);
            double? v = s.Level(z);
            float w = On(z) ? 50 : 42, h = f.Height - 108, bar = Math.Max(w / 2, h * (float)Shmd.Clamp(v ?? 0));
            var track = SKRect.Create(f.MidX - w / 2, f.Top + 48, w, h);
            p.Text(Percent(v), f.MidX, f.Top + 27, 22, ink, Bold, f.Width - 14);
            p.Fill(track, 15, A(c[0], 0.26));
            if (v > 0)
            {
                var b = new SKRect(track.Left, track.Bottom - bar, track.Right, track.Bottom);
                Shmd.Clay(p, b, Math.Min(15, bar / 2), c);
                if (bar > 58) p.Icon(z == Zone.Volume ? "music" : "star", b.MidX, b.Top + 24, 22, W(0.95));
            }
            Badge(f.MidX, f.Bottom - 31, 40, c, LevelIcon(z));
        }
        if (Has(Zone.Buttons))
        {
            var f = Card(Zone.Buttons);
            for (int i = 0; i < 5; i++)
            {
                var c = Cell(f, i);
                bool hot = s.Highlight == i;
                if (hot) p.Fill(Inset(c, 5, 6), 20, A(Tint(i)[0], 0.45));
                Art(i, c.MidX, f.MidY - 9, hot ? 46 : 40);
                p.Text(Face(i).Label, c.MidX, f.MidY + 26, 11.5f, ink, Bold, c.Width - 10);
            }
        }
        if (Has(Zone.Seek))
        {
            var f = Card(Zone.Seek);
            var r = s.Layout.Rect(Zone.Seek);
            var c = pal.Seek;
            double q = On(Zone.Seek) && s.Finger is { } at ? Shmd.Clamp((at.X - r.X) / r.W) : 0.5;
            float l = f.Left + 66, w = f.Width - 132, x = l + w * (float)q, y = f.MidY;
            p.Fill(new(l, y - 6, l + w, y + 6), 6, A(c[0], 0.32));
            Shmd.Clay(p, new(l, y - 6, Math.Max(l + 12, x), y + 6), 6, c, 0.6f);
            p.Dot(x, y + 2, 17, A(c[1], 0.5), 4);
            p.Dot(x, y, 17, W(1));
            Shmd.PuffyStar(p, x, y, 25, own ? Shmd.Honey : pal.Bri);
            Badge(f.Left + 32, y, 38, Tint(1), "back");
            Badge(f.Right - 32, y, 38, Tint(0), "forward");
        }

        var m = Card(Zone.Shape);
        float cx = m.MidX, cy = m.MidY, wide = m.Width - 36;
        void Note(string text) => p.Text(text, cx, cy + 41, 19, ink, Bold, wide);
        if (s.Stroke.Count > 1)
        {
            var line = s.Stroke.Select(Spot).ToArray();
            p.Path(line, A(Shmd.Violet, 0.3), 14, 5);
            p.Path(line, W(1), 14);
            p.Path(line, Tint(0)[1], 8);
        }
        else if (s.Content.Kind == ContentKind.Level)
        {
            p.Text(Percent(s.Content.Value), cx, cy - 13, 74, ink, Bold, wide);
            p.Text(Name(s.Content.Zone), cx, cy + 43, 17, soft, Bold, wide);
        }
        else if (s.Content is { Kind: ContentKind.Buttons, Index: >= 0 and var chosen }) { Art(chosen, cx, cy - 18, 66, 1.4f); Note(Face(chosen).Label); }
        else if (s.Content.Kind == ContentKind.Seek) { bool ahead = s.Content.Index > 0; Badge(cx, cy - 18, 66, Tint(ahead ? 0 : 1), ahead ? "forward" : "back", 1.4f); Note(ahead ? s.ForwardText : s.BackText); }
        else if (s.Content.Kind == ContentKind.Message) { Badge(cx, cy - 18, 66, s.Content.Ok ? Tint(3) : Shmd.Honey, s.Content.Icon, 1.4f); Note(s.Content.Text); }
        else
        {
            double t = s.Time;
            float Sway(double speed, double shift = 0, double by = 3) => (float)(by * Math.Sin(t * speed + shift));
            float y = cy - 14;
            Shmd.Cloud(p, cx - 112, y + 22 + Sway(1.3), 74);
            Shmd.Cloud(p, cx + 112, y - 20 + Sway(1.3, 2), 58);
            p.Icon("heart", cx + 88, y + 32 + Sway(2, 0, 2), 18, Tint(1)[1]);
            p.Icon("sparkle", cx - 82, y - 34 + Sway(2, 1, 2), 22, Tint(2)[1]);
            Shmd.Buddy(p, cx, y + Sway(3.1), 104, 4 * Math.Sin(t * 2.2));
            if (Has(Zone.Shape)) p.Text(s.DrawHint, cx, cy + 55, 15, ink, Bold, wide);
        }
        if (s.Finger != null && s.Active is not (Zone.Seek or Zone.Buttons)) Glow(pal.Of(s.Active ?? Zone.Shape)[1]);
    }
}
