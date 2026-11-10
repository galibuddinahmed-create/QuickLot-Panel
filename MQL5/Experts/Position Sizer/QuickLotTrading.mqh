//+------------------------------------------------------------------+
//|                                              QuickLotTrading.mqh |
//|                QuickLot Panel - trading session checks and alerts |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Used by DoTrade(): warns before sending an order outside the symbol's trading session, sizes a market order from the price at the
// moment it is confirmed, and reports broker rejections in an alert.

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

string LastOrderError = "";  // Description of the last failed order send in DoTrade(). Empty if none.
uint LastOrderRetcode = 0;
string QL_ConfirmationNote = ""; // An extra line at the end of CheckConfirmation()'s message. Empty if none.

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
        any_session = true;
        int start = (int)from, end = (int)to;
        if (end == 0) end = 86400; // 24:00.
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
            any_session = true;
            datetime start = day_start + d * 86400 + (int)from;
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
    if ((sets.StopLossLevel > sets.EntryLevel) != is_sell) // The price went through the stop-loss: the refresh would turn a buy into a sell.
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
        Print(PANEL_NAME + ": " + TRANSLATION_QL_SIZED_AT_OK + " - entry " + DoubleToString(entry_before, _Digits) + " -> " + DoubleToString(sets.EntryLevel, _Digits) +
              ", size " + DoubleToString(size_before, LotStep_digits) + " -> " + DoubleToString(OutputPositionSize, LotStep_digits) + ".");
    return true;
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
