// MaCrossArrows.mq5: two moving averages with arrows on closed bars.
// Guide: https://algodevelop.com/mql5-indicator-tutorial/
#property indicator_chart_window
#property indicator_buffers 4
#property indicator_plots   4
#property indicator_label1  "Fast MA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_label2  "Slow MA"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrOrange
#property indicator_label3  "Cross up"
#property indicator_type3   DRAW_ARROW
#property indicator_color3  clrLimeGreen
#property indicator_label4  "Cross down"
#property indicator_type4   DRAW_ARROW
#property indicator_color4  clrRed
input int InpFast = 10; // Fast period
input int InpSlow = 30; // Slow period
double FastBuf[], SlowBuf[], UpBuf[], DownBuf[];
int hFast = INVALID_HANDLE, hSlow = INVALID_HANDLE;
int OnInit()
  {
   if(InpFast < 1 || InpSlow <= InpFast)
      return(INIT_PARAMETERS_INCORRECT);
   SetIndexBuffer(0, FastBuf, INDICATOR_DATA);
   SetIndexBuffer(1, SlowBuf, INDICATOR_DATA);
   SetIndexBuffer(2, UpBuf,   INDICATOR_DATA);
   SetIndexBuffer(3, DownBuf, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpFast - 1);
   PlotIndexSetInteger(1, PLOT_DRAW_BEGIN, InpSlow - 1);
   PlotIndexSetInteger(2, PLOT_ARROW, 233); // Wingdings up arrow
   PlotIndexSetInteger(3, PLOT_ARROW, 234); // Wingdings down arrow
   for(int p = 0; p < 4; p++)
      PlotIndexSetDouble(p, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   hFast = iMA(_Symbol, _Period, InpFast, 0, MODE_SMA, PRICE_CLOSE);
   hSlow = iMA(_Symbol, _Period, InpSlow, 0, MODE_SMA, PRICE_CLOSE);
   if(hFast == INVALID_HANDLE || hSlow == INVALID_HANDLE)
     {
      Print("iMA handle failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   return(INIT_SUCCEEDED);
  }
void OnDeinit(const int reason)
  {
   if(hFast != INVALID_HANDLE) IndicatorRelease(hFast);
   if(hSlow != INVALID_HANDLE) IndicatorRelease(hSlow);
  }
bool Pull(const int handle, const int count, double &buf[])
  {
   ResetLastError();
   int got = CopyBuffer(handle, 0, 0, count, buf);
   if(got == count)
      return(true);
   Print("CopyBuffer got ", got, " of ", count, ", error ", GetLastError());
   return(false);
  }
int OnCalculate(const int rates_total, const int prev_calculated,
                const datetime &time[], const double &open[],
                const double &high[], const double &low[],
                const double &close[], const long &tick_volume[],
                const long &volume[], const int &spread[])
  {
   if(rates_total <= InpSlow)
      return(0);
   if(BarsCalculated(hFast) < rates_total || BarsCalculated(hSlow) < rates_total)
      return(0); // not ready, try again on the next tick
   ArraySetAsSeries(high, false); // index 0 = oldest bar
   ArraySetAsSeries(low, false);
   int count = (prev_calculated == 0) ? rates_total
                                      : rates_total - prev_calculated + 1;
   if(!Pull(hFast, count, FastBuf) || !Pull(hSlow, count, SlowBuf))
      return(0);
   int start = (prev_calculated == 0) ? 0 : prev_calculated - 1;
   for(int i = start; i < rates_total; i++)
     {
      UpBuf[i] = EMPTY_VALUE;
      DownBuf[i] = EMPTY_VALUE;
      if(i < InpSlow || i == rates_total - 1)
         continue; // no full window yet, or the bar is still open
      if(FastBuf[i - 1] <= SlowBuf[i - 1] && FastBuf[i] > SlowBuf[i])
         UpBuf[i] = low[i];
      if(FastBuf[i - 1] >= SlowBuf[i - 1] && FastBuf[i] < SlowBuf[i])
         DownBuf[i] = high[i];
     }
   return(rates_total);
  }
