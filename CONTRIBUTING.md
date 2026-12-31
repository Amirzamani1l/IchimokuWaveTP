# Contributing to Ichimoku Wave TP

Thanks for your interest in improving this MetaTrader 4 indicator.

## Ways to contribute

- **Bug fixes:** open an issue or pull request describing the problem. One known issue is documented in the README: the Chikou line is missing a closing parenthesis, so the file does not compile as committed. A fix for that is especially welcome.
- **Standard Ichimoku calculation:** the current Tenkan/Kijun/Senkou values use a single bar's high/low instead of the highest high / lowest low over each period. A pull request implementing the standard calculation (with the change clearly described) would be a real improvement.
- **Plotting and alerts:** indicator buffers for the lines, less noisy alerts (for example once per bar), and cleanup of chart objects on removal are all good candidates.
- **Documentation:** installation help, screenshots from a demo account, and clearer explanations are useful.

## Guidelines

- Keep changes focused: one fix or feature per pull request.
- Compile the indicator in MetaEditor before submitting and mention your MetaTrader 4 build; describe how you checked the behavior on a chart (demo account is fine).
- Do not add profit claims, performance promises, or marketing language. This is an educational tool and descriptions must stay honest about its limitations.
- Match the existing code style where practical.

## Reporting issues

Please do not report trading losses as bugs — the indicator is a learning/charting aid, not a trading system, and it cannot guarantee results. Reports about compile errors, incorrect calculations, or confusing documentation are exactly what we want.
