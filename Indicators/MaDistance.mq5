// MaDistance.mq5: distance between the close and its moving average, in points. Converted from MQL4.
// Guide: https://algodevelop.com/trading-bot-development/mt4-to-mt5-conversion/
#property indicator_separate_window
#property indicator_buffers 2
#property indicator_plots   1
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
input int MaPeriod=20;
double Dist[],Ma[];
int    maHandle=INVALID_HANDLE;
int OnInit()
  {
   SetIndexBuffer(0,Dist,INDICATOR_DATA);
   SetIndexBuffer(1,Ma,INDICATOR_CALCULATIONS);
   PlotIndexSetInteger(0,PLOT_DRAW_BEGIN,MaPeriod-1);
   maHandle=iMA(_Symbol,_Period,MaPeriod,0,MODE_SMA,PRICE_CLOSE);
   return(maHandle==INVALID_HANDLE ? INIT_FAILED : INIT_SUCCEEDED);
  }
void OnDeinit(const int reason)
  {
   IndicatorRelease(maHandle);
  }
int OnCalculate(const int rates_total,const int prev_calculated,
                const datetime &time[],const double &open[],
                const double &high[],const double &low[],
                const double &close[],const long &tick_volume[],
                const long &volume[],const int &spread[])
  {
   if(rates_total<MaPeriod || BarsCalculated(maHandle)<rates_total)
      return(0);                       // average not ready, try on the next tick
   int first=(prev_calculated>0) ? prev_calculated-1 : 0;
   int need=rates_total-first;         // new bars plus the open one
   if(CopyBuffer(maHandle,0,0,need,Ma)!=need)
      return(0);
   for(int i=first; i<rates_total; i++)
      Dist[i]=(i<MaPeriod-1) ? 0.0 : (close[i]-Ma[i])/_Point;
   return(rates_total);
  }
