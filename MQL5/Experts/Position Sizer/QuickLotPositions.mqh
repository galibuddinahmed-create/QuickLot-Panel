//+------------------------------------------------------------------+
//|                                            QuickLotPositions.mqh |
//|           QuickLot Panel - open trades and their R:R             |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// The compact view lists the open positions of the trading symbol with their R:R from the entry price, measured like
// the panel's own R:R: (TP profit - commission) / (SL loss + commission), with the commission per lot from
// CalculateCommission() charged on opening and on closing. Set TP moves a position's take-profit so that its R:R
// equals the target typed next to it. The stop-loss is never changed.

#ifndef TRANSLATION_QL_POSITION_NO_SL
#define TRANSLATION_QL_POSITION_NO_SL "no SL"
#endif
#ifndef TRANSLATION_QL_POSITION_NO_TP
#define TRANSLATION_QL_POSITION_NO_TP "no TP"
#endif
#ifndef TRANSLATION_QL_POSITION_RISK_FREE
#define TRANSLATION_QL_POSITION_RISK_FREE "SL in profit"
#endif
#ifndef TRANSLATION_QL_POSITIONS_OF
#define TRANSLATION_QL_POSITIONS_OF "of"
#endif
#ifndef TRANSLATION_QL_MESSAGE_BAD_TARGET
#define TRANSLATION_QL_MESSAGE_BAD_TARGET "type a target R:R above 0 next to Set TP first."
#endif
#ifndef TRANSLATION_QL_MESSAGE_POSITION_GONE
#define TRANSLATION_QL_MESSAGE_POSITION_GONE "is no longer open."
#endif
#ifndef TRANSLATION_QL_MESSAGE_CANT_PRICE
#define TRANSLATION_QL_MESSAGE_CANT_PRICE "can't be priced right now (no quote). Try again in a moment."
#endif
#ifndef TRANSLATION_QL_MESSAGE_NO_SL
#define TRANSLATION_QL_MESSAGE_NO_SL "has no stop-loss, so it has no R:R. Set a stop-loss first."
#endif
#ifndef TRANSLATION_QL_MESSAGE_RISK_FREE
#define TRANSLATION_QL_MESSAGE_RISK_FREE "has its stop-loss at or past the entry, so there is no risk to measure an R:R against."
#endif
#ifndef TRANSLATION_QL_MESSAGE_TP_PASSED
#define TRANSLATION_QL_MESSAGE_TP_PASSED "price is already past it (or too close), so the broker would reject it. The TP was not changed."
#endif
#ifndef TRANSLATION_QL_MESSAGE_MOVE_TP
#define TRANSLATION_QL_MESSAGE_MOVE_TP "Move the take-profit?"
#endif
#ifndef TRANSLATION_QL_MESSAGE_TP_FAILED
#define TRANSLATION_QL_MESSAGE_TP_FAILED "the broker did not move the take-profit"
#endif
#ifndef TRANSLATION_QL_MESSAGE_TP_MOVED
#define TRANSLATION_QL_MESSAGE_TP_MOVED "take-profit moved to"
#endif

struct QLPosition
{
    ulong  ticket;
    bool   buy;
    string symbol;
    double volume;
    double open;
    double sl;     // 0 = none.
    double tp;     // 0 = none.
    double risk;   // Money lost at the SL, commission included. Only meaningful with an SL before the entry.
    double reward; // Money made at the TP, commission deducted. 0 without a TP.
};

// Reads an open position and prices its SL and TP in the account currency. commission / commission_reward are the
// one-way per-lot commissions for the losing and the winning outcome (CalculateCommission() and CommissionReward).
bool QL_ReadPosition(const ulong ticket, const double commission, const double commission_reward, QLPosition &p)
{
    if (!PositionSelectByTicket(ticket)) return false;
    p.ticket = ticket;
    p.buy = (PositionGetInteger(POSITION_TYPE) == POSITION_TYPE_BUY);
    p.symbol = PositionGetString(POSITION_SYMBOL);
    p.volume = PositionGetDouble(POSITION_VOLUME);
    p.open = PositionGetDouble(POSITION_PRICE_OPEN);
    p.sl = PositionGetDouble(POSITION_SL);
    p.tp = PositionGetDouble(POSITION_TP);
    p.risk = 0;
    p.reward = 0;

    ENUM_ORDER_TYPE type = ORDER_TYPE_SELL;
    if (p.buy) type = ORDER_TYPE_BUY;
    if (p.sl > 0)
    {
        double loss = 0;
        if (!OrderCalcProfit(type, p.symbol, p.volume, p.open, p.sl, loss)) return false;
        p.risk = -loss + 2 * commission * p.volume;
    }
    if (p.tp > 0)
    {
        double profit = 0;
        if (!OrderCalcProfit(type, p.symbol, p.volume, p.open, p.tp, profit)) return false;
        p.reward = profit - 2 * commission_reward * p.volume;
    }
    return true;
}

// The stop-loss is at or past the entry: the trade can't lose (before commission).
bool QL_IsRiskFree(const QLPosition &p)
{
    if (p.sl <= 0) return false;
    if (p.buy) return (p.sl >= p.open);
    return (p.sl <= p.open);
}

// Rounded down to 2 decimals like the panel's R:R. The small epsilon keeps 2.0 from showing as 1.99.
double QL_RR(const QLPosition &p)
{
    return MathFloor(p.reward / p.risk * 100 + 0.000001) / 100;
}

string QL_PositionTooltip(const QLPosition &p, const double commission)
{
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    string side = "Sell";
    if (p.buy) side = "Buy";
    string tip = "#" + (string)p.ticket + " " + side + " " + DoubleToString(p.volume, LotStep_digits) + " " + p.symbol + " at " + DoubleToString(p.open, digits);
    if (p.sl > 0) tip += " | SL " + DoubleToString(p.sl, digits) + " (" + DoubleToString(-p.risk, AccountCurrencyDigits) + " " + AccountCurrency + ")";
    else tip += " | no SL";
    if (p.tp > 0) tip += " | TP " + DoubleToString(p.tp, digits) + " (" + DoubleToString(p.reward, AccountCurrencyDigits) + " " + AccountCurrency + ")";
    else tip += " | no TP";
    tip += " | " + DoubleToString(2 * commission * p.volume, AccountCurrencyDigits) + " " + AccountCurrency + " commission included";
    return tip;
}

// Hides the rows (and the caption) that have no trade to show. ShowCompact() shows everything first.
void CPositionSizeCalculator::ShowCompactPositions()
{
    if (m_CmpPosCount == 0)
    {
        m_CmpLblPosCaption.Hide();
        m_CmpLblPosTarget.Hide();
    }
    for (int i = m_CmpPosCount; i < QL_POSITION_ROWS; i++)
    {
        m_CmpLblPos[i].Hide();
        m_CmpLblPosRR[i].Hide();
        m_CmpEdtPosRR[i].Hide();
        m_CmpBtnPosTP[i].Hide();
    }
}

// Places the caption and the rows in use below y. Returns the new bottom.
int CPositionSizeCalculator::LayoutCompactPositions(int y)
{
    if (m_CmpPosCount == 0) return y;
    int row_height = CMP_S(18), gap = CMP_S(3), label_offset = CMP_S(3);

    y += gap + CMP_S(6); // Space between the order card and the open trades.
    m_CmpLblPosCaption.Move(m_CmpLblPosCaption.Left(), y + label_offset);
    m_CmpLblPosTarget.Move(m_CmpLblPosTarget.Left(), y + label_offset + CMP_S(1)); // Smaller font.
    y += row_height;
    for (int i = 0; i < m_CmpPosCount; i++)
    {
        y += gap;
        m_CmpLblPos[i].Move(m_CmpLblPos[i].Left(), y + label_offset);
        m_CmpLblPosRR[i].Move(m_CmpLblPosRR[i].Left(), y + label_offset);
        m_CmpEdtPosRR[i].Move(m_CmpEdtPosRR[i].Left(), y);
        m_CmpBtnPosTP[i].Move(m_CmpBtnPosTP[i].Left(), y);
        y += row_height;
    }
    return y;
}

// Fills the rows with the symbol's open positions. Resizes the panel when their number changes.
void CPositionSizeCalculator::DisplayCompactPositions()
{
    ulong tickets[QL_POSITION_ROWS];
    int count = 0, total = 0;
    for (int i = 0; i < PositionsTotal(); i++)
    {
        ulong ticket = PositionGetTicket(i);
        if ((ticket == 0) || (PositionGetString(POSITION_SYMBOL) != SymbolForTrading)) continue;
        total++;
        if (count < QL_POSITION_ROWS)
        {
            tickets[count] = ticket;
            count++;
        }
    }
    if (count != m_CmpPosCount)
    {
        m_CmpPosCount = count;
        if (!m_minimized)
        {
            ShowCompact();
            MoveAndResize();
        }
    }
    if (count == 0) return;

    string caption = TRANSLATION_QL_POSITIONS_CAPTION;
    if (total > count) caption += " (" + IntegerToString(count) + " " + TRANSLATION_QL_POSITIONS_OF + " " + IntegerToString(total) + ")";
    m_CmpLblPosCaption.Text(caption);

    double commission = CalculateCommission(); // One way per lot, losing outcome. Also refreshes CommissionReward.
    double commission_reward = CommissionReward;
    for (int i = 0; i < count; i++)
    {
        if (m_CmpPosTicket[i] != tickets[i]) // Another trade in this row: its target starts at the TP multiplier.
        {
            m_CmpPosTicket[i] = tickets[i];
            m_CmpEdtPosRR[i].Text(DoubleToString(sets.TPMultiplier, 2));
        }
        QLPosition p;
        if (!QL_ReadPosition(tickets[i], commission, commission_reward, p))
        {
            CompactSetInfo(m_CmpLblPosRR[i], "?", m_CmpPalette.muted);
            continue;
        }

        string arrow = "\x25BC ";
        color side_color = m_CmpPalette.sell;
        if (p.buy)
        {
            arrow = "\x25B2 ";
            side_color = m_CmpPalette.buy;
        }
        CompactSetInfo(m_CmpLblPos[i], arrow + FormatDouble(DoubleToString(p.volume, LotStep_digits), LotStep_digits), side_color);

        string rr_text;
        color rr_color = m_CmpPalette.text;
        if (p.sl <= 0)
        {
            rr_text = TRANSLATION_QL_POSITION_NO_SL;
            rr_color = m_CmpPalette.warning;
        }
        else if (QL_IsRiskFree(p))
        {
            rr_text = TRANSLATION_QL_POSITION_RISK_FREE;
            rr_color = m_CmpPalette.buy;
        }
        else if (p.tp <= 0)
        {
            rr_text = TRANSLATION_QL_POSITION_NO_TP;
            rr_color = m_CmpPalette.muted;
        }
        else rr_text = TRANSLATION_COMPACT_LABEL_RR + " " + DoubleToString(QL_RR(p), 2);
        CompactSetInfo(m_CmpLblPosRR[i], rr_text, rr_color);

        string tip = QL_PositionTooltip(p, commission);
        ObjectSetString(ChartID(), m_name + "m_CmpLblPos" + IntegerToString(i), OBJPROP_TOOLTIP, tip);
        ObjectSetString(ChartID(), m_name + "m_CmpLblPosRR" + IntegerToString(i), OBJPROP_TOOLTIP, tip);
    }
}

// Set TP: moves the row's position take-profit so that its R:R equals the target. Asks first if the Trading tab's
// "Ask for confirmation" is on. The stop-loss stays as it is.
void CPositionSizeCalculator::SetPositionTPForRR(const int row)
{
    if ((row < 0) || (row >= m_CmpPosCount)) return;
    ulong ticket = m_CmpPosTicket[row];
    string trade = PANEL_NAME + ": #" + (string)ticket + " ";

    string s = m_CmpEdtPosRR[row].Text();
    StringReplace(s, ",", ".");
    double target = StringToDouble(s);
    if (target <= 0)
    {
        Alert(PANEL_NAME + ": " + TRANSLATION_QL_MESSAGE_BAD_TARGET);
        return;
    }

    double commission = CalculateCommission();
    double commission_reward = CommissionReward;
    QLPosition p;
    if (!PositionSelectByTicket(ticket))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_POSITION_GONE);
        return;
    }
    if (!QL_ReadPosition(ticket, commission, commission_reward, p))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_CANT_PRICE);
        return;
    }
    if (p.sl <= 0)
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_NO_SL);
        return;
    }
    if (QL_IsRiskFree(p))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_RISK_FREE);
        return;
    }

    // Profit per price unit in the TP direction, measured over the SL distance. Profit is linear in the price distance.
    ENUM_ORDER_TYPE type = ORDER_TYPE_SELL;
    if (p.buy) type = ORDER_TYPE_BUY;
    double sl_distance = MathAbs(p.open - p.sl);
    double test_price = p.open - sl_distance;
    if (p.buy) test_price = p.open + sl_distance;
    double test_profit = 0;
    double bid = SymbolInfoDouble(p.symbol, SYMBOL_BID), ask = SymbolInfoDouble(p.symbol, SYMBOL_ASK);
    if ((!OrderCalcProfit(type, p.symbol, p.volume, p.open, test_price, test_profit)) || (test_profit <= 0) || (bid <= 0) || (ask <= 0))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_CANT_PRICE);
        return;
    }

    // R:R = (TP profit - commission) / risk, so the TP profit has to be target x risk + commission.
    double wanted_profit = target * p.risk + 2 * commission_reward * p.volume;
    double tick = SymbolInfoDouble(p.symbol, SYMBOL_TRADE_TICK_SIZE);
    if (tick <= 0) tick = SymbolInfoDouble(p.symbol, SYMBOL_POINT);
    double tp_distance = MathCeil(wanted_profit / test_profit * sl_distance / tick - 0.0000001) * tick; // Away from the entry, so the R:R isn't below the target.
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    double new_tp = NormalizeDouble(p.open - tp_distance, digits);
    if (p.buy) new_tp = NormalizeDouble(p.open + tp_distance, digits);

    // A buy closes at the bid, so its TP must be above the bid by the broker's stops level; a sell's below the ask.
    double min_gap = (double)SymbolInfoInteger(p.symbol, SYMBOL_TRADE_STOPS_LEVEL) * SymbolInfoDouble(p.symbol, SYMBOL_POINT);
    if (((p.buy) && (new_tp <= bid + min_gap)) || ((!p.buy) && (new_tp >= ask - min_gap)))
    {
        Alert(trade + "TP for R:R " + DoubleToString(target, 2) + " would be " + DoubleToString(new_tp, digits) + ", but " + TRANSLATION_QL_MESSAGE_TP_PASSED);
        return;
    }

    QLPosition after = p;
    after.tp = new_tp;
    double new_profit = 0;
    if (OrderCalcProfit(type, p.symbol, p.volume, p.open, new_tp, new_profit)) after.reward = new_profit - 2 * commission_reward * p.volume;
    string old_tp = "none";
    if (p.tp > 0) old_tp = DoubleToString(p.tp, digits) + " (R:R " + DoubleToString(QL_RR(p), 2) + ")";
    string change = "TP " + old_tp + " -> " + DoubleToString(new_tp, digits) + " (R:R " + DoubleToString(QL_RR(after), 2) + ")";

    if ((sets.AskForConfirmation) && (!MQLInfoInteger(MQL_TESTER)))
    {
        string side = "Sell";
        if (p.buy) side = "Buy";
        string message = side + " " + DoubleToString(p.volume, LotStep_digits) + " " + p.symbol + " #" + (string)ticket + "\n\n" + change + "\nSL " + DoubleToString(p.sl, digits) + " (unchanged)\n\n" + TRANSLATION_QL_MESSAGE_MOVE_TP;
        if (MessageBox(message, PANEL_NAME, MB_YESNO | MB_ICONQUESTION) != IDYES) return;
    }

    if ((!Trade.PositionModify(ticket, p.sl, new_tp)) || (Trade.ResultRetcode() != TRADE_RETCODE_DONE))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_TP_FAILED + ": " + Trade.ResultRetcodeDescription() + " (" + IntegerToString(Trade.ResultRetcode()) + ").");
        return;
    }
    Print(trade + TRANSLATION_QL_MESSAGE_TP_MOVED + " " + DoubleToString(new_tp, digits) + ". " + change + ".");
    DisplayCompactPositions();
    ChartRedraw();
}
//+------------------------------------------------------------------+
