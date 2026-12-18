# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module WatchdogIO
  # Reuse this configuration across requests. Each call creates its own socket.
  class Tracker
    def initialize(endpoint:, site:, timeout: 10)
      @endpoint = String(endpoint).dup.freeze
      @site = String(site).dup.freeze
      @timeout = Float(timeout)
      raise ArgumentError, 'Invalid timeout' unless @timeout.finite? && @timeout.positive?

      WatchdogIO.validate(@endpoint, @site)
    end

    def track(name, path:, **properties)
      deliver_event(name, path, properties)
    end

    def pageview(path, **properties)
      deliver_event('pageview', path, properties)
    end

    private

    def deliver_event(name, path, properties)
      WatchdogIO.deliver(WatchdogIO.request(@endpoint, @site, name, path, properties), @timeout)
    end
  end

  module_function

  def validate(endpoint, site)
    uri = URI.parse(endpoint)
    unless uri.is_a?(URI::HTTPS) && uri.host && !uri.userinfo && !uri.query && !uri.fragment
      raise ArgumentError, 'Invalid endpoint'
    end
    raise ArgumentError, 'Invalid site' if site.strip.empty? || site.match?(/\p{Cc}/)

    uri
  rescue URI::InvalidURIError
    raise ArgumentError, 'Invalid endpoint'
  end

  def request(endpoint, site, name, path, props = {})
    uri = validate(endpoint, site)
    if name.match?(/\A[[:space:]]*\z/) || name.bytesize > 80 ||
       !path.start_with?('/') || path.bytesize > 1024 || path.match?(/[?#]/) ||
       (name + path).match?(/\p{Cc}/) || !props.is_a?(Hash) ||
       props.keys.map(&:to_s).uniq.length != props.size || JSON.generate(props).bytesize > 2048
      raise ArgumentError, 'Invalid event'
    end

    req = Net::HTTP::Post.new(uri)
    req['Content-Type'] = 'text/plain;charset=UTF-8'
    req['User-Agent'] = 'WatchdogRuby/1'
    req.body = JSON.generate(site: site, events: [{ name: name, path: path, props: props }])
    raise ArgumentError, 'Batch too large' if req.body.bytesize > 32_768

    req
  end

  def track(endpoint, site, name, path, props = {})
    deliver(request(endpoint, site, name, path, props), 10)
  end

  def deliver(req, timeout)
    http = Net::HTTP.new(req.uri.hostname, req.uri.port)
    http.use_ssl = true
    http.open_timeout = http.read_timeout = http.write_timeout = timeout
    http.max_retries = 0
    http.request(req).code.to_i
  end
end
