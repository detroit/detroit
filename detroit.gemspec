require_relative 'lib/detroit/version'

# The plugins live in plugins/ and are packaged with Detroit, each one's
# lib directory on the load path. These three wrap services or libraries
# that no longer exist, so they are left out.
defunct = %w[plugins/detroit-grancher plugins/detroit-rubyforge plugins/detroit-turn]
plugins = Dir['plugins/detroit-*'].select { |d| File.directory?("#{d}/lib") } - defunct

Gem::Specification.new do |s|
  s.name        = 'detroit'
  s.version     = Detroit::VERSION
  s.summary     = 'Software production management'
  s.description = 'Detroit is a lifecycle build system. Tools attach to the stages ' \
                  'of a standard lifecycle (test, document, package, release and so on), ' \
                  'and `detroit STAGE` runs every stage up to the one given, in order.'

  s.authors  = ['Thomas Sawyer']
  s.email    = ['transfire@gmail.com']
  s.homepage = 'https://github.com/detroit/detroit'
  s.license  = 'GPL-3.0-or-later'

  s.metadata = {
    'source_code_uri' => 'https://github.com/detroit/detroit',
    'changelog_uri'   => 'https://github.com/detroit/detroit/blob/master/HISTORY.md'
  }

  s.required_ruby_version = '>= 3.1'

  s.files = Dir['bin/*', 'lib/**/*', 'man/*', 'README.md', 'HISTORY.md', 'LICENSE.txt',
                *plugins.flat_map { |d| ["#{d}/lib/**/*", "#{d}/man/*", "#{d}/README*"] }]
  s.bindir        = 'bin'
  s.executables   = ['detroit']
  s.require_paths = ['lib', *plugins.map { |d| "#{d}/lib" }]

  s.add_dependency 'ansi',   '>= 1.5'
  s.add_dependency 'facets', '>= 3.0'

  s.add_development_dependency 'qed', '>= 3.0'
  s.add_development_dependency 'ae',  '>= 1.8'
end
