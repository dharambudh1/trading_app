# 021 Trade — Simple Real-Time Trading App

A fast, clean stock trading and portfolio app built with Flutter. It tracks 10 popular Indian NSE stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`) using an in-app live price engine.

---

## Quick Start

No API key, login, or backend server is needed. Run locally in two commands:

```bash
flutter pub get
flutter run
```

Run code checks and all automated tests:

```bash
flutter analyze
flutter test
```

---

## App Architecture & Flow Charts

### 1. Clean Layered Architecture

Each layer has one clear job. Business math and models live in pure Dart, separate from screens and local storage.

```mermaid
flowchart TD
    UI["Presentation Layer (Watchlist, Markets, Holdings, Orders, Buy/Sell)"]
    State["State Management (WatchlistCubit, HoldingsCubit, OrderTicketCubit, PreferencesCubit)"]
    Domain["Domain Layer (Money, StockQuote, Holding, OrderRecord, OrderValidator)"]
    Data["Data Layer (MockMarketFeed, LocalWatchlistRepository, LocalPortfolioRepository)"]
    Store["Local Storage (SharedPreferences via KeyValueStore)"]

    UI --> State
    UI --> Data
    State --> Domain
    Data --> Domain
    Data --> Store
```

---

### 2. Real-Time Price Flow (Why Scrolling Stays Smooth at 100 Ticks/Sec)

The single `MockMarketFeed` keeps one `ValueNotifier<StockQuote>` per stock. When a stock price moves, **only that single row widget repaints** instead of reloading the whole screen.

```mermaid
sequenceDiagram
    participant Feed as MockMarketFeed
    participant Notifier as StockQuote ValueNotifier
    participant Row as Stock Row (RepaintBoundary)
    participant HC as HoldingsCubit
    participant Card as PortfolioSummaryCard

    Feed->>Notifier: Update single symbol price (snapped to ₹0.05)
    Notifier-->>Row: Rebuild only this symbol's PriceFlashBadge and OdometerText
    Feed->>HC: Broadcast tick on stream
    HC->>Card: Update aggregate Total P&L and Current Value
    Note over HC,Row: Re-sort list ONLY if stock ranking actually changed
```

---

### 3. Buy / Sell Order Flow & Exact Paisa Math

All prices, balances, and totals are stored as **whole integer paise** (`int`, where `100 paise = ₹1.00`) using `Money`. This prevents decimal rounding bugs (`0.1 + 0.2`) and guarantees `Total P&L == Sum of Row P&L`.

```mermaid
flowchart LR
    Start["Tap Stock or New Order"] --> Pick["Pick BUY or SELL and Enter Whole Shares"]
    Pick --> Validate{"OrderValidator Check"}
    Validate -- "Invalid (Empty / Decimal / Low Balance / Not Enough Shares)" --> Error["Show Plain Error Message"]
    Validate -- "Valid Quantity" --> Snapshot["Lock Live Market Price (LTP)"]
    Snapshot --> Calc["Compute Exact Order Value in Paise"]
    Calc --> Update["Update Wallet, Holdings & Avg Cost"]
    Update --> Save["Save to Local Storage"]
    Save --> Receipt["Animated Push to Order Done Screen"]
```

---

### 4. App Navigation & User Journeys

```mermaid
stateDiagram-v2
    [*] --> Watchlist
    Watchlist --> Markets : Floating Nav Bar
    Markets --> Holdings : Floating Nav Bar
    Holdings --> Orders : Floating Nav Bar
    Orders --> Settings : Floating Nav Bar
    Settings --> Watchlist : Floating Nav Bar

    Watchlist --> BuySell : Tap stock row
    Markets --> BuySell : Tap stock tile or card
    Holdings --> BuySell : Tap holding row
    Orders --> BuySell : Tap + New Order button

    BuySell --> OrderDone : Place valid order
    OrderDone --> Watchlist : Done or Close or Back
```

---

## Folder Structure

```text
lib/
├── main.dart                     # App startup and dependency wiring
├── app/
│   ├── app.dart                  # Root BLoC providers, theme, and language setup
│   ├── preferences/              # Saved Theme, Language, Price Highlight, and Odometer settings
│   └── theme/                    # Light/Dark palettes & editorial typography
├── core/
│   ├── constants/                # 10 NSE stocks and initial prices
│   ├── l10n/                     # Easy English & Hindi helpers
│   ├── money/                    # Exact integer paisa Money math & ₹ formatting
│   ├── navigation/               # SafeNav (iOS swipe-back + glide transitions + crash guards)
│   ├── storage/                  # KeyValueStore interface & SharedPreferences adapter
│   └── widgets/                  # FloatingNavBar, OdometerText, PriceFlashBadge, AppFeedback, HugeIcons
├── domain/                       # Pure data models, repository contracts & OrderValidator
├── data/                         # Single-source MockMarketFeed & JSON repositories
├── features/                     # Watchlist, Markets, Holdings, Orders, Settings & Trade screens
└── l10n/                         # English (app_en.arb) & Hindi (app_hi.arb) text files
```

---

## Key Features

### Watchlist
- **Multiple lists**: Create, rename, and delete custom watchlists with clear inline checks (no empty, duplicate, or oversized names).
- **Search & add stocks**: Clean `+` button opens a searchable picker across all 10 NSE stocks.
- **Drag & swipe**: Long-press/drag the handle to sort stocks (live prices stay locked to the right stock) or swipe left to remove.
- **Saved automatically**: Lists and stock order stay saved after closing and reopening the app.

### Live Markets
- **Live price engine**: Runs continuously in the background for all 10 stocks (`₹0.05` exchange tick size).
- **Speed control & stress mode**: Switch between `Slow (5/s)`, `Normal (15/s)`, `Fast (30/s)`, `Stress (60/s)`, `Max (100/s)`, or pick a custom rate (`1–120/s`), plus Pause/Resume.
- **List & Grid views**: Switch layouts smoothly with one tap.
- **Eye-friendly motion**: Digits roll like a smooth odometer and softly highlight changed digits (`Digits`, `Glow`, or `Off`) without harsh full-row flashing.

### Buy / Sell & Orders
- **Live order preview**: Current price and total order cost/proceeds update live while typing shares.
- **Clear error checks**: Blocks decimals (`2.5`), zero/negative numbers, buying above wallet balance (`₹1,00,000.00` start), or selling more shares than owned.
- **Atomic execution**: Executes at the exact live price on submit, saves order history & updated balance, and opens a clean `Order Done` receipt.
- **Reset option**: Reset wallet balance and history anytime from Orders.

### Holdings & P&L
- **Live profit & loss**: Shows shares owned, average buy price, current value, LTP, and live `₹` and `%` P&L.
- **Live ranking**: Sort by `P&L`, `Value`, or `Name`; rows re-rank automatically if P&L crosses.
- **Clean closing**: Selling all shares of a stock removes it cleanly from Holdings.

### Minimalist Look, Dedicated Settings, Apple UX & Multi-Language
- **5-Tab Floating Glass Nav Bar**: `Watchlist`, `Markets`, `Holdings`, `Orders`, and dedicated `Settings` (showing live Account summary, Theme, Price Highlight, Rolling Numbers, Language, Reset Account, and Storage info).
- **Cohesive Inner Screens & HugeIcons**: `Buy / Sell` ticket and `Order Done` receipt use matching elevated theme cards and `hugeicons` indicators across every row, alert, toast, and dialog.
- **Apple & Android Friendly Navigation**: Native iOS edge-swipe back (`CupertinoPageRoute` + bouncing scroll physics), keyboard-dismiss on drag/tap, explicit top back/close actions on all inner screens, and silky `TickerMode`-gated tab transitions.
- **Strict Code Quality**: Enforced via strict Dart analyzer rules in `analysis_options.yaml`, consistent formatting (`dart format`), and concise function comments throughout.
