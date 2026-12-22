// MaFromHandle.mq5: draws the same kind of line, copied from the built-in iMA() with a handle.
// Guide: https://algodevelop.com/mql5-indicator-tutorial/
#property indicator_chart_window
#property indicator_buffers 1
#property indicator_plots   1
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrOrange

input int InpPeriod = 50;          // MA period

double MaBuffer[];
int    MaHandle = INVALID_HANDLE;

int OnInit()
  {
   SetIndexBuffer(0, MaBuffer, INDICATOR_DATA);
   MaHandle = iMA(_Symbol, _Period, InpPeriod, 0, MODE_SMA, PRICE_CLOSE);
   if(MaHandle == INVALID_HANDLE)
     {
      Print("iMA handle failed, error ", GetLastError());
      return(INIT_FAILED);
     }
   return(INIT_SUCCEEDED);
  }

void OnDeinit(const int reason)
  {
   if(MaHandle != INVALID_HANDLE)
      IndicatorRelease(MaHandle);
  }

int OnCalculate(const int rates_total, const int prev_calculated,
                const int begin, const double &price[])
  {
   if(BarsCalculated(MaHandle) < rates_total)  // iMA has not finished yet
      return(0);
   int count = (prev_calculated == 0) ? rates_total
                                      : rates_total - prev_calculated + 1;
   if(CopyBuffer(MaHandle, 0, 0, count, MaBuffer) <= 0)
      return(0);                                 // try again on the next tick
   return(rates_total);
  }
