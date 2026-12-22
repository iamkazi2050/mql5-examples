// SimpleMaLine.mq5: draws a simple moving average, worked out bar by bar.
// Guide: https://algodevelop.com/mql5-indicator-tutorial/
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_label1  "SMA"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrDodgerBlue
#property indicator_width1  2

input int InpPeriod = 20;          // Period

double SmaBuffer[];

int OnInit()
  {
   if(InpPeriod < 1)
      return(INIT_PARAMETERS_INCORRECT);
   SetIndexBuffer(0, SmaBuffer, INDICATOR_DATA);
   PlotIndexSetInteger(0, PLOT_DRAW_BEGIN, InpPeriod - 1);
   PlotIndexSetDouble(0, PLOT_EMPTY_VALUE, EMPTY_VALUE);
   IndicatorSetString(INDICATOR_SHORTNAME, "SMA(" + (string)InpPeriod + ")");
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total, const int prev_calculated,
                const int begin, const double &price[])
  {
   int first = begin + InpPeriod - 1;           // first bar with a full window
   if(rates_total <= first)
      return(0);
   ArraySetAsSeries(price, false);              // index 0 = oldest bar
   ArraySetAsSeries(SmaBuffer, false);
   if(prev_calculated == 0)                     // first call or a reset
      for(int i = 0; i < first; i++)
         SmaBuffer[i] = EMPTY_VALUE;
   int start = (prev_calculated > first) ? prev_calculated - 1 : first;
   for(int i = start; i < rates_total; i++)
     {
      double sum = 0.0;
      for(int k = 0; k < InpPeriod; k++)
         sum += price[i - k];
      SmaBuffer[i] = sum / InpPeriod;
     }
   return(rates_total);
  }
