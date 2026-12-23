//+------------------------------------------------------------------+
//|                                              QuickLotTrading.mqh |
//|                QuickLot Panel - trading session checks and alerts |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Used by DoTrade(): warns before sending an order outside the symbol's trading session, sizes a market order from the price at the
// moment it is confirmed, reports the risk at the fill (and trims it if TrimAfterFill is on), moves a fixed R:R TP to the R:R from the
// fill, and reports broker rejections in an alert.
// Used by CalculateRiskAndPositionSize(): the room a market order's size leaves for the fill (FillMarginPercent).

#ifndef TRANSLATION_QL_MARKET_CLOSED_NOW
#define TRANSLATION_QL_MARKET_CLOSED_NOW "is outside its trading session right now, so the broker will most likely reject the order."
#endif
#ifndef TRANSLATION_QL_SEND_ANYWAY
#define TRANSLATION_QL_SEND_ANYWAY "Send the order anyway?"
#endif
#ifndef TRANSLATION_QL_TRADING_RESUMES
#define TRANSLATION_QL_TRADING_RESUMES "Trading resumes in about"
#endif
#ifndef TRANSLATION_QL_YOUR_TIME
#define TRANSLATION_QL_YOUR_TIME "your time"
#endif
#ifndef TRANSLATION_QL_ORDER_REJECTED
#define TRANSLATION_QL_ORDER_REJECTED "Order rejected by the broker for"
#endif
#ifndef TRANSLATION_QL_SIZE_AT_OK
#define TRANSLATION_QL_SIZE_AT_OK "The size is worked out again from the price when you press OK, so that the risk stays as shown."
#endif
#ifndef TRANSLATION_QL_SL_CROSSED
#define TRANSLATION_QL_SL_CROSSED "the price reached the stop-loss while the confirmation was open. Order not sent."
#endif
#ifndef TRANSLATION_QL_SIZED_AT_OK
#define TRANSLATION_QL_SIZED_AT_OK "sized at the price when OK was pressed"
#endif
#ifndef TRANSLATION_QL_FILLED_AT
#define TRANSLATION_QL_FILLED_AT "filled at"
#endif
#ifndef TRANSLATION_QL_SIZED_FOR
#define TRANSLATION_QL_SIZED_FOR "sized for"
#endif
#ifndef TRANSLATION_QL_RISK_AT_FILL
#define TRANSLATION_QL_RISK_AT_FILL "risk"
#endif
#ifndef TRANSLATION_QL_RISK_LIMIT
#define TRANSLATION_QL_RISK_LIMIT "your risk"
#endif
#ifndef TRANSLATION_QL_TRIMMED
#define TRANSLATION_QL_TRIMMED "closed the extra"
#endif
#ifndef TRANSLATION_QL_RISK_NOW
#define TRANSLATION_QL_RISK_NOW "risk now"
#endif
#ifndef TRANSLATION_QL_CANT_TRIM_MIN
#define TRANSLATION_QL_CANT_TRIM_MIN "not trimmed: what is left would be below the broker's minimum lot"
#endif
#ifndef TRANSLATION_QL_TRIM_FAILED
#define TRANSLATION_QL_TRIM_FAILED "the risk at the fill is above your risk, but closing the extra lots failed"
#endif
#ifndef TRANSLATION_QL_OVER_NOT_TRIMMED
#define TRANSLATION_QL_OVER_NOT_TRIMMED "above your risk (TrimAfterFill is off)"
#endif
#ifndef TRANSLATION_QL_FILL_ROOM
#define TRANSLATION_QL_FILL_ROOM "The size leaves room for a fill up to"
#endif
#ifndef TRANSLATION_QL_FILL_ROOM_WHY
#define TRANSLATION_QL_FILL_ROOM_WHY "worse than the price now (FillMarginPercent of the largest half-second move of the last minute), so the risk here is a little below what you set"
#endif

#define QL_FILL_WINDOW_MSC 500     // The broker fills within about this long of the price the size is worked out for (130-430 ms in the logs).
#define QL_FILL_LOOKBACK_MSC 60000 // The moves of this last stretch of time are measured.

string LastOrderError = "";  // Description of the last failed order send in DoTrade(). Empty if none.
uint LastOrderRetcode = 0;
string QL_ConfirmationNote = ""; // An extra line at the end of CheckConfirmation()'s message. Empty if none.
double QL_LossPerPricePerLot = 0; // Money lost per lot for each 1.0 of price between the entry and the SL. Set by CalculateRiskAndPositionSize().
double QL_CommissionPerLot = 0;   // Commission per lot, both ways, as the panel's risk counts it. Set by CalculateRiskAndPositionSize().
ulong QL_OpenedTickets[];         // Market positions opened by the current DoTrade() call, for QL_AfterFill().
double QL_SizingFillBuffer = 0;   // The room (in price) the current size leaves for the fill. 0 when off or for pending orders.
double QL_FillBuffer = 0;         // QL_FillMoveBuffer()'s last result,
int QL_FillBufferSide = 0;        // for buys (1) or sells (-1),
string QL_FillBufferSymbol = "";  // for this trading symbol,
ulong QL_FillBufferTime = 0;      // worked out at this GetTickCount64().

// SymbolForTrading's point size (falls back to the chart's _Point if unavailable).
double QL_SymbolPoint()
{
    double pt = SymbolInfoDouble(SymbolForTrading, SYMBOL_POINT);
    if (pt <= 0) pt = _Point;
    return pt;
}

// SymbolForTrading's digits (falls back to the chart's _Digits if unavailable).
int QL_SymbolDigits()
{
    int digits = (int)SymbolInfoInteger(SymbolForTrading, SYMBOL_DIGITS);
    if (digits < 0) digits = _Digits;
    return digits;
}

// How much worse than the price now a market order may fill: the largest move against the trade within any half second of the
// last minute (the ask rising for a buy, the bid falling for a sell). Worked out at most once a second. 0 without ticks.
double QL_FillMoveBuffer(const bool is_buy)
{
    int side = -1;
    if (is_buy) side = 1;
    ulong now = GetTickCount64();
    if ((side == QL_FillBufferSide) && (SymbolForTrading == QL_FillBufferSymbol) && (now - QL_FillBufferTime < 1000)) return QL_FillBuffer;
    QL_FillBufferSide = side;
    QL_FillBufferSymbol = SymbolForTrading;
    QL_FillBufferTime = now;
    QL_FillBuffer = 0;

    MqlTick last;
    if ((!SymbolInfoTick(SymbolForTrading, last)) || (last.time_msc <= QL_FILL_LOOKBACK_MSC)) return 0;
    MqlTick ticks[];
    int n = CopyTicksRange(SymbolForTrading, ticks, COPY_TICKS_INFO, (ulong)(last.time_msc - QL_FILL_LOOKBACK_MSC), (ulong)last.time_msc);
    double buffer = 0;
    for (int i = 0; i < n - 1; i++)
    {
        double from = ticks[i].bid;
        if (is_buy) from = ticks[i].ask;
        if (from <= 0) continue;
        for (int k = i + 1; (k < n) && (ticks[k].time_msc - ticks[i].time_msc <= QL_FILL_WINDOW_MSC); k++)
        {
            double move = from - ticks[k].bid;
            if (is_buy) move = ticks[k].ask - from;
            if ((move > buffer) && (ticks[k].bid > 0) && (ticks[k].ask > 0)) buffer = move;
        }
    }
    QL_FillBuffer = buffer;
    return buffer;
}

// The room for the fill that CalculateRiskAndPositionSize() adds to the SL distance when it works out the size: market orders only,
// so that a fill a little worse than the price now still keeps the risk within what you set. FillMarginPercent of the largest move:
// on 34 Fusion trades (16-20 Nov 2026) all of it (1.20) used 92.5% of the risk on average and one trade still went over; 26 of the 34
// filled at the sized price. A quarter (the default since 1.22) would have used 97.8%, with 3 of the 34 slightly over (up to +6.7%).
double QL_SizingBuffer()
{
    QL_SizingFillBuffer = 0;
    if ((FillMarginPercent <= 0) || (sets.EntryType != Instant) || (tStopLossLevel <= 0) || (tStopLossLevel == tEntryLevel)) return 0;
    QL_SizingFillBuffer = QL_FillMoveBuffer(tStopLossLevel < tEntryLevel) * FillMarginPercent / 100.0;
    return QL_SizingFillBuffer;
}

// For the compact view's tooltips: the room the size leaves for the fill, or "" if none.
string QL_FillBufferNote()
{
    if (QL_SizingFillBuffer <= 0) return "";
    return TRANSLATION_QL_FILL_ROOM + " " + IntegerToString((int)MathRound(QL_SizingFillBuffer / QL_SymbolPoint())) + " " + TRANSLATION_COMPACT_LABEL_POINTS + " " + TRANSLATION_QL_FILL_ROOM_WHY + ".";
}

// Returns false if the symbol is outside its trading sessions now (according to the symbol's session table).
// next_open_info gets a " Trading resumes in about ... (HH:MM your time)." text when the next session start is known.
// If the symbol has no session information, returns true and lets the broker decide.
bool IsSymbolSessionOpen(const string symbol, string &next_open_info)
{
    next_open_info = "";
    datetime now = TimeTradeServer();
    MqlDateTime dt;
    TimeToStruct(now, dt);
    int seconds = dt.hour * 3600 + dt.min * 60 + dt.sec; // Server time of day. Session times are in server time too.
    datetime from, to;
    bool any_session = false;

    for (int i = 0; SymbolInfoSessionTrade(symbol, (ENUM_DAY_OF_WEEK)dt.day_of_week, i, from, to); i++)
    {
        int start = (int)from, end = (int)to;
        if ((start == 0) && (end == 0)) continue; // Empty/closed session placeholder.
        any_session = true;
        if (end == 0) end = 86400; // 24:00.
        if (start == end) continue; // Zero-length session.
        if (end > start)
        {
            if ((seconds >= start) && (seconds < end)) return true;
        }
        else if ((seconds >= start) || (seconds < end)) return true; // Session goes over midnight.
    }

    // Closed now - find the next session start within a week.
    datetime day_start = now - seconds;
    datetime next = 0;
    for (int d = 0; (d <= 7) && (next == 0); d++)
    {
        for (int i = 0; SymbolInfoSessionTrade(symbol, (ENUM_DAY_OF_WEEK)((dt.day_of_week + d) % 7), i, from, to); i++)
        {
            int start_sec = (int)from, end_sec = (int)to;
            if ((start_sec == 0) && (end_sec == 0)) continue;
            if (end_sec == 0) end_sec = 86400;
            if (start_sec == end_sec) continue;
            any_session = true;
            datetime start = day_start + d * 86400 + start_sec;
            if ((start > now) && ((next == 0) || (start < next))) next = start;
        }
    }
    if (!any_session) return true; // No session information - can't tell.

    if (next != 0)
    {
        int minutes = (int)((next - now + 59) / 60);
        string wait = IntegerToString(minutes) + " min";
        if (minutes >= 60) wait = IntegerToString(minutes / 60) + " h " + IntegerToString(minutes % 60) + " min";
        next_open_info = " " + TRANSLATION_QL_TRADING_RESUMES + " " + wait + " (" + TimeToString(TimeLocal() + (next - now), TIME_MINUTES) + " " + TRANSLATION_QL_YOUR_TIME + ").";
    }
    return false;
}

// Asks before sending an order outside the trading session. Returns false if the order should not be sent.
bool ConfirmTradingSession()
{
    if (MQLInfoInteger(MQL_TESTER)) return true; // No message boxes in the Strategy Tester.
    string next_open_info;
    if (IsSymbolSessionOpen(SymbolForTrading, next_open_info)) return true;
    string message = SymbolForTrading + " " + TRANSLATION_QL_MARKET_CLOSED_NOW + next_open_info + "\n\n" + TRANSLATION_QL_SEND_ANYWAY;
    return (MessageBox(message, PANEL_NAME, MB_YESNO | MB_ICONWARNING | MB_DEFBUTTON2) == IDYES);
}

// A market order's size is set for the distance from the price to the stop-loss. MT5 pauses the panel while the confirmation is open,
// and on a fast chart the price moves meanwhile: the stop-loss stays at its price, so the old size would risk more or less than shown.
// So a market order is confirmed first, then the levels and the size (and a fixed R:R TP) are refreshed for the price now,
// and DoTrade() goes on without asking again.
// Returns false if the order must not be sent. ask_later: whether DoTrade() still has to ask (pending orders, whose entry doesn't move).
bool QL_ConfirmThenSizeMarketOrder(bool &ask_later)
{
    ArrayResize(QL_OpenedTickets, 0); // A new DoTrade() call.
    ask_later = sets.AskForConfirmation;
    if ((sets.EntryType != Instant) || (MQLInfoInteger(MQL_TESTER))) return true;

    bool is_sell = (sets.StopLossLevel > sets.EntryLevel); // As DoTrade() decides it.
    double entry_before = sets.EntryLevel;
    double size_before = OutputPositionSize;
    if (sets.AskForConfirmation)
    {
        ENUM_ORDER_TYPE ot = ORDER_TYPE_BUY;
        if (is_sell) ot = ORDER_TYPE_SELL;
        QL_ConfirmationNote = TRANSLATION_QL_SIZE_AT_OK;
        bool confirmed = CheckConfirmation(ot, OutputPositionSize, RealStopLossLevelFromBase(sets.StopLossLevel), RealTakeProfitLevelFromBase(sets.TakeProfitLevel));
        QL_ConfirmationNote = "";
        if (!confirmed) return false;
        ask_later = false;
    }

    ExtDialog.RefreshValues(); // The entry at the price now, the stop-loss warning, and the size for them.
    if ((sets.StopLossLevel == sets.EntryLevel) || ((sets.StopLossLevel > sets.EntryLevel) != is_sell)) // The price reached or went through the stop-loss (exact touch would leave a stale size).
    {
        Alert(PANEL_NAME + ": " + SymbolForTrading + " - " + TRANSLATION_QL_SL_CROSSED);
        return false;
    }
    if ((WarningSL != "") && (!sets.DoNotApplyStopLoss)) // The stop-loss is now too close to the price.
    {
        Alert(TRANSLATION_MESSAGE_STOPLOSS_PROBLEM + ": " + WarningSL);
        return false;
    }
    if ((sets.EntryLevel != entry_before) || (OutputPositionSize != size_before))
    {
        int digits = QL_SymbolDigits();
        Print(PANEL_NAME + ": " + TRANSLATION_QL_SIZED_AT_OK + " - entry " + DoubleToString(entry_before, digits) + " -> " + DoubleToString(sets.EntryLevel, digits) +
              ", size " + DoubleToString(size_before, LotStep_digits) + " -> " + DoubleToString(OutputPositionSize, LotStep_digits) + ".");
    }
    return true;
}

// Called by DoTrade() for each market order it opened. On a hedging account the position's ticket is the order's ticket.
void QL_RecordOpenedPosition(const ulong order)
{
    int n = ArraySize(QL_OpenedTickets);
    ArrayResize(QL_OpenedTickets, n + 1);
    QL_OpenedTickets[n] = order;
}

// After a market order fills, called by DoTrade() once the SL / TP are on. The size and the TP were worked out for the price just
// before the order was sent, but the broker fills it a moment later, at a slightly different price:
// 1. QL_ReportFillRisk(): the risk at the fill, in the Experts log - and cut back if TrimAfterFill is on.
// 2. QL_FixedRRTPAfterFill(): in fixed R:R mode, the TP is moved to the fixed R:R measured from the fill.
// Only for a single position on a hedging account:
// in netting mode a position can hold earlier volume, and with multiple TPs (or a split over the broker's maximum) there are several.
void QL_AfterFill()
{
    ulong ticket = 0;
    if (ArraySize(QL_OpenedTickets) == 1) ticket = QL_OpenedTickets[0];
    ArrayResize(QL_OpenedTickets, 0);
    if ((ticket == 0) || (sets.TakeProfitsNumber > 1)) return;
    if (AccountInfoInteger(ACCOUNT_MARGIN_MODE) != ACCOUNT_MARGIN_MODE_RETAIL_HEDGING) return;

    bool found = false;
    for (int i = 0; i < 20; i++) // The position can take a moment to appear after the fill.
    {
        if (PositionSelectByTicket(ticket))
        {
            found = true;
            break;
        }
        Sleep(50);
    }
    if (!found) return;
    QL_ReportFillRisk(ticket);
    QL_FixedRRTPAfterFill(ticket);
}

// When the fill is worse, the distance to the SL - and so the risk - is bigger than planned. FillMarginPercent leaves some room for that,
// so the risk at the fill is only now and then a little above the risk you set. The Experts log gets the risk at the fill either way.
// With TrimAfterFill on (off by default), a risk above the limit is cut back at once by closing the extra lots; the SL and TP stay.
void QL_ReportFillRisk(const ulong ticket)
{
    if ((sets.RiskFromPositionSize) || (sets.DoNotApplyStopLoss)) return; // You set the lots, not the risk - or there is no SL.
    if ((RiskMoney <= 0) || (QL_LossPerPricePerLot <= 0) || (LotStep <= 0)) return;
    if (!PositionSelectByTicket(ticket)) return;
    double open = PositionGetDouble(POSITION_PRICE_OPEN);
    double sl = PositionGetDouble(POSITION_SL);
    double volume = PositionGetDouble(POSITION_VOLUME);
    if ((sl <= 0) || (volume <= 0)) return; // The SL didn't get onto the position (DoTrade() alerts about that): the risk can't be measured.

    // The same risk the panel works out: the distance to the SL that is sent (spread-adjusted), plus the commission both ways.
    double risk_per_lot = MathAbs(open - sl) * QL_LossPerPricePerLot + QL_CommissionPerLot;
    double risk = risk_per_lot * volume;
    string currency = AccountInfoString(ACCOUNT_CURRENCY);
    int digits = QL_SymbolDigits();
    string sign = (sets.StopLossLevel > sets.EntryLevel) ? " - " : " + ";
    string info = PANEL_NAME + ": " + SymbolForTrading + " " + TRANSLATION_QL_FILLED_AT + " " + DoubleToString(open, digits) + " (" + TRANSLATION_QL_SIZED_FOR + " " + DoubleToString(sets.EntryLevel, digits) + sign + IntegerToString((int)MathRound(QL_SizingFillBuffer / QL_SymbolPoint())) + " " + TRANSLATION_COMPACT_LABEL_POINTS + "), " +
                  TRANSLATION_QL_RISK_AT_FILL + " " + DoubleToString(risk, 2) + " " + currency + ", " + TRANSLATION_QL_RISK_LIMIT + " " + DoubleToString(RiskMoney, 2) + " " + currency;
    if (risk <= RiskMoney + 0.005)
    {
        Print(info + ".");
        return;
    }
    if (!TrimAfterFill)
    {
        Print(info + " - " + TRANSLATION_QL_OVER_NOT_TRIMMED + ".");
        return;
    }

    double keep = NormalizeDouble(MathFloor(RiskMoney / risk_per_lot / LotStep + 0.0000001) * LotStep, LotStep_digits); // The most that stays within the risk.
    double close_volume = NormalizeDouble(volume - keep, LotStep_digits);
    if (close_volume < MinLot) close_volume = MinLot; // The broker can't close less than its minimum.
    double kept = NormalizeDouble(volume - close_volume, LotStep_digits);
    if (kept < MinLot)
    {
        Print(info + " - " + TRANSLATION_QL_CANT_TRIM_MIN + ".");
        return;
    }
    if ((!Trade.PositionClosePartial(ticket, close_volume)) || ((Trade.ResultRetcode() != TRADE_RETCODE_DONE) && (Trade.ResultRetcode() != TRADE_RETCODE_DONE_PARTIAL)))
    {
        Print(info + ".");
        Alert(PANEL_NAME + ": " + SymbolForTrading + " - " + TRANSLATION_QL_TRIM_FAILED + " (" + DoubleToString(close_volume, LotStep_digits) + "): " + Trade.ResultRetcodeDescription());
        return;
    }
    Print(info + " - " + TRANSLATION_QL_TRIMMED + " " + DoubleToString(close_volume, LotStep_digits) + " / " + DoubleToString(volume, LotStep_digits) + ", " +
          TRANSLATION_QL_RISK_NOW + " " + DoubleToString(risk_per_lot * kept, 2) + " " + currency + ".");
}

// Fixed R:R mode: the TP that went with the order was worked out for the price before the fill. This moves it to the fixed R:R
// (sets.TPMultiplier) measured from the fill, the way the open trades' Set TP does (QuickLotPositions.mqh): the TP profit minus the
// commission, over the SL loss plus the commission. The SL stays. Without asking, as it's part of placing the trade.
void QL_FixedRRTPAfterFill(const ulong ticket)
{
    if ((!sets.TPLockedOnSL) || (sets.DoNotApplyTakeProfit) || (sets.TPMultiplier <= 0)) return;
    double commission = CalculateCommission(); // Also refreshes CommissionReward.
    QLPosition p;
    if (!QL_ReadPosition(ticket, commission, CommissionReward, p)) return;
    if (!QL_HasRisk(p)) return; // No SL before the entry: there is no R:R to keep.
    double new_tp = 0;
    if (!QL_TPForRR(p, sets.TPMultiplier, CommissionReward, new_tp)) return;
    if (MathAbs(new_tp - p.tp) < QL_TickSize(p.symbol) / 2) return; // Already there.
    QL_ApplyPositionTP(p, new_tp, CommissionReward, false);
}

// Remembers why an order send failed, for the alert at the end of DoTrade().
void RecordOrderError(const string description, const uint retcode)
{
    LastOrderError = description;
    LastOrderRetcode = retcode;
}

// Shows an alert if any order send failed during DoTrade().
void AlertOrderErrors()
{
    if (LastOrderError == "") return;
    string message = PANEL_NAME + ": " + TRANSLATION_QL_ORDER_REJECTED + " " + SymbolForTrading + " - " + LastOrderError + ".";
    if (LastOrderRetcode == TRADE_RETCODE_MARKET_CLOSED)
    {
        string next_open_info;
        IsSymbolSessionOpen(SymbolForTrading, next_open_info);
        message += next_open_info;
    }
    Alert(message);
}
//+------------------------------------------------------------------+
