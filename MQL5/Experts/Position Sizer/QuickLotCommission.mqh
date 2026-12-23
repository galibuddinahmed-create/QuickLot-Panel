//+------------------------------------------------------------------+
//|                                           QuickLotCommission.mqh |
//|       QuickLot Panel - broker's commission or the typed one      |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// The panel uses the broker's commission rules (SymbolInfoCommissions()) when the broker's server sends them for the symbol.
// Otherwise it uses the commission typed in the panel (sets.CommissionPerLot and sets.CommissionType). The typed commission is
// also remembered per trade server and symbol, so other charts of the same symbol start with it.

#ifndef TRANSLATION_QL_COMMISSION_FROM_BROKER
#define TRANSLATION_QL_COMMISSION_FROM_BROKER "from broker"
#endif
#ifndef TRANSLATION_QL_COMMISSION_NOT_SENT
#define TRANSLATION_QL_COMMISSION_NOT_SENT "not sent"
#endif
#ifndef TRANSLATION_QL_COMMISSION_MANUAL
#define TRANSLATION_QL_COMMISSION_MANUAL "manual"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_COMMISSION_FROM_BROKER
#define TRANSLATION_QL_TOOLTIP_COMMISSION_FROM_BROKER "Commission per 1 lot, one way, as sent by your broker. The lot size and R:R include it for opening and closing the trade."
#endif
#ifndef TRANSLATION_QL_TOOLTIP_COMMISSION_NOT_SENT
#define TRANSLATION_QL_TOOLTIP_COMMISSION_NOT_SENT "Your broker does not send its commission to MT5 for this symbol. Type your commission per 1 lot, one way (half the round-turn figure: 7 round turn = 3.50). Leave 0 if this symbol has no commission. Remembered for this symbol on this broker."
#endif
#ifndef TRANSLATION_QL_TOOLTIP_COMMISSION_MANUAL
#define TRANSLATION_QL_TOOLTIP_COMMISSION_MANUAL "AutoCommission is off in the inputs, so the typed commission is used. Per 1 lot, one way (half the round-turn figure: 7 round turn = 3.50). Remembered for this symbol on this broker."
#endif

#define QL_COMMISSION_FILE (SETTINGS_FOLDER + "Commissions.txt") // Lines: <server>|<symbol> TAB <commission> TAB <COMMISSION_TYPE>.

bool CommissionFromBroker = false; // True while the broker's commission rules for the symbol are in use; false while the typed commission is used.
double BrokerCommissionPerLot = 0; // One-way commission per lot from the broker's rules, in the account currency (includes the profit-only part).
string CommissionMemoryKey = "";   // Server and symbol whose remembered commission has already been applied.
bool QL_CommissionAllowRemembered = false; // True only on a fresh chart without saved settings and with DefaultCommission == 0.

// The one-way per-lot commission the calculations use (in % if the typed commission is in %).
double CommissionPerLotInUse()
{
    if (CommissionFromBroker) return BrokerCommissionPerLot;
    return sets.CommissionPerLot;
}

string CommissionStatusText()
{
    if (CommissionFromBroker) return TRANSLATION_QL_COMMISSION_FROM_BROKER;
    if (!AutoCommission) return TRANSLATION_QL_COMMISSION_MANUAL;
    return TRANSLATION_QL_COMMISSION_NOT_SENT;
}

string CommissionStatusTooltip()
{
    if (CommissionFromBroker) return TRANSLATION_QL_TOOLTIP_COMMISSION_FROM_BROKER;
    if (!AutoCommission) return TRANSLATION_QL_TOOLTIP_COMMISSION_MANUAL;
    return TRANSLATION_QL_TOOLTIP_COMMISSION_NOT_SENT;
}

// Key of the remembered commission. Empty until the trade server and the symbol are known.
string CurrentCommissionMemoryKey()
{
    string server = AccountInfoString(ACCOUNT_SERVER);
    if ((server == "") || (SymbolForTrading == "")) return "";
    return server + "|" + SymbolForTrading;
}

// Takes the commission typed for this server and symbol on any chart. Runs once per symbol, only when allowed
// (fresh chart without its own settings file and DefaultCommission == 0).
void ApplyRememberedCommission()
{
    if (!QL_CommissionAllowRemembered) return;
    string key = CurrentCommissionMemoryKey();
    if ((key == "") || (key == CommissionMemoryKey)) return;
    CommissionMemoryKey = key;
    if (!FileIsExist(QL_COMMISSION_FILE)) return;
    int fh = FileOpen(QL_COMMISSION_FILE, FILE_READ | FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_TXT);
    if (fh == INVALID_HANDLE) return;
    while (!FileIsEnding(fh))
    {
        string fields[];
        if (StringSplit(FileReadString(fh), '\t', fields) != 3) continue;
        if (fields[0] != key) continue;
        sets.CommissionPerLot = StringToDouble(fields[1]);
        sets.CommissionType = (COMMISSION_TYPE)StringToInteger(fields[2]);
        break;
    }
    FileClose(fh);
}

// Saves the typed commission for this server and symbol.
void RememberCommission()
{
    string key = CurrentCommissionMemoryKey();
    if (key == "") return;
    CommissionMemoryKey = key;

    string lines[];
    int count = 0;
    int fh;
    if (FileIsExist(QL_COMMISSION_FILE))
    {
        fh = FileOpen(QL_COMMISSION_FILE, FILE_READ | FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_TXT);
        if (fh == INVALID_HANDLE)
        {
            Print(TRANSLATION_MESSAGE_FAILED_TO_OPEN_FOR_WRITING + ": " + QL_COMMISSION_FILE + ". " + TRANSLATION_MESSAGE_ERROR + ": " + IntegerToString(GetLastError()));
            return;
        }
        while (!FileIsEnding(fh))
        {
            string line = FileReadString(fh);
            if ((line == "") || (StringFind(line, key + "\t") == 0)) continue; // This symbol's old line is replaced below.
            ArrayResize(lines, count + 1, 100);
            lines[count] = line;
            count++;
        }
        FileClose(fh);
    }

    string tmp_file = QL_COMMISSION_FILE + "." + IntegerToString(ChartID()) + ".tmp";
    fh = FileOpen(tmp_file, FILE_WRITE | FILE_TXT);
    if (fh == INVALID_HANDLE)
    {
        Print(TRANSLATION_MESSAGE_FAILED_TO_OPEN_FOR_WRITING + ": " + tmp_file + ". " + TRANSLATION_MESSAGE_ERROR + ": " + IntegerToString(GetLastError()));
        return;
    }
    for (int i = 0; i < count; i++) FileWriteString(fh, lines[i] + "\r\n");
    FileWriteString(fh, key + "\t" + DoubleToString(sets.CommissionPerLot, 8) + "\t" + IntegerToString(sets.CommissionType) + "\r\n");
    FileClose(fh);
    if (!FileMove(tmp_file, 0, QL_COMMISSION_FILE, FILE_REWRITE))
    {
        Print(TRANSLATION_MESSAGE_FAILED_TO_OPEN_FOR_WRITING + ": " + QL_COMMISSION_FILE + ". " + TRANSLATION_MESSAGE_ERROR + ": " + IntegerToString(GetLastError()));
        FileDelete(tmp_file);
    }
}

// Main tab's Commission field: the broker's commission (read-only) or the typed one (editable).
void CPositionSizeCalculator::DisplayCommissionField()
{
    // CommissionDecimals always follows the typed commission: the settings file saves the typed commission with it.
    if (sets.CommissionType == COMMISSION_PERCENT) CommissionDecimals = CountDecimalPlaces(sets.CommissionPerLot);
    else CommissionDecimals = (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS);

    string text, unit;
    if (CommissionFromBroker)
    {
        text = DoubleToString(BrokerCommissionPerLot, (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS));
        unit = AccountInfoString(ACCOUNT_CURRENCY); // The broker's commission is always a per-lot value in the account currency.
    }
    else
    {
        text = DoubleToString(sets.CommissionPerLot, CommissionDecimals);
        if (sets.CommissionType == COMMISSION_PERCENT) unit = "%";
        else unit = AccountInfoString(ACCOUNT_CURRENCY);
    }
    // Only changes are written, so a value being typed in isn't overwritten.
    if (m_EdtCommissionSize.Text() != text) m_EdtCommissionSize.Text(text);
    if (m_BtnCommissionType.Text() != unit) m_BtnCommissionType.Text(unit);
    if (m_EdtCommissionSize.ReadOnly() != CommissionFromBroker)
    {
        m_EdtCommissionSize.ReadOnly(CommissionFromBroker);
        if (CommissionFromBroker) m_EdtCommissionSize.ColorBackground(CONTROLS_EDIT_COLOR_DISABLE);
        else m_EdtCommissionSize.ColorBackground(CONTROLS_EDIT_COLOR_ENABLE);
    }
    ObjectSetString(ChartID(), m_name + "m_EdtCommissionSize", OBJPROP_TOOLTIP, CommissionStatusTooltip());
}
//+------------------------------------------------------------------+
