//+------------------------------------------------------------------+
//| IchimokuWaveTP.mq4                                               |
//| Educational Ichimoku-style wave / take-profit level indicator     |
//| for MetaTrader 4. Not financial advice; the TP level is a simple |
//| multiple of one bar's range and price may never reach it. Test   |
//| on a demo account first.                                         |
//+------------------------------------------------------------------+
#property copyright "Amir Zamani"
#property link      "https://github.com/Amirzamani1l/IchimokuWaveTP"
#property version   "1.10"
#property strict
#property indicator_chart_window
#property indicator_buffers 0
#property indicator_plots   0

input int    TenkanPeriod      = 9;    // Tenkan-sen period
input int    KijunPeriod       = 26;   // Kijun-sen period
input int    SenkouSpanBPeriod = 52;   // Senkou Span B period
input double TPFactor          = 1.5;  // Factor to calculate TP
input bool   alertOncePerBar   = true; // true: max 1 alert per bar/direction; false: alert only when the trend label changes

double Tenkan, Kijun, SenkouA, SenkouB, Chikou;

datetime lastAlertBarTime   = 0;
int      lastAlertDirection = 0; // 1 = bullish, -1 = bearish, 0 = none

int OnInit()
{
   if(TenkanPeriod < 1 || KijunPeriod < 1 || SenkouSpanBPeriod < 1)
   {
      Print("IchimokuWaveTP: all periods must be at least 1.");
      return INIT_PARAMETERS_INCORRECT;
   }
   if(TPFactor <= 0)
   {
      Print("IchimokuWaveTP: TP factor must be positive.");
      return INIT_PARAMETERS_INCORRECT;
   }
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   ObjectDelete(0, "BullishWave");
   ObjectDelete(0, "BearishWave");
}

// Function to calculate Ichimoku values.
// NOTE: simplified approximation - each value uses the high/low of the
// single bar `period` bars back, not the highest high / lowest low over
// the whole period as in standard Ichimoku (see README).
void CalculateIchimoku()
{
    Tenkan = (iHigh(NULL, 0, TenkanPeriod) + iLow(NULL, 0, TenkanPeriod)) / 2;
    Kijun = (iHigh(NULL, 0, KijunPeriod) + iLow(NULL, 0, KijunPeriod)) / 2;
    SenkouA = (Tenkan + Kijun) / 2;
    SenkouB = (iHigh(NULL, 0, SenkouSpanBPeriod) + iLow(NULL, 0, SenkouSpanBPeriod)) / 2;
    Chikou = iClose(NULL, 0, KijunPeriod); // Kijun period back (26 by default)
}

// Draw or update a wave trend line. ObjectCreate() fails when the object
// already exists, so update its coordinates in that case instead of
// silently leaving the first tick's line on the chart forever.
void DrawWave(string name, datetime time1, double price1,
              datetime time2, double price2)
{
    if(ObjectFind(0, name) < 0)
        ObjectCreate(0, name, OBJ_TREND, 0, time1, price1, time2, price2);
    else
    {
        ObjectSetInteger(0, name, OBJPROP_TIME, 0, time1);
        ObjectSetDouble(0, name, OBJPROP_PRICE, 0, price1);
        ObjectSetInteger(0, name, OBJPROP_TIME, 1, time2);
        ObjectSetDouble(0, name, OBJPROP_PRICE, 1, price2);
    }
}

// OnCalculate function to draw waves and TP
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
    int maxPeriod = MathMax(TenkanPeriod,
                      MathMax(KijunPeriod, SenkouSpanBPeriod));
    if(rates_total <= maxPeriod)
        return 0;

    CalculateIchimoku();

    // Determine the trend
    double lastClose = iClose(NULL, 0, 0);
    double lastHigh = iHigh(NULL, 0, 1);
    double lastLow = iLow(NULL, 0, 1);

    // iTime() names bars unambiguously, regardless of the indexing
    // direction of the time[] array.
    datetime currentBarTime = iTime(NULL, 0, 0);
    datetime previousBarTime = iTime(NULL, 0, 1);

    int direction = 0;
    double tpPrice = 0;
    if(lastClose > Kijun) // Bullish Trend
    {
        direction = 1;
        tpPrice = lastHigh + (lastHigh - lastLow) * TPFactor;
        ObjectDelete(0, "BearishWave");
        DrawWave("BullishWave", previousBarTime, lastLow,
                 currentBarTime, tpPrice);
    }
    else if(lastClose < Kijun) // Bearish Trend
    {
        direction = -1;
        tpPrice = lastLow - (lastHigh - lastLow) * TPFactor;
        ObjectDelete(0, "BullishWave");
        DrawWave("BearishWave", previousBarTime, lastHigh,
                 currentBarTime, tpPrice);
    }

    if(direction != 0)
    {
        bool shouldAlert;
        if(alertOncePerBar)
            shouldAlert = (currentBarTime != lastAlertBarTime ||
                           direction != lastAlertDirection);
        else
            shouldAlert = (direction != lastAlertDirection);

        if(shouldAlert)
        {
            string trend = (direction == 1) ? "Bullish" : "Bearish";
            Alert(trend, " Trend - TP at: ",
                  DoubleToString(tpPrice, Digits()),
                  " (", Symbol(), " ", Period(),
                  "; educational level, not a trade recommendation)");
            lastAlertBarTime = currentBarTime;
        }
        lastAlertDirection = direction;
    }

    return rates_total;
}
//+------------------------------------------------------------------+
