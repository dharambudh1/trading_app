# 021 Trade — Flutter Trading App

A real-time simulated equity trading and portfolio tracking app built with Flutter (stable channel), powered by a single-source mock market feed for 10 NSE equities (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).

---

## Quick Start

No backend, API keys, or code generation required:

```bash
flutter pub get
flutter run
```

To verify static analysis and all unit + widget tests:

```bash
flutter analyze
flutter test
```

---

## Features Implemented

### 1. Watchlist
- **Multi-watchlist management**: Create, rename, and delete watchlists with inline validation against empty or duplicate names.
- **Stock picker**: Modal picker over all 10 NSE stocks with search filtering and live price previews.
- **Drag-to-reorder & removal**: `ReorderableListView.builder` bound via `ValueKey('<watchlistId>::<symbol>')` preserves exact live price bindings across reorders. Swipe left or toggle Edit mode (`tune` icon) to remove stocks (immediately disposing row listeners).
- **Shared live prices & persistence**: Overlapping stocks across multiple watchlists subscribe to the same `ValueListenable<StockQuote>` and persist across app restarts via `SharedPreferences`.
- **Tap to trade**: Tapping any row opens the Buy/Sell ticket pre-filled with that stock.

### 2. Live Prices Mimic (`Markets`)
- **Single-source `MockMarketFeed`**: Emits bounded random-walk ticks snapped to `₹0.05` across all 10 stocks.
- **Scoped cell-level rebuilds**: Each symbol exposes an independent `ValueNotifier<StockQuote>` wrapped in `RepaintBoundary` (`PriceFlashBadge`), ensuring ticks rebuild **only** the affected stock cell.
- **Directional flash**: Upward ticks flash emerald (`▲`) and downward ticks flash crimson (`▼`) while day change (`₹` and `%`) updates in tabular figures.
- **Configurable tick rate & stress mode**: Preset chips (`Calm 5/s`, `Normal 15/s`, `Fast 30/s`, `Stress 60/s`, `Extreme 100/s`), a custom slider (`1–120 ticks/s`), and Pause/Resume controls with a live throughput counter.
- **Always current**: Because the feed runs independently of UI routes, prices are immediately current upon returning from any screen.

### 3. Buy/Sell Ticket & Order History (`Orders`)
- **Pre-filled & switchable stock**: Opens pre-filled when tapped from Watchlist, Markets, or Holdings, or allows choosing any of the 10 stocks.
- **Live LTP & projected order value**: Updates execution price and `quantity × LTP` in real time as ticks arrive while the form stays open.
- **Strict validation (inline)**: Blocks empty, non-numeric, fractional (`2.5`), negative (`-3`), zero (`0`), over-balance Buy, and over-held-quantity Sell orders.
- **Submission-time execution**: Captures live `lastPrice` atomically at submission, updates wallet balance (initial `₹1,00,000.00`) and holdings, appends an `OrderRecord`, persists the snapshot, and navigates to `OrderConfirmationScreen`.

### 4. Holdings & Portfolio Aggregation (`Holdings`)
- **Live P&L & aggregate summary**: Displays `symbol`, `quantity`, `avg cost`, `LTP`, `current value`, and `P&L (₹ and %)`.
- **Exact summary invariant**: Top summary (`Invested`, `Current Value`, `Total P&L ₹ & %`) is computed in exact integer paise from the same live snapshot so `Total P&L == sum(row.pnl)` at every moment.
- **Rank-diffed live sorting**: Defaults to `P&L` descending (with `Value` and `Symbol` options + direction toggle). Reorders automatically when a stock crosses another in P&L while avoiding list rebuilds on ticks that leave rank unchanged.
- **Zero-quantity cleanup & empty state**: Selling all shares removes the holding and transitions cleanly to an empty state when no holdings remain.

### 5. Editorial Terminal UI, Theme & Localization
- **Floating frosted-glass navigation bar**: Sleek capsule `FloatingNavBar` with backdrop blur (`ImageFilter.blur`), hairline border, and flat pill active states floating above scrollable screens.
- **Restrained fintech components**: Monochrome surfaces separated by hairline dividers, crisp `PriceFlashBadge` tick highlights, `SlidingSegmentControl`, and uncluttered Buy/Sell ticket & confirmation views.
- **Theme switcher & Language switcher**: Persistent `PreferencesCubit` accessible from every tab header via `PreferencesSheet` supporting `System` / `Dark` / `Light` themes and `English` (`en`) / `हिन्दी` (`hi`) localization.
- **Zero hardcoded UI strings**: All UI copy and typed domain validation errors map through `AppLocalizations` (`lib/l10n/app_en.arb`, `lib/l10n/app_hi.arb`).

---

## Architecture & Money Math

```
lib/
├── app/                     # App shell, PreferencesCubit (theme + locale), TradingPalette
├── core/
│   ├── constants/           # Fixed 10-stock NSE universe & starting prices
│   ├── l10n/                # BuildContext & typed domain-to-ARB localization extensions
│   ├── money/               # Fixed-point integer paise Money value object
│   ├── storage/             # KeyValueStore abstraction & SharedPreferences adapter
│   └── widgets/             # FloatingNavBar, PriceFlashBadge, PreferencesSheet, EmptyStateView
├── domain/                  # Pure models, repositories, and typed OrderValidator
├── data/                    # MockMarketFeed & local JSON persistence repositories
├── features/                # Watchlist, Markets, Trade, Holdings, Orders, HomeShell
└── l10n/                    # ARB sources & generated AppLocalizations
```

### Fixed-Point Financial Arithmetic (`Money`)
- All prices, wallet balances, order values, and holding `totalInvested` values are represented in **exact integer paise** (`int paise`, 100 paise = ₹1.00) with `BigInt` intermediate bounds checks — never `double`.
- Weighted average cost (`avgCost = totalInvested.divideHalfUp(quantity)`) and percentage returns (`Money.formatPercent`) use half-up `BigInt` rounding and eliminate `-0.00` / `-0.00%` artifacts.
- Partial sells reduce `totalInvested` proportionally via exact half-up scaling so cash conservation and exact row-sum invariants hold across any sequence of decimal trades.
