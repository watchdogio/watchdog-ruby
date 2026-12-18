# Keep the standalone example compatible. Installed gems use WatchdogIO.
require_relative 'lib/watchdog_io/tracker'
Watchdog = WatchdogIO unless defined?(Watchdog)
