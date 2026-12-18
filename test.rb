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
