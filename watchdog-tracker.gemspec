Gem::Specification.new do |spec|
  spec.name = 'watchdog-tracker'
  spec.version = '0.1.1'
  spec.authors = ['Watchdog.io']
  spec.summary = 'Record screen views and custom actions with Watchdog.io'
  spec.homepage = 'https://github.com/watchdogio/watchdog-ruby'
  spec.license = 'MIT'
  spec.metadata = { 'source_code_uri' => spec.homepage }
  spec.required_ruby_version = '>= 3.1'
  spec.files = Dir['lib/**/*.rb'] + %w[README.md LICENSE]
  spec.add_dependency 'net-http', '>= 0.2', '< 1'
  spec.add_dependency 'json', '>= 2.6', '< 4'
end
