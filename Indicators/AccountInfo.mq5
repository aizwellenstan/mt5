//+------------------------------------------------------------------+
//| Minimum balance to avoid margin call over 320 days               |
//+------------------------------------------------------------------+
#property strict

double GetMDD(string symbol, int days)
{
   double peak = -DBL_MAX, trough = DBL_MAX, mdd = 0.0;
   for(int i=days; i>=0; i--)
   {
      double price = iClose(symbol, PERIOD_D1, i);
      if(price > peak) peak = price;
      if(price < trough) trough = price;
      double dd = (peak - trough) / peak;
      if(dd > mdd) mdd = dd;
   }
   return mdd;
}

void OnStart()
{
   long leverage = AccountInfoInteger(ACCOUNT_LEVERAGE);
   Print("Account leverage: 1:", leverage);
   double margin_call_level = AccountInfoDouble(ACCOUNT_MARGIN_SO_CALL);
   Print("Margin call level (%): ", margin_call_level);
   string symbol = _Symbol;
   double price = iClose(symbol, PERIOD_D1, 0);
   double contract_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_CONTRACT_SIZE);
   double volume = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
   Print("Min volume: ", volume);

   // Step 1: get MDD over last 320 days
   double mdd = GetMDD(symbol, 320);

   // Step 2: notional & margin
   double notional = contract_size * price * volume;
   double margin_used = notional / leverage;

   // Step 3: minimum balance
   double min_balance = (mdd * notional) + (margin_call_level/100.0 * margin_used);

   Print("Minimum balance required: ", min_balance);
}
