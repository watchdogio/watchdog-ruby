require_relative 'watchdog'

args = ['https://example.org/insights', 'wd_demo']
req = Watchdog.request(*args, 'Buy', '/shop', { size: 'S' })
raise unless req.method == 'POST' && req.path == '/insights'
raise unless JSON.parse(req.body) == {
  'site' => 'wd_demo', 'events' => [{ 'name' => 'Buy', 'path' => '/shop', 'props' => { 'size' => 'S' } }]
}
[['é' * 41, '/'], ['Buy', '/?x'], [' ', '/']].each do |name, path|
  begin
    Watchdog.request(*args, name, path)
    raise 'Invalid event accepted'
  rescue ArgumentError
    next
  end
end

require 'minitest/autorun'
require 'minitest/mock'

class TrackerTest < Minitest::Test
  def test_client
    tracker = WatchdogIO::Tracker.new(endpoint: 'https://example.org/in', site: 'wd_demo', timeout: 2)
    sent = []
    transport = ->(req, timeout) { sent << [JSON.parse(req.body)['events'].first, timeout]; 202 }
    WatchdogIO.stub(:deliver, transport) do
      assert_equal 202, tracker.pageview('/shop')
      assert_equal 202, tracker.track('Buy', path: '/shop', size: 'M')
      assert_raises(ArgumentError) { tracker.pageview('/#id') }
    end
    assert_equal 'pageview', sent[0][0]['name']
    assert_equal({ 'size' => 'M' }, sent[1][0]['props'])
    assert_equal 2, sent[0][1]
    assert_equal 2, sent.length
  end

  def test_configuration
    assert_raises(ArgumentError) { WatchdogIO::Tracker.new(endpoint: 'http://example.org', site: 'site') }
    assert_raises(ArgumentError) { WatchdogIO::Tracker.new(endpoint: 'https://example.org', site: 'site', timeout: 0) }
  end
end
