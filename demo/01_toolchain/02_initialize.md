## Loading a toolchain script

A project's toolchain script lists the tools Detroit is to use and their
settings. `Detroit::Script` reads it, written in Ruby or in YAML.

### Ruby

In Ruby, a tool is configured by calling its class name with a block.

    script = Detroit::Script.new do
      Email :myself do |s|
        s.mailto = 'me@example.org'
        s.active = true
      end

      Syntax do |s|
        s.exclude = ['lib/plugins']
        s.active  = false
      end
    end

A name given first becomes the tool's key. Without one, the key is the
class name in lower case.

    script.tools.keys.assert == ['myself', 'syntax']
    script.tools['myself']['tool'].assert == 'Email'
    script.tools['myself']['mailto'].assert == 'me@example.org'
    script.tools['syntax']['active'].assert == false

`tool` configures a tool by name, with its settings as a hash.

    script = Detroit::Script.new do
      tool :tests, :tool => 'custom', :test => 'sh "rake test"'
    end

    script.tools['tests'].assert == {'tool' => 'custom', 'test' => 'sh "rake test"'}

A Ruby script is loaded from a file the same way.

    File.write('Assembly.rb', <<~RUBY)
      RDoc do |s|
        s.output = 'doc'
      end
    RUBY

    script = Detroit::Script.load(File.new('Assembly.rb'))
    script.tools['rdoc']['output'].assert == 'doc'

### YAML

In YAML, each entry is a tool. A file without an extension is read as YAML
when it begins with `---`.

    File.write('Toolchain', <<~YAML)
      ---
      myself:
        tool: email
        mailto: me@example.org
        active: true

      syntax:
        exclude: [lib/plugins]
        active: false
    YAML

    script = Detroit::Script.load(File.new('Toolchain'))
    script.tools['myself']['mailto'].assert == 'me@example.org'
    script.tools['syntax']['exclude'].assert == ['lib/plugins']

The YAML passes through ERB first, with the project's metadata, read from
its gemspec, at hand.

    File.write('sample.gemspec', <<~RUBY)
      Gem::Specification.new do |s|
        s.name    = 'sample'
        s.version = '1.2.3'
        s.summary = 'A sample project'
        s.authors = ['Someone']
      end
    RUBY

    File.write('Toolchain', <<~YAML)
      ---
      announce:
        tool: email
        subject: "[ANN] <%= title %> <%= version %> released"
    YAML

    project = Detroit::Project.factory(Dir.pwd)
    script  = Detroit::Script.load(File.new('Toolchain'), project)
    script.tools['announce']['subject'].assert == '[ANN] Sample 1.2.3 released'
