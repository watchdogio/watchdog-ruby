# Watchdog for Ruby

[![GitHub v0.1.1](https://img.shields.io/badge/GitHub-v0.1.1-24292f)](https://github.com/watchdogio/watchdog-ruby/releases/tag/v0.1.1)

Track explicit actions in Ruby with Net::HTTP. Each request has its own connection, so a configured tracker can be shared across threads.

## Install

[Download the v0.1.1 source](https://github.com/watchdogio/watchdog-ruby/archive/refs/tags/v0.1.1.zip) or see [Development](#development) for local setup. For current registry availability, check the [release notes](https://github.com/watchdogio/watchdog-ruby/releases/tag/v0.1.1).

Ruby 3.1+. Add the gem with Bundler.

```sh
bundle add watchdog-tracker
```

## Record a view and an action

Use your public site ID and your own [first-party HTTPS endpoint](https://watchdog.io/docs/first-party#wire-contract-for-any-server). Keep the proxy key on the server. Run these calls only after consent.

```ruby
require "watchdog_io/tracker"

client = WatchdogIO::Tracker.new(
  endpoint: "https://example.org/insights",
  site: "wd_YOUR_SITE_ID",
  timeout: 5
)
status = client.pageview("/catalog")
status = client.track("SortChanged", path: "/catalog", sort: "price")
```

Keyword properties become JSON fields. The timeout is in seconds per socket operation. Invalid input raises `ArgumentError`. The result is the integer HTTP status. Network and TLS failures raise exceptions.

### Rails and workers

Initialize a shared client in `config/initializers/watchdog.rb` and keep its configuration fixed. Calls block, so perform application-level telemetry in a worker when latency matters. Disable job retries for these events. A worker represents itself, so use the first-party proxy for actual browser visits.

For a one-off request, `WatchdogIO.track(endpoint, site, name, path, props)` is also available.

## What gets counted

Send one `pageview` per visible screen change. A custom action such as `SortChanged` counts separately and does not extend the five-minute online window. Use stable paths like `/catalog` without queries, fragments or customer IDs. Properties are stored in your archive. Leave personal information out.

Names must be nonblank and fit in 80 UTF-8 bytes. Paths start with `/` and fit in 1,024 bytes. Serialized properties have a 2,048-byte limit. The entire request must fit in 32,768 bytes.

| Result | How to handle it |
| --- | --- |
| 202 | Accepted. Check the screen or action in Real-time. |
| 204 | Dropped. Do not retry. |
| 400 or 413 | Check field names, types and UTF-8 sizes. |
| 403 or 404 | Check your site ID, proxy route, key and origin policy. |
| Other status or transport failure | Delivery is uncertain. Replaying the event can double count it. |

Requests describe the device making the call. Native apps usually omit `Origin`. For strict websites, use a separate app site with relaxed origins. Never fabricate an origin. For server-side forwarding, follow the [proxy rules](https://watchdog.io/docs/first-party) to preserve visitor attribution. See the [collection guide](https://watchdog.io/docs/native-apps) for the wire format.

## Development

Run `bundle install`, `bundle exec ruby test.rb` and `gem build watchdog-tracker.gemspec`.

## License

[MIT](https://github.com/watchdogio/watchdog-ruby/blob/v0.1.1/LICENSE) · Copyright 2026 Watchdog.io
