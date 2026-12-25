<div align="center">

<img src="docs/icon.png" width="120" alt="Sehrpad belgisi">

# Sehrpad

**Noutbuk trackpadini boshqaruv paneliga aylantiradi**

Bitta tugmani bosib turing: ovoz, yorqinlik, video va ilovalar barmog‘ingiz ostida.<br>Qo‘yib yuborsangiz, yana oddiy trackpad.

[**⬇ Mac uchun yuklab olish**](https://github.com/Azizbek1731/SehrPad/releases/latest/download/Sehrpad.zip) · **Windows: tez orada**

**O‘zbekcha** · [English](README.en.md)

<img src="docs/panel.jpg" width="640" alt="Sehrpad paneli: ovoz, yorqinlik, tugmalar, video">

<sub>made by Azizbek for Shmd</sub>

</div>

## Nima qila oladi

| Trackpadning joyi | Vazifasi |
|---|---|
| **O‘ng chet** | Ovozni balandlatish va pasaytirish |
| **Chap chet** | Ekran yorqinligi |
| **Past chet** | Videoni oldinga yoki orqaga o‘tkazish |
| **Tepa chiziq** | O‘zingiz tanlagan 5 ta tugma: ilova, sayt, skrinshot, pauza… |
| **O‘rtasi** | Shakl chizish: masalan, aylana hamma oynalarni ko‘rsatadi |

- **Ilovaga mos tugmalar.** Chrome’da tablar, taqdimotda slaydlar uchun alohida tugmalar chiqadi. Istalgan ilovani qo‘shsa bo‘ladi.
- **Matn yozish.** Ko‘p ishlatadigan matningizni bitta tugma bilan yozadi.
- **Shmd dizayni** va yana bir nechta ko‘rinish, 8 rang, 15 til.

## Mac’ga o‘rnatish

macOS 26 yoki yangirog‘i va Apple Silicon (M1 va keyingilari) kerak.

1. [Sehrpad.zip](https://github.com/Azizbek1731/SehrPad/releases/latest/download/Sehrpad.zip) faylini yuklab oling va ikki marta bosib oching.
2. **Sehrpad**’ni **Applications** (Ilovalar) papkasiga suring va oching.
3. macOS ogohlantiradi va ilovani ochmaydi. **Tizim sozlamalari → Maxfiylik va xavfsizlik** bo‘limida pastga tushib, Sehrpad yonidagi **Baribir ochish** (Open Anyway) ni bosing.
4. **Tizim sozlamalari → Maxfiylik va xavfsizlik → Universal kirish** (Accessibility) ro‘yxatida **Sehrpad**’ni yoqing.
5. O‘ng ⌘ ni bosib turing. Tayyor!

> Ogohlantirish ilova Apple’ning pullik tekshiruvidan (notarizatsiya) o‘tmagani uchun chiqadi.

## Windows’ga o‘rnatish (tez orada)

> Windows versiyasi hali chiqmagan, sinovdan o‘tgach shu yerda paydo bo‘ladi. Quyidagi havolalar o‘shanda ishlaydi.

Windows 10 (2004) yoki yangirog‘i va **precision touchpad** kerak.

1. [Sehrpad-Setup.exe](https://github.com/Azizbek1731/SehrPad/releases/download/windows/Sehrpad-Setup.exe) ni yuklab oling va oching ([ARM noutbuklar uchun](https://github.com/Azizbek1731/SehrPad/releases/download/windows/Sehrpad-Setup-arm64.exe)). Administrator huquqi kerak emas.
2. “Windows protected your PC” oynasi chiqsa, **More info → Run anyway** ni bosing: ilova pullik sertifikat bilan imzolanmagan.
3. Tilni tanlang va **o‘ng Ctrl** ni bosib turing.

O‘rnatmasdan ishlatish uchun [portativ nusxa](https://github.com/Azizbek1731/SehrPad/releases/download/windows/Sehrpad-portable-x64.zip) ham bor.

## Yangilanish

Sehrpad yangi versiyani o‘zi tekshiradi va kompyuter bo‘sh turganda o‘rnatadi. Har bir yangilanishning imzosi tekshiriladi, begona fayl o‘rnatilmaydi. Buni **Sozlamalar → Umumiy** bo‘limida o‘chirsa bo‘ladi. Hozir tekshirish uchun sozlamalardagi Sehrpad belgisini bosing.

## Maxfiylik

Universal kirish ruxsati tanlangan tugma bosilganini bilish va kursorni to‘xtatib turish uchun kerak. Sehrpad yozganlaringizni kuzatmaydi va hech qayerga yubormaydi. Internetga faqat GitHub’dan yangi versiyani tekshirish va yuklash uchun chiqadi. “Matn yozish” tugmasidagi matn kompyuteringizda shifrlanmasdan saqlanadi, shuning uchun u yerga parol yozmang.

<details>
<summary><b>Dasturchilar uchun</b></summary>

```bash
./scripts/build.sh      # dist/Sehrpad.app (Xcode Command Line Tools yetadi)
./scripts/test.sh       # mantiq sinovlari
./scripts/release.sh 1.0.1 "Nima yangi"   # hammaga yangi versiya chiqarish (faqat egasi)
```

Windows qismi: [windows/README.md](windows/README.md).

</details>
