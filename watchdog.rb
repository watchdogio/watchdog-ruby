# frozen_string_literal: true

require 'json'
require 'net/http'
require 'uri'

module Watchdog
  module_function

  def request(endpoint, site, name, path, props = {})
    uri = URI.parse(endpoint)
    unless uri.is_a?(URI::HTTPS) && uri.host && !uri.userinfo && !uri.query && !uri.fragment
      raise ArgumentError, 'Invalid endpoint'
    end
    if site.strip.empty? || name.match?(/\A[[:space:]]*\z/) || name.bytesize > 80 ||
       !path.start_with?('/') || path.bytesize > 1024 || path.match?(/[?#]/) ||
       (name + path).match?(/\p{Cc}/) || !props.is_a?(Hash) || JSON.generate(props).bytesize > 2048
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
    req = request(endpoint, site, name, path, props)
    http = Net::HTTP.new(req.uri.host, req.uri.port)
    http.use_ssl = true
    http.open_timeout = http.read_timeout = http.write_timeout = 10
    http.max_retries = 0
    http.request(req).code.to_i
  end
end
