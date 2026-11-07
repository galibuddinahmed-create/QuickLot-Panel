//+------------------------------------------------------------------+
//|                                              QuickLotFixedRR.mqh |
//|     QuickLot Panel - TP from the SL at a fixed R:R after costs   |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Fixed R:R mode is Position Sizer's "TP locked on SL" (sets.TPLockedOnSL), with the TP multiplier (sets.TPMultiplier) as the R:R.
// QuickLot changes three things about it:
// 1. The TP is placed so that the panel's R:R - after the spread adjustment and the commission - equals the multiplier.
//    Position Sizer only multiplies the bare SL distance.
// 2. The TP line and its labels are hidden: the TP follows the SL and isn't dragged. The line object stays on the chart,
//    because the calculations read the TP from it. QL_TPPeriods() is used wherever Position Sizer shows a TP object.
// 3. The mode and the R:R are kept in this MT5's own MQL5\Files folder, and a chart without settings of its own starts with them
//    (removing the panel from a chart deletes that chart's settings). Not FILE_COMMON: each MT5 keeps its own, like the risk.
// The compact view's strings for this mode are in CompactView.mqh, which is included first.

#define QL_TP_DEFAULT_FILE (SETTINGS_FOLDER + "TPDefault.txt") // One line: fixed or free, TAB, the R:R.
#define QL_TP_FIXED "fixed"
#define QL_TP_FREE "free"

double QL_RiskPerLot = 0; // Loss per 1 lot at the SL: the (spread-adjusted) SL distance plus the commission. Set by CalculateRiskAndPositionSize().

// Timeframes for a TP line or label that Position Sizer is about to show: none while fixed R:R hides them.
int QL_TPPeriods()
{
    if (sets.TPLockedOnSL) return OBJ_NO_PERIODS;
    return OBJ_ALL_PERIODS;
}

void QL_SetTPObjectsVisible(const string postfix, const bool visible)
{
    int line_periods = OBJ_NO_PERIODS, label_periods = OBJ_NO_PERIODS, additional_periods = OBJ_NO_PERIODS;
    if (visible)
    {
        line_periods = OBJ_ALL_PERIODS;
        if (ShowMainLineLabels) label_periods = OBJ_ALL_PERIODS;
        if (ShowAdditionalTPLabel) additional_periods = OBJ_ALL_PERIODS;
    }
    ObjectSetInteger(ChartID(), ObjectPrefix + "TakeProfitLine" + postfix, OBJPROP_TIMEFRAMES, line_periods);
    ObjectSetInteger(ChartID(), ObjectPrefix + "TakeProfitLabel" + postfix, OBJPROP_TIMEFRAMES, label_periods);
    ObjectSetInteger(ChartID(), ObjectPrefix + "TPAdditionalLabel" + postfix, OBJPROP_TIMEFRAMES, additional_periods);
}

// Hides the TP lines and their labels in fixed R:R mode. Otherwise shows them the way Position Sizer does (lines on, TP set).
void ApplyTPObjectsVisibility()
{
    QL_SetTPObjectsVisible("", (!sets.TPLockedOnSL) && (sets.ShowLines) && (sets.TakeProfitLevel > 0));
    for (int i = 1; i < sets.TakeProfitsNumber; i++)
        QL_SetTPObjectsVisible(IntegerToString(i), (!sets.TPLockedOnSL) && (sets.ShowLines) && (sets.TP[i] > 0));
}

// The R:R the panel would show (MainOutputRR in CalculateRiskAndPositionSize()) with the main TP line at level.
// -1 while the position size isn't known.
double QL_PanelRRAt(const double level)
{
    if ((ArraySize(ArrayPositionSize) == 0) || (ArrayPositionSize[0] <= 0) || (OutputPositionSize <= 0) || (OutputRiskMoney <= 0) || (TickSize <= 0)) return -1;
    double r_level = RealTakeProfitLevelFromBase(level);
    double unit_cost_reward = UnitCost_reward * FutureRateAdjustment(r_level);
    double reward = Round((MathAbs((r_level - tEntryLevel) * unit_cost_reward / TickSize) - 2 * CommissionReward) * ArrayPositionSize[0], AccountCurrencyDigits, RoundDown);
    return Round(reward / (OutputRiskMoney / OutputPositionSize * ArrayPositionSize[0]), 2, RoundDown);
}

// The main TP line's level for the fixed R:R (sets.TPMultiplier), after the spread adjustment and the commission.
// Returns false if it can't be calculated yet - ProcessTPChange() then uses Position Sizer's formula.
bool FixedRRTakeProfitLevel(double &level)
{
    double target = sets.TPMultiplier;
    if ((target <= 0) || (QL_RiskPerLot <= 0) || (UnitCost_reward <= 0) || (TickSize <= 0)) return false;
    double side; // The TP's side of the entry: above for buys.
    if (tStopLossLevel < tEntryLevel) side = 1;
    else if (tStopLossLevel > tEntryLevel) side = -1;
    else return false;

    // The panel's R:R = (TP profit - commission) / (SL loss + commission), per lot. So the TP has to make this much per lot:
    double profit_needed = target * QL_RiskPerLot + 2 * CommissionReward;
    double distance = 0; // From the entry to the order's TP.
    double rate_adjustment = 1;
    for (int i = 0; i < 3; i++) // FutureRateAdjustment() depends on the TP price when the account currency is the symbol's base currency.
    {
        distance = profit_needed * TickSize / (UnitCost_reward * rate_adjustment);
        double adjustment = FutureRateAdjustment(tEntryLevel + side * distance);
        if (adjustment <= 0) break;
        rate_adjustment = adjustment;
    }
    if (sets.SpreadAdjustmentTP) distance += CurrentSpread(); // The line goes this much farther; RealTakeProfitLevelFromBase() takes the spread off again.
    distance = MathCeil(distance / TickSize - 0.0000001) * TickSize;
    level = NormalizeDouble(tEntryLevel + side * distance, _Digits);

    // Fine-tune by whole ticks against the panel's own rounding: the closest TP at which the panel shows the target (2.00, not 1.99).
    double rr = QL_PanelRRAt(level);
    if (rr < 0) return true; // The position size isn't known yet - the estimate above is used.
    for (int k = 0; (k < 20) && (rr < target - 0.0000001); k++)
    {
        level = NormalizeDouble(level + side * TickSize, _Digits);
        rr = QL_PanelRRAt(level);
    }
    for (int k = 0; k < 20; k++)
    {
        double closer = NormalizeDouble(level - side * TickSize, _Digits);
        if ((closer - tEntryLevel) * side <= 0) break;
        if (QL_PanelRRAt(closer) < target - 0.0000001) break;
        level = closer;
    }
    return true;
}

// Called whenever the mode or the R:R is changed in the panel.
void SaveTPDefault()
{
    if (sets.TPMultiplier <= 0) return;
    string mode = QL_TP_FREE;
    if (sets.TPLockedOnSL) mode = QL_TP_FIXED;

    int fh = FileOpen(QL_TP_DEFAULT_FILE, FILE_WRITE | FILE_TXT);
    if (fh == INVALID_HANDLE)
    {
        Print(TRANSLATION_MESSAGE_FAILED_TO_OPEN_FOR_WRITING + ": " + QL_TP_DEFAULT_FILE + ". " + TRANSLATION_MESSAGE_ERROR + ": " + IntegerToString(GetLastError()));
        return;
    }
    FileWriteString(fh, mode + "\t" + DoubleToString(sets.TPMultiplier, 8) + "\r\n");
    FileClose(fh);
}

// Applies the saved mode and R:R, if there are valid ones. Called only for a chart without settings of its own.
void LoadTPDefault()
{
    if (!FileIsExist(QL_TP_DEFAULT_FILE)) return;
    int fh = FileOpen(QL_TP_DEFAULT_FILE, FILE_READ | FILE_SHARE_READ | FILE_TXT);
    if (fh == INVALID_HANDLE) return;
    string line = FileReadString(fh);
    FileClose(fh);

    string fields[];
    if (StringSplit(line, '\t', fields) != 2) return;
    double rr = StringToDouble(fields[1]);
    if (rr <= 0) return;
    if (fields[0] == QL_TP_FIXED) sets.TPLockedOnSL = true;
    else if (fields[0] == QL_TP_FREE) sets.TPLockedOnSL = false;
    else return;
    sets.TPMultiplier = NormalizeDouble(rr, 8);
}
//+------------------------------------------------------------------+
