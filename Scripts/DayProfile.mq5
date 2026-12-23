// DayProfile: volume profile of the previous day (POC, VAH, VAL) from M1 bars, printed on the Experts tab
// Guide: https://algodevelop.com/volume-profile-indicator-mt5/
// MIT licence, https://github.com/iamkazi2050/mql5-examples
#property script_show_inputs
input int    InpRowPoints = 10;    // Row height in points
input double InpArea      = 70.0;  // Value area, percent

void OnStart()
  {
   datetime from = iTime(_Symbol, PERIOD_D1, 1);
   datetime to   = iTime(_Symbol, PERIOD_D1, 0) - 1;
   MqlRates m1[];
   int n = CopyRates(_Symbol, PERIOD_M1, from, to, m1);
   if(n <= 0 || InpRowPoints < 1)
     { Print("No M1 bars. Open an M1 chart once, then retry. Error ", GetLastError()); return; }

   double step = InpRowPoints * _Point, lo = m1[0].low, hi = m1[0].high;
   long   real = 0;
   for(int i = 0; i < n; i++)
     { lo = MathMin(lo, m1[i].low); hi = MathMax(hi, m1[i].high); real += m1[i].real_volume; }

   int rows = (int)MathFloor((hi - lo) / step + 1e-9) + 1;
   double vol[];
   ArrayResize(vol, rows);
   ArrayInitialize(vol, 0.0);

   double total = 0;
   for(int i = 0; i < n; i++)
     {
      double v = (double)(real > 0 ? m1[i].real_volume : m1[i].tick_volume);
      int a = (int)MathFloor((m1[i].low  - lo) / step + 1e-9);
      int b = (int)MathFloor((m1[i].high - lo) / step + 1e-9);
      for(int r = a; r <= b; r++) vol[r] += v / (b - a + 1);
      total += v;
     }

   int poc = ArrayMaximum(vol), up = poc, dn = poc;
   double sum = vol[poc], target = total * InpArea / 100.0;
   while(sum < target && (up < rows - 1 || dn > 0))
     {
      double above = up < rows - 1 ? vol[up + 1] : -1;
      double below = dn > 0 ? vol[dn - 1] : -1;
      if(above >= below) { up++; sum += above; }
      else               { dn--; sum += below; }
     }

   PrintFormat("%s, %s volume: POC %s, VAH %s, VAL %s", TimeToString(from, TIME_DATE),
               real > 0 ? "real" : "tick",
               DoubleToString(lo + (poc + 0.5) * step, _Digits),
               DoubleToString(lo + (up + 1) * step, _Digits),
               DoubleToString(lo + dn * step, _Digits));
  }
