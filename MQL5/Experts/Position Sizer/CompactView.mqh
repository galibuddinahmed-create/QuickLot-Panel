//+------------------------------------------------------------------+
//|                                                  CompactView.mqh |
//|                                   QuickLot Panel - compact view  |
//|          Built on Position Sizer by EarnForex.com (Apache 2.0)   |
//+------------------------------------------------------------------+
// Compact view: a minimal card (Risk %, SL, TP, Lots, R:R, BUY/SELL) shown instead of the tabbed panel.
// It is implemented as one more "tab" (CompactTab). All inputs are forwarded to the hidden Main tab controls and their handlers,
// so the calculations, validation, lines, and trading work exactly as in the full panel.

// Fallback strings - a translation file may define its own versions of these.
#ifndef TRANSLATION_COMPACT_LABEL_ENTRY
#define TRANSLATION_COMPACT_LABEL_ENTRY TRANSLATION_LABEL_ENTRY
#endif
#ifndef TRANSLATION_COMPACT_LABEL_RISK
#define TRANSLATION_COMPACT_LABEL_RISK "Risk %"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_SL
#define TRANSLATION_COMPACT_LABEL_SL "SL"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_TP
#define TRANSLATION_COMPACT_LABEL_TP TRANSLATION_BUTTON_TP
#endif
#ifndef TRANSLATION_COMPACT_LABEL_LOTS
#define TRANSLATION_COMPACT_LABEL_LOTS "Lots"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_RR
#define TRANSLATION_COMPACT_LABEL_RR "R:R"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_COMMENT
#define TRANSLATION_COMPACT_LABEL_COMMENT "Comment"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_COMMISSION
#define TRANSLATION_COMPACT_LABEL_COMMISSION "Comm."
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_COMMISSION
#define TRANSLATION_COMPACT_TOOLTIP_COMMISSION "Commission per 1 lot, one way. The lot size and R:R include it."
#endif
// Open trades (QuickLotPositions.mqh):
#ifndef TRANSLATION_QL_POSITIONS_CAPTION
#define TRANSLATION_QL_POSITIONS_CAPTION "Open trades"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_POSITIONS
#define TRANSLATION_QL_TOOLTIP_POSITIONS "Open positions on this symbol, with their R:R from the entry price: (TP profit - commission) / (SL loss + commission), the same way as the R:R above. Hover a row for the prices and money."
#endif
#ifndef TRANSLATION_QL_POSITIONS_TARGET
#define TRANSLATION_QL_POSITIONS_TARGET "target R:R"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_POSITION_TARGET
#define TRANSLATION_QL_TOOLTIP_POSITION_TARGET "The R:R you want for this trade. Set TP moves the trade's TP to reach it. Starts at the TP multiplier."
#endif
#ifndef TRANSLATION_QL_BUTTON_SET_TP
#define TRANSLATION_QL_BUTTON_SET_TP "Set TP"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_SET_TP
#define TRANSLATION_QL_TOOLTIP_SET_TP "Move this trade's take-profit so that its R:R equals the target on the left (commission included). The stop-loss stays where it is."
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_COMMENT
#define TRANSLATION_COMPACT_TOOLTIP_COMMENT "Order comment for the trades opened by the panel (same as the Trading tab's Comment). The chart timeframe is added in front automatically. Most brokers keep up to 31 characters."
#endif
#ifndef TRANSLATION_COMPACT_MESSAGE_NOT_SENT_WRONG_SIDE
#define TRANSLATION_COMPACT_MESSAGE_NOT_SENT_WRONG_SIDE "was NOT sent: the stop-loss could not be placed on the correct side of the entry. Check the SL line and try again."
#endif
#ifndef TRANSLATION_COMPACT_MESSAGE_NOT_SENT_NO_PRICE
#define TRANSLATION_COMPACT_MESSAGE_NOT_SENT_NO_PRICE "was NOT sent: no current price for the symbol."
#endif
#ifndef TRANSLATION_COMPACT_LABEL_SPREAD
#define TRANSLATION_COMPACT_LABEL_SPREAD "spread"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_SPREAD
#define TRANSLATION_COMPACT_TOOLTIP_SPREAD "Current spread, in points"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_SL_ADJUSTED
#define TRANSLATION_COMPACT_TOOLTIP_SL_ADJUSTED "SL line + spread, used for the order, the lot size, and the R:R"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_TP_ADJUSTED
#define TRANSLATION_COMPACT_TOOLTIP_TP_ADJUSTED "TP line - spread, used for the order, the reward, and the R:R"
#endif
#ifndef TRANSLATION_COMPACT_LABEL_POINTS
#define TRANSLATION_COMPACT_LABEL_POINTS "pts"
#endif
#ifndef TRANSLATION_COMPACT_BUTTON_BUY
#define TRANSLATION_COMPACT_BUTTON_BUY "BUY"
#endif
#ifndef TRANSLATION_COMPACT_BUTTON_SELL
#define TRANSLATION_COMPACT_BUTTON_SELL "SELL"
#endif
#ifndef TRANSLATION_COMPACT_BUTTON_SETTINGS
#define TRANSLATION_COMPACT_BUTTON_SETTINGS "\x2699"
#endif
#ifndef TRANSLATION_COMPACT_BUTTON_COMPACT
#define TRANSLATION_COMPACT_BUTTON_COMPACT "\x00AB Compact"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_ENTRY
#define TRANSLATION_COMPACT_TOOLTIP_ENTRY "Entry price of the pending order"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_RISK
#define TRANSLATION_COMPACT_TOOLTIP_RISK "Risk tolerance, % of the account size"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_RISK_CASH
#define TRANSLATION_COMPACT_TOOLTIP_RISK_CASH "Risk tolerance, a cash amount in the account currency"
#endif
#ifndef TRANSLATION_QL_RISK_TINY_CASH
#define TRANSLATION_QL_RISK_TINY_CASH "is a tiny part of your account"
#endif
#ifndef TRANSLATION_QL_RISK_MEANT_PERCENT
#define TRANSLATION_QL_RISK_MEANT_PERCENT "Did you mean"
#endif
#ifndef TRANSLATION_QL_RISK_YES
#define TRANSLATION_QL_RISK_YES "Yes: risk"
#endif
#ifndef TRANSLATION_QL_RISK_NO
#define TRANSLATION_QL_RISK_NO "No: risk"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_RISK_MODE
#define TRANSLATION_COMPACT_TOOLTIP_RISK_MODE "Switch between risking a % of the account and a cash amount. The risk stays the same. New charts in this MT5 start with the last risk you set."
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_SL
#define TRANSLATION_COMPACT_TOOLTIP_SL "Stop-loss (price level or distance in points - same mode as in the full panel)"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_TP
#define TRANSLATION_COMPACT_TOOLTIP_TP "Take-profit (0 - none)"
#endif
// Fixed R:R (QuickLotFixedRR.mqh):
#ifndef TRANSLATION_QL_FIXEDRR_LABEL
#define TRANSLATION_QL_FIXEDRR_LABEL "R:R"
#endif
#ifndef TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_ON
#define TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_ON "Click for fixed R:R: the TP follows the SL so that the R:R after spread and commission equals the value you type. The TP line stays on the chart but can't be dragged. New charts in this MT5 start in the mode you used last."
#endif
#ifndef TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_OFF
#define TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_OFF "Fixed R:R is on. Click to place the TP yourself: the TP line stays where the fixed R:R put it, and you can drag it again."
#endif
#ifndef TRANSLATION_QL_TOOLTIP_FIXEDRR_EDIT
#define TRANSLATION_QL_TOOLTIP_FIXEDRR_EDIT "Fixed R:R, after spread and commission (the R:R below shows the result). New charts in this MT5 start with it."
#endif
#ifndef TRANSLATION_QL_TOOLTIP_FIXEDRR_TP
#define TRANSLATION_QL_TOOLTIP_FIXEDRR_TP "TP placed for the fixed R:R (its line follows the SL and can't be dragged). Order TP"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_BUY
#define TRANSLATION_COMPACT_TOOLTIP_BUY "Buy the calculated position size. If the setup is for a sell, SL/TP get mirrored first."
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_SELL
#define TRANSLATION_COMPACT_TOOLTIP_SELL "Sell the calculated position size. If the setup is for a buy, SL/TP get mirrored first."
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_ORDER_TYPE
#define TRANSLATION_COMPACT_TOOLTIP_ORDER_TYPE "Switch between Instant and Pending orders"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_SETTINGS
#define TRANSLATION_COMPACT_TOOLTIP_SETTINGS "Full panel: all tabs and settings"
#endif
#ifndef TRANSLATION_COMPACT_TOOLTIP_COMPACT
#define TRANSLATION_COMPACT_TOOLTIP_COMPACT "Switch to the compact view"
#endif

#define COMPACT_CAPTION_NAME "QuickLot"
#define COMPACT_FONT      "Segoe UI"
#define COMPACT_FONT_BOLD "Segoe UI Semibold"
#define COMPACT_FONT_SIZE 8
#define CMP_S(x) ((int)MathRound((x) * m_DPIScale)) // DPI-scaled size. Only for use inside CPositionSizeCalculator methods.

bool CompactAutoTPPending = false; // Set in OnInit() when a TP should be added once the levels are known.

// Fills the palette for the light or the dark theme.
void GetCompactPalette(const bool dark, CompactPalette &p)
{
    if (dark)
    {
        p.chrome_bg = C'15,17,24';
        p.caption_text = C'218,222,234';
        p.client_bg = C'19,22,30';
        p.client_border = C'46,52,68';
        p.card_bg = C'26,30,41';
        p.card_border = C'48,55,74';
        p.divider = C'36,41,56';
        p.edit_bg = C'13,16,23';
        p.edit_border = C'46,53,72';
        p.text = C'234,237,245';
        p.muted = C'136,144,164';
        p.button_bg = C'33,38,52';
        p.button_border = C'54,62,82';
        p.button_text = C'216,222,235';
        p.accent = C'86,156,255';
        p.buy = C'30,174,108';
        p.sell = C'226,68,68';
        p.amber = C'245,166,35';
        p.warning = C'248,113,113';
    }
    else
    {
        p.chrome_bg = C'235,239,246';
        p.caption_text = C'30,41,59';
        p.client_bg = C'246,248,252';
        p.client_border = C'202,211,224';
        p.card_bg = C'255,255,255';
        p.card_border = C'208,216,228';
        p.divider = C'222,228,238';
        p.edit_bg = C'255,255,255';
        p.edit_border = C'196,206,220';
        p.text = C'15,23,42';
        p.muted = C'100,116,139';
        p.button_bg = C'234,239,246';
        p.button_border = C'200,210,224';
        p.button_text = C'30,41,59';
        p.accent = C'37,99,235';
        p.buy = C'22,163,74';
        p.sell = C'220,38,38';
        p.amber = C'180,83,9';
        p.warning = C'220,38,38';
    }
}

// Mixes two colors: share = 0 returns a, share = 1 returns b.
color CompactBlend(const color a, const color b, const double share)
{
    uint ua = (uint)a, ub = (uint)b;
    uint r = (uint)MathRound((ua & 0xFF) * (1 - share) + (ub & 0xFF) * share);
    uint g = (uint)MathRound(((ua >> 8) & 0xFF) * (1 - share) + ((ub >> 8) & 0xFF) * share);
    uint bl = (uint)MathRound(((ua >> 16) & 0xFF) * (1 - share) + ((ub >> 16) & 0xFF) * share);
    return (color)(r | (g << 8) | (bl << 16));
}

void CompactStyleEdit(CEdit &edt, const CompactPalette &p)
{
    edt.Color(p.text);
    edt.ColorBackground(p.edit_bg);
    edt.ColorBorder(p.edit_border);
}

void CompactStyleButton(CButton &btn, const color bg, const color border, const color text)
{
    btn.ColorBackground(bg);
    btn.ColorBorder(border);
    btn.Color(text);
}

void CompactStylePanel(CPanel &pnl, const color bg, const color border)
{
    pnl.ColorBackground(bg);
    pnl.ColorBorder(border);
}

// Sets the label's text and color. The tooltip repeats the text (it can be cut off by the narrow column) unless a separate one is given.
void CompactSetInfo(CLabel &lbl, const string text, const color clr, const string tooltip = "")
{
    lbl.Text(text);
    lbl.Color(clr);
    if (tooltip == "") ObjectSetString(ChartID(), lbl.Name(), OBJPROP_TOOLTIP, text);
    else ObjectSetString(ChartID(), lbl.Name(), OBJPROP_TOOLTIP, tooltip);
}

bool CPositionSizeCalculator::CreateCompactObjects()
{
    CompactPanelWidth = CMP_S(238);
    int client_width = CompactPanelWidth - 8; // Standard library's dialog border and client area offsets (not DPI-scaled).
    int pad = CMP_S(7), row_height = CMP_S(18), gap = CMP_S(3), button_height = CMP_S(26), hero_height = CMP_S(24), util_height = CMP_S(19);
    int label_width = CMP_S(48), edit_width = CMP_S(82);
    int commission_edit_width = CMP_S(52); // The rest of the edit column shows the commission's unit.
    int edit_x = pad + label_width + CMP_S(4);
    int info_x = edit_x + edit_width + CMP_S(6);
    int right = client_width - pad;
    int spread_width = CMP_S(40), action_gap = CMP_S(4); // Centered pill between BUY and SELL.
    int half = (right - pad - spread_width - 2 * action_gap) / 2;
    int spread_left = pad + half + action_gap;
    int spread_right = right - half - action_gap;
    int spread_center = (spread_left + spread_right) / 2;
    int gear_w = CMP_S(28), util_gap = CMP_S(4);
    int util_rem = right - pad - gear_w - 2 * util_gap;
    int lines_w = util_rem / 2;
    int pos_pad = CMP_S(5);
    int pos_left = pad + pos_pad;
    int pos_right = right - pos_pad;
    int pos_btn_w = CMP_S(44), pos_edit_w = CMP_S(32);
    int pos_btn_x = pos_right - pos_btn_w;
    int pos_edit_x = pos_btn_x - CMP_S(3) - pos_edit_w;
    int pos_rr_x = pos_left + CMP_S(50);

    // Decorative cards & dividers are created first so they stay behind labels, edits and buttons.
    if (!PanelCreate(CompactTabList, m_CmpAccentBar, 0, 0, client_width, CMP_S(2), "m_CmpAccentBar"))                                 return false;
    if (!PanelCreate(CompactTabList, m_CmpHeroCard, pad, pad, right, pad + hero_height, "m_CmpHeroCard"))                             return false;
    if (!PanelCreate(CompactTabList, m_CmpHeroAccent, pad + 1, pad + 1, pad + 1 + CMP_S(3), pad + hero_height - 1, "m_CmpHeroAccent")) return false;
    if (!PanelCreate(CompactTabList, m_CmpDivMeta, pad, pad, right, pad + 1, "m_CmpDivMeta"))                                         return false;
    if (!PanelCreate(CompactTabList, m_CmpSpreadCard, spread_left, pad, spread_right, pad + button_height, "m_CmpSpreadCard", TRANSLATION_COMPACT_TOOLTIP_SPREAD)) return false;
    if (!PanelCreate(CompactTabList, m_CmpPosCard, pad, pad, right, pad + row_height, "m_CmpPosCard"))                                return false;

    // Initial positions. LayoutCompact() rearranges the rows depending on the order type.
    int y = pad;
    if (!LabelCreate(CompactTabList, m_CmpLblEntry, pad, y, pad + label_width, y + row_height, "m_CmpLblEntry", TRANSLATION_COMPACT_LABEL_ENTRY))                                                   return false;
    if (!EditCreate(CompactTabList, m_CmpEdtEntry, edit_x, y, edit_x + edit_width, y + row_height, "m_CmpEdtEntry", "", TRANSLATION_COMPACT_TOOLTIP_ENTRY))                                       return false;
    if (!LabelCreate(CompactTabList, m_CmpLblEntryInfo, info_x, y, right, y + row_height, "m_CmpLblEntryInfo", ""))                                                                              return false;
    y += row_height + gap;
    if (!ButtonCreate(CompactTabList, m_CmpBtnRiskMode, pad, y, pad + label_width, y + row_height, "m_CmpBtnRiskMode", TRANSLATION_COMPACT_LABEL_RISK, TRANSLATION_COMPACT_TOOLTIP_RISK_MODE))     return false;
    if (!EditCreate(CompactTabList, m_CmpEdtRisk, edit_x, y, edit_x + edit_width, y + row_height, "m_CmpEdtRisk", "", TRANSLATION_COMPACT_TOOLTIP_RISK))                                          return false;
    if (!LabelCreate(CompactTabList, m_CmpLblRiskInfo, info_x, y, right, y + row_height, "m_CmpLblRiskInfo", ""))                                                                                return false;
    y += row_height + gap;
    if (!LabelCreate(CompactTabList, m_CmpLblSL, pad, y, pad + label_width, y + row_height, "m_CmpLblSL", TRANSLATION_COMPACT_LABEL_SL))                                                           return false;
    if (!EditCreate(CompactTabList, m_CmpEdtSL, edit_x, y, edit_x + edit_width, y + row_height, "m_CmpEdtSL", "", TRANSLATION_COMPACT_TOOLTIP_SL))                                                return false;
    if (!LabelCreate(CompactTabList, m_CmpLblSLInfo, info_x, y, right, y + row_height, "m_CmpLblSLInfo", ""))                                                                                    return false;
    y += row_height + gap;
    if (!ButtonCreate(CompactTabList, m_CmpBtnTP, pad, y, pad + label_width, y + row_height, "m_CmpBtnTP", TRANSLATION_COMPACT_LABEL_TP, TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_ON))           return false; // Switches TP <-> fixed R:R, like the Risk button switches % <-> cash.
    if (!EditCreate(CompactTabList, m_CmpEdtTP, edit_x, y, edit_x + edit_width, y + row_height, "m_CmpEdtTP", "", TRANSLATION_COMPACT_TOOLTIP_TP))                                                return false;
    if (!LabelCreate(CompactTabList, m_CmpLblTPInfo, info_x, y, right, y + row_height, "m_CmpLblTPInfo", ""))                                                                                    return false;
    y += row_height + gap;
    if (!LabelCreate(CompactTabList, m_CmpLblLots, pad + CMP_S(8), y, pad + label_width, y + hero_height, "m_CmpLblLots", TRANSLATION_COMPACT_LABEL_LOTS))                                       return false;
    if (!LabelCreate(CompactTabList, m_CmpLblLotsValue, edit_x, y, edit_x + edit_width, y + hero_height, "m_CmpLblLotsValue", ""))                                                                return false;
    if (!LabelCreate(CompactTabList, m_CmpLblRR, info_x, y, right - CMP_S(4), y + hero_height, "m_CmpLblRR", ""))                                                                                return false;
    y += hero_height + gap;
    if (!LabelCreate(CompactTabList, m_CmpLblCommission, pad, y, pad + label_width, y + row_height, "m_CmpLblCommission", TRANSLATION_COMPACT_LABEL_COMMISSION, TRANSLATION_COMPACT_TOOLTIP_COMMISSION)) return false;
    if (!EditCreate(CompactTabList, m_CmpEdtCommission, edit_x, y, edit_x + commission_edit_width, y + row_height, "m_CmpEdtCommission", "", TRANSLATION_COMPACT_TOOLTIP_COMMISSION))          return false;
    if (!LabelCreate(CompactTabList, m_CmpLblCommissionUnit, edit_x + commission_edit_width + CMP_S(3), y, edit_x + edit_width, y + row_height, "m_CmpLblCommissionUnit", ""))                 return false;
    if (!LabelCreate(CompactTabList, m_CmpLblCommissionInfo, info_x, y, right, y + row_height, "m_CmpLblCommissionInfo", ""))                                                                    return false;
    y += row_height + gap;
    if (!LabelCreate(CompactTabList, m_CmpLblComment, pad, y, pad + label_width, y + row_height, "m_CmpLblComment", TRANSLATION_COMPACT_LABEL_COMMENT))                                             return false;
    if (!EditCreate(CompactTabList, m_CmpEdtComment, edit_x, y, right, y + row_height, "m_CmpEdtComment", "", TRANSLATION_COMPACT_TOOLTIP_COMMENT))                                              return false;
    y += row_height + gap;
    if (!ButtonCreate(CompactTabList, m_CmpBtnBuy, pad, y, pad + half, y + button_height, "m_CmpBtnBuy", TRANSLATION_COMPACT_BUTTON_BUY, TRANSLATION_COMPACT_TOOLTIP_BUY))                         return false;
    if (!ButtonCreate(CompactTabList, m_CmpBtnSell, right - half, y, right, y + button_height, "m_CmpBtnSell", TRANSLATION_COMPACT_BUTTON_SELL, TRANSLATION_COMPACT_TOOLTIP_SELL))                return false;
    if (!LabelCreate(CompactTabList, m_CmpLblSpreadCaption, spread_center, y, spread_center + 1, y + button_height / 2, "m_CmpLblSpreadCaption", TRANSLATION_COMPACT_LABEL_SPREAD, TRANSLATION_COMPACT_TOOLTIP_SPREAD)) return false;
    if (!LabelCreate(CompactTabList, m_CmpLblSpread, spread_center, y, spread_center + 1, y + button_height, "m_CmpLblSpread", "", TRANSLATION_COMPACT_TOOLTIP_SPREAD))                       return false;
    y += button_height + gap;
    if (!ButtonCreate(CompactTabList, m_CmpBtnLines, pad, y, pad + lines_w, y + util_height, "m_CmpBtnLines", TRANSLATION_BUTTON_HIDE_LINES))                                                      return false;
    if (!ButtonCreate(CompactTabList, m_CmpBtnOrderType, pad + lines_w + util_gap, y, right - gear_w - util_gap, y + util_height, "m_CmpBtnOrderType", TRANSLATION_BUTTON_ORDER_TYPE_INSTANT, TRANSLATION_COMPACT_TOOLTIP_ORDER_TYPE)) return false;
    if (!ButtonCreate(CompactTabList, m_CmpBtnSettings, right - gear_w, y, right, y + util_height, "m_CmpBtnSettings", TRANSLATION_COMPACT_BUTTON_SETTINGS, TRANSLATION_COMPACT_TOOLTIP_SETTINGS)) return false;
    y += util_height + gap;

    // Open trades of the symbol: shown only while there are any (see QuickLotPositions.mqh).
    if (!LabelCreate(CompactTabList, m_CmpLblPosCaption, pos_left, y, pos_edit_x - CMP_S(4), y + row_height, "m_CmpLblPosCaption", TRANSLATION_QL_POSITIONS_CAPTION, TRANSLATION_QL_TOOLTIP_POSITIONS)) return false;
    if (!LabelCreate(CompactTabList, m_CmpLblPosTarget, pos_edit_x, y, pos_right, y + row_height, "m_CmpLblPosTarget", TRANSLATION_QL_POSITIONS_TARGET, TRANSLATION_QL_TOOLTIP_POSITION_TARGET))     return false;
    for (int i = 0; i < QL_POSITION_ROWS; i++)
    {
        y += row_height + gap;
        string n = IntegerToString(i);
        if (!LabelCreate(CompactTabList, m_CmpLblPos[i], pos_left, y, pos_rr_x - CMP_S(2), y + row_height, "m_CmpLblPos" + n, ""))                                                                  return false;
        if (!LabelCreate(CompactTabList, m_CmpLblPosRR[i], pos_rr_x, y, pos_edit_x - CMP_S(3), y + row_height, "m_CmpLblPosRR" + n, ""))                                                            return false;
        if (!EditCreate(CompactTabList, m_CmpEdtPosRR[i], pos_edit_x, y, pos_edit_x + pos_edit_w, y + row_height, "m_CmpEdtPosRR" + n, "", TRANSLATION_QL_TOOLTIP_POSITION_TARGET))                return false;
        if (!ButtonCreate(CompactTabList, m_CmpBtnPosTP[i], pos_btn_x, y, pos_right, y + row_height, "m_CmpBtnPosTP" + n, TRANSLATION_QL_BUTTON_SET_TP, TRANSLATION_QL_TOOLTIP_SET_TP))          return false;
    }

    // The way back from the full view. Sits on the full view's bottom row next to the URL label - MoveAndResize() keeps it there.
    if (!ButtonCreate(PersistentList, m_BtnCompactView, third_column_start, 0, third_column_start + normal_edit_width, element_height, "m_BtnCompactView", TRANSLATION_COMPACT_BUTTON_COMPACT, TRANSLATION_COMPACT_TOOLTIP_COMPACT)) return false;

    for (CStringForList *obj = CompactTabList.GetFirstNode(); obj != NULL; obj = CompactTabList.GetNextNode())
    {
        CWndObj *wnd = dynamic_cast<CWndObj *>(obj.Obj);
        if (wnd == NULL) continue;
        wnd.Font(COMPACT_FONT);
        wnd.FontSize(COMPACT_FONT_SIZE);
    }
    m_CmpBtnRiskMode.Font(COMPACT_FONT_BOLD);
    m_CmpBtnTP.Font(COMPACT_FONT_BOLD);
    m_CmpLblLots.Font(COMPACT_FONT_BOLD);
    m_CmpLblLotsValue.Font(COMPACT_FONT_BOLD);
    m_CmpLblLotsValue.FontSize(10);
    m_CmpLblRR.Font(COMPACT_FONT_BOLD);
    m_CmpBtnBuy.Font(COMPACT_FONT_BOLD);
    m_CmpBtnBuy.FontSize(9);
    m_CmpBtnSell.Font(COMPACT_FONT_BOLD);
    m_CmpBtnSell.FontSize(9);
    m_CmpBtnSettings.Font("Segoe UI Symbol"); // Has the gear glyph.
    m_CmpBtnSettings.FontSize(10);
    m_CmpLblSpreadCaption.FontSize(7);
    m_CmpLblSpread.Font(COMPACT_FONT_BOLD);
    m_CmpLblSpread.FontSize(9);
    // Both spread labels are centered on their X coordinate.
    ObjectSetInteger(ChartID(), m_name + "m_CmpLblSpreadCaption", OBJPROP_ANCHOR, ANCHOR_UPPER);
    ObjectSetInteger(ChartID(), m_name + "m_CmpLblSpread", OBJPROP_ANCHOR, ANCHOR_UPPER);

    m_CmpEdtEntry.TextAlign(ALIGN_RIGHT);
    m_CmpEdtRisk.TextAlign(ALIGN_RIGHT);
    m_CmpEdtSL.TextAlign(ALIGN_RIGHT);
    m_CmpEdtTP.TextAlign(ALIGN_RIGHT);
    m_CmpEdtCommission.TextAlign(ALIGN_RIGHT);
    for (int i = 0; i < QL_POSITION_ROWS; i++)
    {
        m_CmpEdtPosRR[i].TextAlign(ALIGN_RIGHT);
        m_CmpLblPos[i].Font(COMPACT_FONT_BOLD);
    }
    m_CmpLblPosCaption.Font(COMPACT_FONT_BOLD);
    m_CmpLblPosCaption.FontSize(7);
    m_CmpLblPosTarget.FontSize(7);

    return true;
}

void CPositionSizeCalculator::SetTabButtonsVisible(const bool visible)
{
    if (visible)
    {
        m_BtnTabMain.Show();
        m_BtnTabRisk.Show();
        m_BtnTabMargin.Show();
        m_BtnTabSwaps.Show();
        m_BtnTabTrading.Show();
    }
    else
    {
        m_BtnTabMain.Hide();
        m_BtnTabRisk.Hide();
        m_BtnTabMargin.Hide();
        m_BtnTabSwaps.Hide();
        m_BtnTabTrading.Hide();
    }
}

void CPositionSizeCalculator::ShowCompact()
{
    for (CStringForList *obj = CompactTabList.GetFirstNode(); obj != NULL; obj = CompactTabList.GetNextNode())
    {
        obj.Obj.Show();
    }
    if (sets.EntryType == Instant) // Entry follows the current price - nothing to edit.
    {
        m_CmpLblEntry.Hide();
        m_CmpEdtEntry.Hide();
        m_CmpLblEntryInfo.Hide();
    }
    ShowCompactPositions(); // Hides the unused rows of the open trades.
    SetTabButtonsVisible(false);
    m_LblURL.Hide();
    m_BtnCompactView.Hide();
}

void CPositionSizeCalculator::HideCompact()
{
    for (CStringForList *obj = CompactTabList.GetFirstNode(); obj != NULL; obj = CompactTabList.GetNextNode())
    {
        obj.Obj.Hide();
    }
    if (!m_minimized) SetTabButtonsVisible(true); // In the minimized state, all controls stay hidden.
}

// Arranges the rows of the compact view and returns the panel height needed to fit them.
int CPositionSizeCalculator::LayoutCompact()
{
    int pad = CMP_S(7), row_height = CMP_S(18), gap = CMP_S(3), button_height = CMP_S(26), hero_height = CMP_S(24), util_height = CMP_S(19);
    int label_offset = CMP_S(3); // Aligns label text with the text inside the edits.
    m_CmpAccentBar.Move(m_CmpAccentBar.Left(), ClientAreaTop());
    int y = ClientAreaTop() + CMP_S(2) + pad;

    if (sets.EntryType != Instant)
    {
        m_CmpLblEntry.Move(m_CmpLblEntry.Left(), y + label_offset);
        m_CmpEdtEntry.Move(m_CmpEdtEntry.Left(), y);
        m_CmpLblEntryInfo.Move(m_CmpLblEntryInfo.Left(), y + label_offset);
        y += row_height + gap;
    }
    m_CmpBtnRiskMode.Move(m_CmpBtnRiskMode.Left(), y);
    m_CmpEdtRisk.Move(m_CmpEdtRisk.Left(), y);
    m_CmpLblRiskInfo.Move(m_CmpLblRiskInfo.Left(), y + label_offset);
    y += row_height + gap;
    m_CmpLblSL.Move(m_CmpLblSL.Left(), y + label_offset);
    m_CmpEdtSL.Move(m_CmpEdtSL.Left(), y);
    m_CmpLblSLInfo.Move(m_CmpLblSLInfo.Left(), y + label_offset);
    y += row_height + gap;
    m_CmpBtnTP.Move(m_CmpBtnTP.Left(), y);
    m_CmpEdtTP.Move(m_CmpEdtTP.Left(), y);
    m_CmpLblTPInfo.Move(m_CmpLblTPInfo.Left(), y + label_offset);
    y += row_height + gap + CMP_S(2);

    // Hero readout card (Lots & R:R) with left direction stripe.
    m_CmpHeroCard.Move(m_CmpHeroCard.Left(), y);
    m_CmpHeroAccent.Move(m_CmpHeroAccent.Left(), y + 1);
    m_CmpLblLots.Move(m_CmpLblLots.Left(), y + CMP_S(5));
    m_CmpLblLotsValue.Move(m_CmpLblLotsValue.Left(), y + CMP_S(4));
    m_CmpLblRR.Move(m_CmpLblRR.Left(), y + CMP_S(5));
    y += hero_height + CMP_S(4);

    m_CmpDivMeta.Move(m_CmpDivMeta.Left(), y);
    y += 1 + CMP_S(4);

    m_CmpLblCommission.Move(m_CmpLblCommission.Left(), y + label_offset);
    m_CmpEdtCommission.Move(m_CmpEdtCommission.Left(), y);
    m_CmpLblCommissionUnit.Move(m_CmpLblCommissionUnit.Left(), y + label_offset);
    m_CmpLblCommissionInfo.Move(m_CmpLblCommissionInfo.Left(), y + label_offset);
    y += row_height + gap;
    m_CmpLblComment.Move(m_CmpLblComment.Left(), y + label_offset);
    m_CmpEdtComment.Move(m_CmpEdtComment.Left(), y);
    y += row_height + gap + CMP_S(3);

    m_CmpBtnBuy.Move(m_CmpBtnBuy.Left(), y);
    m_CmpBtnSell.Move(m_CmpBtnSell.Left(), y);
    m_CmpSpreadCard.Move(m_CmpSpreadCard.Left(), y);
    m_CmpLblSpreadCaption.Move(m_CmpLblSpreadCaption.Left(), y + CMP_S(2));
    m_CmpLblSpread.Move(m_CmpLblSpread.Left(), y + CMP_S(11));
    y += button_height + gap + CMP_S(1);

    m_CmpBtnLines.Move(m_CmpBtnLines.Left(), y);
    m_CmpBtnOrderType.Move(m_CmpBtnOrderType.Left(), y);
    m_CmpBtnSettings.Move(m_CmpBtnSettings.Left(), y);
    y += util_height;
    y = LayoutCompactPositions(y);
    y += pad;

    return y - Top() + 4; // + standard library's client area offset from the dialog's bottom edge.
}

void CPositionSizeCalculator::DisplayCompactValues()
{
    if (sets.SelectedTab != CompactTab) return;

    // The Entry row is shown only for pending orders. The order type can also be changed by a hotkey.
    if ((!m_minimized) && (m_CmpEdtEntry.IsVisible() != (sets.EntryType != Instant)))
    {
        ShowCompact();
        MoveAndResize();
    }

    //=== Entry
    if (sets.EntryType != Instant)
    {
        if (!m_CmpEdtEntry.PropFlags()) m_CmpEdtEntry.Text(DoubleToString(sets.EntryLevel, _Digits));
        if (WarningEntry != "") CompactSetInfo(m_CmpLblEntryInfo, WarningEntry, m_CmpPalette.warning);
        else
        {
            string order_type;
            if (sets.TradeDirection == Long)
            {
                if (sets.EntryType == StopLimit) order_type = TRANSLATION_MESSAGE_BUY_STOP_LIMIT;
                else if (sets.EntryLevel > SymbolInfoDouble(SymbolForTrading, SYMBOL_ASK)) order_type = TRANSLATION_MESSAGE_BUY_STOP;
                else order_type = TRANSLATION_MESSAGE_BUY_LIMIT;
            }
            else
            {
                if (sets.EntryType == StopLimit) order_type = TRANSLATION_MESSAGE_SELL_STOP_LIMIT;
                else if (sets.EntryLevel < SymbolInfoDouble(SymbolForTrading, SYMBOL_BID)) order_type = TRANSLATION_MESSAGE_SELL_STOP;
                else order_type = TRANSLATION_MESSAGE_SELL_LIMIT;
            }
            CompactSetInfo(m_CmpLblEntryInfo, order_type, m_CmpPalette.muted);
        }
    }

    //=== Risk
    // A % of the account or a cash amount. The info shows the other unit, from the real position size.
    bool cash_risk = ((sets.UseMoneyInsteadOfPercentage) && (!HideMoneyAndPointsValues));
    if (cash_risk)
    {
        m_CmpBtnRiskMode.Text(TRANSLATION_LABEL_RISK + " " + AccountCurrency);
        if (!m_CmpEdtRisk.PropFlags()) m_CmpEdtRisk.Text(m_EdtRiskMIn.Text());
        ObjectSetString(ChartID(), m_name + "m_CmpEdtRisk", OBJPROP_TOOLTIP, TRANSLATION_COMPACT_TOOLTIP_RISK_CASH);
        string risk_percent = "0";
        if (AccSize != 0) risk_percent = FormatDouble(DoubleToString(Round(OutputRiskMoney / AccSize * 100, 2), 2));
        CompactSetInfo(m_CmpLblRiskInfo, risk_percent + " %", m_CmpPalette.amber, QL_FillBufferNote());
        color cash_bg = CompactBlend(m_CmpPalette.amber, m_CmpPalette.card_bg, m_CmpIsDark ? 0.80 : 0.86);
        color cash_bd = CompactBlend(m_CmpPalette.amber, m_CmpPalette.card_border, 0.35);
        CompactStyleButton(m_CmpBtnRiskMode, cash_bg, cash_bd, m_CmpPalette.amber);
    }
    else
    {
        m_CmpBtnRiskMode.Text(TRANSLATION_COMPACT_LABEL_RISK);
        if (!m_CmpEdtRisk.PropFlags()) m_CmpEdtRisk.Text(m_EdtRiskPIn.Text());
        ObjectSetString(ChartID(), m_name + "m_CmpEdtRisk", OBJPROP_TOOLTIP, TRANSLATION_COMPACT_TOOLTIP_RISK);
        CompactSetInfo(m_CmpLblRiskInfo, FormatDouble(DoubleToString(OutputRiskMoney, AccountCurrencyDigits), AccountCurrencyDigits) + " " + AccountCurrency, m_CmpPalette.muted, QL_FillBufferNote());
        CompactStyleButton(m_CmpBtnRiskMode, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    }

    // With spread adjustment on, the lines stay where the trader put them, while the order, the lot size, and the R:R use
    // the SL widened by the spread and the TP narrowed by the spread. The distances below show it as "line + spread".
    int spread_points = (int)MathRound(CurrentSpread() / _Point);

    //=== Stop-loss
    if (!m_CmpEdtSL.PropFlags()) m_CmpEdtSL.Text(m_EdtSL.Text());
    if (WarningSL != "") CompactSetInfo(m_CmpLblSLInfo, WarningSL, m_CmpPalette.warning);
    else if (sets.SLDistanceInPoints) CompactSetInfo(m_CmpLblSLInfo, DoubleToString(RealStopLossLevelFromBase(sets.StopLossLevel), _Digits), m_CmpPalette.muted); // The edit holds points - show the order's level.
    else
    {
        int sl_points = (int)MathRound(MathAbs(sets.EntryLevel - sets.StopLossLevel) / _Point);
        string sl_info = IntegerToString(sl_points);
        string sl_tooltip = "";
        if ((sets.SpreadAdjustmentSL) && (spread_points > 0))
        {
            sl_info += "+" + IntegerToString(spread_points);
            sl_tooltip = TRANSLATION_COMPACT_TOOLTIP_SL_ADJUSTED + ": " + IntegerToString(sl_points) + " + " + IntegerToString(spread_points) + " = " + IntegerToString(sl_points + spread_points) + " " + TRANSLATION_COMPACT_LABEL_POINTS;
        }
        CompactSetInfo(m_CmpLblSLInfo, sl_info + " " + TRANSLATION_COMPACT_LABEL_POINTS, m_CmpPalette.muted, sl_tooltip);
    }

    //=== Take-profit: placed by you (the edit holds the TP), or fixed R:R (the edit holds the R:R, the TP line is locked - QuickLotFixedRR.mqh)
    bool fixed_rr = sets.TPLockedOnSL;
    if (fixed_rr)
    {
        m_CmpBtnTP.Text(TRANSLATION_QL_FIXEDRR_LABEL);
        ObjectSetString(ChartID(), m_name + "m_CmpBtnTP", OBJPROP_TOOLTIP, TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_OFF);
        ObjectSetString(ChartID(), m_name + "m_CmpEdtTP", OBJPROP_TOOLTIP, TRANSLATION_QL_TOOLTIP_FIXEDRR_EDIT);
        if (!m_CmpEdtTP.PropFlags()) m_CmpEdtTP.Text(DoubleToString(sets.TPMultiplier, CountDecimalPlaces(sets.TPMultiplier)));
        color rr_bg = CompactBlend(m_CmpPalette.accent, m_CmpPalette.card_bg, m_CmpIsDark ? 0.78 : 0.86);
        color rr_bd = CompactBlend(m_CmpPalette.accent, m_CmpPalette.card_border, 0.30);
        CompactStyleButton(m_CmpBtnTP, rr_bg, rr_bd, m_CmpPalette.accent);
    }
    else
    {
        m_CmpBtnTP.Text(TRANSLATION_COMPACT_LABEL_TP);
        ObjectSetString(ChartID(), m_name + "m_CmpBtnTP", OBJPROP_TOOLTIP, TRANSLATION_QL_TOOLTIP_FIXEDRR_SWITCH_ON);
        ObjectSetString(ChartID(), m_name + "m_CmpEdtTP", OBJPROP_TOOLTIP, TRANSLATION_COMPACT_TOOLTIP_TP);
        if (!m_CmpEdtTP.PropFlags()) m_CmpEdtTP.Text(m_EdtTP.Text());
        CompactStyleButton(m_CmpBtnTP, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    }
    if (WarningTP != "") CompactSetInfo(m_CmpLblTPInfo, WarningTP, m_CmpPalette.warning);
    else if (sets.TakeProfitLevel == 0) CompactSetInfo(m_CmpLblTPInfo, "\x2014", m_CmpPalette.muted);
    else
    {
        string tp_info;
        string tp_tooltip = "";
        if (sets.TPDistanceInPoints) tp_info = DoubleToString(RealTakeProfitLevelFromBase(sets.TakeProfitLevel), _Digits); // The edit holds points - show the order's level.
        else
        {
            int tp_points = (int)MathRound(MathAbs(sets.TakeProfitLevel - sets.EntryLevel) / _Point);
            tp_info = IntegerToString(tp_points);
            if ((sets.SpreadAdjustmentTP) && (spread_points > 0) && (tp_points > spread_points)) // RealTakeProfitLevelFromBase() keeps the line's level otherwise.
            {
                tp_info += "-" + IntegerToString(spread_points);
                tp_tooltip = TRANSLATION_COMPACT_TOOLTIP_TP_ADJUSTED + ": " + IntegerToString(tp_points) + " - " + IntegerToString(spread_points) + " = " + IntegerToString(tp_points - spread_points) + " " + TRANSLATION_COMPACT_LABEL_POINTS;
            }
            tp_info += " " + TRANSLATION_COMPACT_LABEL_POINTS;
        }
        if (sets.TakeProfitsNumber > 1) tp_info += " \x00D7" + IntegerToString(sets.TakeProfitsNumber); // Multiple TPs are managed in the full view.
        if (fixed_rr) // The tooltip also gives the order's TP price.
        {
            string order_tp = TRANSLATION_QL_TOOLTIP_FIXEDRR_TP + " " + DoubleToString(RealTakeProfitLevelFromBase(sets.TakeProfitLevel), _Digits);
            if (tp_tooltip != "") tp_tooltip = order_tp + ". " + tp_tooltip;
            else tp_tooltip = order_tp;
        }
        CompactSetInfo(m_CmpLblTPInfo, tp_info, m_CmpPalette.muted, tp_tooltip);
    }

    //=== Position size and reward/risk
    m_CmpLblLotsValue.Text(FormatDouble(DoubleToString(OutputPositionSize, LotStep_digits), LotStep_digits));
    if (OutputPositionSize > OutputMaxPositionSize)
    {
        m_CmpLblLotsValue.Color(m_CmpPalette.warning); // Calculated position size is greater than maximum position size by margin.
        ObjectSetString(ChartID(), m_name + "m_CmpLblLotsValue", OBJPROP_TOOLTIP, TRANSLATION_TOOLTIP_WARNING_PS);
    }
    else
    {
        m_CmpLblLotsValue.Color(m_CmpPalette.text);
        ObjectSetString(ChartID(), m_name + "m_CmpLblLotsValue", OBJPROP_TOOLTIP, TRANSLATION_TOOLTIP_MAX_PS_BY_MARGIN);
    }
    if ((sets.TakeProfitLevel == 0) || (OutputRR == "")) CompactSetInfo(m_CmpLblRR, TRANSLATION_COMPACT_LABEL_RR + " \x2014", m_CmpPalette.muted);
    else if ((OutputRR == TRANSLATION_LABEL_WARNING_INVALID_TP) || (OutputRR == TRANSLATION_LABEL_WARNING_TOO_CLOSE)) CompactSetInfo(m_CmpLblRR, OutputRR, m_CmpPalette.warning);
    else CompactSetInfo(m_CmpLblRR, TRANSLATION_COMPACT_LABEL_RR + " " + OutputRR, m_CmpPalette.accent);

    //=== Commission: the broker's (read-only), or typed in when the broker sends none (see QuickLotCommission.mqh)
    if (m_CmpEdtCommission.ReadOnly() != CommissionFromBroker)
    {
        m_CmpEdtCommission.ReadOnly(CommissionFromBroker);
        m_CmpEdtCommission.PropFlags(0);
        StyleCompactCommission();
    }
    if (!m_CmpEdtCommission.PropFlags()) m_CmpEdtCommission.Text(m_EdtCommissionSize.Text()); // DisplayCommissionField() keeps the Main tab's field up to date.
    m_CmpLblCommissionUnit.Text(m_BtnCommissionType.Text());
    color status_color = m_CmpPalette.muted;
    if (CommissionFromBroker) status_color = m_CmpPalette.buy;
    else if (AutoCommission) status_color = m_CmpPalette.amber; // Amber: the panel relies on the typed commission.
    CompactSetInfo(m_CmpLblCommissionInfo, CommissionStatusText(), status_color);
    ObjectSetString(ChartID(), m_name + "m_CmpLblCommissionInfo", OBJPROP_TOOLTIP, CommissionStatusTooltip());
    ObjectSetString(ChartID(), m_name + "m_CmpEdtCommission", OBJPROP_TOOLTIP, CommissionStatusTooltip());

    //=== Open trades of the symbol and their R:R
    DisplayCompactPositions();

    //=== Order comment
    if (!m_CmpEdtComment.PropFlags()) m_CmpEdtComment.Text(sets.Commentary);

    //=== Current spread, in points
    m_CmpLblSpread.Text(IntegerToString(SymbolInfoInteger(SymbolForTrading, SYMBOL_SPREAD)));

    //=== Direction accents and buttons
    color dir_accent = (sets.TradeDirection == Long ? m_CmpPalette.buy : m_CmpPalette.sell);
    CompactStylePanel(m_CmpAccentBar, dir_accent, dir_accent);
    CompactStylePanel(m_CmpHeroAccent, dir_accent, dir_accent);

    // Active direction gets full vibrant fill; the other side stays readable with a subtle tinted frame.
    if (sets.TradeDirection == Long)
    {
        color buy_bd = CompactBlend(m_CmpPalette.buy, clrWhite, m_CmpIsDark ? 0.16 : 0.0);
        CompactStyleButton(m_CmpBtnBuy, m_CmpPalette.buy, buy_bd, clrWhite);
        color sell_bg = CompactBlend(m_CmpPalette.sell, m_CmpPalette.client_bg, m_CmpIsDark ? 0.82 : 0.88);
        color sell_bd = CompactBlend(m_CmpPalette.sell, m_CmpPalette.card_border, 0.45);
        color sell_tx = CompactBlend(m_CmpPalette.sell, m_CmpPalette.text, m_CmpIsDark ? 0.25 : 0.10);
        CompactStyleButton(m_CmpBtnSell, sell_bg, sell_bd, sell_tx);
    }
    else
    {
        color sell_bd = CompactBlend(m_CmpPalette.sell, clrWhite, m_CmpIsDark ? 0.16 : 0.0);
        CompactStyleButton(m_CmpBtnSell, m_CmpPalette.sell, sell_bd, clrWhite);
        color buy_bg = CompactBlend(m_CmpPalette.buy, m_CmpPalette.client_bg, m_CmpIsDark ? 0.82 : 0.88);
        color buy_bd = CompactBlend(m_CmpPalette.buy, m_CmpPalette.card_border, 0.45);
        color buy_tx = CompactBlend(m_CmpPalette.buy, m_CmpPalette.text, m_CmpIsDark ? 0.25 : 0.10);
        CompactStyleButton(m_CmpBtnBuy, buy_bg, buy_bd, buy_tx);
    }

    if (sets.ShowLines)
    {
        m_CmpBtnLines.Text(TRANSLATION_BUTTON_HIDE_LINES);
        CompactStyleButton(m_CmpBtnLines, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    }
    else
    {
        m_CmpBtnLines.Text(TRANSLATION_BUTTON_SHOW_LINES);
        color hide_bg = CompactBlend(m_CmpPalette.amber, m_CmpPalette.card_bg, m_CmpIsDark ? 0.82 : 0.88);
        color hide_bd = CompactBlend(m_CmpPalette.amber, m_CmpPalette.card_border, 0.35);
        CompactStyleButton(m_CmpBtnLines, hide_bg, hide_bd, m_CmpPalette.amber);
    }

    if (sets.EntryType == Instant)
    {
        m_CmpBtnOrderType.Text(TRANSLATION_BUTTON_ORDER_TYPE_INSTANT);
        CompactStyleButton(m_CmpBtnOrderType, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    }
    else
    {
        if (sets.EntryType == Pending) m_CmpBtnOrderType.Text(TRANSLATION_BUTTON_ORDER_TYPE_PENDING);
        else m_CmpBtnOrderType.Text(TRANSLATION_BUTTON_ORDER_TYPE_STOPLIMIT);
        color pend_bg = CompactBlend(m_CmpPalette.accent, m_CmpPalette.card_bg, m_CmpIsDark ? 0.80 : 0.88);
        color pend_bd = CompactBlend(m_CmpPalette.accent, m_CmpPalette.card_border, 0.35);
        CompactStyleButton(m_CmpBtnOrderType, pend_bg, pend_bd, m_CmpPalette.accent);
    }
}

// Auto theme follows the chart's background brightness.
bool CPositionSizeCalculator::IsCompactDark()
{
    if (CompactTheme == COMPACT_THEME_DARK) return true;
    if (CompactTheme == COMPACT_THEME_LIGHT) return false;
    uint bg = (uint)ChartGetInteger(ChartID(), CHART_COLOR_BACKGROUND);
    double luminance = 0.299 * (bg & 0xFF) + 0.587 * ((bg >> 8) & 0xFF) + 0.114 * ((bg >> 16) & 0xFF);
    return (luminance < 128);
}

string CPositionSizeCalculator::CompactCaption()
{
    if (sets.TradeDirection == Short) return "\x25BC " + COMPACT_CAPTION_NAME + " \x00B7 " + SymbolForTrading;
    return "\x25B2 " + COMPACT_CAPTION_NAME + " \x00B7 " + SymbolForTrading;
}

// Colors the dialog frame and the controls for the current view.
void CPositionSizeCalculator::ApplyViewColors()
{
    if (sets.SelectedTab != CompactTab)
    {
        RestoreFullViewChrome();
        return;
    }

    m_CmpIsDark = IsCompactDark();
    GetCompactPalette(m_CmpIsDark, m_CmpPalette);

    ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_BGCOLOR, m_CmpPalette.chrome_bg);
    ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_COLOR, m_CmpPalette.client_border);
    ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_BGCOLOR, m_CmpPalette.chrome_bg);
    ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_COLOR, m_CmpPalette.chrome_bg);
    ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BGCOLOR, m_CmpPalette.chrome_bg);
    ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BORDER_COLOR, m_CmpPalette.chrome_bg);
    ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_COLOR, m_CmpPalette.caption_text);
    ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_BGCOLOR, m_CmpPalette.client_bg);
    ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_COLOR, m_CmpPalette.client_bg);

    color dir_accent = (sets.TradeDirection == Long ? m_CmpPalette.buy : m_CmpPalette.sell);
    CompactStylePanel(m_CmpAccentBar, dir_accent, dir_accent);
    CompactStylePanel(m_CmpHeroCard, m_CmpPalette.card_bg, m_CmpPalette.card_border);
    CompactStylePanel(m_CmpHeroAccent, dir_accent, dir_accent);
    CompactStylePanel(m_CmpDivMeta, m_CmpPalette.divider, m_CmpPalette.divider);
    CompactStylePanel(m_CmpSpreadCard, m_CmpPalette.edit_bg, m_CmpPalette.card_border);
    CompactStylePanel(m_CmpPosCard, m_CmpPalette.card_bg, m_CmpPalette.card_border);

    m_CmpLblEntry.Color(m_CmpPalette.muted);
    m_CmpLblSL.Color(m_CmpPalette.muted);
    m_CmpLblLots.Color(m_CmpPalette.muted);
    m_CmpLblComment.Color(m_CmpPalette.muted);
    m_CmpLblCommission.Color(m_CmpPalette.muted);
    m_CmpLblCommissionUnit.Color(m_CmpPalette.muted);
    m_CmpLblSpreadCaption.Color(m_CmpPalette.muted);
    m_CmpLblSpread.Color(m_CmpPalette.text);
    m_CmpLblEntryInfo.Color(m_CmpPalette.muted);
    m_CmpLblRiskInfo.Color(m_CmpPalette.muted);
    m_CmpLblSLInfo.Color(m_CmpPalette.muted);
    m_CmpLblTPInfo.Color(m_CmpPalette.muted);
    m_CmpLblRR.Color(m_CmpPalette.muted);
    m_CmpLblLotsValue.Color(m_CmpPalette.text);
    CompactStyleEdit(m_CmpEdtEntry, m_CmpPalette);
    CompactStyleEdit(m_CmpEdtRisk, m_CmpPalette);
    CompactStyleEdit(m_CmpEdtSL, m_CmpPalette);
    CompactStyleEdit(m_CmpEdtTP, m_CmpPalette);
    CompactStyleEdit(m_CmpEdtComment, m_CmpPalette);
    StyleCompactCommission();
    m_CmpLblPosCaption.Color(m_CmpPalette.muted);
    m_CmpLblPosTarget.Color(m_CmpPalette.muted);
    for (int i = 0; i < QL_POSITION_ROWS; i++)
    {
        CompactStyleEdit(m_CmpEdtPosRR[i], m_CmpPalette);
        CompactStyleButton(m_CmpBtnPosTP[i], m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    }
    CompactStyleButton(m_CmpBtnLines, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    CompactStyleButton(m_CmpBtnOrderType, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    CompactStyleButton(m_CmpBtnSettings, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    CompactStyleButton(m_CmpBtnTP, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    CompactStyleButton(m_CmpBtnRiskMode, m_CmpPalette.button_bg, m_CmpPalette.button_border, m_CmpPalette.button_text);
    CompactStyleButton(m_CmpBtnBuy, m_CmpPalette.buy, m_CmpPalette.buy, clrWhite);
    CompactStyleButton(m_CmpBtnSell, m_CmpPalette.sell, m_CmpPalette.sell, clrWhite);
}

// The broker's commission can't be edited, so it is shown as plain text. The typed one is a normal edit.
void CPositionSizeCalculator::StyleCompactCommission()
{
    if (m_CmpEdtCommission.ReadOnly())
    {
        m_CmpEdtCommission.Color(m_CmpPalette.text);
        m_CmpEdtCommission.ColorBackground(m_CmpPalette.client_bg);
        m_CmpEdtCommission.ColorBorder(m_CmpPalette.client_bg);
    }
    else CompactStyleEdit(m_CmpEdtCommission, m_CmpPalette);
}

// Returns the dialog frame to the colors that the full view uses: the standard library's defaults or the dark mode set in OnInit().
void CPositionSizeCalculator::RestoreFullViewChrome()
{
    if (DetectedColorMode)
    {
        ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_BGCOLOR, CONTROLS_DIALOG_COLOR_BG);
        ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_COLOR, DARKMODE_TEXT_COLOR);
        ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_BGCOLOR, DARKMODE_BG_DARK_COLOR);
        ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_COLOR, DARKMODE_TEXT_COLOR);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BGCOLOR, DARKMODE_BG_DARK_COLOR);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BORDER_COLOR, DARKMODE_BG_DARK_COLOR);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
        ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_BGCOLOR, DARKMODE_MAIN_AREA_BG_COLOR);
        ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_COLOR, DARKMODE_MAIN_AREA_BORDER_COLOR);
    }
    else
    {
        ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_BGCOLOR, CONTROLS_DIALOG_COLOR_BG);
        ObjectSetInteger(ChartID(), m_name + "Border", OBJPROP_COLOR, CONTROLS_DIALOG_COLOR_BORDER_LIGHT);
        ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_BGCOLOR, CONTROLS_DIALOG_COLOR_BG);
        ObjectSetInteger(ChartID(), m_name + "Back", OBJPROP_COLOR, CONTROLS_DIALOG_COLOR_BORDER_DARK);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BGCOLOR, CONTROLS_DIALOG_COLOR_BG);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_BORDER_COLOR, CONTROLS_DIALOG_COLOR_BG);
        ObjectSetInteger(ChartID(), m_name + "Caption", OBJPROP_COLOR, CONTROLS_DIALOG_COLOR_CAPTION_TEXT);
        ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_BGCOLOR, CONTROLS_DIALOG_COLOR_CLIENT_BG);
        ObjectSetInteger(ChartID(), m_name + "ClientBack", OBJPROP_COLOR, CONTROLS_DIALOG_COLOR_CLIENT_BORDER);
    }
}

// Re-applies the compact colors if the chart's background switched between light and dark.
void CPositionSizeCalculator::RefreshCompactTheme()
{
    if (sets.SelectedTab != CompactTab) return;
    if (IsCompactDark() == m_CmpIsDark) return;
    ApplyViewColors();
    DisplayCompactValues();
    if (!QL_ShouldSuppressRedraw()) ChartRedraw();
}

// Clicking on an edit starts its editing process - its value should not be updated from elsewhere until editing ends.
void CPositionSizeCalculator::ProcessCompactObjectClick(const string sparam)
{
    if (sparam == m_name + "m_CmpEdtEntry") m_CmpEdtEntry.PropFlags(1);
    else if (sparam == m_name + "m_CmpEdtRisk")
    {
        m_CmpEdtRisk.PropFlags(1);
        m_CmpRiskModeSwitchTime = 0; // Fresh click into the risk box cancels any stale-switch guard.
    }
    else if (sparam == m_name + "m_CmpEdtSL") m_CmpEdtSL.PropFlags(1);
    else if (sparam == m_name + "m_CmpEdtTP") m_CmpEdtTP.PropFlags(1);
    else if (sparam == m_name + "m_CmpEdtComment") m_CmpEdtComment.PropFlags(1);
    else if ((sparam == m_name + "m_CmpEdtCommission") && (!m_CmpEdtCommission.ReadOnly())) m_CmpEdtCommission.PropFlags(1); // A read-only edit never gets an end-edit event.
}

void CPositionSizeCalculator::SwitchToFullView()
{
    sets.SelectedTab = MainTab;
    HideCompact(); // Also brings back the tab buttons.
    HideRisk();
    HideMargin();
    HideSwaps();
    HideTrading();
    ApplyViewColors();
    MoveAndResize();
    ShowMain();
    RefreshValues();
}

void CPositionSizeCalculator::SwitchToCompactView()
{
    HideMain();
    HideRisk();
    HideMargin();
    HideSwaps();
    HideTrading();
    sets.SelectedTab = CompactTab;
    ApplyViewColors();
    MoveAndResize();
    ShowCompact();
    RefreshValues();
}

// BUY/SELL. The trade direction in Position Sizer follows the SL line (below the entry = buy, above = sell), so the lines are put
// on the correct sides for the requested direction first: a level on the wrong side is mirrored to the right side at the same
// distance, while a level that is already on the right side stays where the trader put it. Nothing is sent if the result doesn't match.
void CPositionSizeCalculator::ExecuteCompactTrade(const TRADE_DIRECTION direction)
{
    string button = TRANSLATION_COMPACT_BUTTON_BUY;
    if (direction == Short) button = TRANSLATION_COMPACT_BUTTON_SELL;

    RefreshValues(); // Levels and direction exactly as the lines are now.

    if (((ShowATROptions) && (sets.ATRMultiplierSL > 0)) || (sets.EntryType == StopLimit))
    {
        // ATR-based stop-loss and stop-limit orders have extra levels that the standard direction switch takes care of.
        if (sets.TradeDirection != direction) SwitchEntryDirection();
    }
    else
    {
        double entry = sets.EntryLevel;
        if (sets.EntryType == Instant)
        {
            if (direction == Long) entry = SymbolInfoDouble(SymbolForTrading, SYMBOL_ASK);
            else entry = SymbolInfoDouble(SymbolForTrading, SYMBOL_BID);
        }
        if (entry <= 0)
        {
            Alert(PANEL_NAME + ": " + button + " " + TRANSLATION_COMPACT_MESSAGE_NOT_SENT_NO_PRICE);
            return;
        }
        double side = 1; // Take-profit side relative to the entry: above for buys. The stop-loss goes to the opposite side.
        if (direction == Short) side = -1;

        double sl = sets.StopLossLevel;
        if ((sl - entry) * side >= 0) sl = NormalizeDouble(entry - side * MathAbs(sets.EntryLevel - sl), _Digits);
        double tp = sets.TakeProfitLevel;
        if ((tp != 0) && ((tp - entry) * side <= 0)) tp = NormalizeDouble(entry + side * MathAbs(sets.EntryLevel - tp), _Digits);
        for (int i = 1; i < sets.TakeProfitsNumber; i++)
        {
            if ((sets.TP[i] != 0) && ((sets.TP[i] - entry) * side <= 0)) sets.TP[i] = NormalizeDouble(entry + side * MathAbs(sets.EntryLevel - sets.TP[i]), _Digits);
            ObjectSetDouble(ChartID(), ObjectPrefix + "TakeProfitLine" + IntegerToString(i), OBJPROP_PRICE, sets.TP[i]);
        }

        sets.TradeDirection = direction;
        if (sets.EntryType == Instant) sets.EntryLevel = entry;
        sets.StopLossLevel = sl;
        if (sets.SLDistanceInPoints) sets.StopLoss = (int)MathRound(MathAbs(entry - sl) / _Point);
        ObjectSetDouble(ChartID(), ObjectPrefix + "StopLossLine", OBJPROP_PRICE, sl);
        if (tp != 0)
        {
            sets.TakeProfitLevel = tp;
            if (sets.TPDistanceInPoints) sets.TakeProfit = (int)MathRound(MathAbs(tp - entry) / _Point);
            ObjectSetDouble(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_PRICE, tp);
        }
        RefreshValues();
    }

    // Final check: DoTrade() opens a sell only if the stop-loss is above the entry (and uses the panel's direction for pending orders).
    bool sl_on_correct_side = (sets.StopLossLevel < sets.EntryLevel);
    if (direction == Short) sl_on_correct_side = (sets.StopLossLevel > sets.EntryLevel);
    if ((sets.TradeDirection != direction) || (!sl_on_correct_side))
    {
        Alert(PANEL_NAME + ": " + button + " " + TRANSLATION_COMPACT_MESSAGE_NOT_SENT_WRONG_SIDE);
        return;
    }
    Print(PANEL_NAME + ": " + button + " - entry ", DoubleToString(sets.EntryLevel, _Digits), ", SL ", DoubleToString(sets.StopLossLevel, _Digits), ", TP ", DoubleToString(sets.TakeProfitLevel, _Digits), ".");
    ChartRedraw();
    DoTrade(); // Asks for confirmation if it's enabled in the Trading tab.
}

void CPositionSizeCalculator::OnClickBtnCmpBuy()
{
    ExecuteCompactTrade(Long);
}

void CPositionSizeCalculator::OnClickBtnCmpSell()
{
    ExecuteCompactTrade(Short);
}

void CPositionSizeCalculator::OnClickBtnCmpLines()
{
    OnClickBtnLines();
    DisplayCompactValues();
}

// The compact view switches only between Instant and Pending. Stop Limit orders can be set up in the full view.
void CPositionSizeCalculator::OnClickBtnCmpOrderType()
{
    if (sets.EntryType != Instant) sets.EntryType = StopLimit; // OnClickBtnOrderType() switches from Stop Limit to Instant.
    OnClickBtnOrderType();
}

void CPositionSizeCalculator::OnClickBtnCmpSettings()
{
    SwitchToFullView();
}

// Switches between placing the TP yourself and the fixed R:R (QuickLotFixedRR.mqh). The same switch as the Main tab's Lock checkbox.
void CPositionSizeCalculator::OnClickBtnCmpTP()
{
    m_CmpEdtTP.PropFlags(0); // The edit changes meaning (TP <-> R:R), so it gets refilled.
    m_ChkTPLockedOnSL.Checked(!sets.TPLockedOnSL);
    OnChangeChkTPLockedOnSL(); // Moves the TP for the fixed R:R, locks or unlocks the TP line, and remembers the mode.
    DisplayCompactValues();
    ChartRedraw();
}

// Switches between % and cash. CalculateRiskAndPositionSize() keeps sets.Risk and sets.MoneyRisk both current, so the risk
// stays the same (going to % rounds it to 2 decimals). Also becomes this MT5's default for new charts.
void CPositionSizeCalculator::OnClickBtnCmpRiskMode()
{
    if (HideMoneyAndPointsValues) return; // Money values are hidden on purpose.
    string how = "Risk % / cash button";
    if (sets.UseMoneyInsteadOfPercentage)
    {
        // A cash amount below 0.01% of the account rounds to 0%. Refusing then left the panel stuck in cash mode
        // (a mistyped 0.50 USD), so start from the Risk input (0.5%) instead.
        if (sets.Risk < 0.01)
        {
            sets.Risk = DefaultRisk;
            how += ", the cash amount was too small to convert, so it starts from the Risk input";
        }
        sets.UseMoneyInsteadOfPercentage = false;
    }
    else
    {
        if (sets.MoneyRisk <= 0) // The account size isn't known yet.
        {
            Print(PANEL_NAME + ": Risk % / cash button ignored - the account size isn't known yet.");
            return;
        }
        sets.UseMoneyInsteadOfPercentage = true;
    }
    // If the risk box was being typed in, MT5 may report the end of that edit after this click. Remember the pre-switch
    // and post-switch text so OnEndEditCmpRisk() ignores only that stale event and never drops a newly typed value.
    bool was_editing = m_CmpEdtRisk.PropFlags();
    if (was_editing)
    {
        m_CmpRiskModeSwitchOldText = m_CmpEdtRisk.Text();
        m_CmpRiskModeSwitchTime = GetTickCount64();
    }
    else
    {
        m_CmpRiskModeSwitchTime = 0;
        m_CmpRiskModeSwitchOldText = "";
        m_CmpRiskModeSwitchNewText = "";
    }
    m_CmpEdtRisk.PropFlags(0); // Show the amount in the new mode.
    sets.RiskFromPositionSize = false;
    CalculateRiskAndPositionSize();
    DisplayValues();
    if (was_editing) m_CmpRiskModeSwitchNewText = m_CmpEdtRisk.Text();
    SaveRiskDefault(how);
}

// Returns true if a number typed into the cash risk box looks like a % (10 or less, and under 0.05% of the account as cash)
// and the trader confirms they meant a %. Typing 0.5 there used to set a 0.50 USD risk and the minimum lot on every trade.
bool CPositionSizeCalculator::ConfirmCashNotPercent(string text)
{
    if ((MQLInfoInteger(MQL_TESTER)) || (AccSize <= 0)) return false;
    StringReplace(text, ",", ".");
    double value = StringToDouble(text);
    if ((value <= 0) || (value > 10) || (value / AccSize * 100 >= 0.05)) return false;
    string amount = DoubleToString(value, 2);
    string message = TRANSLATION_LABEL_RISK + " " + amount + " " + AccountCurrency + " " + TRANSLATION_QL_RISK_TINY_CASH + " (" + DoubleToString(value / AccSize * 100, 3) + "%).\n\n"
                   + TRANSLATION_QL_RISK_MEANT_PERCENT + " " + amount + "%?\n\n"
                   + TRANSLATION_QL_RISK_YES + " " + amount + "% (" + FormatDouble(DoubleToString(AccSize * value / 100, AccountCurrencyDigits), AccountCurrencyDigits) + " " + AccountCurrency + ")\n"
                   + TRANSLATION_QL_RISK_NO + " " + amount + " " + AccountCurrency;
    bool percent = (MessageBox(message, PANEL_NAME, MB_YESNO | MB_ICONQUESTION) == IDYES);
    string answer = "No, keep " + amount + " " + AccountCurrency;
    if (percent) answer = "Yes, " + amount + "%";
    Print(PANEL_NAME + ": " + amount + " was typed in the cash risk box - asked \"Did you mean " + amount + "%?\": " + answer + ".");
    return percent;
}

// Adds a TP line when the compact view is loaded without one. Waits until the entry and stop-loss levels are available.
void CPositionSizeCalculator::ProcessCompactAutoTP()
{
    if (!CompactAutoTPPending) return;
    if ((tEntryLevel <= 0) || (tStopLossLevel <= 0) || (tEntryLevel == tStopLossLevel)) return; // Data not ready yet.
    CompactAutoTPPending = false;
    if ((sets.SelectedTab != CompactTab) || (sets.TakeProfitLevel != 0)) return;
    ProcessTPChange(true);
}

void CPositionSizeCalculator::OnClickBtnCompactView()
{
    SwitchToCompactView();
}

// Compact edits pass their values to the Main tab's edits and reuse their handlers.
void CPositionSizeCalculator::OnEndEditCmpEntry()
{
    m_CmpEdtEntry.PropFlags(0); // Reset the 'being edited' flag.
    m_EdtEntryLevel.Text(m_CmpEdtEntry.Text());
    OnEndEditEdtEntryLevel();
    DisplayCompactValues();
}

void CPositionSizeCalculator::OnEndEditCmpRisk()
{
    m_CmpEdtRisk.PropFlags(0); // Reset the 'being edited' flag.
    string edited_text = m_CmpEdtRisk.Text();
    if ((m_CmpRiskModeSwitchTime > 0) && (GetTickCount64() - m_CmpRiskModeSwitchTime < 1000) &&
        ((edited_text == m_CmpRiskModeSwitchOldText) || (edited_text == m_CmpRiskModeSwitchNewText))) // Stale: see OnClickBtnCmpRiskMode().
    {
        m_CmpRiskModeSwitchTime = 0;
        m_CmpRiskModeSwitchOldText = "";
        m_CmpRiskModeSwitchNewText = "";
        Print(PANEL_NAME + ": ignored \"" + edited_text + "\" in the risk box - the Risk % / cash button was pressed while it was being typed in.");
        DisplayCompactValues();
        return;
    }
    m_CmpRiskModeSwitchTime = 0;
    m_CmpRiskModeSwitchOldText = "";
    m_CmpRiskModeSwitchNewText = "";
    if ((sets.UseMoneyInsteadOfPercentage) && (!HideMoneyAndPointsValues))
    {
        if (ConfirmCashNotPercent(m_CmpEdtRisk.Text())) // A % typed into the cash box: risk that % instead.
        {
            m_EdtRiskPIn.Text(m_CmpEdtRisk.Text());
            OnEndEditEdtRiskPIn(); // Switches to % and saves it as this MT5's default.
            DisplayCompactValues();
            return;
        }
        m_EdtRiskMIn.Text(m_CmpEdtRisk.Text());
        OnEndEditEdtRiskMIn();
    }
    else
    {
        m_EdtRiskPIn.Text(m_CmpEdtRisk.Text());
        OnEndEditEdtRiskPIn();
    }
    DisplayCompactValues();
}

void CPositionSizeCalculator::OnEndEditCmpSL()
{
    m_CmpEdtSL.PropFlags(0); // Reset the 'being edited' flag.
    m_EdtSL.Text(m_CmpEdtSL.Text());
    OnEndEditEdtSL();
    DisplayCompactValues();
}

void CPositionSizeCalculator::OnEndEditCmpTP()
{
    m_CmpEdtTP.PropFlags(0); // Reset the 'being edited' flag.
    if (sets.TPLockedOnSL) // Fixed R:R: the edit holds the R:R, which is the Main tab's TP multiplier.
    {
        m_EdtTPMultiplier.Text(m_CmpEdtTP.Text());
        OnEndEditEdtTPMultiplier(); // Also moves the TP and remembers the R:R.
    }
    else
    {
        m_EdtTP.Text(m_CmpEdtTP.Text());
        OnEndEditEdtTP();
    }
    DisplayCompactValues();
}

void CPositionSizeCalculator::OnEndEditCmpComment()
{
    m_CmpEdtComment.PropFlags(0); // Reset the 'being edited' flag.
    m_EdtCommentary.Text(m_CmpEdtComment.Text()); // Keep the Trading tab's field in sync.
    OnEndEditEdtCommentary();
}

void CPositionSizeCalculator::OnEndEditCmpCommission()
{
    m_CmpEdtCommission.PropFlags(0); // Reset the 'being edited' flag.
    if (CommissionFromBroker) return; // The broker's commission is in use - it cannot be changed.
    m_EdtCommissionSize.Text(m_CmpEdtCommission.Text());
    OnEndEditEdtCommissionSize(); // Also remembers the commission for this symbol.
    DisplayCommissionField(); // Formats the value even if it didn't change.
    DisplayCompactValues();
}
//+------------------------------------------------------------------+
