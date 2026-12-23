//+------------------------------------------------------------------+
//|                                               QuickLot Panel.mq5 |
//|                                  Copyright © 2026, EarnForex.com |
//|                                       https://www.earnforex.com/ |
//+------------------------------------------------------------------+
// QuickLot Panel - a modified version of Position Sizer 3.16c by EarnForex.com (Apache License 2.0).
// Changes: renamed, compact view added (CompactView.mqh), separate settings folder and object prefix.
#property copyright "EarnForex.com"
#property link      "https://www.earnforex.com/metatrader-expert-advisors/Position-Sizer/"
#property icon      "EF-Icon-64x64px.ico"
#define PANEL_NAME "QuickLot Panel"
#define VERSION "1.38"
#property version VERSION
#define QL_STANDBY_EVENT_ID 7701
#define QL_STANDBY_GV       "SCH_QL_STATE_"
#define QL_FACTORY_RISK 0.5 // The DefaultRisk input as shipped. Any other value was changed on purpose and wins over the remembered risk.
#define QL_FACTORY_TP_MULTIPLIER 1 // The TP_Multiplier input as shipped. Like the risk, any other value wins over the remembered fixed R:R.

#include "Translations\English.mqh"
//#include "Translations\Arabic.mqh"
//#include "Translations\Chinese.mqh"
//#include "Translations\ChineseTraditional.mqh" // Contributed by fxchess.
//#include "Translations\Japanese.mqh" // Contributed by Satoru Hoshino.
//#include "Translations\Portuguese.mqh" // Contributed by Matheus Sevaroli.
//#include "Translations\Russian.mqh"
//#include "Translations\Spanish.mqh"
//#include "Translations\Ukrainian.mqh"

#property description DESCRIPTION_LINE_1
#property description DESCRIPTION_LINE_2
#property description DESCRIPTION_LINE_3
#property description DESCRIPTION_LINE_4
#property description "\r\nBased on Position Sizer 3.16c by EarnForex.com."

#include "Position Sizer.mqh"
#include "CompactView.mqh"
#include "QuickLotCommission.mqh"
#include "QuickLotPositions.mqh"
#include "QuickLotRiskDefault.mqh"
#include "QuickLotFixedRR.mqh"
#include "QuickLotTrading.mqh"
#include "Position Sizer Trading.mqh"
#include "TesterSupport.mqh"

// Default values for settings:
double EntryLevel = 0;
double StopLossLevel = 0;
double TakeProfitLevel = 0;
double StopPriceLevel = 0;
string PanelCaption = "";
string PanelCaptionBase = "";

input group INPUT_GROUP_DESCRIPTION_COMPACTNESS
input(name=INPUT_DESCRIPTION_ShowMainLineLabels) bool ShowMainLineLabels = true; // ShowMainLineLabels: Show point distance for TP/SL near lines?
input(name=INPUT_DESCRIPTION_ShowAdditionalSLLabel) bool ShowAdditionalSLLabel = false; // ShowAdditionalSLLabel: Show SL $/% label?
input(name=INPUT_DESCRIPTION_ShowAdditionalTPLabel) bool ShowAdditionalTPLabel = false; // ShowAdditionalTPLabel: Show TP $/% + R/R label?
input(name=INPUT_DESCRIPTION_ShowAdditionalEntryLabel) bool ShowAdditionalEntryLabel = false; // ShowAdditionalEntryLabel: Show Position Size label?
input(name=INPUT_DESCRIPTION_DrawTextAsBackground) bool DrawTextAsBackground = false; // DrawTextAsBackground: Draw label objects as background?
input(name=INPUT_DESCRIPTION_HideAccSize) bool HideAccSize = false; // HideAccSize: Hide account size?
input(name=INPUT_DESCRIPTION_HideMoneyAndPointsValues) bool HideMoneyAndPointsValues = false; // HideMoneyAndPointsValues: Hide money and points values?
input(name=INPUT_DESCRIPTION_ShowPointValue) bool ShowPointValue = false; // ShowPointValue: Show point value?
input(name=INPUT_DESCRIPTION_ShowMaxPSButton) bool ShowMaxPSButton = false; // ShowMaxPSButton: Show Max Position Size button?
input(name=INPUT_DESCRIPTION_StartPanelMinimized) bool StartPanelMinimized = false; // StartPanelMinimized: Start the panel minimized?
input(name=INPUT_DESCRIPTION_ShowATROptions) bool ShowATROptions = false; // ShowATROptions: If true, SL and TP can be set via ATR.
input(name=INPUT_DESCRIPTION_ShowMaxParametersOnTrading) bool ShowMaxParametersOnTrading = true; // Show max parameters on Trading tab?
input(name=INPUT_DESCRIPTION_ShowFusesOnTrading) bool ShowFusesOnTrading = true; // Show trading "fuses" on Trading tab?
input(name=INPUT_DESCRIPTION_ShowCheckboxesOnTrading) bool ShowCheckboxesOnTrading = true; // Show checkboxes on Trading tab?
input(name=INPUT_DESCRIPTION_HideEntryLineOnInstant) bool HideEntryLineOnInstant = false; // Hide Entry line for Instant orders?
input(name=INPUT_DESCRIPTION_ShowAdditionalMarginSettings) bool ShowAdditionalMarginSettings = false; // Show additional margin settings/info?
input(name=INPUT_DESCRIPTION_AdditionalTradeButtons) ADDITIONAL_TRADE_BUTTONS AdditionalTradeButtons = ADDITIONAL_TRADE_BUTTONS_NONE; // Additional Trade buttons:
input bool StartInCompactView = true; // StartInCompactView: Start with the compact view (new charts)?
input COMPACT_THEME CompactTheme = COMPACT_THEME_AUTO; // CompactTheme: Color theme of the compact view.
input bool CompactAutoTP = true; // CompactAutoTP: Add a TP (TP Multiplier x SL) when the compact view loads without one?
input group INPUT_GROUP_DESCRIPTION_FONTS
input(name=INPUT_DESCRIPTION_sl_label_font_color) color sl_label_font_color = clrRed; // SL Label Color
input(name=INPUT_DESCRIPTION_tp_label_font_color) color tp_label_font_color = clrLimeGreen; // TP Label Color
input(name=INPUT_DESCRIPTION_sp_label_font_color) color sp_label_font_color = clrPurple; // Stop Price Label Color
input(name=INPUT_DESCRIPTION_entry_label_font_color) color entry_label_font_color = clrDodgerBlue; // Entry Label Font Color
input(name=INPUT_DESCRIPTION_font_size) uint font_size = 13; // Labels Font Size
input(name=INPUT_DESCRIPTION_font_face) string font_face = "Courier"; // Labels Font Face
input group INPUT_GROUP_DESCRIPTION_LINES
input(name=INPUT_DESCRIPTION_entry_line_color) color entry_line_color = clrDodgerBlue; // Entry Line Color
input(name=INPUT_DESCRIPTION_stoploss_line_color) color stoploss_line_color = clrRed; // Stop-Loss Line Color
input(name=INPUT_DESCRIPTION_takeprofit_line_color) color takeprofit_line_color = clrLimeGreen; // Take-Profit Line Color
input(name=INPUT_DESCRIPTION_stopprice_line_color) color stopprice_line_color = clrPurple; // Stop Price Line Color
input(name=INPUT_DESCRIPTION_be_line_color) color be_line_color = clrNONE; // BE Line Color
input(name=INPUT_DESCRIPTION_entry_line_style) ENUM_LINE_STYLE entry_line_style = STYLE_SOLID; // Entry Line Style
input(name=INPUT_DESCRIPTION_stoploss_line_style) ENUM_LINE_STYLE stoploss_line_style = STYLE_SOLID; // Stop-Loss Line Style
input(name=INPUT_DESCRIPTION_takeprofit_line_style) ENUM_LINE_STYLE takeprofit_line_style = STYLE_SOLID; // Take-Profit Line Style
input(name=INPUT_DESCRIPTION_stopprice_line_style) ENUM_LINE_STYLE stopprice_line_style = STYLE_DOT; // Stop Price Line Style
input(name=INPUT_DESCRIPTION_be_line_style) ENUM_LINE_STYLE be_line_style = STYLE_DOT; // BE Line Style
input(name=INPUT_DESCRIPTION_entry_line_width) uint entry_line_width = 2; // Entry Line Width
input(name=INPUT_DESCRIPTION_stoploss_line_width) uint stoploss_line_width = 2; // Stop-Loss Line Width
input(name=INPUT_DESCRIPTION_takeprofit_line_width) uint takeprofit_line_width = 2; // Take-Profit Line Width
input(name=INPUT_DESCRIPTION_stopprice_line_width) uint stopprice_line_width = 1; // Stop Price Line Width
input(name=INPUT_DESCRIPTION_be_line_width) uint be_line_width = 1; // BE Line Width
input group INPUT_GROUP_DESCRIPTION_DEFAULTS
input(name=INPUT_DESCRIPTION_DefaultTradeDirection) TRADE_DIRECTION DefaultTradeDirection = Long; // TradeDirection: Default trade direction.
input(name=INPUT_DESCRIPTION_DefaultSL) int DefaultSL = 0; // SL: Default stop-loss value, in points.
input(name=INPUT_DESCRIPTION_DefaultTP) int DefaultTP = 0; // TP: Default take-profit value, in points.
input(name=INPUT_DESCRIPTION_DefaultStopLimitDistance) int DefaultStopLimitDistance = 0; // Default stop-limit price distance, in points.
input(name=INPUT_DESCRIPTION_DefaultTakeProfitsNumber) int DefaultTakeProfitsNumber = 1; // TakeProfitsNumber: More than 1 target to split trades.
input(name=INPUT_DESCRIPTION_DefaultEntryType) ENTRY_TYPE DefaultEntryType = Instant; // EntryType: Instant, Pending, or StopLimit.
input(name=INPUT_DESCRIPTION_DefaultShowLines) bool DefaultShowLines = true; // ShowLines: Show the lines by default?
input(name=INPUT_DESCRIPTION_DefaultLinesSelected) bool DefaultLinesSelected = true; // LinesSelected: SL/TP (Entry in Pending) lines selected.
input(name=INPUT_DESCRIPTION_DefaultATRPeriod) int DefaultATRPeriod = 14; // ATRPeriod: Default ATR period.
input(name=INPUT_DESCRIPTION_DefaultATRMultiplierSL) double DefaultATRMultiplierSL = 0; // ATRMultiplierSL: Default ATR multiplier for SL.
input(name=INPUT_DESCRIPTION_DefaultATRMultiplierTP) double DefaultATRMultiplierTP = 0; // ATRMultiplierTP: Default ATR multiplier for TP.
input(name=INPUT_DESCRIPTION_DefaultATRTimeframe) ENUM_TIMEFRAMES DefaultATRTimeframe = PERIOD_CURRENT; // ATRTimeframe: Default timeframe for ATR.
// On by default in QuickLot Panel. Renamed from DefaultSpreadAdjustmentSL/TP so that charts already running the EA pick up the new default.
input(name=INPUT_DESCRIPTION_DefaultSpreadAdjustmentSL) bool SpreadAdjustSL = true; // SpreadAdjustmentSL: Adjust SL by Spread value.
input(name=INPUT_DESCRIPTION_DefaultSpreadAdjustmentTP) bool SpreadAdjustTP = true; // SpreadAdjustmentTP: Adjust TP by Spread value.
input(name=INPUT_DESCRIPTION_DefaultCommission) double DefaultCommission = 0; // Commission: Default one-way commission per 1 lot.
input(name=INPUT_DESCRIPTION_DefaultCommissionType) COMMISSION_TYPE DefaultCommissionType = COMMISSION_CURRENCY; // CommissionType: Default commission type.
input(name=INPUT_DESCRIPTION_AutoCommission) bool AutoCommission = true; // AutoCommission: Get commission rules from the broker's server?
input(name=INPUT_DESCRIPTION_DefaultAccountButton) ACCOUNT_BUTTON DefaultAccountButton = Balance; // AccountButton: Balance/Equity/Balance-CPR
input(name=INPUT_DESCRIPTION_DefaultRisk) double DefaultRisk = QL_FACTORY_RISK; // Risk: Initial risk tolerance in percentage points
input(name=INPUT_DESCRIPTION_DefaultMoneyRisk) double DefaultMoneyRisk = 0; // MoneyRisk: If > 0, money risk tolerance in currency.
input(name=INPUT_DESCRIPTION_DefaultPositionSize) double DefaultPositionSize = 0; // PositionSize: If > 0, position size in lots.
input(name=INPUT_DESCRIPTION_DefaultIncludeOrders) INCLUDE_ORDERS DefaultIncludeOrders = INCLUDE_ORDERS_ALL; // IncludeOrders: Include which orders for portfolio risk?
input(name=INPUT_DESCRIPTION_DefaultIgnoreOrdersWithoutSL) bool DefaultIgnoreOrdersWithoutSL = false; // IgnoreOrdersWithoutSL: Ignore orders w/o SL in portfolio risk.
input(name=INPUT_DESCRIPTION_DefaultIgnoreOrdersWithoutTP) bool DefaultIgnoreOrdersWithoutTP = false; // IgnoreOrdersWithoutTP: Ignore orders w/o TP in portfolio risk.
input(name=INPUT_DESCRIPTION_DefaultIncludeSymbols) INCLUDE_SYMBOLS DefaultIncludeSymbols = INCLUDE_SYMBOLS_ALL; // IncludeSymbols: Include trades in which symbols for portfolio risk?
input(name=INPUT_DESCRIPTION_DefaultIncludeDirections) INCLUDE_DIRECTIONS DefaultIncludeDirections = INCLUDE_DIRECTIONS_ALL; // IncludeDirections: Include which directions for portfolio risk?
input(name=INPUT_DESCRIPTION_DefaultCustomLeverage) double DefaultCustomLeverage = 0; // CustomLeverage: Default custom leverage for Margin tab.
input(name=INPUT_DESCRIPTION_DefaultMagicNumber) int DefaultMagicNumber = 2022052714; // MagicNumber: Default magic number for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultCommentary) string DefaultCommentary = ""; // Commentary: Default order comment for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultCommentAutoSuffix) bool DefaultCommentAutoSuffix = false; // AutoSuffix: Automatic suffix for order comment in Trading tab.
input(name=INPUT_DESCRIPTION_DefaultCommentBalance) bool DefaultCommentBalance = false; // CommentBalance: Add current balance in front of order comment?
input bool CommentTimeframe = true; // CommentTimeframe: Start order comments with the chart's timeframe (e.g. H1)?
input int FillMarginPercent = 25; // FillMarginPercent: Room for the fill in a market order's size, % of the largest half-second move against it in the last minute (0 = none).
input bool TrimAfterFill = false; // TrimAfterFill: If a market order's risk at the fill is above the risk set, close the extra lots?
input(name=INPUT_DESCRIPTION_DefaultDisableTradingWhenLinesAreHidden) bool DefaultDisableTradingWhenLinesAreHidden = false; // DisableTradingWhenLinesAreHidden: for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxSlippage) int DefaultMaxSlippage = 0; // MaxSlippage: Maximum slippage for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxSpread) int DefaultMaxSpread = 0; // MaxSpread: Maximum spread for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxEntrySLDistance) int DefaultMaxEntrySLDistance = 0; // MaxEntrySLDistance: Maximum entry/SL distance for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMinEntrySLDistance) int DefaultMinEntrySLDistance = 0; // MinEntrySLDistance: Minimum entry/SL distance for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxRiskPercentage) double DefaultMaxRiskPercentage = 0; // MaxRiskPercentage: Maximum risk % for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxMarginPerc) double DefaultMaxMarginPerc = 0; // MaxMarginPerc: Maximum margin % for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxPositionSizeTotal) double DefaultMaxPositionSizeTotal = 0; // Maximum position size total for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultMaxPositionSizePerSymbol) double DefaultMaxPositionSizePerSymbol = 0; // Maximum position size per symbol for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultSubtractOPV) bool DefaultSubtractOPV = false; // SubtractOPV: Subtract open positions volume (Trading tab).
input(name=INPUT_DESCRIPTION_DefaultSubtractPOV) bool DefaultSubtractPOV = false; // SubtractPOV: Subtract pending orders volume (Trading tab).
input(name=INPUT_DESCRIPTION_DefaultDoNotApplyStopLoss) bool DefaultDoNotApplyStopLoss = false; // DoNotApplyStopLoss: Don't apply SL for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultDoNotApplyTakeProfit) bool DefaultDoNotApplyTakeProfit = false; // DoNotApplyTakeProfit: Don't apply TP for Trading tab.
input(name=INPUT_DESCRIPTION_DefaultAskForConfirmation) bool DefaultAskForConfirmation = false; // AskForConfirmation: Ask for confirmation for Trading tab. QuickLot: off - BUY / SELL send at once, so the size fits the price.
input(name=INPUT_DESCRIPTION_DefaultPanelPositionX) int DefaultPanelPositionX = 0; // PanelPositionX: Panel's X coordinate.
input(name=INPUT_DESCRIPTION_DefaultPanelPositionY) int DefaultPanelPositionY = 15; // PanelPositionY: Panel's Y coordinate.
input(name=INPUT_DESCRIPTION_DefaultPanelPositionCorner) ENUM_BASE_CORNER DefaultPanelPositionCorner = CORNER_LEFT_UPPER; // PanelPositionCorner: Panel's corner.
input(name=INPUT_DESCRIPTION_DefaultTPLockedOnSL) bool DefaultTPLockedOnSL = false; // TPLockedOnSL: Lock TP to (multiplied) SL distance.
input(name=INPUT_DESCRIPTION_DefaultTrailingStop) int DefaultTrailingStop = 0; // TrailingStop: For the Trading tab.
input(name=INPUT_DESCRIPTION_DefaultBreakEven) int DefaultBreakEven = 0; // BreakEven: For the Trading tab.
input(name=INPUT_DESCRIPTION_DefaultExpiryMinutes) int DefaultExpiryMinutes = 0; // ExpiryMinutes: Pending order expiration in minutes. Min = 2.
input(name=INPUT_DESCRIPTION_DefaultMaxNumberOfTradesTotal) int DefaultMaxNumberOfTradesTotal = 0; // MaxNumberOfTradesTotal: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultMaxNumberOfTradesPerSymbol) int DefaultMaxNumberOfTradesPerSymbol = 0; // MaxNumberOfTradesPerSymbol: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultMaxRiskTotal) double DefaultMaxRiskTotal = 0; // MaxRiskTotal: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultMaxRiskPerSymbol) double DefaultMaxRiskPerSymbol = 0; // MaxRiskPerSymbol: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultMaxMarginPercTotal) double DefaultMaxMarginPercTotal = 0; // MaxMarginPercTotal: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultMaxMarginPercPerSymbol) double DefaultMaxMarginPercPerSymbol = 0; // MaxMarginPercPerSymbol: For the Trading tab. 0 - no limit.
input(name=INPUT_DESCRIPTION_DefaultSLDistanceInPoints) bool DefaultSLDistanceInPoints = false; // SLDistanceInPoints: SL distance in points instead of a level.
input(name=INPUT_DESCRIPTION_DefaultTPDistanceInPoints) bool DefaultTPDistanceInPoints = false; // TPDistanceInPoints: TP distance in points instead of a level.
input(name=INPUT_DESCRIPTION_DefaultStopLimitDistanceInPoints) bool DefaultStopLimitDistanceInPoints = false; // StopLimitDistanceInPoints: Stop-limit price distance in points.
input(name=INPUT_DESCRIPTION_DefaultMarginUtilizationBase) MARGIN_UTILIZATION_BASE DefaultMarginUtilizationBase = MUB_BALANCE; // Margin utilization base.
input(name=INPUT_DESCRIPTION_DefaultMUBStartingBalance) double DefaultMUBStartingBalance = 0; // Starting balance for margin utilization base.
input group INPUT_GROUP_DESCRIPTION_KEYBOARD_SHORTCUTS
input bool EnableHotkeys = false; // EnableHotkeys: Turn on the keyboard shortcuts below? (Off: no key does anything.)
input string ____ = INPUT_DESCRIPTION_____;
input(name=INPUT_DESCRIPTION_TradeHotKey) string TradeHotKey = "Shift+T"; // TradeHotKey: Execute a trade.
input(name=INPUT_DESCRIPTION_SwitchOrderTypeHotKey) string SwitchOrderTypeHotKey = "O"; // SwitchOrderTypeHotKey: Switch order type.
input(name=INPUT_DESCRIPTION_SwitchEntryDirectionHotKey) string SwitchEntryDirectionHotKey = "TAB"; // SwitchEntryDirectionHotKey: Switch entry direction.
input(name=INPUT_DESCRIPTION_SwitchHideShowLinesHotKey) string SwitchHideShowLinesHotKey = "H"; // SwitchHideShowLinesHotKey: Switch Hide/Show lines.
input(name=INPUT_DESCRIPTION_SetStopLossHotKey) string SetStopLossHotKey = "S"; // SetStopLossHotKey: Set SL to where mouse pointer is.
input(name=INPUT_DESCRIPTION_SetTakeProfitHotKey) string SetTakeProfitHotKey = "P"; // SetTakeProfitHotKey: Set TP to where mouse pointer is.
input(name=INPUT_DESCRIPTION_SetEntryHotKey) string SetEntryHotKey = "E"; // SetEntryHotKey: Set Entry to where mouse pointer is.
input(name=INPUT_DESCRIPTION_MinimizeMaximizeHotkey) string MinimizeMaximizeHotkey = "`"; // MinimizeMaximizeHotkey: Minimize/maximize the panel.
input(name=INPUT_DESCRIPTION_SwitchSLPointsLevelHotKey) string SwitchSLPointsLevelHotKey = "Shift+S"; // SwitchSLPointsLevelHotKey: Switch SL between points and level.
input(name=INPUT_DESCRIPTION_SwitchTPPointsLevelHotKey) string SwitchTPPointsLevelHotKey = "Shift+P"; // SwitchTPPointsLevelHotKey: Switch TP between points and level.
input(name=INPUT_DESCRIPTION_SwitchStopLimitPointsLevelHotKey) string SwitchStopLimitPointsLevelHotKey = "Shift+L"; // SwitchStopLimitPointsLevelHotKey: Switch stop-limit price between points and level.
input group INPUT_GROUP_DESCRIPTION_MISCELLANEOUS
input(name=INPUT_DESCRIPTION_TP_Multiplier) double TP_Multiplier = 1; // TP Multiplier for SL value (for take-profit button).
input(name=INPUT_DESCRIPTION_UseCommissionToSetTPDistance) bool UseCommissionToSetTPDistance = false; // UseCommissionToSetTPDistance: For TP button.
input(name=INPUT_DESCRIPTION_ShowSpread) SHOW_SPREAD ShowSpread = No; // ShowSpread: Show current spread in points or as an SL ratio.
input(name=INPUT_DESCRIPTION_AdditionalFunds) double AdditionalFunds = 0; // AdditionalFunds: Added to account balance for risk calculation.
input(name=INPUT_DESCRIPTION_CustomBalance) double CustomBalance = 0; // CustomBalance: Overrides AdditionalFunds value.
input(name=INPUT_DESCRIPTION_ATRCandle) CANDLE_NUMBER ATRCandle = Current_Candle; // ATRCandle: Candle to get ATR value from.
input(name=INPUT_DESCRIPTION_CalculateUnadjustedPositionSize) bool CalculateUnadjustedPositionSize = false; // CalculateUnadjustedPositionSize: Ignore broker's restrictions.
input(name=INPUT_DESCRIPTION_SurpassBrokerMaxPositionSize) bool SurpassBrokerMaxPositionSize = false; // Surpass Broker Max Position Size with multiple trades.
input(name=INPUT_DESCRIPTION_RoundDown) bool RoundDown = true; // RoundDown: Position size and potential reward are rounded down.
input(name=INPUT_DESCRIPTION_QuickRisk1) double QuickRisk1 = 0; // QuickRisk1: First quick risk button, in percentage points.
input(name=INPUT_DESCRIPTION_QuickRisk2) double QuickRisk2 = 0; // QuickRisk2: Second quick risk button, in percentage points.
input(name=INPUT_DESCRIPTION_ObjectPrefix) string ObjectPrefix = "QL_"; // ObjectPrefix: To prevent confusion with other indicators/EAs.
input(name=INPUT_DESCRIPTION_SymbolChange) SYMBOL_CHART_CHANGE_REACTION SymbolChange = SYMBOL_CHART_CHANGE_EACH_OWN; // SymbolChange: What to do with the panel on chart symbol change?
input(name=INPUT_DESCRIPTION_DisableStopLimit) bool DisableStopLimit = false; // DisableStopLimit: If true, Stop Limit will be skipped.
input(name=INPUT_DESCRIPTION_TradeSymbol) string TradeSymbol = ""; // TradeSymbol: If non-empty, this symbol will be traded.
input(name=INPUT_DESCRIPTION_DisableTradingSounds) bool DisableTradingSounds = false; // DisableTradingSounds: If true, no sound for trading actions.
input(name=INPUT_DESCRIPTION_IgnoreMarketExecutionMode) bool IgnoreMarketExecutionMode = true; // IgnoreMarketExecutionMode: If true, ignore Market execution.
input(name=INPUT_DESCRIPTION_MarketModeApplySLTPAfterAllTradesExecuted) bool MarketModeApplySLTPAfterAllTradesExecuted = false; // Market Mode: Apply SL/TP after all trades executed.
input(name=INPUT_DESCRIPTION_DarkMode) bool DarkMode = false; // DarkMode: Enable dark mode for a less bright panel.
input(name=INPUT_DESCRIPTION_AutoDetectDarkMode) bool AutoDetectDarkMode = false; // AutoDetectDarkMode: Dark/light mode will be autodetected.
input(name=INPUT_DESCRIPTION_SettingsFile) string SettingsFile = ""; // SettingsFile: Custom settings file from \Files\QuickLot_Settings\
input(name=INPUT_DESCRIPTION_PrefillAdditionalTPsBasedOnMain) bool PrefillAdditionalTPsBasedOnMain = true; // Prefill additional TPs based on Main?
input(name=INPUT_DESCRIPTION_AskBeforeClosing) bool AskBeforeClosing = false; // Ask for confirmation before closing the panel?
input(name=INPUT_DESCRIPTION_CapMaxPositionSizeBasedOnMargin) bool CapMaxPositionSizeBasedOnMargin = false; // Cap position size based on available margin?
input(name=INPUT_DESCRIPTION_LessRestrictiveMaxLimits) bool LessRestrictiveMaxLimits = false; // Allow smaller trades when trading limits are exceeded?
input(name=INPUT_DESCRIPTION_LongButtonColor) color LongButtonColor = CONTROLS_BUTTON_COLOR_BG; // Long Button Color
input(name=INPUT_DESCRIPTION_ShortButtonColor) color ShortButtonColor = CONTROLS_BUTTON_COLOR_BG; // Short Button Color
input(name=INPUT_DESCRIPTION_TradeButtonColor) color TradeButtonColor = CONTROLS_BUTTON_COLOR_BG; // Trade Button Color
input(name=INPUT_DESCRIPTION_DoNotDeleteLinesLabels) bool DoNotDeleteLinesLabels = false; // Do Not Delete Lines/Labels on deinitialization?
input(name=INPUT_DESCRIPTION_ConvertToPendingIfMaxMinEntrySLFails) bool ConvertToPendingIfMaxMinEntrySLFails = false; // Convert instant to pending if Max/Min Entry/SL distance fails?
input bool StartHidden = false; // StartHidden: Load in zero-CPU standby until toggled by SesChart.
input bool StandbyMode = false; // StandbyMode: Boot awake in standby-capable mode (× hides instead of removing).

CPositionSizeCalculator* ExtDialog;

// Global variables:
bool Dont_Move_the_Panel_to_Default_Corner_X_Y = true;
ulong LastRecalculationTime = 0;
bool StopLossLineIsBeingMoved = false;
bool TakeProfitLineIsBeingMoved[]; // Separate for each TP.
bool StopPriceLineIsBeingMoved = false;
bool AdditionalTPLineMoved = false;
int DeinitializationReason = -1;
string OldSymbol = "";
int OldTakeProfitsNumber = -1;
string SymbolForTrading;
int Mouse_Last_X = 0, Mouse_Last_Y = 0; // For SL/TP hotkeys.
color LongButtonColorAdjusted, ShortButtonColorAdjusted, TradeButtonColorAdjusted; // Based on the DarkMode setting.
bool DetectedColorMode;
HotkeyDef Hotkeys[HK_COUNT];
bool PanelEditActive = false; // True while one of the panel's edit fields is being typed in - hotkeys are ignored then.
// Instant Standby Mode (used by SesChart template so QuickLot toggles in < 5 ms with zero reload flicker).
bool   QL_StandbyActive  = false;
bool   QL_Initialized    = false;
bool   QL_SuppressRedraw = false;
bool   QL_ResetPrevOnTop = false;
bool   QL_PrewarmPending = false;
bool   QL_ZOrderApplied  = false;
bool   QL_ShownOnce      = false;
bool   QL_PositionedByWake = false;
string QL_HiddenObjs[];
long   QL_HiddenTf[];
string QL_OwnedObjs[];
int    QL_OwnedScanTotal = -1;

struct QLRedrawState
{
    bool   valid;
    double bid;
    double ask;
    double entry;
    double sl;
    double tp;
    double stopPrice;
    double tpExtraHash;
    double balance;
    double equity;
    int    posCount;
    int    ordersCount;
    long   spread;
    bool   isDark;
    int    panelX;
    int    panelY;
    int    panelW;
    int    panelH;
    int    chartW;
    int    chartH;
};
QLRedrawState QL_LastRedraw;

bool QL_StandbyEnabled()
{
    return (StartHidden || StandbyMode);
}

bool QL_ShouldSuppressRedraw()
{
    return QL_SuppressRedraw;
}

void QL_NotifyLinesChanged()
{
    if (!QL_StandbyActive && !QL_SuppressRedraw)
        EventChartCustom(0, 7702, 0, 0, "");
}

bool QL_IsOffscreenCoord(const int x, const int y)
{
    return (x <= -1000 || y <= -1000);
}

void QL_ResolveFallbackWakePos(int &wx, int &wy)
{
    string gvx = "SCH_QL_POS_X_" + IntegerToString(ChartID());
    string gvy = "SCH_QL_POS_Y_" + IntegerToString(ChartID());
    if (GlobalVariableCheck(gvx) && GlobalVariableCheck(gvy))
    {
        double gx = GlobalVariableGet(gvx);
        double gy = GlobalVariableGet(gvy);
        if (gx >= 0.0 && gy >= 0.0)
        {
            wx = (int)gx;
            wy = (int)gy;
            return;
        }
    }
    wx = MathMax(0, DefaultPanelPositionX);
    wy = MathMax(0, DefaultPanelPositionY);
}

bool QL_RedrawStateChanged(const bool update)
{
    QLRedrawState cur;
    cur.valid       = true;
    cur.bid         = SymbolInfoDouble(SymbolForTrading, SYMBOL_BID);
    cur.ask         = SymbolInfoDouble(SymbolForTrading, SYMBOL_ASK);
    cur.entry       = ObjectGetDouble(0, ObjectPrefix + "EntryLine", OBJPROP_PRICE, 0);
    cur.sl          = ObjectGetDouble(0, ObjectPrefix + "StopLossLine", OBJPROP_PRICE, 0);
    cur.tp          = ObjectGetDouble(0, ObjectPrefix + "TakeProfitLine", OBJPROP_PRICE, 0);
    cur.stopPrice   = DisableStopLimit ? 0.0 : ObjectGetDouble(0, ObjectPrefix + "StopPriceLine", OBJPROP_PRICE, 0);
    cur.tpExtraHash = 0.0;
    for (int i = 1; i < sets.TakeProfitsNumber; i++)
    {
        cur.tpExtraHash += ObjectGetDouble(0, ObjectPrefix + "TakeProfitLine" + IntegerToString(i), OBJPROP_PRICE, 0) * (double)(i + 1);
    }
    cur.balance     = AccountInfoDouble(ACCOUNT_BALANCE);
    cur.equity      = AccountInfoDouble(ACCOUNT_EQUITY);
    cur.posCount    = PositionsTotal();
    cur.ordersCount = OrdersTotal();
    cur.spread      = SymbolInfoInteger(SymbolForTrading, SYMBOL_SPREAD);
    cur.isDark      = (sets.SelectedTab == CompactTab && CheckPointer(ExtDialog) == POINTER_DYNAMIC)
                      ? ExtDialog.CompactDarkState()
                      : DetectedColorMode;
    if (CheckPointer(ExtDialog) == POINTER_DYNAMIC)
    {
        cur.panelX = ExtDialog.Left();
        cur.panelY = ExtDialog.Top();
        cur.panelW = ExtDialog.Width();
        cur.panelH = ExtDialog.Height();
    }
    else
    {
        cur.panelX = 0; cur.panelY = 0; cur.panelW = 0; cur.panelH = 0;
    }
    cur.chartW = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
    cur.chartH = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);

    bool changed = (!QL_LastRedraw.valid ||
                    cur.bid         != QL_LastRedraw.bid ||
                    cur.ask         != QL_LastRedraw.ask ||
                    cur.entry       != QL_LastRedraw.entry ||
                    cur.sl          != QL_LastRedraw.sl ||
                    cur.tp          != QL_LastRedraw.tp ||
                    cur.stopPrice   != QL_LastRedraw.stopPrice ||
                    cur.tpExtraHash != QL_LastRedraw.tpExtraHash ||
                    cur.balance     != QL_LastRedraw.balance ||
                    cur.equity      != QL_LastRedraw.equity ||
                    cur.posCount    != QL_LastRedraw.posCount ||
                    cur.ordersCount != QL_LastRedraw.ordersCount ||
                    cur.spread      != QL_LastRedraw.spread ||
                    cur.isDark      != QL_LastRedraw.isDark ||
                    cur.panelX      != QL_LastRedraw.panelX ||
                    cur.panelY      != QL_LastRedraw.panelY ||
                    cur.panelW      != QL_LastRedraw.panelW ||
                    cur.panelH      != QL_LastRedraw.panelH ||
                    cur.chartW      != QL_LastRedraw.chartW ||
                    cur.chartH      != QL_LastRedraw.chartH);
    if (update) QL_LastRedraw = cur;
    return changed;
}

void QL_MarkRedrawState()
{
    QL_RedrawStateChanged(true);
}

bool QL_IsOwnedObjectName(const string name, const string dlgPrefix, const int dlgLen, const int pfxLen)
{
    return ((dlgLen > 0 && StringFind(name, dlgPrefix) == 0) ||
            (pfxLen > 0 && StringFind(name, ObjectPrefix) == 0));
}

void QL_TrackOwnedObj(const string name)
{
    int n = ArraySize(QL_OwnedObjs);
    for (int i = 0; i < n; i++)
    {
        if (QL_OwnedObjs[i] == name) return;
    }
    ArrayResize(QL_OwnedObjs, n + 1, 64);
    QL_OwnedObjs[n] = name;
}

void QL_SyncPositionObjsToCache()
{
    int posTotal = PositionsTotal();
    for (int i = 0; i < posTotal; i++)
    {
        ulong ticket = PositionGetTicket(i);
        if (ticket == 0) continue;
        string tStr = IntegerToString((long)ticket);
        string lineName = ObjectPrefix + QL_POS_LINE + tStr;
        string textName = ObjectPrefix + QL_POS_TEXT + tStr;
        if (ObjectFind(0, lineName) >= 0) QL_TrackOwnedObj(lineName);
        if (ObjectFind(0, textName) >= 0) QL_TrackOwnedObj(textName);
    }
}

void QL_RebuildOwnedObjCache()
{
    ArrayResize(QL_OwnedObjs, 0);
    string dlgPrefix = (CheckPointer(ExtDialog) == POINTER_DYNAMIC) ? ExtDialog.Name() : "";
    int dlgLen = StringLen(dlgPrefix);
    int pfxLen = StringLen(ObjectPrefix);
    int total = ObjectsTotal(0, -1, -1);
    int count = 0;
    for (int i = 0; i < total; i++)
    {
        string name = ObjectName(0, i, -1, -1);
        if (!QL_IsOwnedObjectName(name, dlgPrefix, dlgLen, pfxLen)) continue;
        ArrayResize(QL_OwnedObjs, count + 1, 256);
        QL_OwnedObjs[count++] = name;
    }
    QL_OwnedScanTotal = total;
}

void QL_ApplyZOrderPass(const int pass, const string dlgPrefix, const int total, int &updated)
{
    for (int i = 0; i < total; i++)
    {
        string name = QL_OwnedObjs[i];
        if (StringFind(name, dlgPrefix) != 0) continue;
        if (ObjectFind(0, name) < 0) continue;
        long type = ObjectGetInteger(0, name, OBJPROP_TYPE);
        int objPass = 1;
        long z = 16;
        if (name == dlgPrefix + "Back" ||
            name == dlgPrefix + "ClientBack" ||
            name == dlgPrefix + "Border")
        {
            objPass = 0;
            z = 15;
        }
        else if (name == dlgPrefix + "Caption" ||
                 name == dlgPrefix + "Close" ||
                 name == dlgPrefix + "MinMax" ||
                 type == OBJ_BUTTON)
        {
            objPass = 4;
            z = 25;
        }
        else if (type == OBJ_EDIT || type == OBJ_BITMAP_LABEL)
        {
            objPass = 3;
            z = 22;
        }
        else if (type == OBJ_LABEL)
        {
            objPass = 2;
            z = 18;
        }
        else if (type == OBJ_RECTANGLE_LABEL)
        {
            objPass = 1;
            z = 16;
        }
        if (objPass != pass) continue;
        // Guard writes to avoid needless churn / MT5 draw-order reordering.
        if (ObjectGetInteger(0, name, OBJPROP_BACK) != 0)
            ObjectSetInteger(0, name, OBJPROP_BACK, false);
        if (ObjectGetInteger(0, name, OBJPROP_ZORDER) != z)
            ObjectSetInteger(0, name, OBJPROP_ZORDER, z);
        updated++;
    }
}

void QL_ApplyZOrder()
{
    if (CheckPointer(ExtDialog) != POINTER_DYNAMIC) return;
    string dlgPrefix = ExtDialog.Name();
    int dlgLen = StringLen(dlgPrefix);
    if (dlgLen <= 0) return;

    QL_RebuildOwnedObjCache();
    int total = ArraySize(QL_OwnedObjs);
    int updated = 0;
    // Apply strictly bottom-to-top (never touch cards/panels AFTER labels).
    for (int pass = 0; pass <= 4; pass++)
        QL_ApplyZOrderPass(pass, dlgPrefix, total, updated);
    QL_ZOrderApplied = (updated > 0);
}

string QL_StandbyGvName()
{
    return QL_STANDBY_GV + IntegerToString(ChartID());
}

void QL_SetStateGv(const double val)
{
    string gv = QL_StandbyGvName();
    GlobalVariableTemp(gv);
    GlobalVariableSet(gv, val);
}

void QL_MoveToWakePos(const int wake_x, const int wake_y)
{
    if (CheckPointer(ExtDialog) != POINTER_DYNAMIC) return;
    if (wake_x < 0 || wake_y < 0) return;
    int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
    int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
    int pw = ExtDialog.Width();
    int ph = ExtDialog.Height();
    int wx = MathMax(0, wake_x);
    int wy = MathMax(0, wake_y);
    if (cw > pw && wx + pw > cw) wx = cw - pw;
    if (ch > ph && wy + ph > ch)
    {
        // On short charts where bottom would clip, only pull upward enough to fit;
        // never pull above y=0 (and when ch <= ph, keep top visible at wy).
        int clampedY = MathMax(0, ch - ph);
        if (clampedY < wy) wy = clampedY;
    }
    ExtDialog.remember_left = wx;
    ExtDialog.remember_top  = wy;
    ExtDialog.Move(wx, wy);
    ExtDialog.FixatePanelPosition();
}

void QL_ClampPanelToChart()
{
    if (CheckPointer(ExtDialog) != POINTER_DYNAMIC) return;
    int cw = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
    int ch = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
    int pw = ExtDialog.Width();
    int ph = ExtDialog.Height();
    int curX = ExtDialog.Left();
    int curY = ExtDialog.Top();
    if (QL_IsOffscreenCoord(curX, curY))
    {
        int rx = 0, ry = 0;
        QL_ResolveFallbackWakePos(rx, ry);
        QL_MoveToWakePos(rx, ry);
        return;
    }
    int nx = MathMax(0, curX);
    int ny = MathMax(0, curY);
    if (cw > pw && nx + pw > cw) nx = cw - pw;
    if (ch > ph && ny + ph > ch) ny = ch - ph;
    if (nx != curX || ny != curY)
    {
        ExtDialog.remember_left = nx;
        ExtDialog.remember_top  = ny;
        ExtDialog.Move(nx, ny);
        ExtDialog.FixatePanelPosition();
    }
}

void QL_ResetInteractiveFlags()
{
    PanelEditActive = false;
    QL_MouseLeftDown = false;
    StopLossLineIsBeingMoved = false;
    StopPriceLineIsBeingMoved = false;
    AdditionalTPLineMoved = false;
    ArrayInitialize(TakeProfitLineIsBeingMoved, false);
    if (CheckPointer(ExtDialog) == POINTER_DYNAMIC)
    {
        ExtDialog.ResetEditFlagsForSleep();
        ExtDialog.ResetCloseButtonState();
    }
}

void QL_HideObjectsForSleep()
{
    ArrayResize(QL_HiddenObjs, 0);
    ArrayResize(QL_HiddenTf, 0);
    // Sleep is rare/user-triggered: scan directly so newly created TP/SL/StopPrice/BE/PosTP
    // objects are never missed even when unrelated objects were deleted, and prune QL_OwnedObjs[].
    QL_RebuildOwnedObjCache();
    int ownedCount = ArraySize(QL_OwnedObjs);
    for (int i = 0; i < ownedCount; i++)
    {
        string name = QL_OwnedObjs[i];
        if (ObjectFind(0, name) < 0) continue;
        long tf = ObjectGetInteger(0, name, OBJPROP_TIMEFRAMES);
        if (tf == OBJ_NO_PERIODS) continue;
        int n = ArraySize(QL_HiddenObjs);
        ArrayResize(QL_HiddenObjs, n + 1, 128);
        ArrayResize(QL_HiddenTf, n + 1, 128);
        QL_HiddenObjs[n] = name;
        QL_HiddenTf[n]   = tf;
        ObjectSetInteger(0, name, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
    }
}

void QL_RestoreObjectsFromSleep()
{
    int n = ArraySize(QL_HiddenObjs);
    for (int i = 0; i < n; i++)
    {
        if (ObjectFind(0, QL_HiddenObjs[i]) >= 0)
            ObjectSetInteger(0, QL_HiddenObjs[i], OBJPROP_TIMEFRAMES, QL_HiddenTf[i]);
    }
    ArrayResize(QL_HiddenObjs, 0);
    ArrayResize(QL_HiddenTf, 0);
}

void QL_Sleep()
{
    if (QL_StandbyActive) return;
    QL_ResetInteractiveFlags();
    bool canSave = (QL_Initialized && CheckPointer(ExtDialog) == POINTER_DYNAMIC);
    if (canSave)
        QL_HideObjectsForSleep();
    EventKillTimer();
    QL_StandbyActive = true;
    QL_SetStateGv(0.0);
    if (!QL_SuppressRedraw) ChartRedraw(0);
    if (canSave)
    {
        ExtDialog.SaveSettingsOnDisk();
        if (!QL_IsOffscreenCoord(ExtDialog.Left(), ExtDialog.Top()) &&
            !QL_IsOffscreenCoord(ExtDialog.remember_left, ExtDialog.remember_top))
        {
            ExtDialog.IniFileSave();
        }
    }
}

bool QL_OnCloseButton()
{
    if (!QL_StandbyEnabled()) return false;
    QL_Sleep();
    return true;
}

void QL_Wake(const int x, const int y)
{
    if (QL_PrewarmPending)
    {
        QL_PrewarmPending = false;
        EventKillTimer();
    }
    if (!QL_StandbyActive) return;
    if (!QL_Initialized)
    {
        QL_StandbyActive  = false;
        QL_SuppressRedraw = true;
        DeinitializationReason = -1; // Ensure QL_FinishInit creates ExtDialog even after a TF switch while uninitialized.
        int rc = QL_FinishInit(x, y);
        if (rc != INIT_SUCCEEDED)
        {
            EventKillTimer();
            QL_SuppressRedraw = false;
            QL_StandbyActive  = true;
            QL_SetStateGv(0.0);
            Print("QuickLot Panel: standby wake init failed (", rc, ")");
            return;
        }
        QL_Initialized = true;
        QL_PositionedByWake = (x >= 0 && y >= 0);
        ExtDialog.SetCloseButtonTooltip("Hide");
        ExtDialog.ResetCloseButtonState();
        QL_ApplyZOrder();
        ExtDialog.RefreshCompactTheme();
        ExtDialog.RefreshValues();
        QL_ClampPanelToChart();
        ExtDialog.HideShowMaximize();
        QL_ShownOnce = true;
        QL_ResetPrevOnTop = true;
        QL_SetStateGv(1.0);
        QL_MarkRedrawState();
        QL_SuppressRedraw = false;
        ChartRedraw(0);
        EventChartCustom(0, 7702, 0, 0, ""); // Re-stack SesChart cards above draggable back=false lines.
        return;
    }

    QL_SuppressRedraw = true;
    ExtDialog.ResetCloseButtonState();
    ExtDialog.RefreshCompactTheme();
    ExtDialog.RefreshValues();
    if (x >= 0 && y >= 0 && !QL_PositionedByWake)
    {
        QL_MoveToWakePos(x, y);
        QL_PositionedByWake = true;
    }
    else if ((x < 0 || y < 0) && QL_IsOffscreenCoord(ExtDialog.Left(), ExtDialog.Top()))
    {
        int rx = 0, ry = 0;
        QL_ResolveFallbackWakePos(rx, ry);
        QL_MoveToWakePos(rx, ry);
    }
    QL_ClampPanelToChart();
    QL_RestoreObjectsFromSleep();
    if (!QL_ZOrderApplied || !QL_ShownOnce)
    {
        QL_ApplyZOrder();
        ExtDialog.HideShowMaximize();
        QL_ShownOnce = true;
    }
    QL_StandbyActive  = false;
    QL_ResetPrevOnTop = true;
    if (!(bool)MQLInfoInteger(MQL_VISUAL_MODE)) EventSetTimer(1);
    QL_SetStateGv(1.0);
    QL_MarkRedrawState();
    QL_SuppressRedraw = false;
    ChartRedraw(0);
    EventChartCustom(0, 7702, 0, 0, ""); // Re-stack SesChart cards above draggable back=false lines.
}

int OnInit()
{
    if (QL_StandbyEnabled())
    {
        if (DeinitializationReason == REASON_CHARTCHANGE && QL_StandbyActive && (!QL_Initialized || OldSymbol == _Symbol))
        {
            QL_SetStateGv(0.0);
            if (!QL_Initialized && ChartGetInteger(0, CHART_BRING_TO_TOP) && !(bool)MQLInfoInteger(MQL_VISUAL_MODE))
            {
                QL_PrewarmPending = true;
                EventSetMillisecondTimer(250);
            }
            return INIT_SUCCEEDED;
        }
        if (DeinitializationReason == REASON_CHARTCHANGE && QL_StandbyActive && QL_Initialized && OldSymbol != _Symbol)
        {
            QL_SuppressRedraw = true;
            QL_StandbyActive  = false;
            int rcSym = QL_FinishInit(-1, -1);
            if (rcSym != INIT_SUCCEEDED)
            {
                EventKillTimer();
                QL_StandbyActive  = true;
                QL_SuppressRedraw = false;
                return rcSym;
            }
            QL_Initialized      = true;
            QL_ShownOnce        = false;
            QL_PositionedByWake = false; // Symbol change may change SesChart card height/stacking.
            QL_ApplyZOrder();
            QL_Sleep();
            QL_SuppressRedraw = false;
            return INIT_SUCCEEDED;
        }
        if (StartHidden && DeinitializationReason != REASON_CHARTCHANGE)
        {
            QL_StandbyActive    = true;
            QL_Initialized      = false;
            QL_ZOrderApplied    = false;
            QL_ShownOnce        = false;
            QL_PrewarmPending   = false;
            QL_PositionedByWake = false;
            ArrayResize(QL_OwnedObjs, 0);
            QL_OwnedScanTotal = -1;
            ArrayResize(QL_HiddenObjs, 0);
            ArrayResize(QL_HiddenTf, 0);
            QL_LastRedraw.valid = false;
            QL_SetStateGv(0.0);
            if (ChartGetInteger(0, CHART_BRING_TO_TOP) && !(bool)MQLInfoInteger(MQL_VISUAL_MODE))
            {
                QL_PrewarmPending = true;
                EventSetMillisecondTimer(250);
            }
            return INIT_SUCCEEDED;
        }
    }

    int rc = QL_FinishInit(-1, -1);
    if (rc == INIT_SUCCEEDED)
    {
        QL_Initialized   = true;
        QL_StandbyActive = false;
        QL_ShownOnce     = true;
        QL_ApplyZOrder();
        if (QL_StandbyEnabled())
        {
            ExtDialog.SetCloseButtonTooltip("Hide");
            QL_SetStateGv(1.0);
        }
        QL_MarkRedrawState();
    }
    return rc;
}

int QL_FinishInit(const int wake_x = -1, const int wake_y = -1)
{
    if (AutoDetectDarkMode) DetectedColorMode = DetectDarkMode();
    else DetectedColorMode = DarkMode;
    
    if (DetectedColorMode && sets.SelectedTab != CompactTab)
    {
        CONTROLS_EDIT_COLOR_ENABLE  = DARKMODE_EDIT_BG_COLOR;
        CONTROLS_EDIT_COLOR_DISABLE = 0x999999;
        CONTROLS_BUTTON_COLOR_ENABLE  = DARKMODE_BUTTON_BG_COLOR;
        CONTROLS_BUTTON_COLOR_DISABLE = 0x919999;
    }
    else
    {
        CONTROLS_EDIT_COLOR_ENABLE  = C'255,255,255';
        CONTROLS_EDIT_COLOR_DISABLE = C'221,221,211';
        CONTROLS_BUTTON_COLOR_ENABLE  = C'200,200,200';
        CONTROLS_BUTTON_COLOR_DISABLE = C'224,224,224';
    }
    if (LongButtonColor == CONTROLS_BUTTON_COLOR_BG) // Default color is used.
    {
        if (DetectedColorMode && sets.SelectedTab != CompactTab) LongButtonColorAdjusted = DARKMODE_BUTTON_BG_COLOR;
        else LongButtonColorAdjusted = CONTROLS_BUTTON_COLOR_BG;
    }
    else
    {
        LongButtonColorAdjusted = LongButtonColor;
    }
    if (ShortButtonColor == CONTROLS_BUTTON_COLOR_BG) // Default color is used.
    {
        if (DetectedColorMode && sets.SelectedTab != CompactTab) ShortButtonColorAdjusted = DARKMODE_BUTTON_BG_COLOR;
        else ShortButtonColorAdjusted = CONTROLS_BUTTON_COLOR_BG;
    }
    else
    {
        ShortButtonColorAdjusted = ShortButtonColor;
    }
    if (TradeButtonColor == CONTROLS_BUTTON_COLOR_BG) // Default color is used.
    {
        if (DetectedColorMode && sets.SelectedTab != CompactTab) TradeButtonColorAdjusted = DARKMODE_BUTTON_BG_COLOR;
        else TradeButtonColorAdjusted = CONTROLS_BUTTON_COLOR_BG;
    }
    else
    {
        TradeButtonColorAdjusted = TradeButtonColor;
    }
    
    TickSize = -1;

    if (DeinitializationReason != REASON_CHARTCHANGE) ExtDialog = new CPositionSizeCalculator; // Create the panel only if it is not a symbol/timeframe change.
    else OldTakeProfitsNumber = sets.TakeProfitsNumber; // Will be used to resize the panel if needed when switching symbols in some modes.

    MathSrand(GetTickCount() + 293041); // Used by CreateInstanceId() in Dialog.mqh (standard library). Keep the second number unique across other panel indicators/EAs.
    
    if (SettingsFile != "") // Load a custom settings file if given via input parameters.
    {
        ExtDialog.SetFileName(SettingsFile);
    }

    Dont_Move_the_Panel_to_Default_Corner_X_Y = true;
    
    PanelCaptionBase = PANEL_NAME + " (ver. " + VERSION + ")";

    // Symbol changed.
    if ((DeinitializationReason == REASON_CHARTCHANGE) && (OldSymbol != _Symbol))
    {
        ObjectsDeleteAll(0, ObjectPrefix, -1, OBJ_HLINE); // All lines should be deleted, so that they could be recreated at new sets. values.
        ObjectsDeleteAll(0, ObjectPrefix + QL_POS_TEXT, -1, OBJ_LABEL); // Remove open-trade TP labels so they aren't orphaned on the new symbol.
        if (SymbolChange == SYMBOL_CHART_CHANGE_EACH_OWN)
        {
            ExtDialog.SaveSettingsOnDisk(OldSymbol); // Save old symbol's settings.
        }
        ExtDialog.UpdateFileName(); // Update the filename.

        // Reset everything.
        OutputPointValue = ""; OutputSwapsType = TRANSLATION_LABEL_UNKNOWN; SwapsTripleDay = "?";
        OutputSwapsDailyLongLot = "?"; OutputSwapsDailyShortLot = "?"; OutputSwapsDailyLongPS = "?"; OutputSwapsDailyShortPS = "?";
        OutputSwapsYearlyLongLot = "?"; OutputSwapsYearlyShortLot = "?"; OutputSwapsYearlyLongPS = "?"; OutputSwapsYearlyShortPS = "?";
        OutputSwapsCurrencyDailyLot = ""; OutputSwapsCurrencyDailyPS = ""; OutputSwapsCurrencyYearlyLot = ""; OutputSwapsCurrencyYearlyPS = "";
        WarnedAboutZeroUnitCost = 0;

        if (SymbolChange == SYMBOL_CHART_CHANGE_HARD_RESET)
        {
            // Lines are treated as a part of the panel.
            if (DefaultLinesSelected) LinesSelectedStatus = 1; // Flip lines to selected.
            else LinesSelectedStatus = 2; // Flip lines to unselected.
        }
    }

    bool is_InitControlsValues_required = false;
    QL_CommissionAllowRemembered = false;
    QL_RiskSource = "this chart's own settings"; // For the Experts tab. The block below sets it for a chart without settings.
    // Normal attempt to load settings fails (attempted in not chart change case and in chart case with 'each pair own settings' case
    if ((((DeinitializationReason != REASON_CHARTCHANGE) || ((DeinitializationReason == REASON_CHARTCHANGE) && (OldSymbol != _Symbol) && (SymbolChange == SYMBOL_CHART_CHANGE_EACH_OWN))) && (!ExtDialog.LoadSettingsFromDisk())) 
    // OR chart change with hard_reset configured and with symbol change.
      || ((DeinitializationReason == REASON_CHARTCHANGE) && (SymbolChange == SYMBOL_CHART_CHANGE_HARD_RESET) && (OldSymbol != _Symbol)))
    {
        sets.TradeDirection = DefaultTradeDirection;
        sets.EntryLevel = EntryLevel;
        sets.StopLossLevel = StopLossLevel;
        sets.TakeProfitLevel = TakeProfitLevel; // Optional
        sets.TPMultiplier = TP_Multiplier;
        sets.TakeProfitsNumber = DefaultTakeProfitsNumber;
        if (sets.TakeProfitsNumber < 1) sets.TakeProfitsNumber = 1; // At least one TP.
        ArrayResize(sets.TP, sets.TakeProfitsNumber);
        ArrayResize(sets.TPShare, sets.TakeProfitsNumber);
        ArrayResize(TakeProfitLineIsBeingMoved, sets.TakeProfitsNumber);
        ArrayInitialize(sets.TP, 0);
        ArrayInitialize(sets.TPShare, 100 / sets.TakeProfitsNumber);
        ArrayResize(sets.WasSelectedAdditionalTakeProfitLine, sets.TakeProfitsNumber - 1); // -1 because the flag for the main TP is saved elsewhere.
        sets.StopPriceLevel = StopPriceLevel; // Optional
        sets.ATRPeriod = DefaultATRPeriod;
        sets.ATRMultiplierSL = DefaultATRMultiplierSL;
        sets.ATRMultiplierTP = DefaultATRMultiplierTP;
        sets.ATRTimeframe = DefaultATRTimeframe;
        sets.SpreadAdjustmentSL = SpreadAdjustSL; // Wasn't initialized for fresh charts in Position Sizer 3.16c.
        sets.SpreadAdjustmentTP = SpreadAdjustTP;
        sets.EntryType = DefaultEntryType; // If Instant, Entry level will be updated to current Ask/Bid price automatically; if Pending, Entry level will remain intact and StopLevel warning will be issued if needed.
        sets.Risk = DefaultRisk; // Risk tolerance in percentage points
        sets.MoneyRisk = DefaultMoneyRisk; // Risk tolerance in account currency
        if (DefaultMoneyRisk > 0) sets.UseMoneyInsteadOfPercentage = true;
        else sets.UseMoneyInsteadOfPercentage = false;
        // Start with this MT5's last risk, unless the inputs were changed on purpose.
        if (DefaultMoneyRisk > 0) QL_RiskSource = "the MoneyRisk input";
        else if (DefaultRisk != QL_FACTORY_RISK) QL_RiskSource = "the Risk input";
        else if (LoadRiskDefault()) QL_RiskSource = "this MT5's remembered default";
        else QL_RiskSource = "the Risk input, nothing remembered yet";
        if (DefaultPositionSize > 0)
        {
            sets.RiskFromPositionSize = true;
            sets.PositionSize = DefaultPositionSize;
            OutputPositionSize = DefaultPositionSize;
        }
        else sets.RiskFromPositionSize = false;
        sets.CommissionPerLot = DefaultCommission; // Commission charged per lot (one side) in account currency or %.
        sets.CommissionType = DefaultCommissionType;
        QL_CommissionAllowRemembered = (DefaultCommission == 0); // Remembered commission applies only when the input wasn't set on purpose.
        sets.CustomBalance = CustomBalance;
        sets.AccountButton = DefaultAccountButton;
        sets.IncludeOrders = DefaultIncludeOrders; // Will portfolio risk calculation include all orders?
        sets.IgnoreOrdersWithoutSL = DefaultIgnoreOrdersWithoutSL; // If true, portfolio risk calculation will skip orders without stop-loss.
        sets.IgnoreOrdersWithoutTP = DefaultIgnoreOrdersWithoutTP; // If true, portfolio risk calculation will skip orders without take-profit.
        sets.IncludeSymbols = DefaultIncludeSymbols; // Include all symbols in portfolio risk calculation?
        sets.IncludeDirections = DefaultIncludeDirections; // Include all trade directions in portfolio risk calculation?
        sets.HideAccSize = HideAccSize; // If true, account size line will not be shown.
        sets.ShowLines = DefaultShowLines;
        if (StartInCompactView) sets.SelectedTab = CompactTab;
        else sets.SelectedTab = MainTab;
        sets.CustomLeverage = DefaultCustomLeverage;
        sets.MagicNumber = DefaultMagicNumber;
        sets.Commentary = DefaultCommentary;
        sets.CommentAutoSuffix = DefaultCommentAutoSuffix;
        sets.DisableTradingWhenLinesAreHidden = DefaultDisableTradingWhenLinesAreHidden;
        if (sets.TakeProfitsNumber > 1)
        {
            for (int i = 0; i < sets.TakeProfitsNumber; i++)
            {
                sets.TP[i] = TakeProfitLevel;
                sets.TPShare[i] = 100 / sets.TakeProfitsNumber;
            }
        }
        sets.MaxSlippage = DefaultMaxSlippage;
        sets.MaxSpread = DefaultMaxSpread;
        sets.MaxEntrySLDistance = DefaultMaxEntrySLDistance;
        sets.MinEntrySLDistance = DefaultMinEntrySLDistance;
        sets.MaxRiskPercentage = DefaultMaxRiskPercentage;
        sets.MaxMarginPerc = DefaultMaxMarginPerc;
        sets.MaxPositionSizeTotal = DefaultMaxPositionSizeTotal;
        sets.MaxPositionSizePerSymbol = DefaultMaxPositionSizePerSymbol;
        if ((sets.MaxPositionSizeTotal < sets.MaxPositionSizePerSymbol) && (sets.MaxPositionSizeTotal != 0)) sets.MaxPositionSizeTotal = sets.MaxPositionSizePerSymbol;
        sets.StopLoss = 0;
        sets.TakeProfit = 0;
        sets.StopLimit = 0;
        sets.SubtractPendingOrders = DefaultSubtractPOV;
        sets.SubtractPositions = DefaultSubtractOPV;
        sets.DoNotApplyStopLoss = DefaultDoNotApplyStopLoss;
        sets.DoNotApplyTakeProfit = DefaultDoNotApplyTakeProfit;
        sets.AskForConfirmation = DefaultAskForConfirmation;
        sets.WasSelectedEntryLine = false;
        sets.WasSelectedStopLossLine  = false;
        sets.WasSelectedTakeProfitLine = false;
        sets.WasSelectedStopPriceLine = false;
        sets.TPLockedOnSL = DefaultTPLockedOnSL;
        if ((!DefaultTPLockedOnSL) && (MathAbs(TP_Multiplier - QL_FACTORY_TP_MULTIPLIER) < 0.0000001)) LoadTPDefault(); // Start in this MT5's last TP mode (fixed R:R or not) and R:R, unless the inputs were changed on purpose.
        sets.TrailingStopPoints = DefaultTrailingStop;
        sets.BreakEvenPoints = DefaultBreakEven;
        sets.ExpiryMinutes = DefaultExpiryMinutes;
        if ((sets.ExpiryMinutes != 0) && (sets.ExpiryMinutes < 2)) sets.ExpiryMinutes = 0;
        sets.MaxNumberOfTradesTotal = DefaultMaxNumberOfTradesTotal;
        sets.MaxNumberOfTradesPerSymbol = DefaultMaxNumberOfTradesPerSymbol;
        if ((sets.MaxNumberOfTradesTotal < sets.MaxNumberOfTradesPerSymbol) && (sets.MaxNumberOfTradesTotal != 0)) sets.MaxNumberOfTradesTotal = sets.MaxNumberOfTradesPerSymbol;
        sets.MaxRiskTotal = DefaultMaxRiskTotal;
        sets.MaxRiskPerSymbol = DefaultMaxRiskPerSymbol;
        if ((sets.MaxRiskTotal < sets.MaxRiskPerSymbol) && (sets.MaxRiskTotal != 0)) sets.MaxRiskTotal = sets.MaxRiskPerSymbol;
        sets.MaxMarginPercTotal = DefaultMaxMarginPercTotal;
        sets.MaxMarginPercPerSymbol = DefaultMaxMarginPercPerSymbol;
        if ((sets.MaxMarginPercTotal < sets.MaxMarginPercPerSymbol) && (sets.MaxMarginPercTotal != 0)) sets.MaxMarginPercTotal = sets.MaxMarginPercPerSymbol;
        // Because it is the first load:
        Dont_Move_the_Panel_to_Default_Corner_X_Y = false;
        sets.ShareVolumeMode = Decreasing;
        sets.SLDistanceInPoints = DefaultSLDistanceInPoints;
        sets.TPDistanceInPoints = DefaultTPDistanceInPoints;
        sets.StopLimitDistanceInPoints = DefaultStopLimitDistanceInPoints;
        sets.LastAdditionalTPScheme = ADDITIONAL_TP_SCHEME_OUTWARD;
        sets.MarginUtilizationBase = DefaultMarginUtilizationBase;
        sets.MUBStartingBalance = DefaultMUBStartingBalance;
        if (DeinitializationReason == REASON_CHARTCHANGE) is_InitControlsValues_required = true;
    }
    if (sets.TakeProfitsNumber < 1) // Read an old settings file with absent or bogus TakeProfitNumber parameter
    {
        sets.TakeProfitsNumber = 1; // At least one TP.
        ArrayResize(sets.TP, sets.TakeProfitsNumber);
        ArrayResize(sets.TPShare, sets.TakeProfitsNumber);
        ArrayResize(TakeProfitLineIsBeingMoved, sets.TakeProfitsNumber);
        ArrayInitialize(sets.TP, 0);
        ArrayInitialize(sets.TPShare, 100 / sets.TakeProfitsNumber);
        ArrayResize(sets.WasSelectedAdditionalTakeProfitLine, sets.TakeProfitsNumber - 1); // -1 because the flag for the main TP is saved elsewhere.
    }

    if (DeinitializationReason != REASON_CHARTCHANGE)
    {
        int init_x = (wake_x >= 0 || wake_x <= -1000) ? wake_x : DefaultPanelPositionX;
        int init_y = (wake_y >= 0 || wake_y <= -1000) ? wake_y : DefaultPanelPositionY;
        if (!ExtDialog.Create(0, PANEL_NAME, 0, init_x, init_y))
        {
            delete ExtDialog;
            ExtDialog = NULL;
            return INIT_FAILED;
        }
        ExtDialog.Run();

        // No ini file - move the panel according to the inputs.
        if (!FileIsExist(ExtDialog.IniFileName() + ExtDialog.IniFileExt()))
        {
            Dont_Move_the_Panel_to_Default_Corner_X_Y = false;
        }
        ExtDialog.IniFileLoad();
        // Do not let stale per-symbol INI coordinates overwrite an explicit wake or off-screen pre-warm position.
        if (wake_x >= 0 && wake_y >= 0)
        {
            ExtDialog.remember_left = wake_x;
            ExtDialog.remember_top  = wake_y;
            ExtDialog.Move(wake_x, wake_y);
            ExtDialog.FixatePanelPosition();
        }
        else if (QL_IsOffscreenCoord(wake_x, wake_y))
        {
            // Keep pre-warm strictly off-screen without calling FixatePanelPosition() so (-5000,-5000) never poisons INI.
            ExtDialog.Move(wake_x, wake_y);
        }

        // If a hotkey is given, break up the string to check for hotkey presses in OnChartEvent().
        SetupHotkey(TradeHotKey,                Hotkeys[HK_Trade]);
        SetupHotkey(SwitchEntryDirectionHotKey, Hotkeys[HK_SwitchEntryDirection]);
        SetupHotkey(SwitchOrderTypeHotKey,      Hotkeys[HK_SwitchOrderType]);
        SetupHotkey(SwitchHideShowLinesHotKey,  Hotkeys[HK_SwitchHideShowLines]);
        SetupHotkey(SetStopLossHotKey,          Hotkeys[HK_SetStopLoss]);
        SetupHotkey(SetTakeProfitHotKey,        Hotkeys[HK_SetTakeProfit]);
        SetupHotkey(SetEntryHotKey,             Hotkeys[HK_SetEntry]);
        SetupHotkey(SwitchSLPointsLevelHotKey,  Hotkeys[HK_SwitchSLPointsLevel]);
        SetupHotkey(SwitchTPPointsLevelHotKey,  Hotkeys[HK_SwitchTPPointsLevel]);
        SetupHotkey(SwitchStopLimitPointsLevelHotKey, Hotkeys[HK_SwitchStopLimitPointsLevel]);
        SetupHotkey(MinimizeMaximizeHotkey,     Hotkeys[HK_MinimizeMaximize]);
    }
    else if (OldSymbol != _Symbol)
    {
        if (SymbolChange == SYMBOL_CHART_CHANGE_HARD_RESET) // Reset Entry, SL, and all TPs if it was a symbol change and a hard reset is required.
        {
            sets.EntryLevel = 0;
            sets.StopLossLevel = 0;
            sets.StopLoss = 0;
            sets.TakeProfitLevel = 0;
            sets.TakeProfit = 0;
            for (int i = 0; i < sets.TakeProfitsNumber; i++)
            {
                sets.TP[i] = 0;
            }
            sets.StopPriceLevel = 0;
            sets.StopLimit = 0;
            Dont_Move_the_Panel_to_Default_Corner_X_Y = false;
        }
    }    

    if (TradeSymbol != "") SymbolForTrading = TradeSymbol;
    else SymbolForTrading = _Symbol;

    // Avoid re-initialization on timeframe change and on symbol change with the 'keep panel' setting.
    if ((DeinitializationReason != REASON_CHARTCHANGE) || ((DeinitializationReason == REASON_CHARTCHANGE) && (OldSymbol != _Symbol) && ((SymbolChange == SYMBOL_CHART_CHANGE_HARD_RESET) || (SymbolChange == SYMBOL_CHART_CHANGE_EACH_OWN))))
    {
        Initialization();
        if (DeinitializationReason == REASON_CHARTCHANGE) // Do not run if it is not the symbol change because 'CPositionSizeCalculator::Create()' takes care of that in other cases.
        {
            // Remove extra empty space on the panel when going from a panel with more TPs to a panel with fewer TPs.
            if (sets.TakeProfitsNumber < OldTakeProfitsNumber)
            {
                int NewTakeProfitsNumber = sets.TakeProfitsNumber;
                sets.TakeProfitsNumber = OldTakeProfitsNumber; // Used and decremented inside OnClickBtnTakeProfitsNumberRemove().
                while (sets.TakeProfitsNumber > NewTakeProfitsNumber)
                {
                    ExtDialog.OnClickBtnTakeProfitsNumberRemove();
                }
            }
            else
            {
                // Create necessary panel elements if newly loaded symbol has more TPs.
                int NewTakeProfitsNumber = sets.TakeProfitsNumber;
                sets.TakeProfitsNumber = OldTakeProfitsNumber; // It will be increased inside OnClickBtnTakeProfitsNumberAdd().
                while (sets.TakeProfitsNumber < NewTakeProfitsNumber)
                {
                    ExtDialog.OnClickBtnTakeProfitsNumberAdd();
                }
            }
        }
    }

    // Moved this down to let the additional TP controls get created before actually trying to hide them.
    if ((DeinitializationReason == REASON_CHARTCHANGE) && (OldSymbol != _Symbol) && (SymbolChange == SYMBOL_CHART_CHANGE_EACH_OWN)) // Load the INI file if it was a symbol change and a each symbol has its own settings.
    {
        ExtDialog.IniFileLoad();
    }
    
    // Brings panel on top of other objects without actual maximization of the panel (deferred to QL_Wake when suppressed).
    if (!QL_SuppressRedraw) ExtDialog.HideShowMaximize();
    if (wake_x >= 0 && wake_y >= 0)
    {
        QL_MoveToWakePos(wake_x, wake_y);
    }
    else if (wake_x <= -1000 && wake_y <= -1000)
    {
        // Keep pre-warm off-screen until the real QL_Wake(x, y) arrives.
    }
    else if (!Dont_Move_the_Panel_to_Default_Corner_X_Y)
    {
        int new_x = DefaultPanelPositionX, new_y = DefaultPanelPositionY;
        int chart_width = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
        int chart_height = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
        int panel_width = ExtDialog.Width();
        int panel_height = ExtDialog.Height();

        // Invert coordinate if necessary.
        if (DefaultPanelPositionCorner == CORNER_LEFT_LOWER)
        {
            new_y = chart_height - panel_height - new_y;
        }
        else if (DefaultPanelPositionCorner == CORNER_RIGHT_UPPER)
        {
            new_x = chart_width - panel_width - new_x;
        }
        else if (DefaultPanelPositionCorner == CORNER_RIGHT_LOWER)
        {
            new_x = chart_width - panel_width - new_x;
            new_y = chart_height - panel_height - new_y;
        }

        ExtDialog.remember_left = new_x;
        ExtDialog.remember_top = new_y;
        ExtDialog.Move(new_x, new_y);
        ExtDialog.FixatePanelPosition(); // Remember the panel's new position for the INI file.
    }

    if ((StartPanelMinimized) && (!ExtDialog.IsMinimized()) && (!Dont_Move_the_Panel_to_Default_Corner_X_Y) && !QL_IsOffscreenCoord(wake_x, wake_y)) // Minimize only if needs minimization. Never minimize during off-screen pre-warm (would save -5000 to INI).
    {
        // No access to the minmax button, no way to edit the chart height.
        // Dummy variables for passing as references.
        long lparam = 0;
        double dparam = 0;
        string sparam = "";
        // Increasing the height of the panel beyond that of the chart will trigger its minimization.
        ExtDialog.Height((int)ChartGetInteger(ChartID(), CHART_HEIGHT_IN_PIXELS) + 1);
        // Call the chart event processing function.
        ExtDialog.ChartEvent(CHARTEVENT_CHART_CHANGE, lparam, dparam, sparam);
    }

    if (!(bool)MQLInfoInteger(MQL_VISUAL_MODE))
    {
        if (!EventSetTimer(1)) Print(TRANSLATION_MESSAGE_ERROR_SETTING_TIMER + ": ", GetLastError());
    }

    if (ShowATROptions) ExtDialog.InitATR();

    if (DetectedColorMode && sets.SelectedTab != CompactTab)
    {
        int total = ObjectsTotal(ChartID());
        for (int i = 0; i < total; i++)
        {
            string obj_name = ObjectName(ChartID(), i);
            if (StringSubstr(obj_name, 0, StringLen(ExtDialog.Name())) != ExtDialog.Name()) continue; // Skip non-panel objects.
            if (obj_name == ExtDialog.Name() + "Back")
            {
                
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_BG_DARK_COLOR);
            }
            if (obj_name == ExtDialog.Name() + "Caption")
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_BG_DARK_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_BG_DARK_COLOR);
            }
            else if (obj_name == ExtDialog.Name() + "ClientBack")
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_MAIN_AREA_BORDER_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_MAIN_AREA_BG_COLOR);
            }
            else if (obj_name == ExtDialog.Name() + "m_BtnEntry") // Long/Short
            {
                if (sets.TradeDirection == Long)
                {
                    ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, LongButtonColorAdjusted);
                }
                else if (sets.TradeDirection == Short)
                {
                    ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, ShortButtonColorAdjusted);
                }
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
            }
            else if ((obj_name == ExtDialog.Name() + "m_BtnMainTrade") || (obj_name == ExtDialog.Name() + "m_BtnTrade") || (obj_name == ExtDialog.Name() + "m_OutsideTradeButton")) // Any of the Trade buttons (Main tab, Trading tab, outside).
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, TradeButtonColorAdjusted);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
            }
            else if (StringSubstr(obj_name, 0, StringLen(ExtDialog.Name() + "m_Edt")) == ExtDialog.Name() + "m_Edt")
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_EDIT_BG_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
            }
            else if (StringSubstr(obj_name, 0, StringLen(ExtDialog.Name() + "m_Btn")) == ExtDialog.Name() + "m_Btn")
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_BUTTON_BG_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_CONTROL_BORDER_COLOR);
            }
            else if (StringSubstr(obj_name, 0, StringLen(ExtDialog.Name() + "m_Chk")) == ExtDialog.Name() + "m_Chk")
            {
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_TEXT_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_MAIN_AREA_BG_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_MAIN_AREA_BG_COLOR);
            }
            else if (StringSubstr(obj_name, 0, StringLen(ExtDialog.Name() + "m_Rgp")) == ExtDialog.Name() + "m_Rgp")
            {
                if (ObjectGetInteger(ChartID(), obj_name, OBJPROP_TYPE) == OBJ_RECTANGLE_LABEL) ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_MAIN_AREA_BG_COLOR);
                else ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_TEXT_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BGCOLOR, DARKMODE_MAIN_AREA_BG_COLOR);
                ObjectSetInteger(ChartID(), obj_name, OBJPROP_BORDER_COLOR, DARKMODE_MAIN_AREA_BG_COLOR);
            }
            else
            {
                if (obj_name == ExtDialog.Name() + "m_LblURL") ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, 0x224400);
                else ObjectSetInteger(ChartID(), obj_name, OBJPROP_COLOR, DARKMODE_TEXT_COLOR);
            }
        }
    }
    ExtDialog.ApplyViewColors(); // The compact view has its own colors, which the loop above overwrites.

    // If symbol change with a reset was enacted.
    if (is_InitControlsValues_required) ExtDialog.InitControlsValues();

    // Compact view: add a TP line on load if there is none. Done in RefreshValues() once the levels are known.
    if ((CompactAutoTP) && (DeinitializationReason != REASON_CHARTCHANGE)) CompactAutoTPPending = true;

    // Populate TP line, Lots and R:R on frame 1 when quotes are live (QL_Wake handles refresh + single redraw in standby wake).
    if (!QL_SuppressRedraw)
    {
        if (DeinitializationReason != REASON_CHARTCHANGE &&
            SymbolInfoDouble(SymbolForTrading, SYMBOL_BID) > 0.0 &&
            SymbolInfoDouble(SymbolForTrading, SYMBOL_ASK) > 0.0)
        {
            ExtDialog.RefreshValues();
        }
        ChartRedraw(0);
    }

    QL_LogRisk("at the start, from " + QL_RiskSource); // Experts tab: the risk this chart starts with (only if it changed).

    return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
    QL_PrewarmPending = false;
    if (reason != REASON_CHARTCHANGE)
    {
        string gv = QL_StandbyGvName();
        if (GlobalVariableCheck(gv)) GlobalVariableDel(gv);
        ArrayResize(QL_OwnedObjs, 0);
        QL_OwnedScanTotal   = -1;
        QL_ZOrderApplied    = false;
        QL_ShownOnce        = false;
        QL_StandbyActive    = false;
        QL_PositionedByWake = false;
        QL_LastRedraw.valid = false;
    }
    if (!QL_Initialized)
    {
        DeinitializationReason = reason;
        EventKillTimer();
        if (reason == REASON_CHARTCHANGE) OldSymbol = _Symbol;
        return;
    }

    DeinitializationReason = reason; // Remember reason to avoid recreating the panel in the OnInit() if it is not deleted here.
    
    EventKillTimer();

    if (reason == REASON_TEMPLATE) sets.TemplateChanged = true; // Will be used to select lines according to the DefaultLinesSelected input parameter.

    if ((reason == REASON_CLOSE) || (reason == REASON_REMOVE) || (reason == REASON_CHARTCLOSE) || (reason == REASON_PROGRAM) || (QL_StandbyEnabled() && (reason == REASON_PARAMETERS || reason == REASON_TEMPLATE)))
    {
        if (!DoNotDeleteLinesLabels) ObjectsDeleteAll(0, ObjectPrefix); // Delete all lines if platform was closed or re-entering standby.
        if ((reason == REASON_REMOVE) || (reason == REASON_PROGRAM))
        {
            if (SettingsFile == "") ExtDialog.DeleteSettingsFile();
            if (!FileDelete(ExtDialog.IniFileName() + ExtDialog.IniFileExt())) Print(TRANSLATION_MESSAGE_FAILED_DELETE_INI + ": ", GetLastError());
        }
    }
    
    // It is deinitialization due to input parameters change - save current parameters values (that are also changed via panel) to global variables.
    if (reason == REASON_PARAMETERS) GlobalVariableSet("QL-" + IntegerToString(ChartID()) + "-Parameters", 1);

    if ((!QL_StandbyActive) && (reason != REASON_CHARTCHANGE) && (reason != REASON_REMOVE) && (reason != REASON_PROGRAM))
    {
        ExtDialog.SaveSettingsOnDisk();
        if (!QL_IsOffscreenCoord(ExtDialog.Left(), ExtDialog.Top()) &&
            !QL_IsOffscreenCoord(ExtDialog.remember_left, ExtDialog.remember_top))
        {
            ExtDialog.IniFileSave();
        }
    } 

    if (reason == REASON_CHARTCHANGE)
    {
        OldSymbol = _Symbol;
    }
    else
    {
        if (!DoNotDeleteLinesLabels)
        {
            ObjectDelete(0, ObjectPrefix + "StopLossLabel");
            ObjectsDeleteAll(0, ObjectPrefix + "TakeProfitLabel", -1, OBJ_LABEL);
            ObjectDelete(0, ObjectPrefix + "StopPriceLabel");
            ObjectsDeleteAll(0, ObjectPrefix + "TPAdditionalLabel", -1, OBJ_LABEL);
            ObjectDelete(0, ObjectPrefix + "SLAdditionalLabel");
            ObjectDelete(0, ObjectPrefix + "EntryAdditionalLabel");
        }
        ExtDialog.Destroy();
        delete ExtDialog;
        QL_Initialized = false;
    }
    
    if (!DoNotDeleteLinesLabels) ObjectsDeleteAll(0, ObjectPrefix + "BE"); // Delete all BE lines and labels.
    
    ChartRedraw();
}

void OnTick()
{
    if (QL_StandbyActive) return;

    // Strategy Tester (visual mode) support:
    if ((bool)MQLInfoInteger(MQL_VISUAL_MODE))
    {
        ListenToChartEvents(ExtDialog.Name()); // Synthesizes panel events from the raw chart objects because the tester doesn't deliver them.
        ExtDialog.UpdateStrategyTesterTrades(); // Updates the outside Close buttons and removes those of the trades that no longer exist.
    }

    static ulong last_tick_refresh_ms = 0;
    ulong now_ms = GetTickCount64();
    if (now_ms - last_tick_refresh_ms >= 120)
    {
        last_tick_refresh_ms = now_ms;
        ExtDialog.RefreshValues();
    }

    if (sets.TrailingStopPoints > 0) DoTrailingStop();
}

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
    if (id == CHARTEVENT_CUSTOM + QL_STANDBY_EVENT_ID)
    {
        if (sparam == "1") QL_Wake((int)lparam, (int)dparam);
        else if (sparam == "0") QL_Sleep();
        else if (QL_StandbyActive) QL_Wake((int)lparam, (int)dparam);
        else QL_Sleep();
        return;
    }
    if (id == CHARTEVENT_CUSTOM + 7702) return; // Ignore our own re-stack trigger sent to SesChart.
    if (id == CHARTEVENT_CUSTOM + 7703)
    {
        // SesChart just brought its cards above our draggable lines; re-stack our dialog above the cards (never emits 7702 back).
        if (!QL_StandbyActive && QL_Initialized && CheckPointer(ExtDialog) == POINTER_DYNAMIC)
        {
            ExtDialog.HideShowMaximize();
            QL_MarkRedrawState();
            ChartRedraw(0);
        }
        return;
    }
    if (QL_StandbyActive) return;

    static bool ql_dialog_drag_active = false;
    bool ql_skip_dialog_event = false;
    if (id == CHARTEVENT_MOUSE_MOVE)
    {
        static bool prev_mouse_down = false;
        static ulong last_pos_lbl_ms = 0;
        Mouse_Last_X = (int)lparam;
        Mouse_Last_Y = (int)dparam;
        QL_MouseLeftDown = (((uint)sparam & 1) == 1);
        bool just_pressed  = (!prev_mouse_down && QL_MouseLeftDown);
        bool just_released = (prev_mouse_down && !QL_MouseLeftDown);
        prev_mouse_down = QL_MouseLeftDown;
        if (!QL_MouseLeftDown && !just_released) return; // Never churn ExtDialog.OnEvent / redraw on idle mouse moves.

        bool inside_dialog = false;
        if (CheckPointer(ExtDialog) == POINTER_DYNAMIC)
        {
            int dx = ExtDialog.Left(), dy = ExtDialog.Top();
            int dw = ExtDialog.Width(), dh = ExtDialog.Height();
            inside_dialog = (Mouse_Last_X >= dx - 8 && Mouse_Last_X <= dx + dw + 8 &&
                             Mouse_Last_Y >= dy - 8 && Mouse_Last_Y <= dy + dh + 8);
        }
        if (just_pressed && inside_dialog) ql_dialog_drag_active = true;
        if (QL_MouseLeftDown)
        {
            ulong now_ms = GetTickCount64();
            if (now_ms - last_pos_lbl_ms >= 40)
            {
                last_pos_lbl_ms = now_ms;
                ExtDialog.UpdatePositionLineLabels(); // A trade's TP line may be dragged: its R:R follows.
            }
        }
        ql_skip_dialog_event = (!ql_dialog_drag_active && !inside_dialog && !just_released);
        if (just_released) ql_dialog_drag_active = false;
        if (((uint)sparam & 1) == 1) // While left mouse button is down.
        {
            if ((sets.SLDistanceInPoints) || ((ShowATROptions) && (sets.ATRMultiplierSL > 0)))
            {
                double current_line_price = NormalizeDouble(ObjectGetDouble(ChartID(), ObjectPrefix + "StopLossLine", OBJPROP_PRICE, 0), _Digits);
                if (MathAbs(current_line_price - tStopLossLevel) > _Point / 2.0) // != for doubles.
                {
                    StopLossLineIsBeingMoved = true;
                }
                else StopLossLineIsBeingMoved = false;
            }
            if ((sets.StopLimitDistanceInPoints) && (sets.EntryType == StopLimit))
            {
                double current_sp_line_price = NormalizeDouble(ObjectGetDouble(ChartID(), ObjectPrefix + "StopPriceLine", OBJPROP_PRICE, 0), _Digits);
                if (MathAbs(current_sp_line_price - tStopPriceLevel) > _Point / 2.0) // != for doubles.
                {
                    StopPriceLineIsBeingMoved = true;
                }
                else StopPriceLineIsBeingMoved = false;
            }
            if ((sets.TPDistanceInPoints) || ((ShowATROptions) && (sets.ATRMultiplierTP > 0)))
            {
                ArrayInitialize(TakeProfitLineIsBeingMoved, false);
                double current_line_price = NormalizeDouble(ObjectGetDouble(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_PRICE, 0), _Digits);
                if (MathAbs(current_line_price - tTakeProfitLevel) > _Point / 2.0) // != for doubles.
                {
                    TakeProfitLineIsBeingMoved[0] = true;
                }
                // Additional take-profits.
                else
                {
                    for (int i = 1; i < sets.TakeProfitsNumber; i++) // Will fire only if sets.TakeProfitsNumber > 1.
                    {
                        if (sets.TP[i] != 0) // With zero points TP, keep the TP lines at zero level - as with the main TP level.
                        {
                            current_line_price = NormalizeDouble(ObjectGetDouble(ChartID(), ObjectPrefix + "TakeProfitLine" + IntegerToString(i), OBJPROP_PRICE, 0), _Digits);
                            if (MathAbs(current_line_price - sets.TP[i]) > _Point / 2.0) // != for doubles.
                            {
                                TakeProfitLineIsBeingMoved[i] = true;
                                break;
                            }
                        }
                    }
                }
            }
        }
    }

    // An open trade's TP line was released: move that trade's TP (QuickLotPositions.mqh).
    if ((id == CHARTEVENT_OBJECT_DRAG) && (StringFind(sparam, ObjectPrefix + QL_POS_LINE) == 0))
    {
        ExtDialog.OnPositionLineDropped(sparam);
        return;
    }

    // Clicks on objects that cannot be processed via the class Event Map.
    if (id == CHARTEVENT_OBJECT_CLICK)
    {
        // Strategy Tester (visual mode) support - the outside Close buttons and their corner switch:
        if ((bool)MQLInfoInteger(MQL_VISUAL_MODE))
        {
            if (StringFind(sparam, "m_BtnOutsideCloseButtonsSwitchButton") >= 0)
            {
                ExtDialog.ProcessOutsideCloseButtonsSwitchClick();
                return;
            }
            else if (StringFind(sparam, "m_BtnOutsideClose") >= 0)
            {
                int start_pos = StringFind(sparam, "m_BtnOutsideClose") + StringLen("m_BtnOutsideClose");
                ExtDialog.ProcessOutsideCloseButtonClick((ulong)StringToInteger(StringSubstr(sparam, start_pos)));
                return;
            }
        }
        // This cannot be done using the panel's event handler because the outside trade button isn't added to its list of controls.
        if (sparam == ExtDialog.Name() + "m_OutsideTradeButton")
        {
            ExtDialog.m_OutsideTradeButton.Pressed(false);
            DoTrade();
        }
        // Setting flags to mark Edit controls as being edited to avoid changing their values during that process:
        else if (sparam == ExtDialog.Name() + "m_EdtPosSize")
        {
            ExtDialog.OnClickEdtPosSize();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtEntryLevel")
        {
            ExtDialog.OnClickEdtEntryLevel();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtSL")
        {
            ExtDialog.OnClickEdtSL();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtTP")
        {
            ExtDialog.OnClickEdtTP();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtAccount")
        {
            ExtDialog.OnClickEdtAccount();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtRiskPIn")
        {
            ExtDialog.OnClickEdtRiskPIn();
        }
        else if (sparam == ExtDialog.Name() + "m_EdtRiskMIn")
        {
            ExtDialog.OnClickEdtRiskMIn();
        }
        else if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_EdtAdditionalTPEdits")) == ExtDialog.Name() + "m_EdtAdditionalTPEdits")
        {
            int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_EdtAdditionalTPEdits"))) - 1;
            ExtDialog.OnClickAdditionalTPEdit(i);
        }
        else if (sparam == ExtDialog.Name() + "m_EdtTradingTPEdit1") // Needed only for the main TP as others aren't updated unless their lines are being moved, which means that the Edits aren't in focus at that time.
        {
            ExtDialog.OnClickEdtTradingTPEdit1();
        }
        else ExtDialog.ProcessCompactObjectClick(sparam); // Edits of the compact view.
    }

    if (id == CHARTEVENT_CLICK) // Avoid "sticking" of xxxLineIsBeingMoved variables.
    {
        StopLossLineIsBeingMoved = false;
        StopPriceLineIsBeingMoved = false;
        ArrayInitialize(TakeProfitLineIsBeingMoved, false);
    }

    // Remember the panel's location to have the same location for minimized and maximized states.
    if ((id == CHARTEVENT_CUSTOM + ON_DRAG_END) && (lparam == -1))
    {
        ExtDialog.remember_top = ExtDialog.Top();
        ExtDialog.remember_left = ExtDialog.Left();
    }

    // Catch multiple TP fields.
    if (sets.TakeProfitsNumber > 1)
    {
        if (id == CHARTEVENT_OBJECT_ENDEDIT)
        //if (id == CHARTEVENT_CUSTOM + ON_END_EDIT)
        {
            // Additional take-profit field #N on Main tab.
            if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_EdtAdditionalTPEdits")) == ExtDialog.Name() + "m_EdtAdditionalTPEdits")
            {
                int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_EdtAdditionalTPEdits"))) - 1;
                ExtDialog.UpdateAdditionalTPEdit(i);
            }
            // Take-profit field #N on Trading tab.
            else if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_EdtTradingTPEdit")) == ExtDialog.Name() + "m_EdtTradingTPEdit")
            {
                int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_EdtTradingTPEdit"))) - 1;
                ExtDialog.UpdateTradingTPEdit(i);
            }
            // Take-profit share field #N on Trading tab.
            else if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_EdtTradingTPShareEdit")) == ExtDialog.Name() + "m_EdtTradingTPShareEdit")
            {
                int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_EdtTradingTPShareEdit"))) - 1;
                ExtDialog.UpdateTradingTPShareEdit(i);
            }
        }
        else if (id == CHARTEVENT_CUSTOM + ON_CLICK)
        {
            // Additional take-profit increase button #N on Main tab.
            if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_BtnAdditionalTPButtonsIncrease")) == ExtDialog.Name() + "m_BtnAdditionalTPButtonsIncrease")
            {
                int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_BtnAdditionalTPButtonsIncrease"))) - 1;
                ExtDialog.ProcessAdditionalTPButtonsIncrease(i);
            }
            // Additional take-profit decrease button #N on Main tab.
            else if (StringSubstr(sparam, 0, StringLen(ExtDialog.Name() + "m_BtnAdditionalTPButtonsDecrease")) == ExtDialog.Name() + "m_BtnAdditionalTPButtonsDecrease")
            {
                int i = (int)StringToInteger(StringSubstr(sparam, StringLen(ExtDialog.Name() + "m_BtnAdditionalTPButtonsDecrease"))) - 1;
                ExtDialog.ProcessAdditionalTPButtonsDecrease(i);
            }
            // Because there is a bug that keeps a control's Id() = -1 if it is created after the panel is initialized. So, it cannot be processed with the panel's event processor.
            else if (sparam == ExtDialog.Name() + "m_BtnTakeProfitsNumberRemove")
            {
                ExtDialog.OnClickBtnTakeProfitsNumberRemove();
            }
            else if (sparam == ExtDialog.Name() + "m_BtnTPsInward")
            {
                ExtDialog.OnClickBtnTPsInward();
            }
            else if (sparam == ExtDialog.Name() + "m_BtnTPsOutward")
            {
                ExtDialog.OnClickBtnTPsOutward();
            }
            else if (sparam == ExtDialog.Name() + "m_BtnTradingTPShare")
            {
                ExtDialog.OnClickBtnTradingTPShare();
            }
        }
    }

    // Track whether one of the panel's edit fields is being typed in: from a click on an editable field until its editing ends (or another object is clicked).
    if (id == CHARTEVENT_OBJECT_CLICK)
    {
        PanelEditActive = ((StringFind(sparam, ExtDialog.Name()) == 0) && (ObjectGetInteger(ChartID(), sparam, OBJPROP_TYPE) == OBJ_EDIT) && (!ObjectGetInteger(ChartID(), sparam, OBJPROP_READONLY)));
    }
    else if (id == CHARTEVENT_OBJECT_ENDEDIT) PanelEditActive = false;

    if ((id == CHARTEVENT_KEYDOWN) && (EnableHotkeys) && (!PanelEditActive)) // Hotkeys are off by default. Typing into the panel's fields must never trigger them (e.g., Shift+T would open a trade, Tab would flip the direction).
    {
        short key = (short)lparam;
        if (key < 65 || (key > 90 && key < 97) || key > 122) // Not a capital or normal letter.
        {
            // Get Unicode key value.
            key = TranslateKey((int)lparam);
            // In case of failure, use raw value.
            if (key == -1) key = (short)lparam;
        }

        // Trade direction:
        if (HotkeyPressed(Hotkeys[HK_SwitchEntryDirection], key))
        {
            SwitchEntryDirection();
        }
        // Order type:
        else if (HotkeyPressed(Hotkeys[HK_SwitchOrderType], key))
        {
            ExtDialog.OnClickBtnOrderType();
            QL_MarkRedrawState();
            ChartRedraw();
        }
        // Hide/Show lines:
        else if (HotkeyPressed(Hotkeys[HK_SwitchHideShowLines], key))
        {
            ExtDialog.OnClickBtnLines();
            QL_MarkRedrawState();
            ChartRedraw();
        }  
        // Trade:
        else if (HotkeyPressed(Hotkeys[HK_Trade], key))
        {
            DoTrade(); 
        }
        // Set stop-loss:
        else if (HotkeyPressed(Hotkeys[HK_SetStopLoss], key))
        {
            // Capture point price location.
            int subwindow;
            double price;
            datetime time; // Dummy.
            ChartXYToTimePrice(ChartID(), Mouse_Last_X, Mouse_Last_Y, subwindow, time, price);
            // If valid, move the SL line there.
            if ((subwindow == 0) && (price > 0))
            {
                if (TickSize > 0) price = NormalizeDouble(MathRound(price / TickSize) * TickSize, _Digits);
                ObjectSetDouble(ChartID(), ObjectPrefix + "StopLossLine", OBJPROP_PRICE, price);
                if ((sets.SLDistanceInPoints) || (ShowATROptions)) ExtDialog.UpdateFixedSL();
                ExtDialog.RefreshValues();
                QL_MarkRedrawState();
                ChartRedraw();
            }
        }
        // Set take-profit:
        else if (HotkeyPressed(Hotkeys[HK_SetTakeProfit], key))
        {
            // Capture point price location.
            int subwindow;
            double price;
            datetime time; // Dummy.
            ChartXYToTimePrice(ChartID(), Mouse_Last_X, Mouse_Last_Y, subwindow, time, price);
            // If valid, move the TP line there.
            if ((subwindow == 0) && (price > 0))
            {
                // If "TP locked on SL" mode was on, turn it off.
                if (sets.TPLockedOnSL)
                {
                    sets.TPLockedOnSL = false;
                    ObjectSetInteger(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_SELECTABLE, true);
                    ObjectSetInteger(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_SELECTED, sets.WasSelectedTakeProfitLine);
                    ExtDialog.ResetChkTPLockedOnSL();
                    SaveTPDefault(); // QuickLot: fixed R:R is off now - new charts in this MT5 start that way.
                }
                if (TickSize > 0) price = NormalizeDouble(MathRound(price / TickSize) * TickSize, _Digits);
                ObjectSetDouble(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_PRICE, price);
                if (sets.ShowLines) ObjectSetInteger(ChartID(), ObjectPrefix + "TakeProfitLine", OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
                if ((sets.TPDistanceInPoints) || (ShowATROptions)) ExtDialog.UpdateFixedTP();
                ExtDialog.ShowTPRelatedEdits();
                ExtDialog.RefreshValues();
                if ((PrefillAdditionalTPsBasedOnMain) && (sets.TakeProfitsNumber > 1))
                {
                    ExtDialog.DoPrefillAdditionalTPsBasedOnMain();
                }
                ExtDialog.HideShowMaximize();
                ExtDialog.MoveAndResize();
            }
        }
        // Set entry:
        else if (HotkeyPressed(Hotkeys[HK_SetEntry], key))
        {
            // Capture point price location.
            int subwindow;
            double price;
            datetime time; // Dummy.
            ChartXYToTimePrice(ChartID(), Mouse_Last_X, Mouse_Last_Y, subwindow, time, price);
            // If valid, move the Entry line there and switch from Instant to Pending if necessary.
            if ((subwindow == 0) && (price > 0))
            {
                if (TickSize > 0) price = NormalizeDouble(MathRound(price / TickSize) * TickSize, _Digits);
                ObjectSetDouble(ChartID(), ObjectPrefix + "EntryLine", OBJPROP_PRICE, price);
                if (sets.EntryType == Instant)
                {
                    ExtDialog.OnClickBtnOrderType(); // Includes RefreshValues().
                }
                else ExtDialog.RefreshValues();
                QL_MarkRedrawState();
                ChartRedraw();
            }
        }
        // Minimize/maximize:
        else if (HotkeyPressed(Hotkeys[HK_MinimizeMaximize], key))
        {
            ExtDialog.EmulateMinMaxClick();
        }
        // Switch SL between points and level:
        else if (HotkeyPressed(Hotkeys[HK_SwitchSLPointsLevel], key))
        {
            if (sets.SLDistanceInPoints) sets.SLDistanceInPoints = false; // If was in points, set to level.
            else
            {
                sets.SLDistanceInPoints = true; // If was in level, set to points.
                sets.StopLoss = (int)MathRound(MathAbs(sets.StopLossLevel - sets.EntryLevel) / _Point);
            }
            ExtDialog.UpdateSLLabelText(); // The label's (or button's) text differs between the level and points modes.
            ExtDialog.RefreshValues();
        }
        // Switch TP between points and level:
        else if (HotkeyPressed(Hotkeys[HK_SwitchTPPointsLevel], key))
        {
            if (sets.TPDistanceInPoints) sets.TPDistanceInPoints = false; // If was in points, set to level.
            else
            {
                sets.TPDistanceInPoints = true; // If was in level, set to points.
                if (sets.TakeProfitLevel != 0) sets.TakeProfit = (int)MathRound(MathAbs(sets.TakeProfitLevel - sets.EntryLevel) / _Point);
                // Additional take-profits.
                if (sets.TakeProfitsNumber > 1)
                {
                    for (int i = 1; i < sets.TakeProfitsNumber; i++)
                    {
                        if (sets.TP[i] != 0) // With zero points TP, keep the TP lines at zero level - as with the main TP level.
                        {
                            if (sets.TP[i] != 0) ExtDialog.AdditionalTPEdits[i - 1].Text(DoubleToString(MathAbs(MathRound((sets.TP[i] - sets.EntryLevel) / _Point)), 0));
                        }
                    }
                }
            }
            ExtDialog.RefreshValues();
        }
        // Switch stop-limit price between points and level:
        else if (HotkeyPressed(Hotkeys[HK_SwitchStopLimitPointsLevel], key))
        {
            if (sets.StopLimitDistanceInPoints) sets.StopLimitDistanceInPoints = false; // If was in points, set to level.
            else
            {
                sets.StopLimitDistanceInPoints = true; // If was in level, set to points.
                sets.StopLimit = (int)MathRound(MathAbs(sets.StopPriceLevel - sets.EntryLevel) / _Point);
            }
            ExtDialog.RefreshValues();
        }
    }

    // Call Panel's event handler only if it is not a CHARTEVENT_CHART_CHANGE - workaround for minimization bug on chart switch.
    if (id != CHARTEVENT_CHART_CHANGE && !ql_skip_dialog_event)
    {
        ExtDialog.OnEvent(id, lparam, dparam, sparam);
        if (id >= CHARTEVENT_CUSTOM)
        {
            QL_MarkRedrawState();
            ChartRedraw();
        }
    }

    // Recalculate on chart changes, clicks, and certain object dragging.
    if ((id == CHARTEVENT_CLICK) || (id == CHARTEVENT_CHART_CHANGE) ||
            ((id == CHARTEVENT_OBJECT_DRAG) && ((sparam == ObjectPrefix + "EntryLine") || (sparam == ObjectPrefix + "StopLossLine") || (StringFind(sparam, ObjectPrefix + "TakeProfitLine") != -1) || (sparam == ObjectPrefix + "StopPriceLine"))))
    {
        if (id == CHARTEVENT_OBJECT_DRAG)
        {
            // Moving lines when fixed SL/TP distance is enabled. Should set a new fixed SL/TP distance.
            if ((sets.SLDistanceInPoints) || (sets.TPDistanceInPoints) || (sets.StopLimitDistanceInPoints) || (ShowATROptions))
            {
                if (sparam == ObjectPrefix + "StopLossLine") ExtDialog.UpdateFixedSL();
                else if (sparam == ObjectPrefix + "TakeProfitLine") ExtDialog.UpdateFixedTP();
                else if ((sets.StopLimitDistanceInPoints) && (sparam == ObjectPrefix + "StopPriceLine")) ExtDialog.UpdateFixedStopLimit();
                else if ((sets.TakeProfitsNumber > 1) && (StringFind(sparam, ObjectPrefix + "TakeProfitLine") != -1))
                {
                    int len = StringLen(ObjectPrefix + "TakeProfitLine");
                    int i = (int)StringToInteger(StringSubstr(sparam, len));
                    if (i >= 1) ExtDialog.UpdateAdditionalFixedTP(i); // Prevents accessing AdditionalTPEdits[] at -1 if a stray object with a similar name is found.
                }
            }
            // Update required for additional TP fields on the Trading panel.
            if ((!sets.TPDistanceInPoints) && (sets.TakeProfitsNumber > 1) && (StringFind(sparam, ObjectPrefix + "TakeProfitLine") != -1))
            {
                AdditionalTPLineMoved = true; // Will refresh the .Text of the Trading panel's respective TP Edit in DisplayValues().
            }
        }

        if (sparam == ObjectPrefix + "StopLossLine") StopLossLineIsBeingMoved = false; // In any case ending moving state for the stop-loss line.
        if (sparam == ObjectPrefix + "StopPriceLine") StopPriceLineIsBeingMoved = false; // In any case ending moving state for the stop price line.
        if (StringFind(sparam, ObjectPrefix + "TakeProfitLine") != -1) ArrayInitialize(TakeProfitLineIsBeingMoved, false); // In any case ending moving state for the take-profit line.

        if (id == CHARTEVENT_CHART_CHANGE)
        {
            ChartWidth = ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
            ExtDialog.RefreshCompactTheme(); // The chart's background color might have changed.
        }
        else ExtDialog.RefreshValues();

        static bool prev_chart_on_top = false;
        if (QL_ResetPrevOnTop)
        {
            prev_chart_on_top = (bool)ChartGetInteger(ChartID(), CHART_BRING_TO_TOP);
            QL_ResetPrevOnTop = false;
        }
        bool chart_on_top = (bool)ChartGetInteger(ChartID(), CHART_BRING_TO_TOP);
        bool moved_panel = false;
        // If this is an active chart, make sure the panel is visible (not behind the chart's borders). For inactive chart, this will work poorly, because inactive charts get minimized by MetaTrader.
        if (chart_on_top)
        {
            int cur_left = ExtDialog.Left();
            int cur_top  = ExtDialog.Top();
            int chart_height = (int)ChartGetInteger(0, CHART_HEIGHT_IN_PIXELS);
            int chart_width  = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS);
            int new_left = cur_left;
            int new_top  = cur_top;
            if (new_top < 0) new_top = 0;
            if (chart_height > ExtDialog.Height() && new_top + ExtDialog.Height() > chart_height) new_top = chart_height - ExtDialog.Height();
            if (new_left < 0) new_left = 0;
            if (chart_width > ExtDialog.Width() && new_left + ExtDialog.Width() > chart_width) new_left = chart_width - ExtDialog.Width();
            if (new_left != cur_left || new_top != cur_top)
            {
                ExtDialog.Move(new_left, new_top);
                ExtDialog.FixatePanelPosition();
                moved_panel = true;
            }
            // If chart was brought on top, refresh values to move labels.
            if ((prev_chart_on_top == false) && ((ShowMainLineLabels) || (ShowAdditionalEntryLabel) || (ShowAdditionalTPLabel) || (ShowAdditionalSLLabel))) ExtDialog.RefreshValues();
        }
        bool came_to_top = (!prev_chart_on_top && chart_on_top);
        // Remember if the chart is on top or is minimized.
        prev_chart_on_top = chart_on_top;
        if (id != CHARTEVENT_CHART_CHANGE || came_to_top || moved_panel || QL_RedrawStateChanged(false))
        {
            QL_MarkRedrawState();
            ChartRedraw();
        }
    }
}

//+------------------------------------------------------------------+
//| Trade event handler                                              |
//+------------------------------------------------------------------+
void OnTrade()
{
    if (QL_StandbyActive) return;
    ExtDialog.RefreshValues();
    QL_MarkRedrawState();
    ChartRedraw();
}

//+------------------------------------------------------------------+
//| Timer event handler                                              |
//+------------------------------------------------------------------+
void OnTimer()
{
    if (QL_PrewarmPending)
    {
        if (QL_StandbyActive && !QL_Initialized)
        {
            EventKillTimer();
            QL_PrewarmPending = false;
            if (ChartGetInteger(0, CHART_BRING_TO_TOP))
            {
                QL_SuppressRedraw = true;
                QL_StandbyActive  = false;
                DeinitializationReason = -1; // Ensure QL_FinishInit creates ExtDialog even after a TF switch while uninitialized.
                // Read SesChart's published wake anchor if available; otherwise pre-warm off-screen so nothing ever flashes above Close.
                string gvx = "SCH_QL_POS_X_" + IntegerToString(ChartID());
                string gvy = "SCH_QL_POS_Y_" + IntegerToString(ChartID());
                int px = -5000, py = -5000;
                if (GlobalVariableCheck(gvx) && GlobalVariableCheck(gvy))
                {
                    double gx = GlobalVariableGet(gvx);
                    double gy = GlobalVariableGet(gvy);
                    if (gx >= 0.0 && gy >= 0.0)
                    {
                        px = (int)gx;
                        py = (int)gy;
                    }
                }
                int rc = QL_FinishInit(px, py);
                if (rc == INIT_SUCCEEDED)
                {
                    QL_Initialized      = true;
                    QL_PositionedByWake = false; // Always let the first real QL_Wake(x, y) place accurately.
                    QL_ShownOnce        = false; // HideShowMaximize() was deferred while suppressed; run on first wake.
                    ExtDialog.SetCloseButtonTooltip("Hide");
                    ExtDialog.ResetCloseButtonState();
                    QL_ApplyZOrder();
                    QL_HideObjectsForSleep();
                    EventKillTimer(); // QL_FinishInit() armed EventSetTimer(1) — keep pre-warmed standby at zero CPU.
                    QL_StandbyActive = true;
                    QL_SetStateGv(0.0);
                }
                else
                {
                    EventKillTimer();
                    QL_StandbyActive = true;
                    QL_SetStateGv(0.0);
                    Print("QuickLot Panel: pre-warm init failed (", rc, ")");
                }
                QL_SuppressRedraw = false;
            }
        }
        else
        {
            EventKillTimer();
            QL_PrewarmPending = false;
        }
        return;
    }
    if (QL_StandbyActive) return;
    /**
     * Release resource 50ms to prevent freeze
     * when change symbols or close Position Sizer
     * */
    if (GetTickCount64() - LastRecalculationTime < 50) return; 
    bool restored = ExtDialog.CheckAndRestoreLines(); // Check if any lines should be restored.
    if (GetTickCount64() - LastRecalculationTime < 1000)
    {
        if (restored) { QL_MarkRedrawState(); ChartRedraw(); }
        return; // Do not recalculate on timer if less than 1 second passed.
    }
    ExtDialog.RefreshValues();
    if (QL_RedrawStateChanged(true) || restored)
        ChartRedraw();
}

// true = dark mode
// false = light mode
bool DetectDarkMode()
{
    string theme = TerminalInfoString(TERMINAL_COLORTHEME_NAME);
    if (theme == "Dark") return true;
    if (theme == "Light") return false;
    // "System":
    color window_color = (color)TerminalInfoInteger(THEME_COLOR_WINDOW);
    if (window_color == clrWhite) return false;
    return true;
}
//+------------------------------------------------------------------+