# The design artifact's own index, vendored

Copied verbatim from `project/CLAUDE.md` of artifact `cd93b353-c66c-4ad4-97b1-80bcdf9a4e78`,
version `1796561686-d5f9`, on 2026-12-06. It is the design's own set of rules, written in
Russian by whoever edits the mockups, and it is kept here because it holds two things nothing
else records: which variants are frozen, and the palette as it came out of the contrast audit
together with the reasoning for each value.

It describes the *design document*, not this repository. Where it and `CLAUDE.md` disagree
about how the app is built, `CLAUDE.md` wins.

---

# Awake (Wake On Lan) — правила проекта

## Зафиксированные макеты

Файл `Awake iOS 26 Redesign.dc.html` содержит два тура вариантов редизайна.

**Варианты 1a (Glass), 1b (Tiles), 1c (Utility) — приняты и заморожены. Не редактировать никогда.**
Если пользователь просит доработать 1a / 1b / 1c — создавать **отдельный новый файл** (например
`Awake 1a Glass v2.dc.html`), а исходные варианты в `Awake iOS 26 Redesign.dc.html` оставлять
без изменений.

Варианты 2a–2e (Focus, Wallet, Editorial, Inline, Thumb) — тоже не трогать без прямой просьбы.

## Активные файлы

- `Awake Green Combo.dc.html` — принятая сборка на зелёной палитре (туры 3, 4, 5).
- `Awake Design System.dc.html` — дизайн-система, 8 разделов, включая аудит контраста.
- `Awake Components.dc.html` — компоненты, вынесенные из сборки Green Combo, 7 разделов.

Новые варианты добавляются новым туром сверху, старые туры не заменяются.
Принято из тура 5: заметка с обводкой акцентом и заливкой 10% (вариант 5a) — перенесена в 3a и 3c,
компонент описан в разделе 05 дизайн-системы. Не больше одной заметки на экран.

## Источники

- Репозиторий: `tr1ckyf0x-studio/wakeonlan-ios`, ветка `development` (см. `github.md`).
- Палитра из `Colors.xcassets`: Primary #E4E5E7 / #303136, Secondary #93959A,
  SecondaryVariant #636469 / #E4E5E7, Warning #D84547.
- Иконки устройств и UI — SF Symbols из приложенного Figma-файла, собраны в SVG-спрайт
  внутри макета (`<symbol id="ic-*">`), плюс `icons/*.svg` и логотип `icons/owl.svg`.
- Язык интерфейса в макетах — русский.

## Технические заметки

- Иконки в макетах рендерятся через `<svg><use href="#ic-…">`, а не через CSS `mask`:
  маски не отображаются в конвейере скриншотов и экспорта.

## Палитра после аудита контраста (тёмная · светлая)

Все значения проверены по WCAG 2.1 против тех поверхностей, на которых токен лежит.

- text-primary #F3F3F5 · #17181B
- text-secondary #A8AAAF · #5A5B60
- text-tertiary #808287 · #6A6C71 — поднят с #6E7075 / #93959A, те не давали 4,5 : 1
- accent #ADE04C, on-accent #1D2A08, accent-text #ADE04C · #49601C — литералом,
  не `color-mix`: каталог ассетов хочет фиксированный hex, и вычисление разъезжалось с документацией
- accEdge transparent · #5E7A29 — обводка главной кнопки на светлой
- status-on #ADE04C · #5E7A29, status-quiet #6E7075 · #7C7E83 — у индикатора свои токены
- warning #D84547 в обеих, warning-text #FF8A8B · #A82B2E — светлое значение считано
  против подложки пилюли (warning 20% над surface), а не против самой surface

Прозрачности в цветах статуса нет — множитель 0,6 проваливал порог. При правке палитры
обновлять разделы 01 и 08 дизайн-системы — там цифры зашиты в разметку.
Третичный текст живёт только на background и surface: на подсвеченной строке (accent 9%)
11px третичного не берёт 4,5 : 1 на тёмной теме, там хвост строки — text-secondary.
