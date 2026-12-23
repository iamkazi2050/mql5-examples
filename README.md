# MQL5 examples for MetaTrader 5

Two Expert Advisors, four indicators and one script from the guides on AlgoDevelop, as files you can open in MetaEditor. Each one is short and shows one technique: new-bar checks, indicator handles, buffers, arrows, a volume profile, or reading why a trade is blocked.

| File | What it does | Guide |
|---|---|---|
| `Experts/MaCrossEA.mq5` | Buys when a fast moving average crosses above a slow one and closes on the cross back down. It works on closed bars and finds its own position by magic number | [Pine Script vs MQL5](https://algodevelop.com/pine-script-vs-mql/) |
| `Experts/WhyNoTrade.mq5` | Checks connection, permissions, session, spread, lot size and margin every minute and prints what would block a trade. It never sends an order | [MT5 EA not trading](https://algodevelop.com/mt5-ea-not-trading/) |
| `Indicators/SimpleMaLine.mq5` | Draws a simple moving average with its own loop. It can also be applied to another indicator | [MQL5 indicator tutorial](https://algodevelop.com/mql5-indicator-tutorial/) |
| `Indicators/MaFromHandle.mq5` | Draws a moving average that comes from `iMA()` through a handle and `CopyBuffer()` | [MQL5 indicator tutorial](https://algodevelop.com/mql5-indicator-tutorial/) |
| `Indicators/MaCrossArrows.mq5` | Two averages with an arrow where they cross. The open bar gets no arrow, so arrows do not flicker | [MQL5 indicator tutorial](https://algodevelop.com/mql5-indicator-tutorial/) |
| `Indicators/MaDistance.mq5` | Shows how far the price is from its average, in points. The guide has the old MQL4 loop next to it | [MT4 to MT5 conversion](https://algodevelop.com/trading-bot-development/mt4-to-mt5-conversion/) |
| `Scripts/DayProfile.mq5` | Prints the point of control and the value area of the previous day, counted from M1 bars | [Volume profile indicator for MT5](https://algodevelop.com/volume-profile-indicator-mt5/) |

## Install a file

1. In MetaTrader 5, open File and then Open Data Folder.
2. Copy the `.mq5` file into `MQL5/Experts`, `MQL5/Indicators` or `MQL5/Scripts`, the same folder name as here.
3. Open it in MetaEditor and press F7. The result is on the Errors tab.
4. In MetaTrader, right-click the Navigator and choose Refresh. Then drag the program onto a chart.

`python test.py` compiles all of them in a temporary folder and compares the table above with the files. It needs Windows with MetaTrader 5.

## What to watch out for

We compiled the seven files on 23 December 2026 with MetaEditor builds 6202 and 6410, with 0 errors and 0 warnings. That is a check of the code only. We have not run them on a chart or a live account.

`MaCrossEA` is a teaching example. It trades a fixed 0.10 lots without a stop loss and checks neither the spread nor the lot sizes your broker allows, so keep it on a demo account. Its first tick can already trade if the cross happened on the last closed bar. When the broker answers 10030 (invalid filling type), add `trade.SetTypeFillingBySymbol(_Symbol);` to `OnInit`.

`WhyNoTrade` reads the conditions around an EA and cannot see the EA's own rules. Set the lot size and the spread limit to the values your EA uses. Its messages are on the Experts tab.

`DayProfile` uses real volume when the broker sends it and tick volume otherwise. It spreads the volume of each M1 bar evenly over the rows the bar touched, so the levels are an estimate and can differ from another tool.

In all four indicators the last bar still moves, because its close is not final yet.

## Official documentation

- [MQL5 Reference](https://www.mql5.com/en/docs), for example [OnCalculate](https://www.mql5.com/en/docs/event_handlers/oncalculate), [iMA](https://www.mql5.com/en/docs/indicators/ima) and [CTrade](https://www.mql5.com/en/docs/standardlibrary/tradeclasses/ctrade)
- [How to compile in MetaEditor](https://www.metatrader5.com/en/metaeditor/help/development/compile)

Written by [AlgoDevelop](https://algodevelop.com/). Trading is risky and these files are examples, so test on a demo account first. The code is under the MIT licence.
