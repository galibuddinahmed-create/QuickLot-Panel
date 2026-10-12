//+------------------------------------------------------------------+
//|                                              QuickLotTrading.mqh |
//|                QuickLot Panel - trading session checks and alerts |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Used by DoTrade(): warns before sending an order outside the symbol's trading session and reports broker rejections in an alert.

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

string LastOrderError = "";  // Description of the last failed order send in DoTrade(). Empty if none.
uint LastOrderRetcode = 0;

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
