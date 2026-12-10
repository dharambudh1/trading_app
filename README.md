# 021 Trade — A Calm, Real-Time Stock Trading App Built for Speed, Clarity & Precision

**Imagine watching ten live stock tickers update up to 120 times every second—numbers rolling smoothly like a mechanical airport departure board, trades executing to the exact paisa without a single rounding error, and every button, sheet, and system bar adapting instantly from pitch-black dark mode to crisp daylight—all without a single dropped frame or backend server.** That is **021 Trade**: a minimalist, zero-setup Flutter trading experience for 10 flagship Indian NSE stocks, engineered with the calm editorial aesthetic of *021.trade* and the deterministic precision of a financial ledger.

> **Zero setup required:** No API keys, no sign-up walls, no external servers. Clone, run `flutter pub get && flutter run`, and trade immediately with a simulated `₹1,00,000.00` wallet.
>
> **Android APK:** Download the universal release build directly from [`docs/apk/021-trade-release.apk`](docs/apk/021-trade-release.apk) (supports both 64-bit `arm64-v8a` and 32-bit `armeabi-v7a` Android phones).
>
> **Original Assignment Brief:** Built for the **021 Trading** Flutter Developer Assignment — original brief archived in [`docs/assignment/021_trading_flutter_assignment.pdf`](docs/assignment/021_trading_flutter_assignment.pdf).

---

## Live End-to-End Walkthrough

[![021 Trade Live Walkthrough](docs/demo/021_trade_walkthrough.gif)](https://github.com/dharambudh1/trading_app/raw/main/docs/demo/021_trade_walkthrough.mp4)

> **Watch Full HD Video (57s):** [`docs/demo/021_trade_walkthrough.mp4`](https://github.com/dharambudh1/trading_app/raw/main/docs/demo/021_trade_walkthrough.mp4) — covers app launch, Watchlist & live Markets, buying RELIANCE, Order Done receipt, live Holdings P&L, Orders history, Dark/Auto theme switch, and selling RELIANCE.

---

## App Previews (iOS & Android)

### iPhone (iOS)

| Watchlist | Markets | Holdings | Orders | Settings |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/ios_watchlist.png" width="180" alt="iOS Watchlist"/> | <img src="docs/screenshots/ios_markets.png" width="180" alt="iOS Markets"/> | <img src="docs/screenshots/ios_holdings.png" width="180" alt="iOS Holdings"/> | <img src="docs/screenshots/ios_orders.png" width="180" alt="iOS Orders"/> | <img src="docs/screenshots/ios_settings.png" width="180" alt="iOS Settings"/> |

### Android

| Watchlist | Markets | Holdings | Orders | Settings |
| :---: | :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/android_watchlist.png" width="180" alt="Android Watchlist"/> | <img src="docs/screenshots/android_markets.png" width="180" alt="Android Markets"/> | <img src="docs/screenshots/android_holdings.png" width="180" alt="Android Holdings"/> | <img src="docs/screenshots/android_orders.png" width="180" alt="Android Orders"/> | <img src="docs/screenshots/android_settings.png" width="180" alt="Android Settings"/> |

---

## Table of Contents

- [Quick Start](#-quick-start)
- [Design Inspiration & Visual Philosophy](#-design-inspiration--visual-philosophy)
- [System Architecture (The Big Picture)](#-system-architecture-the-big-picture)
- [System Structure & Folder Map](#-system-structure--folder-map)
- [Under the Hood: Every Mechanism Explained](#-under-the-hood-every-mechanism-explained)
  - [1. The Single-Source Live Price Engine (`MockMarketFeed`)](#1-the-single-source-live-price-engine-mockmarketfeed)
  - [2. Why Scrolling Stays Silky at 100+ Ticks/Sec (Surgical Rebuilds)](#2-why-scrolling-stays-silky-at-100-tickssec-surgical-rebuilds)
  - [3. Zero-Drift Money Math (`Money` in Whole Paise)](#3-zero-drift-money-math-money-in-whole-paise)
  - [4. Atomic Buy & Sell Order Execution (`OrderValidator` + `LocalPortfolioRepository`)](#4-atomic-buy--sell-order-execution-ordervalidator--localportfoliorepository)
  - [5. Live Portfolio P&L & Smart Re-Ranking (`HoldingsCubit`)](#5-live-portfolio-pl--smart-re-ranking-holdingscubit)
  - [6. Multi-Watchlist Drag, Swipe & Persistence (`WatchlistCubit`)](#6-multi-watchlist-drag-swipe--persistence-watchlistcubit)
  - [7. Cross-Platform Edge-to-Edge System UI (`SystemUiSync`)](#7-cross-platform-edge-to-edge-system-ui-systemuisync)
  - [8. Rolling Odometer Digits, Price Highlights & Safe Navigation](#8-rolling-odometer-digits-price-highlights--safe-navigation)
- [Complete Requirements Coverage Matrix](#-complete-requirements-coverage-matrix)
- [The 10 NSE Stocks Universe](#-the-10-nse-stocks-universe)
- [Automated Verification & Test Suite](#-automated-verification--test-suite)

---

## Quick Start

```bash
flutter pub get
flutter run
```

Run static analysis and the full automated test suite:

```bash
flutter analyze
flutter test
```

| Default Setting | Value | Behavior |
| :--- | :--- | :--- |
| **Theme** | `Auto` (`ThemeMode.system`) | Follows iOS / Android OS Light & Dark mode live |
| **Price Highlight** | `Digits` (`TickFlashStyle.trailing`) | Only changed digits softly flash green/red |
| **Rolling Numbers** | `ON` (`odometerEnabled = true`) | Smooth vertical digit roll on price ticks |
| **Language** | `English` (`en`) | Instant live switch between English & Hindi (`हिन्दी`) |
| **Starting Wallet** | `₹1,00,000.00` | Persisted locally on device via `SharedPreferences` |

---

## Design Inspiration & Visual Philosophy

Most trading apps look like noisy casino dashboards—flashing entire rows neon green and red, cramming dozens of borders onto a tiny screen, and exhausting the eyes. **021 Trade** takes the opposite path, inspired by **editorial financial typography and calm precision instruments**:

- **Quiet Surfaces, Sharp Contrast**: Deep obsidian zinc (`#09090B`) in Dark mode and pure gallery white (`#FFFFFF`) in Light mode, paired with restrained warm gold accents (`#D4AF37` / `#B48A1E`) so attention naturally lands on prices and P&L.
- **Tabular Monospace Alignment (`JetBrains Mono`)**: Every price, percentage, and rupee figure uses fixed-width tabular numerals (`tnum`), so digits never jitter horizontally left or right while ticking at high speed.
- **Floating Frosted-Glass Dock (`FloatingNavBar`)**: A 5-tab pill capsule (`Watchlist`, `Markets`, `Holdings`, `Orders`, `Settings`) hovers cleanly over a subtle bottom fade veil, keeping maximum vertical space for market data.
- **Bilingual & Platform-Native**: Instant switching between **English** and **Hindi** without restarting, paired with native iOS edge-swipe back gestures (`CupertinoPageRoute`) and full edge-to-edge system bars across Android and iOS.

---

## System Architecture (The Big Picture)

Think of **021 Trade** like a well-organized restaurant:
- **The Dining Room (Presentation Layer)** is what you see and tap—the screens, cards, and rolling numbers. It never does financial math itself.
- **The Head Chef / Coordinator (State Management — Cubits)** takes your taps (like "Place Order" or "Switch Theme"), asks the rulebook if it's allowed, and tells only the affected part of the screen to update.
- **The Rulebook & Calculator (Domain Layer)** is pure, framework-independent Dart math (`Money`, `OrderValidator`, `Holding`, `StockQuote`). It has zero dependency on Flutter UI or storage.
- **The Kitchen & Pantry (Data & Storage Layer)** runs the live price generator (`MockMarketFeed`) and saves your watchlists, wallet, orders, and preferences safely as JSON on your device (`SharedPreferences`).

```mermaid
flowchart TD
    subgraph UI["Presentation Layer (Screens & Reusable Widgets)"]
        direction LR
        S1["Watchlist"]
        S2["Markets"]
        S3["Holdings"]
        S4["Orders"]
        S5["Settings"]
        S6["Buy / Sell Ticket & Order Done"]
    end

    subgraph State["State Management (BLoC / Cubit)"]
        direction LR
        C1["WatchlistCubit"]
        C2["HoldingsCubit"]
        C3["OrderTicketCubit"]
        C4["PreferencesCubit"]
    end

    subgraph Domain["Domain Layer (Pure Dart Rules & Exact Math)"]
        direction LR
        D1["Money (Integer Paise)"]
        D2["OrderValidator"]
        D3["StockQuote / Holding / OrderRecord"]
        D4["Repository & Feed Contracts"]
    end

    subgraph Data["Data Layer (Live Engine & Persistence)"]
        direction LR
        M1["MockMarketFeed (Single Price Source)"]
        M2["LocalWatchlistRepository"]
        M3["LocalPortfolioRepository"]
    end

    subgraph Storage["Device & Native Platform"]
        direction LR
        P1["SharedPreferences (JSON + Settings)"]
        P2["Android MainActivity / iOS AppDelegate"]
    end

    UI --> State
    UI --> M1
    UI --> P2
    State --> Domain
    State --> Data
    Data --> Domain
    Data --> P1
```

---

## System Structure & Folder Map

```text
trading_app/
├── lib/
│   ├── main.dart                         # App entry: edge-to-edge init, store & repository wiring
│   ├── app/
│   │   ├── app.dart                      # TradingApp root: MultiBlocProvider, MaterialApp, SystemUiSync
│   │   ├── preferences/                  # PreferencesCubit & PreferencesState (Theme, Language, Highlight, Odometer)
│   │   └── theme/                        # AppTheme, TradingPalette (Light/Dark), typography & SystemUiOverlayStyle
│   ├── core/
│   │   ├── constants/                    # StockUniverse: 10 NSE stocks, sectors & starting prices
│   │   ├── l10n/                         # Localization extensions & enum label helpers
│   │   ├── money/                        # Money value object (integer paise math + ₹ Indian formatting)
│   │   ├── navigation/                   # SafeNav (iOS swipe-back, glide route transitions, modal guards)
│   │   ├── storage/                      # KeyValueStore abstraction & SharedPreferencesStore
│   │   └── widgets/                      # FloatingNavBar, OdometerText, PriceFlashBadge, SystemUiSync, AppFeedback
│   ├── domain/                           # Pure contracts & models (MarketFeed, PortfolioRepository, OrderValidator)
│   ├── data/                             # MockMarketFeed, LocalWatchlistRepository, LocalPortfolioRepository
│   ├── features/
│   │   ├── home/                         # HomeShell: 5-tab animated stack with TickerMode gating
│   │   ├── watchlist/                    # WatchlistScreen, selector bar, reorderable list, stock picker sheet
│   │   ├── markets/                      # MarketsScreen: speed presets, stress slider (1–120/s), list/grid toggle
│   │   ├── holdings/                     # HoldingsScreen: live aggregate summary card & auto-sorted positions
│   │   ├── orders/                       # OrdersScreen: executed order history & account reset
│   │   ├── trade/                        # BuySellTicketScreen & OrderConfirmationScreen (Order Done)
│   │   └── settings/                     # SettingsScreen: brand card, account snapshot, theme/motion/language controls
│   └── l10n/                             # English (app_en.arb) & Hindi (app_hi.arb)
├── android/app/src/main/
│   ├── AndroidManifest.xml               # App metadata & INTERNET permission
│   ├── kotlin/.../MainActivity.kt        # Edge-to-edge & contrast-scrim control for 3-btn/2-btn/gesture/physical nav
│   └── res/values*/styles.xml            # Theme-matched Android launch & normal window backgrounds
├── ios/Runner/
│   ├── AppDelegate.swift                 # Window userInterfaceStyle, background color & status bar sync
│   ├── SceneDelegate.swift               # UIScene lifecycle integration
│   └── Base.lproj/*.storyboard           # Adaptive systemBackgroundColor launch & main storyboards
└── test/                                 # 44 unit, widget & end-to-end tests
```

---

## Under the Hood: Every Mechanism Explained

### 1. The Single-Source Live Price Engine (`MockMarketFeed`)

**In plain English:** Instead of every screen inventing its own stock prices, there is **one central price ticker** in the app. Watchlist, Markets, Holdings, and the Buy/Sell ticket all listen to that exact same source—so `RELIANCE` never shows ₹1,290 in one tab and ₹1,295 in another.

**Under the hood:**
- `MockMarketFeed` maintains **one `_TrackedValueNotifier<StockQuote>` per stock** (10 notifiers total).
- On startup, each stock begins with a small realistic spread around its reference close price, snapped to the NSE exchange tick size of **`₹0.05` (5 paise)**.
- A single `Timer` fires at the configured rate (**1 to 120 ticks/sec**; presets: `Calm 5/s`, `Normal 15/s`, `Fast 30/s`, `Stress 60/s`, `Extreme 100/s`).
- Each tick picks a stock, computes a bounded random-walk price delta snapped to `5 paise`, updates `tickDirection` (`up` / `down` / `flat`), and pushes the new immutable `StockQuote` to **only that stock's `ValueNotifier`** and the shared broadcast stream.

```mermaid
xychart-beta
    title "Live Tick Speed Presets & Custom Range (Ticks / Second)"
    x-axis ["Calm", "Normal (Default)", "Fast", "Stress", "Extreme", "Custom Max"]
    y-axis "Ticks per Second" 0 --> 130
    bar [5, 15, 30, 60, 100, 120]
```

---

### 2. Why Scrolling Stays Silky at 100+ Ticks/Sec (Surgical Rebuilds)

**In plain English:** Imagine a classroom of 10 students. If only one student needs to update their answer, a naive app makes *all 10 students* stand up and sit down 100 times a second—causing lag and battery drain. **021 Trade** taps *only the one student* whose number changed.

**Under the hood:**
- Each stock row (`WatchlistStockRow`, `MarketStockTile`, `HoldingRow`) binds directly to `marketFeed.quoteListenable(symbol)` via `ValueListenableBuilder<StockQuote>`.
- Each row is wrapped in a `RepaintBoundary`, isolating its GPU raster cache layer from neighboring rows and the scroll container.
- Inactive tabs inside `HomeShell` are wrapped in `TickerMode(enabled: isActive || isAnimating)` and `Offstage`, pausing background animations on hidden tabs while keeping scroll position intact.
- Result: Even at **100–120 ticks/sec**, scrolling stays smooth at 60–120fps with zero list-wide rebuild churn.

```mermaid
sequenceDiagram
    participant Timer as Market Tick Timer (15–120/s)
    participant Feed as MockMarketFeed
    participant VN as ValueNotifier (e.g. RELIANCE only)
    participant Row as RELIANCE Row (RepaintBoundary)
    participant Others as Other 9 Rows (Untouched)
    participant HC as HoldingsCubit

    Timer->>Feed: Emit next tick for RELIANCE
    Feed->>VN: Set new StockQuote (snapped to ₹0.05)
    VN-->>Row: Rebuild ONLY RELIANCE PriceFlashBadge & OdometerText
    Note over Others: 0 rebuilds, 0 repaints!
    Feed->>HC: Broadcast tick event
    HC->>HC: Recalculate Total P&L & Value
    Note over HC: Re-sort list ONLY if rank order changed
```

---

### 3. Zero-Drift Money Math (`Money` in Whole Paise)

**In plain English:** Computers store normal decimals (like `0.1 + 0.2`) in binary, which famously produces `0.30000000000000004`. Over hundreds of trades, those tiny fractions cause balances and P&L totals to drift by a paisa. **021 Trade** never uses floating-point numbers for money—it counts everything in **whole integer paise** (just like counting pennies instead of dollars).

**Under the hood:**
- `Money` wraps a 64-bit integer `paise` (`100 paise = ₹1.00`).
- Multiplication (`qty * price.paise`), addition, subtraction, and weighted-average cost (`(oldQty * oldAvg + buyQty * execPrice) ~/ newQty`) are exact integer operations with overflow guards.
- Negative-zero (`-₹0.00`) is normalized to `₹0.00`, and values format cleanly using **Indian numbering commas** (e.g., `₹1,00,000.00` instead of `₹100,000.00`).

```text
Standard Float Math:  1285.50 * 3 + 0.10  ──▶  3856.6000000000004  (Drift risk!)
021 Trade (Paise):    128550  * 3 + 10    ──▶  385660 paise        ──▶  ₹3,856.60 (Exact!)
```

---

### 4. Atomic Buy & Sell Order Execution (`OrderValidator` + `LocalPortfolioRepository`)

**In plain English:** When you buy or sell a stock, the app checks your rules in real time as you type, locks the exact live market price the millisecond you hit submit, updates your wallet and shares together as one indivisible step, saves everything to disk, and prints your receipt.

```mermaid
flowchart LR
    Open["Open Buy/Sell Ticket"] --> Live["Live LTP & Order Value Preview"]
    Live --> Check{"OrderValidator"}
    Check -- "Empty / 0 / Negative / Decimal (2.5)" --> Err1["Inline Validation Error"]
    Check -- "Buy > Wallet Balance" --> Err2["Insufficient Balance Error"]
    Check -- "Sell > Shares Owned" --> Err3["Insufficient Holdings Error"]
    Check -- "Valid Whole Quantity" --> Lock["Lock Exact Live LTP (Paise)"]
    Lock --> Atomic["Atomic Update: Wallet + Holdings + Avg Cost + Order Record"]
    Atomic --> Persist["Persist JSON to SharedPreferences"]
    Persist --> Done["Navigate to Order Done Receipt"]
```

**Under the hood:**
- **Buy**: Checks `orderValue <= walletBalance`. Deducts `qty * ltp`, creates a new `Holding` (or updates weighted average cost), prepends an `OrderRecord`, and persists atomically.
- **Sell**: Checks `qty <= heldQty`. Adds `qty * ltp` to wallet, reduces holding quantity (and **removes the holding completely** if quantity reaches `0`), prepends the `OrderRecord`, and persists.

---

### 5. Live Portfolio P&L & Smart Re-Ranking (`HoldingsCubit`)

**In plain English:** Your Holdings screen always tells the truth: the big Total P&L number at the top is **mathematically guaranteed** to equal the sum of every individual stock row below it. And when you sort by P&L, rows glide into their new rank only when a stock actually overtakes another.

**Under the hood:**
- `HoldingsCubit` merges `PortfolioSnapshot` (holdings & avg cost) with live `MarketFeed` quotes.
- Sort modes: **P&L (`₹`)**, **Current Value (`₹`)**, or **Symbol (`A–Z`)**—defaulting to **P&L descending**.
- On each tick, `HoldingsCubit` recomputes the summary (`Total Invested`, `Current Value`, `Total P&L ₹ & %`) and checks if the sorted symbol order actually changed before emitting a new list state—avoiding unnecessary list-level rebuilds.

---

### 6. Multi-Watchlist Drag, Swipe & Persistence (`WatchlistCubit`)

**In plain English:** Create as many watchlists as you want (e.g., *Favourites*, *Banking*, *Long Term*), rename or delete them, drag stocks into any order, or swipe left to remove them. Close the app completely and reopen it—everything is right where you left it.

**Under the hood:**
- Watchlists are stored as JSON in `SharedPreferences` via `KeyValueStore`.
- Each `WatchlistStockRow` uses `ValueKey(symbol)` inside `ReorderableListView`, so dragging a stock to a new index keeps its `ValueNotifier<StockQuote>` binding locked to the exact right ticker (zero stale-price bleed).
- Removing a stock unsubscribes its `ValueListenableBuilder` cleanly and persists immediately.

---

### 7. Cross-Platform Edge-to-Edge System UI (`SystemUiSync`)

**In plain English:** Whether you use an Android phone with **physical buttons**, **on-screen gestures**, **2-button**, or **3-button navigation**, or an iPhone with a **Home button (iPhone 6/7/8)** or **notch/Dynamic Island + Home indicator (iPhone X/11/12–18)**, the status bar at the top and navigation bar at the bottom seamlessly match the app's **Auto / Light / Dark** theme—with zero grey boxes, zero lag, and zero invisible icons.

```mermaid
flowchart TD
    Trigger["Theme Change / OS Dark Flip / App Resume / Nav Mode Change"] --> Sync["SystemUiSync (Dart)"]
    Sync --> Flutter["SystemChrome.setSystemUIOverlayStyle + AnnotatedRegion"]
    Sync --> Channel["MethodChannel: com.zero21.trading_app/system_ui"]
    Channel --> Android["Android MainActivity.kt"]
    Channel --> iOS["iOS AppDelegate.swift"]

    Android --> A1["WindowCompat.setDecorFitsSystemWindows(false)"]
    Android --> A2["Disable OS Contrast Scrims (API 29+)"]
    Android --> A3["Clear Translucent Flags & Match DecorView Color"]
    Android --> A4["Update Status & Nav Icon Contrast (Light/Dark)"]

    iOS --> I1["Set window.overrideUserInterfaceStyle"]
    iOS --> I2["Update Window & RootView Background Color"]
    iOS --> I3["Refresh Status Bar Appearance Immediately"]
```

---

### 8. Rolling Odometer Digits, Price Highlights & Safe Navigation

- **`OdometerText`**: Animates changed digits vertically like a mechanical counter when enabled, and falls back cleanly to static tabular text when toggled off in Settings.
- **`PriceFlashBadge`**: Offers three modes—`Digits` (default: only changed digits tint green/red), `Glow` (soft background wash), or `Off`—keeping exact layout bounds so rows never shift.
- **`SafeNav` & `HomeShell`**: Uses `CupertinoPageRoute` for native iOS edge-swipe back, prevents accidental double-pushes, dismisses keyboards on scroll/tap, and wraps modal bottom sheets in `AppBottomSheetSurface` so even open sheets repaint immediately on theme change.

---

## Complete Requirements Coverage Matrix

> Reference specification: [`docs/assignment/021_trading_flutter_assignment.pdf`](docs/assignment/021_trading_flutter_assignment.pdf) (021 Trading Flutter Developer Assignment).

| Area | Requirement | Implemented How |
| :--- | :--- | :--- |
| **Stack & Setup** | Flutter stable, `flutter pub get && flutter run`, no backend | 100% self-contained in-app `MockMarketFeed` + `SharedPreferences` |
| **10 Stocks** | `RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK` | Single immutable `StockUniverse` used across every feature |
| **Watchlist** | Multi-list CRUD, 10-stock picker, drag reorder, swipe remove, persistence, tap-to-ticket | `WatchlistCubit`, `LocalWatchlistRepository`, `ReorderableListView`, `StockPickerSheet` |
| **Live Prices** | Continuous ticks, configurable/stress rate (50+ ticks/sec), green/red flash, per-cell updates | `MockMarketFeed` (1–120/s), per-symbol `ValueNotifier`, `RepaintBoundary`, `PriceFlashBadge` |
| **Buy / Sell** | Pre-fill from row, Buy/Sell side, live LTP & value, balance/qty/decimal validation, persistence, receipt | `BuySellTicketScreen`, `OrderValidator`, `LocalPortfolioRepository`, `OrderConfirmationScreen` |
| **Holdings** | Qty, avg cost, LTP, value, `₹`/`%` P&L, sort (P&L/Value/Symbol), exact aggregate summary, removal at 0 | `HoldingsCubit`, `PortfolioSummaryCard`, `HoldingRow`, atomic removal on full sell |
| **Polish & Extra** | Thoughtful dense-data UI, theme/system bars, multi-language, strict tests | 021.trade editorial theme, `SystemUiSync`, English & Hindi l10n, 44 automated tests |

---

## The 10 NSE Stocks Universe

| Symbol | Company | Sector | Reference Starting Price |
| :--- | :--- | :--- | :---: |
| `RELIANCE` | Reliance Industries Ltd | Energy & Retail | `₹1,285.50` |
| `TCS` | Tata Consultancy Services | IT Services | `₹4,120.75` |
| `INFY` | Infosys Ltd | IT Services | `₹1,890.40` |
| `HDFCBANK` | HDFC Bank Ltd | Banking | `₹1,745.25` |
| `ICICIBANK` | ICICI Bank Ltd | Banking | `₹1,312.60` |
| `SBIN` | State Bank of India | Banking | `₹835.80` |
| `ITC` | ITC Ltd | FMCG | `₹478.35` |
| `LT` | Larsen & Toubro Ltd | Infrastructure | `₹3,640.90` |
| `BHARTIARTL` | Bharti Airtel Ltd | Telecom | `₹1,625.15` |
| `AXISBANK` | Axis Bank Ltd | Banking | `₹1,168.45` |

---

## Automated Verification & Test Suite

Every core rule, UI state transition, high-frequency tick stress test, and platform bar sync is covered by automated tests:

```text
test/
├── core/money_test.dart                            # Fixed-point paise math, Indian grouping, overflow guards
├── app/preferences_cubit_test.dart                 # Default settings & persistence across restarts
├── data/mock_market_feed_test.dart                 # 60+ ticks/sec stress emission & single-source consistency
├── widget/
│   ├── buy_sell_ticket_validation_test.dart        # Live order preview, decimal/balance/qty blocks & execution
│   ├── holdings_live_pnl_test.dart                 # Live P&L, rank-crossing re-sort & exact summary sum
│   ├── watchlist_reorder_and_live_price_test.dart  # Stock picker add & edit-mode removal
│   ├── theme_language_and_floating_nav_test.dart   # 5-tab FloatingNavBar, live Theme & English/Hindi switches
│   ├── system_ui_sync_test.dart                    # Dark/Light/Auto OS flips & 0/24/34/48dp nav bar backing
│   ├── lifecycle_and_modal_resilience_test.dart    # Modal sheet live theme sync, iOS swipe-back & error guards
│   ├── odometer_text_test.dart & price_flash_badge_test.dart
├── assignment_requirements_e2e_test.dart           # Full end-to-end persistence, drag, sell & 10-stock stress tests
└── widget_test.dart                                # Root app boot & tab navigation smoke test
```

- `flutter analyze`: **0 issues**
- `flutter test`: **44 / 44 passing**
