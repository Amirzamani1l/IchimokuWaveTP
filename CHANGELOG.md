# Changelog

All notable changes to IchimokuWaveTP are documented here. This is an
educational indicator; nothing here is financial advice or a claim about
trading results.

## [Unreleased]

### Fixed
- The wave trend line now actually updates: previously `ObjectCreate()` was
  called with the same object name on every tick, which fails once the
  object exists, so the line stayed frozen at the first tick's coordinates.
  The existing object is now moved, the opposite direction's line is
  removed, and both objects are deleted when the indicator is removed.
- Alerts no longer fire on every tick: by default at most one alert per bar
  per direction (`alertOncePerBar = true`); set it to `false` to alert only
  when the trend label changes.
- Chikou now uses `KijunPeriod` bars back instead of a hardcoded 26, so it
  stays consistent when the input is changed (default behavior unchanged).
- Bar times are read with `iTime()` instead of indexing the `time[]` array,
  whose indexing direction depends on series settings.
- Input validation in `OnInit` and a guard for charts with too few bars.

### Added
- Indicator metadata (`#property` version 1.10, strict mode).
- Issue templates; stale compile-bug note removed from CONTRIBUTING.

## [0.1.0] - unreleased

Initial version: simplified Ichimoku-style values, close-vs-Kijun trend
label, TP level from the previous bar's range, wave trend line, and an
alert on every tick. A missing closing parenthesis that prevented
compilation was fixed before this changelog was added (PR #3).
