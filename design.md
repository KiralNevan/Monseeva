# Monseeva - Design Specification

## 🎨 Design Overview

Aplikasi ini mengadopsi gaya modern SaaS dari referensi **Upstream** dengan penyesuaian untuk audiens mahasiswa yang lebih ramah dan santai. Desain fokus pada:

- **Kartu rounded di atas kanvas terang** — clean, banyak white space
- **Angka besar tebal** sebagai fokus utama
- **Badge tren** dengan warna semantik
- **Donut chart** dengan gradient menarik
- **Pill toggle** navigasi periodik

---

## 🌈 Color System

### Base Colors

| Role | Name | Hex Code | Usage |
|------|------|----------|-------|
| Primary Blue | `primary` | `#4C6FFF` | Tombol utama, icon aktif, pill active |
| Primary Light | `primaryLight` | `#E8EDFF` | Background pill, badge inactive |
| Background | `background` | `#F5F7FB` | App background (off-white kebiruan) |
| Surface | `surface` | `#FFFFFF` | Kartu, cards, modal sheets |
| Text Main | `textPrimary` | `#16181D` | Judul, angka besar, text utama |
| Text Muted | `textSecondary` | `#8A90A2` | Label kecil, secondary info |
| Border | `borderLight` | `#ECEEF4` | Dividers, subtle borders |

### Gradient Accents

**Hero Card & Donut Chart Gradient:**
```dart
// Linear gradient 45° dari hijau → ungu
Gradient: #3FB984 → #9B6DFF
Points: Left-Bottom to Right-Top
```

**Full Rainbow Gradient (untuk decorative badges):**
```dart
// Green → Pink → Purple rainbow
Stop 0%: #3FB984 (Hijau)
Stop 50%: #F0679E (Pink)
Stop 100%: #9B6DFF (Ungu)
```

### Semantic Colors

| Type | Name | Hex | Meaning |
|------|------|-----|---------|
| Income Positive | `incomeGreen` | `#3FB984` | Pemasukan, hematturun |
| Expense Negative | `expensePink` | `#F0679E` | Pengeluaran, biaya |
| Trend Up Bad | `trendBadRed` | `#E07A5F` | Naik >10% (negatif impact) |
| Trend Up Good | `trendGoodGreen` | `#3FA672` | Turun/baik (+hemat) |
| Warning Orange | `warningOrange` | `#F59E0B` | Budget >80%, warning |
| Danger Red | `dangerRed` | `#EF4444` | Budget exceed 100% |

---

## 🔤 Typography

### Font Family
**Plus Jakarta Sans** (bundled asset) - Modern, readable, friendly untuk anak muda Indonesia

### Font Weights

| Weight | File | Use Case |
|--------|------|----------|
| Regular (400) | PlusJakartaSans-Regular.ttf | Body text, labels |
| Medium (500) | PlusJakartaSans-Medium.ttf | Buttons, chips |
| SemiBold (600) | PlusJakartaSans-SemiBold.ttf | Subtitles, secondary titles |
| Bold (700) | PlusJakartaSans-Bold.ttf | Numbers (hero), primary titles |

### Type Scale

| Style | Size | Weight | Line Height | Color | Usage |
|-------|------|--------|-------------|-------|-------|
| Hero Number | 40sp | 700 | 44px | textPrimary | "Uang aman hari ini" angka |
| Page Title | 24sp | 700 | 28px | textPrimary | Halaman headers |
| Card Title | 16sp | 600 | 20px | textPrimary | Subsection headers |
| Body | 14sp | 400 | 20px | textSecondary | Deskripsi body |
| Small Label | 12sp | 500 | 16px | textSecondary | Labels, captions |
| Button | 14sp | 600 | 20px | surface/primary | CTA buttons |

---

## 📐 Spacing & Layout

### Spacing Scale

| Name | Value | Usage |
|------|-------|-------|
| `xs` | 4px | Icon padding, tiny gaps |
| `sm` | 8px | Padding inside card |
| `md` | 12px | Standard gap |
| `base` | 16px | Default card margin |
| `lg` | 20px | Screen padding |
| `xl` | 24px | Section separator |
| `2xl` | 32px | Major section break |
| `3xl` | 40px | Hero element spacing |

### Radius

| Element | Radius | Notes |
|---------|--------|-------|
| Card | 20px | Rounded corners hero style |
| Button | 16px | Pill/button radius |
| Pill Toggle | 999px | Full pill shape |
| Avatar/Circle | 999px | Perfectly round |
| Chip | 12px | Small tag radius |

### Shadow System

| Level | Blur | Offset Y | Opacity | Alpha |
|-------|------|----------|---------|-------|
| Soft | 24 | 8 | 6% | `rgba(0,0,0,0.06)` |
| Light | 12 | 4 | 4% | `rgba(0,0,0,0.04)` |
| None | 0 | 0 | 0% | `transparent` |

---

## 🖼️ Component Specifications

### 1. MetricCard (2x2 Grid)

**Purpose**: Display income/expense metrics with trend badge

**Layout Structure**:
```
┌──────────────────────┐
│ Total Masuk          │ ← label small label 12sp
│                      │
│   Rp2.500.000       │ ← number big bold 40sp
│                      │
│ ── 12% ↑             │ ← trend badge right-bottom
└──────────────────────┘
```

**Dimensions**:
- Width: `screenWidth / 2 - 28` (with 20px gap between cards)
- Height: auto min 120px
- Padding: 20px internal

**Colors**:
- Background: surface (white)
- Label: textSecondary (#8A90A2)
- Number: textPrimary (#16181D)
- Trend Badge: trendGoodGreen for income increase

**Trend Badge**:
- Position: bottom-right absolute
- Format: "+12%" atau "-8%"
- Color: trendGoodGreen (turun/hemat) or trendBadRed (naik boros)
- Arrow: ↑ green = good (hemat), ↓ red = bad (boros)

---

### 2. HeroBalanceCard (Gradient Hero)

**Purpose**: The main dashboard feature showing daily remaining budget

**Visual Style**:
```
┌────────────────────────────────┐
│ Uang aman hari ini            │ ← header medium 14sp white
│                                │
│    Rp23.450                   │ ← hero number 40sp white bold
│                                │
│ Sisa 12 hari lagi bulan ini  │ ← subtext 12sp light
└────────────────────────────────┘
         [Gradient background]
```

**Dimensions**:
- Width: screen width - 20px margins
- Height: auto ~140-160px

**Gradient**:
- Direction: linear 45° (bottom-left to top-right)
- Stops: #3FB984 → #9B6DFF (green to purple)
- Add pink accent at 50% for depth

**Typography**:
- Header: 14sp semi-bold white
- Number: 40sp bold white
- Subtext: 12sp regular white (light opacity 0.9)

---

### 3. DonutBreakdown Chart

**Purpose**: Show expense breakdown by category with donut visualization

**Layout**:
```
┌─────────────────────────────────┐
│ Komposisi Pengeluaran           │ ← title 16sp bold
│                                 │
│     ┌──────────┐                │
│     │          │                │
│     │    ○     │  ← Donut chart
│     │  ████    │    Diameter 120px
│     │          │
│     └──────────┘
│                                 │
│ • Makan        Rp850.000 34%   │ ← list mini legend
│ • Transport    Rp320.000 13%   │
│ • Nongkrong    Rp450.000 18%  │
│ • Kos          Rp500.000 20%  │
│ • Lainnya      Rp380.000 15%  │
└─────────────────────────────────┘
```

**Dimensions**:
- Chart circle: 120px diameter
- List items: each ~40px height
- Total card height: 300-350px

**Colors**:
- Segments: blue #4C6FFF, yellow #F2B84B, purple #8B7CF6, green #3FB984, pink #F0679E
- Active segment on tap: highlighted
- List item dot: circular avatar with category color

**Interactions**:
- Tap segment → highlight corresponding list item
- Show tooltip on long-press (future)

---

### 4. PillToggle

**Purpose**: Period selection toggle (Month comparison, type selection)

**Active State**:
```
┌──────────────────┐
│ Bulan Ini   Bulan Lalu │ ← selected left pill active
└──────────────────┘
  ^^^ blue bg white text
```

**Inactive State**:
```
┌──────────────────┐
│ Bulan Ini   Bulan Lalu │ ← non-selected grey
└──────────────────┘
         ^^^ transparent bg grey text
```

**Dimensions**:
- Height: 40px total
- Gap between pills: 4px
- Corner radius: 999px (full pill)

**Animation**:
- Slide transition smooth 200ms
- Easing: ease-in-out
- Scale effect on press: 0.95

---

### 5. CategoryAvatar

**Purpose**: Round colored avatar for categories in lists and selection grids

**Layout**:
```
┌────────┐
│  🍜    │ ← emoji/icon centered
└────────┘
```

**Dimensions**:
- Circle diameter: 32px (in lists), 48px (in selection grid)
- Inner padding: 8px

**Colors**:
- Background: category-specific color (per definition)
- Icon: white contrast

**Categories Palette**:
1. Makan/Minum: #F2B84B (orange) 🍜
2. Transport: #4C6FFF (blue) 🚌
3. Kos/Kontrakan: #8B7CF6 (purple) 🏠
4. Kuota/Internet: #3FB984 (green) 📱
5. Kebutuhan Kuliah: #F0679E (pink) 📚
6. Nongkrong: #E07A5F (peach) ☕
7. Laundry: #4CC9F0 (cyan) 👕
8. Kesehatan: #1DD1A1 (teal) 💊
9. Lain-lain: #9CA3AF (gray) ⚪

---

### 6. TransactionCard (History)

**Purpose**: Individual transaction card in history list

**Layout**:
```
┌──────────────────────────────────────┐
│  🍜  Makan Seblak                 │ ← icon + name + note
│       Jalan Dago                     │    timestamp small right
│                                      │
│                      Rp25.000 14:30 │ ← amount right (red/green)
└──────────────────────────────────────┘
```

**Dimensions**:
- Width: full width
- Height: ~90px compact
- Internal padding: 16px horizontal, 12px vertical

**Color Logic**:
- Expense: amount text pink/red (#F0679E)
- Income: amount text green (#3FB984)
- Separator line: borderLight #ECEEF4

**Touch States**:
- Press: scale 0.98, slight shadow lift
- Swipe right: show edit button
- Swipe left: show delete button

---

### 7. InputTransactionSheet (Bottom Sheet)

**Purpose**: Quick transaction entry dialog

**Structure**:
```
╔═══════════════════════════════════╗
║         ╲                    ║   ← draggable handle
╠═══════════════════════════════════╣
║                                   ║
║   [Pengeluaran ● ]  [Masukan ○ ]║ ← Pill toggle top
║                                   ║
║   ┌─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┬─┐    ║
║   │ 🍜│ 🚌│ 🏠│ 📱│      │    ║
║   ├─┼─┼─┼─┼─┼─┼─┼─┼─┼─┼─┼─┤    ║
║   │ ☕│ 👕│ 💊│ ... │      │    ║
║   └─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┴─┘    ║   ← Category grid 4 columns
║                                   ║
║   ┌─────────┐ ┌─────────┐       ║
║   │Rp5rb  │ │Rp10rb │       ║   ← Preset chips
║   └─────────┘ └─────────┘       ║
║                                   ║
║   ┌─────────────────────────┐   ║
║   │ 0                        │   ║   ← Keypad input
║   └─────────────────────────┘   ║
║                                   ║
║   ┌─────────┐ ┌─────────┐       ║
║   │   1    │ │   2    │       ║   ← Numeric keypad
║   ├────────┼────────┤       ║
║   │   3    │ │   4    │       ║
║   └────────┴────────┘       ║
║                              ║
║   [ Simpan ✅ Large button]║   ← Primary action
╚═══════════════════════════════════╝
```

**Behavior**:
- Auto-select first category on open
- Keypad increments number
- Preset chips add/subtract from current value
- Save closes sheet + shows notification

**Animations**:
- Slide up from bottom (smooth)
- Category grid fade-in on scroll
- Success animation on save (checkmark bounce)

---

## 📱 Screen Layouts

### Dashboard Screen

**Screen Dimensions**: Full screen minus navigation

**Elements Ordered Top-to-Down**:

1. **Header Bar** (~60px)
   ```
   Hai, Kiran 👋         [Settings icon]
   ```

2. **Hero Balance Card** (~160px)
   ```
   [Gradient Card]
   Uang aman hari ini
   Rp23.450
   Sisa 12 hari lagi bulan ini
   ```

3. **Metrics Grid** (~220px)
   ```
   ┌───────┐ ┌───────┐
   │ Masuk │ │ Keluar│
   │Rp2.5M │ │Rp1.2M │
   │12%↑  │ │8%↓   │
   └───────┘ └───────┘
   ```

4. **Period Toggle** (~40px)
   ```
   [Bulan Ini] [Bulan Lalu]
   ```

5. **Donut Breakdown** (~350px)
   ```
   [Composizione Chart]
   [Category List]
   ```

6. **Floating Action Button** (FAB +80px)
   ```
            [ + Large Gradient ]
   ```

**Total Height**: Dynamic based on content, typically 800-900px

---

### History Screen

**Screen Layout**:

```
┌─────────────────────────────────┐
│ Riwayat Transaksi               │ ← sticky header 60px
│ Total bulan ini: Rp2.100.000   │ ← subtitle
└─────────────────────────────────┘

[Date Group: Hari ini (3)]
├─ TransactionCard 1
├─ TransactionCard 2
└─ TransactionCard 3

[Date Group: Kemarin (2)]
├─ TransactionCard 1
└─ TransactionCard 2

... continue scrolling
```

**Pull-to-Refresh**: Enabled

---

### Settings Screen (Future V1.1)

**Screen Layout**:

```
┌─────────────────────────────────┐
│ Pengaturan                       │
└─────────────────────────────────┘

• Notifikasi Reminder    [Toggle ON/OFF]
• Jam Pengingat         [Time Picker]
• Tema                   [Light/Dark]
• Backup Data           [Export CSV]
• Tentang Aplikasi      →
└─────────────────────────────────┘
```

---

## 🎭 Interaction Patterns

### Touch Feedback
- All buttons: 0.05s scale down on press, scale up on release
- List items: ripple effect
- Cards: elevation lift on hover/touch

### Loading States
- Skeleton screens for async data
- Shimmer effect on loading
- Error state: retry button + friendly message

### Empty States
- Illustration placeholder (simple geometric shapes)
- Friendly text: "Belum ada catatan nih. Yuk mulai catat!"
- CTA: "Catat Pertama Anda" → opens input

### Success Animation
- Confetti burst (subtle)
- Checkmark bounce
- Toast notification: "Tersimpan! 💰"

---

## 📦 Asset Requirements

### Fonts (Required)
- `assets/fonts/PlusJakartaSans-Regular.ttf`
- `assets/fonts/PlusJakartaSans-Medium.ttf`
- `assets/fonts/PlusJakartaSans-SemiBold.ttf`
- `assets/fonts/PlusJakartaSans-Bold.ttf`

### Icons (Optional Future)
- Feather icons or Material Symbols (embedded)
- Emoji fallback for category icons (🍜🚌 etc.)

---

## 🧩 Design Tokens Export

For consistency across widgets, use these named tokens:

```dart
// core/theme/app_colors.dart
final appColors = AppColors(
  primary: const Color(0xFF4C6FFF),
  background: const Color(0xFFF5F7FB),
  surface: const Color(0xFFFFFFFF),
  textPrimary: const Color(0xFF16181D),
  textSecondary: const Color(0xFF8A90A2),
  borderLight: const Color(0xFFECEEF4),
  // ... plus semantic colors
);

// core/theme/app_spacing.dart
final spacing = {
  'xs': 4.0,
  'sm': 8.0,
  'md': 12.0,
  'base': 16.0,
  'lg': 20.0,
  'xl': 24.0,
};

// core/theme/app_typography.dart
final typography = Typography(
  heroNumber: TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
  pageTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
  // ...
);
```

---

## 📝 Implementation Notes

1. **Use ThemeData consistently** — avoid hardcoded colors throughout codebase
2. **Responsive layout** — support foldable devices
3. **Dark mode preparation** — design tokens should support future dark theme
4. **Accessibility** — minimum touch target 48dp, contrast ratio ≥ 4.5:1
5. **Performance** — lazy load charts, optimize donut chart rendering
