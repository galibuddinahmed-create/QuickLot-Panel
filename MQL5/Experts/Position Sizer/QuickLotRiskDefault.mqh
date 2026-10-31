//+------------------------------------------------------------------+
//|                                          QuickLotRiskDefault.mqh |
//|        QuickLot Panel - the risk a new chart starts with         |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Removing the panel from a chart deletes that chart's settings, so a new attach would always start from the inputs.
// Instead, the last risk set in the panel (% or cash, and the amount) is kept in this MT5's own MQL5\Files folder, and a
// chart without settings of its own starts with it. Not FILE_COMMON: that folder is shared by all MT5s, and each one
// keeps its own default.

#define QL_RISK_DEFAULT_FILE (SETTINGS_FOLDER + "RiskDefault.txt") // One line: percent or cash, TAB, the amount.
#define QL_RISK_PERCENT "percent"
#define QL_RISK_CASH "cash"

// Called whenever the risk is set in the panel.
void SaveRiskDefault()
{
    if (sets.RiskFromPositionSize) return; // The lots were typed, not a risk.
    string mode = QL_RISK_PERCENT;
    double amount = sets.Risk;
    if (sets.UseMoneyInsteadOfPercentage)
    {
        mode = QL_RISK_CASH;
        amount = sets.MoneyRisk;
    }
    if (amount <= 0) return;

    int fh = FileOpen(QL_RISK_DEFAULT_FILE, FILE_WRITE | FILE_TXT);
    if (fh == INVALID_HANDLE)
    {
        Print(TRANSLATION_MESSAGE_FAILED_TO_OPEN_FOR_WRITING + ": " + QL_RISK_DEFAULT_FILE + ". " + TRANSLATION_MESSAGE_ERROR + ": " + IntegerToString(GetLastError()));
        return;
    }
    FileWriteString(fh, mode + "\t" + DoubleToString(amount, 8) + "\r\n");
    FileClose(fh);
}

// Applies the saved default, if there is a valid one. Called only for a chart without settings of its own.
void LoadRiskDefault()
{
    if (!FileIsExist(QL_RISK_DEFAULT_FILE)) return;
    int fh = FileOpen(QL_RISK_DEFAULT_FILE, FILE_READ | FILE_SHARE_READ | FILE_TXT);
    if (fh == INVALID_HANDLE) return;
    string line = FileReadString(fh);
    FileClose(fh);

    string fields[];
    if (StringSplit(line, '\t', fields) != 2) return;
    double amount = StringToDouble(fields[1]);
    if (amount <= 0) return;
    if (fields[0] == QL_RISK_PERCENT)
    {
        sets.Risk = amount;
        sets.UseMoneyInsteadOfPercentage = false;
    }
    else if ((fields[0] == QL_RISK_CASH) && (!HideMoneyAndPointsValues))
    {
        sets.MoneyRisk = amount;
        sets.UseMoneyInsteadOfPercentage = true;
    }
}
//+------------------------------------------------------------------+
