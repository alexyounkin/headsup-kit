# The personal HeadsUp layout

This is the layout from the video, not a screenshot of [Window Meter](SETUP.md). The drawings use invented readings, session names and account labels. They show one possible configuration. Display size, session count and optional controls change the geometry. Measurements are in macOS points, not image pixels.

**What ships:** Window Meter has two usage rings, a hover panel, ordinary reset countdowns, optional read-only Codex reset information and source controls. It uses copper **CC** and blue **CX** labels. It has no session list, account selector, Claude credit balance or reset action. Neither provider endorses this project.

## 1. Compact view

![Annotated compact example. A and B stand in for the provider marks. The outer rings show 71% and 88%.](assets/reference-compact.svg)

The black strip touches the top edge. From left to right: Claude ring, Claude sessions, camera gap, Codex sessions, Codex ring. An optional count can sit before the right ring. Each side grows independently. The gap stays aligned with the camera, even if the two sides differ.

| Part | Personal layout |
|---|---|
| Camera | Measure the top safe area and the gap between the screen’s two upper usable areas. The drawing uses a 180 × 36 pt gap. Without a notch, center a 22 pt strip. |
| Shell | Black `#000000`, square top corners. Bottom radius: 10 pt with a notch, 9 pt without. Each camera-side wing is at least 32 pt wide. |
| Standard spacing | 14 pt outside inset, 12 pt between a ring and its session group, 6 pt between session slots. The denser setting uses 8, 8 and 4 pt respectively. |
| Usage ring | 15 pt slot, 14 pt circle, 2 pt round-ended stroke. Start at twelve o’clock. Track: white at 18% opacity. Center a 6.5 pt monochrome mark at 80% white. Missing readings hide that ring in the personal version. |
| Session mark | Fit a 12.5 pt mark in a 14 pt slot. Use a soft matching shadow, 2.5 pt radius. Green means a response is needed, red means working, gray means idle. Session colors describe activity, not usage. |

The personal rings use green `#40DB73`, amber `#FFB840` and red `#FF524D` for increasing usage. The **arc length** shows the highest percentage used across the selected provider’s windows. Window Meter instead keeps each provider’s color constant.

## 2. Expanded view

![Annotated personal panel with sample sessions, two Claude accounts, Codex, ordinary renewal times and inert reset controls.](assets/reference-expanded.svg)

The camera row stays at the top. Each side gains half the extra width. The panel starts at 420 pt wide, with 18 pt lower corners and 16 pt side insets. It can widen for longer reset text. The optional wider setting on an external display targets 24% of usable width, between 420 and 500 pt where space permits. The list area is capped at 520 pt.

| Part | Placement and typography |
|---|---|
| Sessions | A 24 pt heading precedes each group of 46 pt rows. A 26 pt tile holds a white mark at 56% of tile size. Claude uses a terracotta tile `#CC7352`; Codex uses dark gray `#474747`. A status dot sits at the lower right. Leave 11 pt to the 12 pt semibold title and 11 pt subtitle. |
| Usage heading | Set **USAGE** at 9.5 pt semibold with 0.6 pt tracking. An optional account selector sits opposite. **Both** shows separate rows. The ring follows the account with the highest five-hour usage, then its highest window. The example selects 42% over 30%, so the ring shows that account’s 71% weekly reading. |
| Provider | Each group starts 16 pt from the left. A 66 pt column holds a 10 pt mark and an 11 pt semibold label with a 5 pt gap. Leave 10 pt before the first window. Separate groups by 6 pt. |
| Window | Starting at x = 92 pt, use a 32 pt label, a 44–90 × 5 pt bar, a 32 pt right-aligned percentage and the renewal detail. Leave 7 pt between columns. Use 20 pt rows and 10.5 pt text with tabular percentage digits. |
| Footer | Reserve 32 pt. Place settings and any available list controls at the right. |

### Reading the two reset rows

**Ordinary renewal** sits beside the percentage. At the illustrated time, Thursday 14:28, `resets 15:40 · 1h 12m` gives the local clock and remaining time. Later days add the weekday. Longer intervals add the month and day. Details can move below the bar with a 2 pt gap. The personal layout can highlight an approaching weekly renewal in amber.

**Extra credits** occupy a separate line beneath the windows. A 10 pt circular arrow precedes the count, with 5 pt gaps. Blue `#73BFFF` becomes amber near expiry. A shared deadline reads **Expires**. Different deadlines use **First expires**. The right-aligned gray capsules in the drawing use 10 pt semibold text, 7 pt horizontal padding and 2 pt vertical padding. The arrow on the Claude capsule indicates an external destination.

Those capsules are **inert illustrations of the personal version**. Window Meter never offers them. Its Codex row shows a count and the earliest listed available expiry only when supplied. The documented Claude Code status line does not report extra credits. See [data sources](USAGE-SOURCES.md).

## 3. Where to see the real marks

| Placeholder | Appearance in the personal layout | Official source and usage rules |
|---|---|---|
| **A · Claude** | The irregular radial **Claude Spark**, not a wordmark or a mascot. | [Anthropic newsroom](https://www.anthropic.com/news) · [Official press kit (ZIP)](https://www.anthropic.com/press-kit), under **Claude logos → 3 Claude Spark** · [Trademark guidelines](https://www.anthropic.com/legal/trademark-guidelines) |
| **B · Codex** | The interwoven **OpenAI Blossom** alone identifies Codex in this layout. It is not the complete Codex product logo. | [OpenAI brand assets](https://openai.com/brand/) · [Codex product logo](https://openai.com/brand/#product-logos) · [Usage terms](https://openai.com/brand/#usage-terms) |

The personal layout uses small monochrome marks for gauges, tinted marks for sessions and white marks on tiles. This describes the appearance, not permission to reproduce it. No provider artwork is bundled.

For a custom build, keep the original letter badges unless you have permission for the exact asset, context and size. Obtain any required approval first. Use the authorized file unchanged, preserve its proportions and required clear space, and follow the owner’s color and minimum-size rules. If a slot is too small, enlarge it or keep the letters. Do not crop a product logo to extract a symbol, recolor a mark without permission or use it as your app icon.
