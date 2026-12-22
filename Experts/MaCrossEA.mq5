// MaCrossEA.mq5: buys when the fast average crosses above the slow one and closes on the cross back down.
// It trades without a stop loss and does not check the spread or the lot size, so use it on a demo account only.
// Guide: https://algodevelop.com/pine-script-vs-mql/
#include <Trade\Trade.mqh>

input int    FastLen = 10;
input int    SlowLen = 30;
input double Lots    = 0.10;
input ulong  Magic   = 261105;

CTrade   trade;
int      fastHandle = INVALID_HANDLE;
int      slowHandle = INVALID_HANDLE;
datetime lastBar    = 0;

int OnInit()
{
   fastHandle = iMA(_Symbol, _Period, FastLen, 0, MODE_SMA, PRICE_CLOSE);
   slowHandle = iMA(_Symbol, _Period, SlowLen, 0, MODE_SMA, PRICE_CLOSE);
   if(fastHandle == INVALID_HANDLE || slowHandle == INVALID_HANDLE)
      return INIT_FAILED;
   trade.SetExpertMagicNumber(Magic);
   return INIT_SUCCEEDED;
}

void OnDeinit(const int reason)
{
   IndicatorRelease(fastHandle);
   IndicatorRelease(slowHandle);
}

// Ticket of this EA's open position on this symbol, or 0
ulong OurPosition()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket > 0 && PositionGetString(POSITION_SYMBOL) == _Symbol
         && (ulong)PositionGetInteger(POSITION_MAGIC) == Magic)
         return ticket;
   }
   return 0;
}

void OnTick()
{
   datetime barTime = iTime(_Symbol, _Period, 0);
   if(barTime == lastBar)
      return;                                   // act once per new bar

   double fast[2], slow[2];                     // [0] = two bars ago, [1] = last closed bar
   if(CopyBuffer(fastHandle, 0, 1, 2, fast) != 2 ||
      CopyBuffer(slowHandle, 0, 1, 2, slow) != 2)
      return;                                   // data not ready, try on the next tick
   lastBar = barTime;

   bool crossUp   = fast[0] <= slow[0] && fast[1] > slow[1];
   bool crossDown = fast[0] >= slow[0] && fast[1] < slow[1];
   ulong ticket   = OurPosition();

   if(crossUp && ticket == 0)
   {
      if(!trade.Buy(Lots, _Symbol))
         Print("Buy failed: ", trade.ResultRetcode(), " ", trade.ResultRetcodeDescription());
   }
   else if(crossDown && ticket > 0)
   {
      if(!trade.PositionClose(ticket))
         Print("Close failed: ", trade.ResultRetcode(), " ", trade.ResultRetcodeDescription());
   }
}
