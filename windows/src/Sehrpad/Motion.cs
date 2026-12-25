using System.Diagnostics;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using SkiaSharp;

namespace Sehrpad;

/// <summary>
/// A moving Skia drawing. It rests while its window is not the active one, and stands still when animations are switched off in Windows:
/// then the time it is given is null.
/// </summary>
sealed class Motion : FrameworkElement
{
    readonly DispatcherTimer timer = new(DispatcherPriority.Render) { Interval = TimeSpan.FromMilliseconds(33) };
    readonly Stopwatch clock = new();
    readonly Action<SKCanvas, float, float, double?> paint;
    WriteableBitmap? bitmap;

    public Motion(Action<SKCanvas, float, float, double?> painter, bool always = false)
    {
        paint = painter;
        FlowDirection = FlowDirection.LeftToRight;
        timer.Tick += (_, _) => { if (always || Window.GetWindow(this) is { IsActive: true }) Paint(); };
        Loaded += (_, _) => { clock.Start(); Paint(); if (SystemParameters.ClientAreaAnimation) timer.Start(); };
        Unloaded += (_, _) => timer.Stop();
    }

    protected override void OnRenderSizeChanged(SizeChangedInfo i) { base.OnRenderSizeChanged(i); Paint(); }
    protected override void OnRender(DrawingContext d) { if (bitmap != null) d.DrawImage(bitmap, new Rect(RenderSize)); }

    void Paint()
    {
        if (ActualWidth < 1 || ActualHeight < 1) return;
        double s = VisualTreeHelper.GetDpi(this).DpiScaleX;
        int w = (int)Math.Ceiling(ActualWidth * s), h = (int)Math.Ceiling(ActualHeight * s);
        if (bitmap is null || bitmap.PixelWidth != w || bitmap.PixelHeight != h) { bitmap = new(w, h, 96 * s, 96 * s, PixelFormats.Pbgra32, null); InvalidateVisual(); }
        bitmap.Lock();
        using (var f = SKSurface.Create(new SKImageInfo(w, h, SKColorType.Bgra8888, SKAlphaType.Premul), bitmap.BackBuffer, bitmap.BackBufferStride))
        {
            f.Canvas.Clear(SKColors.Transparent);
            f.Canvas.Scale((float)s);
            double? now = SystemParameters.ClientAreaAnimation ? clock.Elapsed.TotalSeconds : null;
            paint(f.Canvas, (float)ActualWidth, (float)ActualHeight, now);
            f.Flush();
        }
        bitmap.AddDirtyRect(new Int32Rect(0, 0, w, h));
        bitmap.Unlock();
    }
}
