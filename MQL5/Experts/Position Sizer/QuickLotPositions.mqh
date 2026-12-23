//+------------------------------------------------------------------+
//|                                            QuickLotPositions.mqh |
//|           QuickLot Panel - open trades and their R:R             |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// The compact view lists the open positions of the trading symbol with their R:R from the entry price, measured like
// the panel's own R:R: (TP profit - commission) / (SL loss + commission), with the commission per lot from
// CalculateCommission() charged on opening and on closing. Set TP moves a position's take-profit so that its R:R
// equals the target typed next to it.
// Each of those positions also gets its own TP line on the chart (dashed; dotted at the target R:R when the trade has no
// TP yet). Its label shows the R:R live while the line is dragged, and releasing it moves the trade's TP there.
// The panel's own entry / SL / TP lines stay for the next trade. Stop-losses are never changed.
// In fixed R:R mode, a new market order's TP is set this way right after the fill (QL_FixedRRTPAfterFill(), QuickLotTrading.mqh).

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
#ifndef TRANSLATION_QL_LINE_RELEASE
#define TRANSLATION_QL_LINE_RELEASE "release to move TP"
#endif
#ifndef TRANSLATION_QL_LINE_NO_TP
#define TRANSLATION_QL_LINE_NO_TP "no TP - drag to set"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_LINE
#define TRANSLATION_QL_TOOLTIP_LINE "This open trade's take-profit. Drag the line and release it to move the TP there (the panel asks first if Ask for confirmation is on). The solid green line is for the next trade."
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

#define QL_POS_LINE "PosTPLine" // ObjectPrefix + QL_POS_LINE + ticket: an open trade's TP line.
#define QL_POS_TEXT "PosTPText" // ObjectPrefix + QL_POS_TEXT + ticket: its label.

bool QL_MouseLeftDown = false; // Set from CHARTEVENT_MOUSE_MOVE. While it's down, the TP lines aren't put back, so a drag isn't undone.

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

    if (p.sl > 0)
    {
        double loss = 0;
        if (!OrderCalcProfit(QL_OrderType(p), p.symbol, p.volume, p.open, p.sl, loss)) return false;
        p.risk = -loss + 2 * commission * p.volume;
    }
    if (p.tp > 0)
    {
        double profit = 0;
        if (!OrderCalcProfit(QL_OrderType(p), p.symbol, p.volume, p.open, p.tp, profit)) return false;
        p.reward = profit - 2 * commission_reward * p.volume;
    }
    return true;
}

ENUM_ORDER_TYPE QL_OrderType(const QLPosition &p)
{
    if (p.buy) return ORDER_TYPE_BUY;
    return ORDER_TYPE_SELL;
}

// The stop-loss is at or past the entry: the trade can't lose (before commission).
bool QL_IsRiskFree(const QLPosition &p)
{
    if (p.sl <= 0) return false;
    if (p.buy) return (p.sl >= p.open);
    return (p.sl <= p.open);
}

// An R:R can be measured: there is an SL before the entry.
bool QL_HasRisk(const QLPosition &p)
{
    return ((p.sl > 0) && (!QL_IsRiskFree(p)) && (p.risk > 0));
}

// Rounded down to 2 decimals like the panel's R:R. The small epsilon keeps 2.0 from showing as 1.99.
double QL_RoundRR(const double rr)
{
    return MathFloor(rr * 100 + 0.000001) / 100;
}

double QL_RR(const QLPosition &p)
{
    return QL_RoundRR(p.reward / p.risk);
}

// The R:R the position would have with its TP at price.
bool QL_RRAtPrice(const QLPosition &p, const double price, const double commission_reward, double &rr)
{
    if (!QL_HasRisk(p)) return false;
    double profit = 0;
    if (!OrderCalcProfit(QL_OrderType(p), p.symbol, p.volume, p.open, price, profit)) return false;
    rr = QL_RoundRR((profit - 2 * commission_reward * p.volume) / p.risk);
    return true;
}

// The TP price that gives the position an R:R of target, rounded one tick away from the entry so the R:R isn't below it.
bool QL_TPForRR(const QLPosition &p, const double target, const double commission_reward, double &tp)
{
    if (!QL_HasRisk(p)) return false;
    // Initial estimate from a test probe in the TP direction; then refined with OrderCalcProfit() so pairs where
    // account currency == base currency (non-linear profit conversion) still land on the exact target R:R.
    double sl_distance = MathAbs(p.open - p.sl);
    if ((!p.buy) && (p.open - sl_distance <= 0)) sl_distance = p.open * 0.5;
    if (sl_distance <= 0) return false;
    double side = p.buy ? 1.0 : -1.0;
    double test_price = p.open + side * sl_distance;
    double test_profit = 0;
    if ((!OrderCalcProfit(QL_OrderType(p), p.symbol, p.volume, p.open, test_price, test_profit)) || (test_profit <= 0)) return false;

    // R:R = (TP profit - commission) / risk, so the TP profit has to be target x risk + commission.
    double wanted_profit = target * p.risk + 2 * commission_reward * p.volume;
    double tick = QL_TickSize(p.symbol);
    if (tick <= 0) return false;
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    double tp_distance = wanted_profit / test_profit * sl_distance;

    // Refine for non-linear FX conversion (e.g. USD account on USDJPY).
    for (int iter = 0; iter < 3; iter++)
    {
        double candidate = p.open + side * tp_distance;
        if (candidate <= 0) break;
        double actual_profit = 0;
        if ((!OrderCalcProfit(QL_OrderType(p), p.symbol, p.volume, p.open, candidate, actual_profit)) || (actual_profit <= 0)) break;
        double adjusted_distance = tp_distance * (wanted_profit / actual_profit);
        if (MathAbs(adjusted_distance - tp_distance) < tick / 2)
        {
            tp_distance = adjusted_distance;
            break;
        }
        tp_distance = adjusted_distance;
    }

    tp_distance = MathCeil(tp_distance / tick - 0.0000001) * tick;
    tp = NormalizeDouble(p.open + side * tp_distance, digits);
    if (tp <= 0) return false;

    // Fine-tune by whole ticks against QL_RRAtPrice() so the displayed R:R matches target at the closest tick.
    double rr = 0;
    if (!QL_RRAtPrice(p, tp, commission_reward, rr)) return true;
    for (int k = 0; (k < 200) && (rr < target - 0.0000001); k++)
    {
        double next = NormalizeDouble(tp + side * tick, digits);
        if (next <= 0) break;
        tp = next;
        if (!QL_RRAtPrice(p, tp, commission_reward, rr)) break;
    }
    for (int k = 0; k < 200; k++)
    {
        double closer = NormalizeDouble(tp - side * tick, digits);
        if ((closer <= 0) || ((closer - p.open) * side <= 0)) break;
        double closer_rr = 0;
        if ((!QL_RRAtPrice(p, closer, commission_reward, closer_rr)) || (closer_rr < target - 0.0000001)) break;
        tp = closer;
    }
    return true;
}

double QL_TickSize(const string symbol)
{
    double tick = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
    if (tick <= 0) tick = SymbolInfoDouble(symbol, SYMBOL_POINT);
    return tick;
}

string QL_Lots(const QLPosition &p)
{
    string side = "Sell ";
    if (p.buy) side = "Buy ";
    return side + DoubleToString(p.volume, LotStep_digits);
}

string QL_PositionTooltip(const QLPosition &p, const double commission)
{
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    string tip = "#" + (string)p.ticket + " " + QL_Lots(p) + " " + p.symbol + " at " + DoubleToString(p.open, digits);
    if (p.sl > 0) tip += " | SL " + DoubleToString(p.sl, digits) + " (" + DoubleToString(-p.risk, AccountCurrencyDigits) + " " + AccountCurrency + ")";
    else tip += " | no SL";
    if (p.tp > 0) tip += " | TP " + DoubleToString(p.tp, digits) + " (" + DoubleToString(p.reward, AccountCurrencyDigits) + " " + AccountCurrency + ")";
    else tip += " | no TP";
    tip += " | " + DoubleToString(2 * commission * p.volume, AccountCurrencyDigits) + " " + AccountCurrency + " commission included";
    return tip;
}

// Asks (if confirm and the Trading tab's "Ask for confirmation" are on) and moves the position's TP to new_tp. The SL stays.
// Returns true if the broker moved it.
bool QL_ApplyPositionTP(const QLPosition &p, const double new_tp, const double commission_reward, const bool confirm = true)
{
    string trade = PANEL_NAME + ": #" + (string)p.ticket + " ";
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    double bid = SymbolInfoDouble(p.symbol, SYMBOL_BID), ask = SymbolInfoDouble(p.symbol, SYMBOL_ASK);
    if ((bid <= 0) || (ask <= 0))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_CANT_PRICE);
        return false;
    }
    // A buy closes at the bid, so its TP must be above the bid by the broker's stops level; a sell's below the ask.
    double min_gap = (double)SymbolInfoInteger(p.symbol, SYMBOL_TRADE_STOPS_LEVEL) * SymbolInfoDouble(p.symbol, SYMBOL_POINT);
    if (((p.buy) && (new_tp <= bid + min_gap)) || ((!p.buy) && (new_tp >= ask - min_gap)))
    {
        Alert(trade + "a TP at " + DoubleToString(new_tp, digits) + " won't work: " + TRANSLATION_QL_MESSAGE_TP_PASSED);
        return false;
    }

    string old_tp = "none";
    if (p.tp > 0)
    {
        old_tp = DoubleToString(p.tp, digits);
        if (QL_HasRisk(p)) old_tp += " (R:R " + DoubleToString(QL_RR(p), 2) + ")";
    }
    string change = "TP " + old_tp + " -> " + DoubleToString(new_tp, digits);
    double rr = 0;
    if (QL_RRAtPrice(p, new_tp, commission_reward, rr)) change += " (R:R " + DoubleToString(rr, 2) + ")";

    if ((confirm) && (sets.AskForConfirmation) && (!MQLInfoInteger(MQL_TESTER)))
    {
        string sl = "none";
        if (p.sl > 0) sl = DoubleToString(p.sl, digits);
        string message = QL_Lots(p) + " " + p.symbol + " #" + (string)p.ticket + "\n\n" + change + "\nSL " + sl + " (unchanged)\n\n" + TRANSLATION_QL_MESSAGE_MOVE_TP;
        if (MessageBox(message, PANEL_NAME, MB_YESNO | MB_ICONQUESTION) != IDYES) return false;
    }

    if ((!Trade.PositionModify(p.ticket, p.sl, new_tp)) || (Trade.ResultRetcode() != TRADE_RETCODE_DONE))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_TP_FAILED + ": " + Trade.ResultRetcodeDescription() + " (" + IntegerToString(Trade.ResultRetcode()) + ").");
        return false;
    }
    Print(trade + TRANSLATION_QL_MESSAGE_TP_MOVED + " " + DoubleToString(new_tp, digits) + ". " + change + ".");
    return true;
}

// The symbol's open positions, in the terminal's order, at most QL_POSITION_ROWS. Returns how many there are in total.
int QL_SymbolPositions(ulong &tickets[], int &count)
{
    int total = 0;
    count = 0;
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
    return total;
}

// Hides the rows (and the caption / card) that have no trade to show. ShowCompact() shows everything first.
void CPositionSizeCalculator::ShowCompactPositions()
{
    if (m_CmpPosCount == 0)
    {
        m_CmpPosCard.Hide();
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

// Places the bordered open-trades card, caption, and rows in use below y. Returns the new bottom.
int CPositionSizeCalculator::LayoutCompactPositions(int y)
{
    if (m_CmpPosCount == 0) return y;
    int row_height = CMP_S(18), gap = CMP_S(3), label_offset = CMP_S(3);
    int cap_height = CMP_S(14), card_pad = CMP_S(4);

    y += CMP_S(6); // Space between the utility bar and the open-trades card.
    int card_top = y;
    y += card_pad;
    m_CmpLblPosCaption.Move(m_CmpLblPosCaption.Left(), y + CMP_S(1));
    m_CmpLblPosTarget.Move(m_CmpLblPosTarget.Left(), y + CMP_S(1));
    y += cap_height;
    for (int i = 0; i < m_CmpPosCount; i++)
    {
        y += gap;
        m_CmpLblPos[i].Move(m_CmpLblPos[i].Left(), y + label_offset);
        m_CmpLblPosRR[i].Move(m_CmpLblPosRR[i].Left(), y + label_offset);
        m_CmpEdtPosRR[i].Move(m_CmpEdtPosRR[i].Left(), y);
        m_CmpBtnPosTP[i].Move(m_CmpBtnPosTP[i].Left(), y);
        y += row_height;
    }
    y += card_pad;
    m_CmpPosCard.Move(m_CmpPosCard.Left(), card_top);
    m_CmpPosCard.Height(y - card_top);
    return y;
}

// Fills the rows with the symbol's open positions. Resizes the panel when their number changes.
void CPositionSizeCalculator::DisplayCompactPositions()
{
    ulong tickets[QL_POSITION_ROWS];
    int count = 0;
    int total = QL_SymbolPositions(tickets, count);
    if (count != m_CmpPosCount)
    {
        m_CmpPosCount = count;
        if (!m_minimized)
        {
            ShowCompact();
            MoveAndResize();
        }
    }
    if (count == 0)
    {
        ArrayInitialize(m_CmpPosTicket, 0);
        return;
    }

    string caption = TRANSLATION_QL_POSITIONS_CAPTION;
    if (total > count) caption += " (" + IntegerToString(count) + " " + TRANSLATION_QL_POSITIONS_OF + " " + IntegerToString(total) + ")";
    m_CmpLblPosCaption.Text(caption);

    // Remember previous ticket -> typed target R:R so a trade shifting up when another closes keeps its own target.
    ulong prev_tickets[QL_POSITION_ROWS];
    string prev_targets[QL_POSITION_ROWS];
    for (int i = 0; i < QL_POSITION_ROWS; i++)
    {
        prev_tickets[i] = m_CmpPosTicket[i];
        prev_targets[i] = m_CmpEdtPosRR[i].Text();
    }

    double commission = CalculateCommission(); // One way per lot, losing outcome. Also refreshes CommissionReward.
    double commission_reward = CommissionReward;
    for (int i = 0; i < count; i++)
    {
        if (m_CmpPosTicket[i] != tickets[i]) // Another trade in this row: keep its typed target if it moved from another row.
        {
            string target_text = DoubleToString(sets.TPMultiplier, 2);
            for (int p_idx = 0; p_idx < QL_POSITION_ROWS; p_idx++)
            {
                if ((prev_tickets[p_idx] == tickets[i]) && (prev_targets[p_idx] != ""))
                {
                    target_text = prev_targets[p_idx];
                    break;
                }
            }
            m_CmpPosTicket[i] = tickets[i];
            m_CmpEdtPosRR[i].Text(target_text);
        }
        QLPosition p;
        if (!QL_ReadPosition(tickets[i], commission, commission_reward, p))
        {
            CompactSetInfo(m_CmpLblPos[i], "", m_CmpPalette.muted);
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

// The target R:R for a trade: what is typed in its row, or the TP multiplier.
double CPositionSizeCalculator::PositionTarget(const ulong ticket)
{
    for (int i = 0; i < m_CmpPosCount; i++)
    {
        if (m_CmpPosTicket[i] != ticket) continue;
        string s = m_CmpEdtPosRR[i].Text();
        StringReplace(s, ",", ".");
        double target = StringToDouble(s);
        if (target > 0) return target;
    }
    return sets.TPMultiplier;
}

// Set TP: moves the row's position take-profit so that its R:R equals the target.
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
    double new_tp = 0;
    if (!QL_TPForRR(p, target, commission_reward, new_tp))
    {
        Alert(trade + TRANSLATION_QL_MESSAGE_CANT_PRICE);
        return;
    }
    if (MathAbs(new_tp - p.tp) < QL_TickSize(p.symbol) / 2) return; // Already at the target R:R.
    QL_ApplyPositionTP(p, new_tp, commission_reward);
    UpdatePositionLines();
    DisplayCompactPositions();
    ChartRedraw();
}

// Draws, moves and removes the open trades' TP lines. Called on every refresh.
void CPositionSizeCalculator::UpdatePositionLines()
{
    ulong tickets[QL_POSITION_ROWS];
    int count = 0;
    if ((sets.ShowLines) && (SymbolForTrading == _Symbol)) QL_SymbolPositions(tickets, count); // A chart of another symbol can't show the trade's prices.

    // Lines of trades that are no longer listed.
    string line_prefix = ObjectPrefix + QL_POS_LINE;
    for (int i = ObjectsTotal(ChartID(), 0, OBJ_HLINE) - 1; i >= 0; i--)
    {
        string name = ObjectName(ChartID(), i, 0, OBJ_HLINE);
        if (StringFind(name, line_prefix) != 0) continue;
        string ticket = StringSubstr(name, StringLen(line_prefix));
        bool listed = false;
        for (int j = 0; j < count; j++)
        {
            if ((string)tickets[j] == ticket) listed = true;
        }
        if (listed) continue;
        ObjectDelete(ChartID(), name);
        ObjectDelete(ChartID(), ObjectPrefix + QL_POS_TEXT + ticket);
    }
    // Also remove any orphaned TP labels (e.g. after symbol change deleted only OBJ_HLINE, or manual line deletion).
    string text_prefix = ObjectPrefix + QL_POS_TEXT;
    for (int i = ObjectsTotal(ChartID(), 0, OBJ_LABEL) - 1; i >= 0; i--)
    {
        string name = ObjectName(ChartID(), i, 0, OBJ_LABEL);
        if (StringFind(name, text_prefix) != 0) continue;
        string ticket = StringSubstr(name, StringLen(text_prefix));
        bool listed = false;
        for (int j = 0; j < count; j++)
        {
            if ((string)tickets[j] == ticket) listed = true;
        }
        if (listed) continue;
        ObjectDelete(ChartID(), name);
    }
    if (count == 0)
    {
        ArrayInitialize(m_PosLineDrawnTicket, 0);
        ArrayInitialize(m_PosLineDrawnPrice, 0);
        return;
    }

    m_PosLineCommission = CalculateCommission(); // Kept for the live labels while dragging.
    m_PosLineCommissionReward = CommissionReward;
    // Clear slots belonging to closed/unlisted tickets so newly opened tickets can always claim a slot.
    for (int j = 0; j < QL_POSITION_ROWS; j++)
    {
        if (m_PosLineDrawnTicket[j] == 0) continue;
        bool still_listed = false;
        for (int k = 0; k < count; k++)
        {
            if (tickets[k] == m_PosLineDrawnTicket[j]) still_listed = true;
        }
        if (!still_listed)
        {
            m_PosLineDrawnTicket[j] = 0;
            m_PosLineDrawnPrice[j] = 0;
        }
    }
    bool created_fg_label = false;
    for (int j = 0; j < count; j++)
    {
        if (DrawPositionLine(tickets[j])) created_fg_label = true;
    }
    if (created_fg_label && !QL_ShouldSuppressRedraw()) HideShowMaximize();
}

bool CPositionSizeCalculator::DrawPositionLine(const ulong ticket)
{
    string line = ObjectPrefix + QL_POS_LINE + (string)ticket;
    string text = ObjectPrefix + QL_POS_TEXT + (string)ticket;
    QLPosition p;
    if (!QL_ReadPosition(ticket, m_PosLineCommission, m_PosLineCommissionReward, p)) return false;

    // Where the line belongs: the trade's TP; without one, the TP for the target R:R (only with an SL to measure it from).
    double price = p.tp;
    if ((price <= 0) && (!QL_TPForRR(p, PositionTarget(ticket), m_PosLineCommissionReward, price)))
    {
        ObjectDelete(ChartID(), line);
        ObjectDelete(ChartID(), text);
        return false;
    }

    if (ObjectFind(ChartID(), line) < 0)
    {
        ObjectCreate(ChartID(), line, OBJ_HLINE, 0, 0, price);
        ObjectSetInteger(ChartID(), line, OBJPROP_COLOR, takeprofit_line_color);
        ObjectSetInteger(ChartID(), line, OBJPROP_WIDTH, 1); // MT5 draws dashes only at width 1.
        ObjectSetInteger(ChartID(), line, OBJPROP_SELECTABLE, true);
        ObjectSetInteger(ChartID(), line, OBJPROP_SELECTED, true); // Draggable right away.
        ObjectSetInteger(ChartID(), line, OBJPROP_HIDDEN, true);
        ObjectSetInteger(ChartID(), line, OBJPROP_BACK, true);
        ObjectSetString(ChartID(), line, OBJPROP_TOOLTIP, TRANSLATION_QL_TOOLTIP_LINE);
    }
    bool created_label = false;
    if (ObjectFind(ChartID(), text) < 0)
    {
        ObjectCreate(ChartID(), text, OBJ_LABEL, 0, 0, 0);
        ObjectSetInteger(ChartID(), text, OBJPROP_COLOR, tp_label_font_color);
        ObjectSetInteger(ChartID(), text, OBJPROP_FONTSIZE, QL_LineFontSize());
        ObjectSetString(ChartID(), text, OBJPROP_FONT, font_face);
        ObjectSetInteger(ChartID(), text, OBJPROP_SELECTABLE, false);
        ObjectSetInteger(ChartID(), text, OBJPROP_HIDDEN, true);
        ObjectSetInteger(ChartID(), text, OBJPROP_CORNER, CORNER_LEFT_UPPER);
        ObjectSetInteger(ChartID(), text, OBJPROP_BACK, DrawTextAsBackground);
        ObjectSetString(ChartID(), text, OBJPROP_TOOLTIP, TRANSLATION_QL_TOOLTIP_LINE);
        created_label = true;
    }
    ENUM_LINE_STYLE style = STYLE_DOT; // No TP yet: a suggestion.
    if (p.tp > 0) style = STYLE_DASH;
    ObjectSetInteger(ChartID(), line, OBJPROP_STYLE, style);
    if (!ObjectGetInteger(ChartID(), line, OBJPROP_BACK))
        ObjectSetInteger(ChartID(), line, OBJPROP_BACK, true);
    if (!QL_MouseLeftDown) ObjectSetDouble(ChartID(), line, OBJPROP_PRICE, price); // Back to the trade's TP, unless it is being dragged.
    QL_DrawPositionLineLabel(p, m_PosLineCommissionReward);
    double current_price = ObjectGetDouble(ChartID(), line, OBJPROP_PRICE);
    for (int j = 0; j < QL_POSITION_ROWS; j++)
    {
        if ((m_PosLineDrawnTicket[j] == ticket) || (m_PosLineDrawnTicket[j] == 0))
        {
            m_PosLineDrawnTicket[j] = ticket;
            m_PosLineDrawnPrice[j] = current_price;
            break;
        }
    }
    return (created_label && !DrawTextAsBackground);
}

int QL_LineFontSize()
{
    return (int)MathMax(6, (int)font_size - 3);
}

// "Buy 0.40 TP  R:R 1.62", at the line's current price, so it changes while the line is dragged.
void QL_DrawPositionLineLabel(const QLPosition &p, const double commission_reward)
{
    string line = ObjectPrefix + QL_POS_LINE + (string)p.ticket;
    double price = ObjectGetDouble(ChartID(), line, OBJPROP_PRICE);
    double tick = QL_TickSize(p.symbol);
    bool moved = ((p.tp <= 0) || (MathAbs(price - p.tp) >= tick / 2));

    string s = QL_Lots(p) + " TP";
    double rr = 0;
    if (QL_RRAtPrice(p, price, commission_reward, rr)) s += "  " + TRANSLATION_COMPACT_LABEL_RR + " " + DoubleToString(rr, 2);
    if ((p.tp <= 0) && (!QL_MouseLeftDown)) s += "  " + TRANSLATION_QL_LINE_NO_TP;
    else if ((moved) && (QL_MouseLeftDown)) s += "  " + TRANSLATION_QL_LINE_RELEASE;
    DrawLineLabel(ObjectPrefix + QL_POS_TEXT + (string)p.ticket, s, price, true, QL_LineFontSize() - (int)font_size);
}

// While the mouse button is down: refresh only the labels whose line actually moved, so panning the chart does zero extra work.
void CPositionSizeCalculator::UpdatePositionLineLabels()
{
    bool has_drawn = false;
    for (int j = 0; j < QL_POSITION_ROWS; j++)
    {
        if (m_PosLineDrawnTicket[j] != 0)
        {
            has_drawn = true;
            break;
        }
    }
    if (!has_drawn) return;

    string line_prefix = ObjectPrefix + QL_POS_LINE;
    bool any = false;
    for (int i = ObjectsTotal(ChartID(), 0, OBJ_HLINE) - 1; i >= 0; i--)
    {
        string name = ObjectName(ChartID(), i, 0, OBJ_HLINE);
        if (StringFind(name, line_prefix) != 0) continue;
        ulong ticket = (ulong)StringToInteger(StringSubstr(name, StringLen(line_prefix)));
        double price = ObjectGetDouble(ChartID(), name, OBJPROP_PRICE);
        int slot = -1;
        bool moved = true;
        for (int j = 0; j < QL_POSITION_ROWS; j++)
        {
            if (m_PosLineDrawnTicket[j] == ticket)
            {
                slot = j;
                moved = (MathAbs(price - m_PosLineDrawnPrice[j]) > 0.000000001);
                break;
            }
        }
        if (!moved) continue;
        QLPosition p;
        if (!QL_ReadPosition(ticket, m_PosLineCommission, m_PosLineCommissionReward, p)) continue;
        QL_DrawPositionLineLabel(p, m_PosLineCommissionReward);
        if (slot >= 0) m_PosLineDrawnPrice[slot] = price;
        any = true;
    }
    if (any) ChartRedraw();
}

// A trade's TP line was released: move the trade's TP to it.
void CPositionSizeCalculator::OnPositionLineDropped(const string name)
{
    QL_MouseLeftDown = false;
    string line_prefix = ObjectPrefix + QL_POS_LINE;
    ulong ticket = (ulong)StringToInteger(StringSubstr(name, StringLen(line_prefix)));
    double commission = CalculateCommission();
    double commission_reward = CommissionReward;
    QLPosition p;
    if (!QL_ReadPosition(ticket, commission, commission_reward, p))
    {
        Alert(PANEL_NAME + ": #" + (string)ticket + " " + TRANSLATION_QL_MESSAGE_POSITION_GONE);
        UpdatePositionLines();
        ChartRedraw();
        return;
    }
    double tick = QL_TickSize(p.symbol);
    if (tick <= 0) return;
    int digits = (int)SymbolInfoInteger(p.symbol, SYMBOL_DIGITS);
    double price = NormalizeDouble(MathRound(ObjectGetDouble(ChartID(), name, OBJPROP_PRICE) / tick) * tick, digits);
    if ((p.tp <= 0) || (MathAbs(price - p.tp) >= tick / 2)) QL_ApplyPositionTP(p, price, commission_reward); // Not moved = nothing to do.
    UpdatePositionLines(); // Puts the line back at the trade's TP if it didn't change.
    DisplayCompactPositions();
    ChartRedraw();
}
//+------------------------------------------------------------------+
