using System.Text.Json;
using System.Text.Json.Serialization;
using PadCore;
using static PadDraw.L;

namespace PadDraw;

public enum TriggerKey { RightCtrl, RightAlt, RightShift, CapsLock, LeftCtrl }
public enum SeekMode { Arrows, Tracks }
public enum ActionKind { None, OpenApp, OpenUrl, Snip, Screenshot, Desktop, TaskView, PlayPause, NextTrack, PrevTrack, Mute, Search, QuickSettings, Clipboard, Emoji, Lock, DisplayOff, TypeText, NewTab, CloseTab, ReopenTab, PrevSlide, NextSlide }

public sealed record PadAction(ActionKind Kind, string? Value = null, string? Name = null)
{
    [JsonIgnore] public Uri? Url
    {
        get
        {
            var v = Value?.Trim();
            if (Kind != ActionKind.OpenUrl || string.IsNullOrEmpty(v)) return null;
            return Uri.TryCreate(v.Contains("://") ? v : "https://" + v, UriKind.Absolute, out var u) && u.Scheme is "http" or "https" && u.Host.Length > 0 ? u : null;
        }
    }
    [JsonIgnore] public string Title => Kind switch
    {
        ActionKind.OpenApp => string.IsNullOrEmpty(Value) ? T("Ilova tanlang", "Выберите приложение", "Choose an app") : !string.IsNullOrWhiteSpace(Name) ? Name : AppName(Value),
        ActionKind.OpenUrl => Url is { } u ? (u.Host.StartsWith("www.") ? u.Host[4..] : u.Host) : T("Sayt", "Сайт", "Website"),
        ActionKind.TypeText => string.IsNullOrWhiteSpace(Value) ? Kind.Title() : Short(Value),
        _ => Kind.Title(),
    };
    /// <summary>The beginning of a saved text, enough to recognise it on a button.</summary>
    static string Short(string text)
    {
        var one = string.Join(' ', text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        var e = new System.Globalization.StringInfo(one);
        return e.LengthInTextElements <= 18 ? one : e.SubstringByTextElements(0, 17).TrimEnd() + "…";
    }
    /// <summary>For the narrow buttons of the panel.</summary>
    [JsonIgnore] public string ShortTitle => Kind == ActionKind.Snip ? ActionKind.Screenshot.Title() : Title;
    [JsonIgnore] public string Icon => Kind == ActionKind.OpenApp && Value?.EndsWith("notepad.exe", StringComparison.OrdinalIgnoreCase) == true ? "notepad" : Kind.Icon();
    static string AppName(string path)
    {
        var n = path[(path.LastIndexOfAny(['\\', '/']) + 1)..];
        int dot = n.LastIndexOf('.');
        if (dot > 0) n = n[..dot];
        return n.Length > 0 ? char.ToUpperInvariant(n[0]) + n[1..] : path;
    }
}

public static class Names
{
    public static string Title(this ActionKind k) => k switch
    {
        ActionKind.None => T("Hech narsa", "Ничего", "Nothing"),
        ActionKind.OpenApp => T("Ilova ochish", "Открыть приложение", "Open app"),
        ActionKind.OpenUrl => T("Sayt ochish", "Открыть сайт", "Open website"),
        ActionKind.Snip => T("Skrinshot (qism)", "Снимок области", "Area screenshot"),
        ActionKind.Screenshot => T("Skrinshot", "Скриншот", "Screenshot"),
        ActionKind.Desktop => T("Ish stoli", "Рабочий стол", "Show Desktop"),
        ActionKind.TaskView => T("Hamma oynalar", "Все окна", "Task View"),
        ActionKind.PlayPause => T("Play/Pauza", "Плей/Пауза", "Play/Pause"),
        ActionKind.NextTrack => T("Keyingi trek", "Следующий трек", "Next track"),
        ActionKind.PrevTrack => T("Oldingi trek", "Предыдущий трек", "Previous track"),
        ActionKind.Mute => T("Ovozsiz", "Без звука", "Mute"),
        ActionKind.Search => T("Qidiruv", "Поиск", "Search"),
        ActionKind.QuickSettings => T("Tezkor sozlamalar", "Быстрые настройки", "Quick settings"),
        ActionKind.Clipboard => T("Nusxalar tarixi", "Журнал буфера обмена", "Clipboard history"),
        ActionKind.Emoji => T("Emoji", "Эмодзи", "Emoji"),
        ActionKind.Lock => T("Ekranni qulflash", "Заблокировать экран", "Lock screen"),
        ActionKind.TypeText => T("Matn yozish", "Вставить текст", "Type text"),
        ActionKind.NewTab => T("Yangi tab", "Новая вкладка", "New tab"),
        ActionKind.CloseTab => T("Tabni yopish", "Закрыть вкладку", "Close tab"),
        ActionKind.ReopenTab => T("Yopilgan tab", "Вернуть вкладку", "Reopen tab"),
        ActionKind.PrevSlide => T("Oldingi slayd", "Предыдущий слайд", "Previous slide"),
        ActionKind.NextSlide => T("Keyingi slayd", "Следующий слайд", "Next slide"),
        _ => T("Ekranni o‘chirish", "Выключить экран", "Turn display off"),
    };
    public static string Icon(this ActionKind k) => k switch
    {
        ActionKind.OpenApp => "app", ActionKind.OpenUrl => "globe", ActionKind.Snip => "snip", ActionKind.Screenshot => "screenshot", ActionKind.Desktop => "desktop", ActionKind.TaskView => "taskview",
        ActionKind.PlayPause => "playpause", ActionKind.NextTrack => "next", ActionKind.PrevTrack => "prev", ActionKind.Mute => "vol0", ActionKind.Search => "search", ActionKind.QuickSettings => "quick",
        ActionKind.Clipboard => "clipboard", ActionKind.Emoji => "emoji", ActionKind.Lock => "lock", ActionKind.DisplayOff => "moon",
        ActionKind.TypeText => "text", ActionKind.NewTab => "newtab", ActionKind.CloseTab => "closetab", ActionKind.ReopenTab => "reopen", ActionKind.PrevSlide => "prevslide", ActionKind.NextSlide => "nextslide", _ => "none",
    };
    public static string Title(this TriggerKey k) => k switch
    {
        TriggerKey.RightCtrl => T("O‘ng Ctrl", "Правый Ctrl", "Right Ctrl"),
        TriggerKey.RightAlt => T("O‘ng Alt", "Правый Alt", "Right Alt"),
        TriggerKey.RightShift => T("O‘ng Shift", "Правый Shift", "Right Shift"),
        TriggerKey.LeftCtrl => T("Chap Ctrl", "Левый Ctrl", "Left Ctrl"),
        _ => "Caps Lock",
    };
    public static int Vk(this TriggerKey k) => k switch { TriggerKey.RightCtrl => 0xA3, TriggerKey.RightAlt => 0xA5, TriggerKey.RightShift => 0xA1, TriggerKey.LeftCtrl => 0xA2, _ => 0x14 };
    public static string Title(this Zone z) => z switch
    {
        Zone.Volume => T("Ovoz", "Громкость", "Volume"), Zone.Brightness => T("Yorqinlik", "Яркость", "Brightness"), Zone.Seek => T("Video", "Видео", "Video"),
        Zone.Buttons => T("Tugmalar", "Кнопки", "Buttons"), _ => T("Shakllar", "Фигуры", "Shapes"),
    };
    public static string Title(this PadShape s) => s switch
    {
        PadShape.Circle => T("Aylana", "Круг", "Circle"), PadShape.Triangle => T("Uchburchak", "Треугольник", "Triangle"), PadShape.Square => T("Kvadrat", "Квадрат", "Square"),
        PadShape.Check => T("V belgisi", "Галочка V", "V mark"), PadShape.Caret => T("Tepa burchak", "Уголок вверх", "Caret"), PadShape.Zed => T("Z harfi", "Буква Z", "Letter Z"),
        PadShape.Left => T("Chapga chiziq", "Линия влево", "Line left"), PadShape.Right => T("O‘ngga chiziq", "Линия вправо", "Line right"),
        PadShape.Up => T("Tepaga chiziq", "Линия вверх", "Line up"), _ => T("Pastga chiziq", "Линия вниз", "Line down"),
    };
    public static string Title(this PadStyle s) => s switch
    {
        PadStyle.Shmd => "Shmd", PadStyle.Fluent => "Fluent", PadStyle.Rgb => "RGB",
        PadStyle.Tomchi => T("Tomchi", "Капля", "Droplet"), PadStyle.Plitka => T("Plitka", "Плитка", "Tiles"), PadStyle.Terminal => T("Terminal", "Терминал", "Terminal"),
        PadStyle.Regulyator => T("Regulyator", "Регулятор", "Knobs"), _ => T("Qog‘oz (yorug‘)", "Бумага (светлая)", "Paper (light)"),
    };
    public static string Title(this PadColor c) => c switch
    {
        PadColor.Asl => T("Asl rangi", "Исходный", "Original"), PadColor.Okean => T("Okean", "Океан", "Ocean"), PadColor.Shafaq => T("Shafaq", "Закат", "Sunset"), PadColor.Zumrad => T("Zumrad", "Изумруд", "Emerald"),
        PadColor.Sakura => T("Gilos guli", "Сакура", "Blossom"), PadColor.Neon => T("Neon", "Неон", "Neon"), PadColor.Oltin => T("Oltin", "Золото", "Gold"), _ => T("Oq-qora", "Чёрно-белый", "Mono"),
    };
}

/// <summary>The five buttons of one program. <see cref="Exe"/> is the name of its process, without ".exe".</summary>
public sealed record AppButtons(string Exe, string Name, PadAction[] Buttons)
{
    static readonly string[] Browsers = ["chrome", "msedge", "firefox", "brave", "opera", "browser", "vivaldi"], Slides = ["POWERPNT"];
    static bool In(string[] l, string exe) => l.Contains(exe, StringComparer.OrdinalIgnoreCase);
    static PadAction[] Make(params ActionKind[] k) => [.. k.Select(x => new PadAction(x))];
    /// <summary>A ready set for programs we know; the others start from the common buttons.</summary>
    public static PadAction[] Template(string exe, PadAction[] common) =>
        In(Browsers, exe) ? Make(ActionKind.NewTab, ActionKind.CloseTab, ActionKind.ReopenTab, ActionKind.PlayPause, ActionKind.Mute)
        : In(Slides, exe) ? Make(ActionKind.PrevSlide, ActionKind.NextSlide, ActionKind.Screenshot, ActionKind.PlayPause, ActionKind.Mute) : [.. common];
    public static AppButtons[] Standard => [.. new[] { ("chrome", "Chrome"), ("msedge", "Edge"), ("POWERPNT", "PowerPoint") }.Select(x => new AppButtons(x.Item1, x.Item2, Template(x.Item1, [])))];
    public bool Is(string? exe) => string.Equals(Exe, exe, StringComparison.OrdinalIgnoreCase);
}

public sealed record Settings
{
    public bool Enabled { get; init; } = true;
    /// <summary>Null until the user has chosen a language.</summary>
    public Lang? Language { get; init; }
    public TriggerKey Trigger { get; init; } = TriggerKey.RightCtrl;
    public bool ShowPanel { get; init; } = true;
    public PadStyle Style { get; init; } = PadStyle.Shmd;
    public PadColor Color { get; init; } = PadColor.Asl;
    public Zone[] Zones { get; init; } = Enum.GetValues<Zone>();
    public double Sensitivity { get; init; } = 1;
    public bool AbsoluteLevels { get; init; }
    public SeekMode Seek { get; init; } = SeekMode.Arrows;
    /// <summary>"Start with Windows" was switched on once; after that the user's choice is respected.</summary>
    public bool AutostartApplied { get; init; }
    public bool AutoUpdate { get; init; } = true;
    /// <summary>The first look at the settings points once at the key to hold.</summary>
    public bool KeyTipShown { get; init; }
    public PadAction[] Buttons { get; init; } = DefaultButtons;
    /// <summary>While one of these programs is in front, the panel shows its own buttons.</summary>
    public AppButtons[] Apps { get; init; } = AppButtons.Standard;
    public Dictionary<PadShape, PadAction> Shapes { get; init; } = DefaultShapes;

    public PadAction[] ButtonsFor(string? exe) => Apps.FirstOrDefault(a => a.Is(exe))?.Buttons ?? Buttons;
    public Settings WithButtons(string? exe, PadAction[] b) => exe is null ? this with { Buttons = b } : this with { Apps = [.. Apps.Select(a => a.Is(exe) ? a with { Buttons = b } : a)] };

    public static PadAction[] DefaultButtons => [new(ActionKind.OpenApp, @"C:\Windows\System32\notepad.exe"), new(ActionKind.Snip), new(ActionKind.Desktop), new(ActionKind.PlayPause), new(ActionKind.Mute)];
    public static Dictionary<PadShape, PadAction> DefaultShapes => new()
    {
        [PadShape.Circle] = new(ActionKind.TaskView), [PadShape.Square] = new(ActionKind.Screenshot), [PadShape.Triangle] = new(ActionKind.PlayPause), [PadShape.Check] = new(ActionKind.Desktop),
        [PadShape.Caret] = new(ActionKind.QuickSettings), [PadShape.Zed] = new(ActionKind.DisplayOff), [PadShape.Right] = new(ActionKind.NextTrack), [PadShape.Left] = new(ActionKind.PrevTrack),
    };

    [JsonIgnore] public PadLayout Layout => Style.Layout() with { Enabled = new HashSet<Zone>(Zones) };
    public PadAction Shape(PadShape s) => Shapes.GetValueOrDefault(s) ?? new(ActionKind.None);

    static readonly JsonSerializerOptions Json = new() { WriteIndented = true, Converters = { new JsonStringEnumConverter() } };
    public string ToJson() => JsonSerializer.Serialize(this, Json);

    /// <summary>Every field is read on its own: one unknown value (from a newer version, say) must not lose the rest.</summary>
    public static Settings FromJson(string text)
    {
        var d = new Settings();
        System.Text.Json.Nodes.JsonObject? o;
        try { o = System.Text.Json.Nodes.JsonNode.Parse(text) as System.Text.Json.Nodes.JsonObject; } catch (JsonException) { return d; }
        if (o is null) return d;
        V Get<V>(string k, V def) { try { return o[k] is { } n ? n.Deserialize<V>(Json) ?? def : def; } catch (Exception e) when (e is JsonException or NotSupportedException or InvalidOperationException) { return def; } }
        E Known<E>(E v, E def) where E : struct, Enum => Enum.IsDefined(v) ? v : def;
        var b = Get(nameof(Buttons), d.Buttons);
        return d with
        {
            Enabled = Get(nameof(Enabled), d.Enabled), Language = Get<Lang?>(nameof(Language), null) is { } l && Enum.IsDefined(l) ? l : null,
            Trigger = Known(Get(nameof(Trigger), d.Trigger), d.Trigger), ShowPanel = Get(nameof(ShowPanel), d.ShowPanel),
            Style = Known(Get(nameof(Style), d.Style), d.Style), Color = Known(Get(nameof(Color), d.Color), d.Color),
            Zones = Get(nameof(Zones), d.Zones).Where(Enum.IsDefined).Distinct().ToArray(), Sensitivity = Math.Clamp(Get(nameof(Sensitivity), d.Sensitivity), 0.5, 2),
            AbsoluteLevels = Get(nameof(AbsoluteLevels), d.AbsoluteLevels), Seek = Known(Get(nameof(Seek), d.Seek), d.Seek), AutostartApplied = Get(nameof(AutostartApplied), d.AutostartApplied), AutoUpdate = Get(nameof(AutoUpdate), d.AutoUpdate), KeyTipShown = Get(nameof(KeyTipShown), d.KeyTipShown),
            Buttons = b.Length == 5 && b.All(x => x is not null && Enum.IsDefined(x.Kind)) ? b : d.Buttons,
            Apps = [.. Get(nameof(Apps), d.Apps).Where(a => a is { Exe.Length: > 0, Name: not null, Buttons.Length: 5 } && a.Buttons.All(x => x is not null && Enum.IsDefined(x.Kind))).DistinctBy(a => a.Exe.ToLowerInvariant())],
            Shapes = Get(nameof(Shapes), d.Shapes).Where(x => x.Value is not null && Enum.IsDefined(x.Key) && Enum.IsDefined(x.Value.Kind)).ToDictionary(),
        };
    }

    public static Settings Load(string path) { try { return FromJson(File.ReadAllText(path)); } catch (Exception e) when (e is IOException or UnauthorizedAccessException) { return new(); } }
    /// <summary>Written next to the file and swapped in, so a crash cannot leave half a file.</summary>
    public void Save(string path)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path)!);
        File.WriteAllText(path + ".new", ToJson());
        File.Move(path + ".new", path, true);
    }
}
