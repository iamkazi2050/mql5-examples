// WhyNoTrade.mq5: prints what would block a trade on this chart. It never sends an order.
// Guide: https://algodevelop.com/mt5-ea-not-trading/
input double InpLots      = 0.01; // the lot size your EA uses
input int    InpMaxSpread = 30;   // your EA's spread limit, in points
bool SessionOpen()
{
   MqlDateTime t;
   datetime now = TimeTradeServer(t);
   long sec = (long)now % 86400;
   datetime from, to;
   for(uint i = 0; SymbolInfoSessionTrade(_Symbol, (ENUM_DAY_OF_WEEK)t.day_of_week, i, from, to); i++)
   {
      long a = (long)from % 86400, b = (long)to % 86400;
      if(b == 0) b = 86400;   // a session that ends at midnight
      if(sec >= a && sec < b) return true;
   }
   return false;
}
string Blockers()
{
   string s = "";
   if(!TerminalInfoInteger(TERMINAL_CONNECTED))     s += "no connection; ";
   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED)) s += "Algo Trading button is off; ";
   if(!MQLInfoInteger(MQL_TRADE_ALLOWED))           s += "this program may not trade; ";
   if(!AccountInfoInteger(ACCOUNT_TRADE_ALLOWED))   s += "account is read only or disabled; ";
   if(!AccountInfoInteger(ACCOUNT_TRADE_EXPERT))    s += "server forbids EAs; ";
   if(SymbolInfoInteger(_Symbol, SYMBOL_TRADE_MODE) != SYMBOL_TRADE_MODE_FULL)
      s += "symbol is not in full trade mode; ";
   if(!SessionOpen()) s += "outside the trading session; ";
   long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(spread > InpMaxSpread) s += StringFormat("spread %I64d is over %d; ", spread, InpMaxSpread);
   double vmin = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   if(InpLots < vmin) s += StringFormat("lot %g is under the minimum %g; ", InpLots, vmin);
   double margin = 0, ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   if(!OrderCalcMargin(ORDER_TYPE_BUY, _Symbol, InpLots, ask, margin))
      s += StringFormat("margin check failed, error %d; ", GetLastError());
   else if(margin > freeMargin)
      s += StringFormat("needs %.2f margin, free %.2f; ", margin, freeMargin);
   return s;
}
void Report()
{
   string s = Blockers();
   Print(_Symbol, ": ", s == "" ? "nothing outside the EA blocks a trade" : s);
}
int OnInit()
{
   EventSetTimer(60);
   Report();
   return INIT_SUCCEEDED;
}
void OnDeinit(const int reason) { EventKillTimer(); }
void OnTimer() { Report(); }
