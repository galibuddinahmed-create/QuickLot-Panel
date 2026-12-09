# QuickLot Panel

QuickLot Panel is a MetaTrader 5 expert advisor based on [Position Sizer 3.16c](https://github.com/EarnForex/PositionSizer) by EarnForex.com, which is licensed under Apache 2.0. It adds a compact card view with BUY and SELL buttons, and keeps the full Position Sizer panel one click away behind ⚙.

```
┌ ▲ QuickLot · EURUSD ─── _ x ┐
│ Entry  [ 1.08450 ] Buy Limit│  ← pending orders only
│[Risk %][    1.00 ] 100.00 USD│  ← click the button: % or cash ([Risk USD])
│ SL     [ 1.08200 ]  25 pts  │
│ [TP]   [ 1.08900 ]  45-2 pts│  ← click [TP]: fixed R:R ([R:R] [ 2 ] 77-2 pts,
│ Lots     0.40     R:R 1.80  │    TP line locked)
│ Comm.  [ 3.50 ] USD not sent│  ← or "from broker" (read-only)
│ Comment [ breakout setup   ]│
│ [   BUY   ] spread [  SELL  ]│  ← live spread in points
│ [         ]   12   [        ]│
│ [Hide lines] [Instant]  [⚙] │
│ Open trades       target R:R│  ← only while the symbol has
│ ▲ 0.40  R:R 1.62 [2.00][Set TP]│    open positions (up to 4)
└─────────────────────────────┘
```

Only the MT5 version is changed. The `MQL4` folder is the untouched original.

## Install or update on this PC

```powershell
powershell -ExecutionPolicy Bypass -File tools\deploy.ps1
```

The script does the following:
- Copies `MQL5\Experts\Position Sizer\` to `MQL5\Experts\QuickLot Panel\` in every MT5 terminal under `%APPDATA%\MetaQuotes\Terminal`.
- Compiles `QuickLot Panel.mq5` there with that terminal's own MetaEditor.
- Copies the sources and the `.ex5` to `Documents\QuickLot Panel`.

To install by hand, copy the folder to `MQL5\Experts\QuickLot Panel` and compile **only** `QuickLot Panel.mq5`.

**Every release also goes into the MT5 Kit Installer** (Galib's rule). The installer lives in the `mt5-indicators` repo (local clone `Desktop\mt5 indicator`). Its `make-kit.ps1` packs everything in Fusion's `MQL5`, QuickLot included. After `deploy.ps1`:
1. Run `make-kit.ps1` there.
2. Publish an `mt5-indicators` release `vYYYY.MM.DD` (`.1`, `.2` for more that day), uploading `dist\MT5 Kit Installer.exe` as `MT5-Kit-Installer.exe` plus the by-hand zip `mt5-indicators-<tag>.zip`.
3. Copy the previous release's notes and zip layout, and add the QuickLot version.

The installer doesn't overwrite by default, so the notes must say to tick "Also replace files that differ".

**MT5 build requirement:** builds 6090, 6230 and 6241 compile it; builds 5660 and 5830 don't. The original 3.16c code uses `MqlCommission` and `SymbolInfoCommissions`, which old builds lack. Update the terminal (Help → Check Desktop Updates) and run the script again. A failed compile deletes that terminal's `.ex5`. As of 1.23 (2026-11-30), Fusion is the only MT5 installed on this PC, so the script installs only there.

## What is different from Position Sizer

| Area | Change |
|---|---|
| Name | The main file is `QuickLot Panel.mq5`, with `PANEL_NAME` "QuickLot Panel" and `VERSION` 1.25. The panel caption and English messages are renamed. The dialog is created as `PANEL_NAME` without the version, so its INI file (panel position) survives updates. |
| Default risk | `DefaultRisk` is 0.5% (`QL_FACTORY_RISK`; Position Sizer uses 1%). It only applies until a risk has been set in that MT5 (see the next row). |
| Cash risk and the remembered risk | The compact view's risk label is a button, `m_CmpBtnRiskMode` ("Risk %" / "Risk USD"), that switches `sets.UseMoneyInsteadOfPercentage` (`OnClickBtnCmpRiskMode()`). `CalculateRiskAndPositionSize()` keeps `sets.Risk` and `sets.MoneyRisk` both current, so the switch converts the amount and the risk stays the same (going to % rounds to 2 decimals). The edit mirrors and forwards to `m_EdtRiskPIn` or `m_EdtRiskMIn`, and the info column shows the other unit. With `HideMoneyAndPointsValues` the view stays in %. New file `QuickLotRiskDefault.mqh`: every risk set in the panel (compact or Main tab, including the quick-risk buttons) is written at once by `SaveRiskDefault()` to `MQL5\Files\QuickLot_Settings\RiskDefault.txt`. That is one file per MT5 and deliberately not `FILE_COMMON`. `LoadRiskDefault()` applies it in the `OnInit()` defaults block, which only runs for a chart without a settings file, so charts that already have the panel keep their own risk. If `DefaultRisk` / `DefaultMoneyRisk` differ from their shipped values, the inputs win. Typed lots (`RiskFromPositionSize`) aren't saved. Since 1.23, switching from cash to % always works. A cash amount below 0.01% of the account rounds to 0%, and the button used to refuse, so a mistyped 0.50 USD stayed stuck; it now starts from `DefaultRisk` instead. `ConfirmCashNotPercent()` asks "Did you mean 0.50%?" when the compact cash box gets 10 or less and that is under 0.05% of the account. That case gave the minimum lot on every trade on 2026-11-30. Nothing showed how the panel got there, so since 1.24 every risk change goes to the Experts tab: `QL_LogRisk()` writes "risk 0.50% -> 52.26 USD cash (Risk % / cash button, saved as this MT5's default for new charts)". The `how` argument of `SaveRiskDefault()` says what set it. Each attach also logs the risk it starts with and where that came from (`QL_RiskSource`: this chart's own settings, this MT5's remembered default, the Risk / MoneyRisk input), and the "Did you mean" answer is logged too. Also since 1.24: if the % / cash button is pressed while the risk box is being typed in, an end of that edit within a second (`m_CmpRiskModeSwitchTime`) is ignored and logged. MT5 may report it after the click, and its text belongs to the old mode; read as cash, "0.50" would become 0.50 USD. Also fixed: changing any input while in cash mode used to flip the panel back to % (`Parameter_DefaultMoneyRisk` in `LoadSettingsFromDisk()`). |
| Chart lines | Entry, SL and TP lines default to 2 px wide (`*_line_width` inputs; Position Sizer uses 1). Colors: SL `clrRed`, TP `clrLimeGreen`, entry `clrDodgerBlue`; their labels use the same colors. |
| Hotkeys | Off by default. The new input `EnableHotkeys` (false, in the Keyboard shortcuts group) gates the whole `CHARTEVENT_KEYDOWN` block. The individual key inputs only matter when it is on. |
| Market hours and rejections | New file `QuickLotTrading.mqh`. Before sending, `DoTrade()` calls `ConfirmTradingSession()`: outside the symbol's trading session (from its session table) a Yes/No warning shows when trading resumes, in local time, with No as the default. Failed sends are recorded with `RecordOrderError()`, and `AlertOrderErrors()` shows them in an alert at the end of `DoTrade()`. |
| Size at the price on OK | Added in 1.17, in `QuickLotTrading.mqh`. Position Sizer asks for confirmation with the size already worked out and sends that size after OK. MT5 pauses the EA while the box is open, so on a fast chart the price moves in the meantime. The SL stays at its price, so the old size risks more or less than shown. For market orders, `QL_ConfirmThenSizeMarketOrder()` now asks first, with a note under the message (`QL_ConfirmationNote`). It then runs `RefreshValues()` at the price of the moment and lets `DoTrade()` go on without asking again. The entry, size, fuses, spread adjustment and fixed R:R TP all come from that price. If the price crossed the SL meanwhile, which would turn a buy into a sell, or the SL is now too close, the order isn't sent. A changed size is printed in the Experts log. Pending orders are unchanged: their entry doesn't move. Since 1.18 the confirmation is off by default (`DefaultAskForConfirmation` = false), so BUY / SELL send at once. The logs showed the box adding 1–3 seconds to every market order, which on 2–5 pip stops moved the risk by up to about 12%. It can still be turned on in the Trading tab. |
| Room for the fill, and the report after it | Added in 1.20 (1.19 trimmed by default), in `QuickLotTrading.mqh`. The broker fills a market order a moment after it is sent: 130–430 ms in the logs. A worse fill puts the SL farther away, so the risk would go over the limit. **Room:** `CalculateRiskAndPositionSize()` works out a market order's size for the SL distance plus `QL_SizingBuffer()`. That is the input `FillMarginPercent` (25; 0 = none) of the largest move against the trade in any half second (`QL_FILL_WINDOW_MSC`) of the last minute (`QL_FILL_LOOKBACK_MSC`): the ask rising for a buy, the bid falling for a sell, from `CopyTicksRange()`. It is worked out at most once a second. 1.20 used all of it, which on 34 Fusion trades (16–20 Nov) used only 92.5% of the risk on average. 26 of those filled at the sized price, and one still went over. Replayed with a quarter (1.22), they used 97.8%, with 3 of 34 slightly over (worst +6.7%). Lot rounding costs 0.6% on top. The compact Risk row shows the risk at the current price, and its tooltip gives the room (`QL_FillBufferNote()`). **Report:** `DoTrade()` records each opened position with `QL_RecordOpenedPosition()`. After the SL / TP are applied, `QL_AfterFill()` finds the position. `QL_ReportFillRisk()` then takes its open price, SL and volume. It works out the risk the same way the panel does: `|open - SL| × QL_LossPerPricePerLot + QL_CommissionPerLot` per lot, both set next to `QL_RiskPerLot`. It prints the result in the Experts log. **Trim:** only with the input `TrimAfterFill` (false). A risk above `RiskMoney` is then cut back at once with `PositionClosePartial()`, rounded down to the lot step and at least the broker's minimum; the SL and TP stay. TradeRelay receivers copy a partial close in proportion. Report and trim: one position on a hedging account, risk set (not `RiskFromPositionSize`), no multiple TPs. **Fixed R:R TP from the fill (1.21):** in fixed R:R mode, `QL_FixedRRTPAfterFill()` then moves the TP to `sets.TPMultiplier` measured from the fill, without asking. It uses `QL_ReadPosition()` / `QL_TPForRR()` / `QL_ApplyPositionTP(..., false)`, the same as the open trades' Set TP: TP profit minus commission, over SL loss plus commission. The SL stays. It runs once, right after the fill. If the SL is moved later, the TP isn't followed. Pending orders aren't covered, since they fill later. |
| Spread adjustment | On by default. The lines stay where the trader puts them. The order, the lot size and the R:R use the SL moved away from the entry by the current spread and the TP moved toward it by the spread (Position Sizer's own `RealStopLossDistance()` / `RealTakeProfitLevelFromBase()`). The inputs were renamed to `SpreadAdjustSL` / `SpreadAdjustTP` (from `DefaultSpreadAdjustmentSL/TP`) so charts already running the EA pick up `true`. They are now applied to `sets` in `OnInit()` for fresh charts; 3.16c never did that. The compact view shows the distances as `25+2 pts` / `45-2 pts` (line ± spread). |
| Fixed R:R | Added in 1.15, in the new file `QuickLotFixedRR.mqh`. It is Position Sizer's "TP locked on SL" (`sets.TPLockedOnSL`, the Main tab's Lock checkbox), with `sets.TPMultiplier` as the R:R, changed in two ways. **After costs:** `ProcessTPChange()` first asks `FixedRRTakeProfitLevel()`. That function places the TP line so the panel's own R:R, which counts the spread adjustment and the commission on both sides, equals the multiplier. It works from `QL_RiskPerLot` (set next to `OutputRiskMoney` in `CalculateRiskAndPositionSize()`), `CommissionReward` and `UnitCost_reward`, iterates `FutureRateAdjustment()` and adds the spread back for the line. It then fine-tunes by whole ticks against `QL_PanelRRAt()`, a copy of the `MainOutputRR` formula, so the panel shows 2.00, not 1.99, with the closest TP. Because the lock recalculates on every refresh, the TP follows the SL, the entry and the live spread. **Locked TP line:** the line and its labels stay visible, so you see where the TP is. Position Sizer itself makes the main TP line unselectable while TP is locked on SL, in every create, restore and redraw path, so it can't be dragged. (1.15 hid the line; 1.16 shows it again.) **Toggle:** the compact view's TP label button (`m_CmpBtnTP`, "TP" / "R:R") flips the Lock checkbox and calls `OnChangeChkTPLockedOnSL()`. In R:R mode the TP edit holds the multiplier and forwards to `OnEndEditEdtTPMultiplier()`, which now rejects values ≤ 0. Turning the mode off leaves the line where the fixed R:R put it and makes it draggable again. This replaced the compact "TP = SL × multiplier" button; the Main tab's TP button still does that. **Remembered:** `SaveTPDefault()` writes the mode and R:R to `MQL5\Files\QuickLot_Settings\TPDefault.txt` (per MT5, not `FILE_COMMON`). `LoadTPDefault()` applies it to charts without settings of their own, unless `DefaultTPLockedOnSL` or `TP_Multiplier` (`QL_FACTORY_TP_MULTIPLIER`) were changed. Multiple TPs: the main TP is fixed, and the others are prefilled from it as before. |
| Spread | The compact view shows the current spread in points (`SYMBOL_SPREAD` of the trading symbol) between the BUY and SELL buttons, updated with every refresh. |
| Commission | New file `QuickLotCommission.mqh`. The compact view has a Comm. row that says whether the broker sends its commission. **from broker** (green): `SymbolInfoCommissions()` returned rules for the symbol, and the value is read-only. **not sent** (amber): the broker sent no rules, or fetching them failed, and the value can be typed in (one way, per lot). **manual**: the `AutoCommission` input is off. The Main tab's Commission field follows the same rule (`DisplayCommissionField()`). `CalculateAutoCommission()` returns -1 for "no rules" too, so the typed value is used instead of 0. The broker's value goes to `BrokerCommissionPerLot` (with `CommissionFromBroker`), and `sets.CommissionPerLot` / `sets.CommissionType` now hold only the typed commission. A typed commission is also saved to `MQL5\Files\QuickLot_Settings\Commissions.txt`, keyed by trade server and symbol, and new charts of that symbol start with it (`ApplyRememberedCommission()` in `CalculateCommission()`). |
| Open trades | New file `QuickLotPositions.mqh`. Below the buttons, the compact view lists the open positions of the trading symbol (any magic number), up to `QL_POSITION_ROWS` (4, in `Defines.mqh`), and shows "(4 of N)" when there are more. Each row shows the direction and lots, then the R:R from the entry, calculated like the panel's own R:R: (TP profit − commission) / (SL loss + commission), using `OrderCalcProfit()` and the commission per lot from `CalculateCommission()`. It shows "no SL", "no TP" or "SL in profit" instead when those apply, and hovering gives the prices and money. Each row also has a target R:R box (it starts at the TP multiplier) and a **Set TP** button. `SetPositionTPForRR()` works out the TP price for the target, rounded one tick away from the entry, checks that it is beyond the current price plus the stops level, asks for confirmation when the Trading tab's "Ask for confirmation" is on, and sends `Trade.PositionModify()` with the SL unchanged. The R:R updates every refresh, so it follows a TP dragged on the chart too, but only after the drag is released. |
| Open trades' TP lines | Added in 1.12 because the panel's own entry, SL and TP lines belong to the *next* trade, so dragging them never touched an open one. Each listed trade gets its own line, `QL_PosTPLine<ticket>`, in the TP color at width 1. It is dashed at the trade's TP, or dotted at the target R:R's TP when the trade has none (only if it has an SL to measure from). The lines are selected when created, so they can be dragged straight away. The label above each line (`QL_PosTPText<ticket>`, drawn with `DrawLineLabel()`) reads "Buy 0.40 TP  R:R 1.62". While the left mouse button is down, `UpdatePositionLineLabels()` (from `CHARTEVENT_MOUSE_MOVE`) shows the R:R at the dragged price, and `UpdatePositionLines()` (end of `RefreshValues()`) doesn't put the line back. Releasing the line (`CHARTEVENT_OBJECT_DRAG` → `OnPositionLineDropped()`) rounds the price to the tick and goes through `QL_ApplyPositionTP()`: the same checks and confirmation as Set TP. A refused or cancelled change snaps the line back to the trade's TP. The lines follow Hide lines and are drawn only when the trading symbol is the chart's symbol. |
| Order comment | The compact view has a Comment row, kept in sync with the Trading tab's Comment (`sets.Commentary`). The new input `CommentTimeframe` (true) starts every order comment with the chart timeframe, e.g. `H1 breakout` (in `DoTrade()`, `Position Sizer Trading.mqh`). |
| Compact view | New file `CompactView.mqh`. It works as a 6th "tab", `CompactTab` in `Defines.mqh`. Since 1.25: upgraded compact card chrome (238 px wide) matching the MT5 suite palette (dark & light), with a 2 px top direction accent bar, bordered hero Lots/R:R card with direction stripe, hairline metadata divider, recessed spread pill between active/tinted BUY & SELL buttons, semantic active pills for Cash risk (amber), Fixed R:R (blue), Pending orders (blue) and hidden lines (amber), full-width utility bar, and a bordered Open trades card. |
| Kept apart from the original | Settings go to `MQL5\Files\QuickLot_Settings\` (`SETTINGS_FOLDER` in `Defines.mqh`). ObjectPrefix is `QL_`, the global variable prefix is `QL-`, and there is a different `MathSrand` seed. |
| New inputs (Compactness group) | `StartInCompactView` (true), `CompactTheme` (Auto/Light/Dark; Auto follows the chart background), `CompactAutoTP` (true: adds a TP of TP Multiplier × SL distance when the compact view loads without a TP). |

How the compact view works:
- Its edits pass values to the hidden Main-tab edits and call their existing handlers (`OnEndEditEdtSL()` etc.). All calculations, lines and trading stay original.
- BUY and SELL use `ExecuteCompactTrade()`. In Position Sizer the direction follows the SL line (below the entry = buy, above = sell), so the button places the lines first. A level on the wrong side of the entry for the requested direction is mirrored to the right side at the same distance. A level already on the right side stays where it is. A final check makes sure the SL is on the correct side and the panel's direction matches; otherwise nothing is sent and an alert is shown. Then `DoTrade()` runs, and the confirmation dialog still applies. ATR-based SL and Stop Limit orders use the original `SwitchEntryDirection()` before the check.
- Hotkeys are ignored while any of the panel's edit fields is being typed in. `PanelEditActive` in the .mq5 is set by a click on an editable panel field and cleared on end-edit or a click on another object. Without this, typing a comment could flip the direction (Tab), move SL/TP to the mouse (S/P), toggle SL/TP points mode (Shift+S/Shift+P), or open a trade (Shift+T).

## Updating to a new Position Sizer release

The original project is configured as the `upstream` remote.

```bash
git fetch upstream
git merge upstream/master
```

To see everything QuickLot changed, run `git diff upstream/master -- MQL5`. If the merge conflicts, these are the hook points to keep.

**`Position Sizer.mqh`**
- Class: the "Compact view" member and method blocks (including the decorative `CPanel` cards/dividers, `PanelCreate()`, the open-trades members and the `OnClickBtnCmpPosTP0..3` wrappers).
- `EVENT_MAP` entries for the `m_Cmp*` controls (one `m_CmpBtnPosTP[i]` entry per `QL_POSITION_ROWS`).
- `InitVariables()`: `m_CmpPosCount` and `m_CmpPosTicket`.
- `CompactTabList` in the constructor and destructor.
- `InitVariables()`.
- `CreateObjects()` calls `CreateCompactObjects()`.
- `HideCompact()` / `ShowCompact()` in `InitObjects()` and `Maximize()`.
- `MoveAndResize()`: the `CompactTab` case and the width switch.
- `DisplayValues()`: the short caption and `DisplayCompactValues()`.
- `m_BtnCompactView.Show()` in the `Show*()` tab methods.
- The `ShowTPRelatedEdits()` guard.
- `RefreshValues()` calls `ProcessCompactAutoTP()` and then `UpdatePositionLines()`.
- Public `UpdatePositionLines()` / `UpdatePositionLineLabels()` / `OnPositionLineDropped()` declarations.
- The `FindControlId()` branch.
- `CompactTab` in the margin-calculation condition.
- `SETTINGS_FOLDER` / `SETTINGS_LEGACY_PREFIX` paths.
- The `QL-` global variable.
- Commission: `DisplayCommissionField()` in `InitControlsValues()` and `DisplayValues()` (in place of the original field code). The `CommissionFromBroker` guards in `OnClickBtnCommissionType()` and `OnEndEditEdtCommissionSize()`, plus `RememberCommission()` in both. `CommissionPerLotInUse()` in `ProcessTPChange()`. `return -1` for "no rules" in `CalculateAutoCommission()`. In `CalculateCommission()`: `ApplyRememberedCommission()`, `CommissionFromBroker`, and `BrokerCommissionPerLot`, which no longer overwrites `sets.CommissionPerLot`.
- Risk: `SaveRiskDefault(how)` at the end of `OnEndEditEdtRiskPIn()`, `OnEndEditEdtRiskMIn()` and `OnClickBtnQuickRisk1/2()`. `m_CmpRiskModeSwitchTime` in the class and `InitVariables()`. In `LoadSettingsFromDisk()`, `Parameter_DefaultMoneyRisk` only turns cash mode off when that input was above 0 before.
- `SpreadAdjustSL` / `SpreadAdjustTP` in the `Parameter_DefaultSpreadAdjustment*` save/load lines.
- Fixed R:R: the `FixedRRTakeProfitLevel()` branch at the top of `ProcessTPChange()`; `QL_RiskPerLot` (and, for the trim after a fill, `QL_LossPerPricePerLot` / `QL_CommissionPerLot`) after `OutputRiskMoney` in `CalculateRiskAndPositionSize()`; `QL_SizingBuffer()` added to `StopLoss` in its risk-based `PositionSize` line; the end of `OnChangeChkTPLockedOnSL()`; and `OnEndEditEdtTPMultiplier()`.

**`QuickLot Panel.mq5`**
- Header, `PANEL_NAME`, `VERSION`, `QL_FACTORY_RISK` and `DefaultRisk = QL_FACTORY_RISK`, line widths of 2, line and label colors, the `CommentTimeframe` input.
- `ExtDialog.Create(0, PANEL_NAME, ...)`, without the version.
- `LoadRiskDefault()` in the `OnInit()` defaults block, right after the `UseMoneyInsteadOfPercentage` lines, setting `QL_RiskSource` (which is first set before the settings load); `QL_LogRisk("at the start, ...")` just before `return INIT_SUCCEEDED`.
- `QL_FACTORY_TP_MULTIPLIER` and `LoadTPDefault()` right after `sets.TPLockedOnSL = DefaultTPLockedOnSL;`. `SaveTPDefault()` where the Set-TP hotkey turns the lock off.
- `#include "CompactView.mqh"`, `"QuickLotCommission.mqh"`, `"QuickLotPositions.mqh"`, `"QuickLotRiskDefault.mqh"`, `"QuickLotFixedRR.mqh"` and `"QuickLotTrading.mqh"`, in that order, all before `Position Sizer Trading.mqh`. `QuickLotPositions.mqh` uses macros from `CompactView.mqh`, so it has to come after it. The fixed R:R strings are in `CompactView.mqh` for the same reason.
- The 3 compact inputs and `ObjectPrefix = "QL_"`.
- The `SelectedTab` default.
- `DefaultAskForConfirmation` default false.
- The `FillMarginPercent` (25) and `TrimAfterFill` (false) inputs after `CommentTimeframe`.
- `SpreadAdjustSL` / `SpreadAdjustTP` inputs (renamed, default true) and their two `sets.SpreadAdjustment*` lines in the `OnInit()` defaults block.
- The `MathSrand` seed.
- `ApplyViewColors()` after the dark-mode loop.
- `ProcessCompactObjectClick()` in `OnChartEvent`.
- `OnChartEvent`: `QL_MouseLeftDown` / `UpdatePositionLineLabels()` at the top of the `CHARTEVENT_MOUSE_MOVE` block, and the `CHARTEVENT_OBJECT_DRAG` check for `QL_POS_LINE` before the object-click section.
- `PanelEditActive` tracking and the `EnableHotkeys` / `PanelEditActive` guard on `CHARTEVENT_KEYDOWN`.
- `RefreshCompactTheme()` on chart change.
- `CompactAutoTPPending` at the end of `OnInit()`.

**`Position Sizer Trading.mqh`**
- `DoTrade()`: the `CommentTimeframe` block after the comment is built.
- `DoTrade()`: `ConfirmTradingSession()` / `RecordOrderError("", 0)` / `QL_ConfirmThenSizeMarketOrder(ask_for_confirmation)` after the SL warning check, and `ask_for_confirmation` instead of `sets.AskForConfirmation` at the market-order `CheckConfirmation()`.
- `CheckConfirmation()`: `QL_ConfirmationNote` before `MessageBox()`.
- `DoTrade()`: `QL_RecordOpenedPosition(order)` after the market order's "Order ID" print, and `QL_AfterFill()` after the SL / TP failure alert of the market-order branch.
- `DoTrade()`: `RecordOrderError(...)` at the three send-failure prints.
- `DoTrade()`: `AlertOrderErrors()` before the final `PlaySound()`.
- Break-even: `CommissionPerLotInUse()` in the `UseCommissionToSetTPDistance` condition.

**`Defines.mqh`**
- `CompactTab`, `COMPACT_THEME`, `QL_POSITION_ROWS`, `CompactPalette`, settings macros.

**`Translations/English.mqh`**
- The renamed messages, and the fixed R:R wording of the Lock / TP multiplier tooltips and input descriptions.

**All translations**
- The settings path in `INPUT_DESCRIPTION_SettingsFile`.

Upstream renames its main file to `Position Sizer.mq5` again on every release. Apply its changes to `QuickLot Panel.mq5`, for example with `git merge -X rename-threshold=50%` or by hand. Then bump `VERSION`, compile, and run `tools\deploy.ps1`.

## Gotchas

- **Line endings:** keep the files CRLF. In Git Bash, `sed -i` silently turns CRLF into LF. Use an editor, or run `unix2dos` afterwards.
- **Compiling from the command line:** MetaEditor needs the source inside a terminal's own `MQL5` folder, or `#resource` fails with error 313. A copy under some other `MQL5\Experts` folder fails too, even with `/include:`. To test-compile, use a temporary folder in a terminal's `MQL5\Experts` and delete it afterwards. Run `MetaEditor64.exe /compile:"<path>\QuickLot Panel.mq5" /log:"<log>"` from PowerShell (`Start-Process`).
- **Settings files** are per chart (`<Symbol><ChartID>.txt`). Removing the EA from a chart deletes its settings file. `RiskDefault.txt` and `Commissions.txt` in the same folder are per MT5 and stay.
