//+------------------------------------------------------------------+
//|                                          QuickLotRiskDefault.mqh |
//|        QuickLot Panel - the risk a new chart starts with         |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Removing the panel from a chart deletes that chart's settings, so a new attach would always start from the inputs.
// Instead, the last risk set in the panel (% or cash, and the amount) is kept in this MT5's own MQL5\Files folder, and a
// chart without settings of its own starts with it. Not FILE_COMMON: that folder is shared by all MT5s, and each one
// keeps its own default.
// Every change of the risk, and the risk each chart starts with, is written to the Experts tab (since 1.24): on 2026-11-30
// the panel ended up on a 0.50 USD cash risk and nothing showed how it got there.

#define QL_RISK_DEFAULT_FILE (SETTINGS_FOLDER + "RiskDefault.txt") // One line: percent or cash, TAB, the amount.
#define QL_RISK_PERCENT "percent"
#define QL_RISK_CASH "cash"

string QL_LoggedRisk = "";  // The risk last written to the Experts tab, so that only changes are logged.
string QL_RiskSource = "";  // Where the risk at the start came from (OnInit()).

// "0.50%" or "0.50 USD cash (0.005% of the account)".
string QL_RiskText()
{
    if (!sets.UseMoneyInsteadOfPercentage) return DoubleToString(sets.Risk, 2) + "%";
    string text = DoubleToString(sets.MoneyRisk, (int)AccountInfoInteger(ACCOUNT_CURRENCY_DIGITS)) + " " + AccountInfoString(ACCOUNT_CURRENCY) + " cash";
    if (AccSize > 0) text += " (" + DoubleToString(sets.MoneyRisk / AccSize * 100, 3) + "% of the account)";
    return text;
}

// Writes the panel's risk to the Experts tab with how it was set, when it differs from what was logged last.
void QL_LogRisk(const string how)
{
    string now = QL_RiskText();
    if (now == QL_LoggedRisk) return;
    string from = "";
    if (QL_LoggedRisk != "") from = QL_LoggedRisk + " -> ";
    Print(PANEL_NAME + ": risk " + from + now + " (" + how + ").");
    QL_LoggedRisk = now;
}

// Called whenever the risk is set in the panel. how: what set it, for the Experts tab.
void SaveRiskDefault(const string how)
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
        QL_LogRisk(how);
        return;
    }
    FileWriteString(fh, mode + "\t" + DoubleToString(amount, 8) + "\r\n");
    FileClose(fh);
    QL_LogRisk(how + ", saved as this MT5's default for new charts");
}

// Applies the saved default, if there is a valid one. Called only for a chart without settings of its own.
// Returns true if it was applied.
bool LoadRiskDefault()
{
    if (!FileIsExist(QL_RISK_DEFAULT_FILE)) return false;
    int fh = FileOpen(QL_RISK_DEFAULT_FILE, FILE_READ | FILE_SHARE_READ | FILE_TXT);
    if (fh == INVALID_HANDLE) return false;
    string line = FileReadString(fh);
    FileClose(fh);

    string fields[];
    if (StringSplit(line, '\t', fields) != 2) return false;
    double amount = StringToDouble(fields[1]);
    if (amount <= 0) return false;
    if (fields[0] == QL_RISK_PERCENT)
    {
        sets.Risk = amount;
        sets.UseMoneyInsteadOfPercentage = false;
        return true;
    }
    if ((fields[0] == QL_RISK_CASH) && (!HideMoneyAndPointsValues))
    {
        sets.MoneyRisk = amount;
        sets.UseMoneyInsteadOfPercentage = true;
        return true;
    }
    return false;
}
//+------------------------------------------------------------------+
