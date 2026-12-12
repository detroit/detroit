# Detroit

## Detroit is retired

Detroit is no longer developed, and this repository is archived and kept
for reference. Its job is now done by Rake, Bundler's gem tasks and
continuous integration services such as GitHub Actions.

The last release on RubyGems is 0.4.0. The code here is 0.5.0, which was
never released: it runs on Ruby 3.1 to 4.0, reads project metadata from the
gemspec, and packages the working plugins, merged in from their own
repositories under `plugins/`, into a single gem. To try it, build the gem
from this repository (`gem build detroit.gemspec`).


## About

Detroit is a software production management aid, aka a *build tool*.
Detroit utilizes a life-cycle methodology to help developers
prepare and release software in a clear, repeatable, and linear fashion.
While written in, and therefore well-suited to Ruby development, Detroit
can be used for any language and production requirements.


## How It Works

Detroit defines development processions call *assemblies* which consist of
a set of production *lines* each with a series of named *stations*, or
*stops*. Developers attach work elements to stations by configuring
tool instances in a configuration file placed in a project's root
directory. This file can be written in either YAML or a Ruby DSL.

For example, a project's `Toolchain` file might hold:

    ---
    tests:
      tool: minitest
      tests: [test/test_*.rb]

    rdoc:
      title: <%= title %> <%= version %>
      output: doc/rdoc

    gem:
      gemspec: <%= name %>.gemspec

As this example demonstrates, tool configurations can draw on project
metadata via ERB embedded tags. Detroit reads this information from the
project's gemspec: `name`, `version`, `summary`, `description`, `authors`,
`email`, `homepage` and the rest, plus `title`, which is the gemspec's
`metadata['title']` if given, otherwise the name capitalized.

With tool configuration and metadata in place, using Detroit is simply
a matter of passing a stop to the `detroit` command. 

    $ detroit document

The use of lines may seem constrictive to users of tools like Rake, but
there is a benefit to this approach. It helps ensure a project is 
always up-to-date and in-sync --that no necessary steps are missed.
Detroit standard asembly has two lines. The most significant of which is
main line which entails a route with ordred stops:

    prepare     # prepare services and ensure requirements
    generate    # code generation
    compile     # compile source code
    test        # run tests and/or specifications
    analyze     # run code analysis
    document    # generate documentation
    package     # create packages
    install     # install package locally
    verify      # post package verification (eg. integration tests)
    publish     # publish website/documentation
    release     # release packages
    deploy      # deply system to servers
    promote     # tell the world about you awesome work

The second line is maintainence line which consits of three stops:

    reset       # mark build files as out-of-date
    clean       # remove minor build files
    purge       # remove all build files

Where reset marks generated files out-of-date, clean removes temporary
products and purge removes all generated prodcuts.

To refine control over the build process, tool instances can be grouped into
different *tracks*. For example, a Github gh-pages tool might be configured
to be on a `site` track, so publishing a project's website only occurs if
the `site` track is specified along with `publish` stop.

    $ detroit site:publish

Try the `--help` option to see the detroit command's help information.
Each plugin's manual, in its `man/` directory, documents its settings.


## Install

Detroit needs Ruby 3.1 or later. The plugins are packaged with it, so
building the gem from this repository gives Detroit and every working
plugin:

    $ gem build detroit.gemspec
    $ gem install detroit-0.5.0.gem

(The newest release on RubyGems is 0.4.1, from 2014, which does not run on
current Ruby. It and the plugins' own gems need `gem install detroit-NAME`
for each plugin.)

The tools themselves are separate gems, installed as needed: `rdoc`,
`yard`, `qed`, `rspec-core`, `minitest`, `mast`, `ronn-ng`, `dnote`,
`vclog`, `yardstick`.


## Plugins

The plugins were once separate repositories in the
[detroit](https://github.com/detroit) organization. They are now here,
in `plugins/`, each with its own history and licence. Their release tags
carry the plugin's name, as `detroit-rdoc-0.4.0`; Detroit's own tags are
plain version numbers. Detroit's gemspec packages each working plugin's
`lib/` with Detroit; the packaging files left in a plugin's directory
(`.gemspec`, `.index`, `var/`) are those of its last separate release.

| Directory | What it is | Status (Ruby 3.4, December 2026) |
|-----------|------------|--------|
| `plugins/detroit-commons` | Meta-package with Detroit and most official plugins | Not needed now |
| `plugins/detroit-custom` | Custom tool plugin | Works |
| `plugins/detroit-dnote` | DNote plugin | Works |
| `plugins/detroit-email` | Email plugin | Works |
| `plugins/detroit-erbside` | Erbside inline template plugin | Erbside itself fails to load |
| `plugins/detroit-extconf` | Extconf.rb compile plugin | Loads; not run |
| `plugins/detroit-gem` | RubyGems plugin | Works (`package` run; `install` and `release` not) |
| `plugins/detroit-github` | GitHub plugin | Works (gh-pages) |
| `plugins/detroit-grancher` | Grancher plugin | Defunct; not packaged |
| `plugins/detroit-locat` | LOCat plugin | LOCat needs gitlab-grit, which does not build |
| `plugins/detroit-mast` | Mast plugin | Works |
| `plugins/detroit-minitest` | MiniTest plugin | Works |
| `plugins/detroit-qed` | QED and QEDoc plugins | Works |
| `plugins/detroit-rdoc` | RDoc and RI plugins | Works |
| `plugins/detroit-ronn` | Ronn plugin | Works with ronn-ng (whose HTML output fails with Mustache 1.1) |
| `plugins/detroit-rspec` | RSpec plugin | Works |
| `plugins/detroit-rubyforge` | RubyForge plugin | Defunct (RubyForge closed in 2014); not packaged |
| `plugins/detroit-standard` | Standard Assembly | Works |
| `plugins/detroit-syntax` | Ruby syntax checker | Works |
| `plugins/detroit-turn` | Turn test runner plugin | Defunct; not packaged |
| `plugins/detroit-vclog` | VCLog plugin | Works |
| `plugins/detroit-yard` | YARD plugin | Works |
| `plugins/detroit-yardstick` | Documentation coverage reports for YARD | Works |


## Issues

All in all, Detroit works well. There are some rough edges with regards
to the plugins, so from time to time you might run into an odd error.
Ususally it just means a tool confirguraiton needs adjustment.

Please note, Windows support has not been considered at all. While we see
no specific reason it should not work, there may well be issues we have not
considered since we do not use Windows. If you are Windows user and give
Detroit a try please let us know of any issues you encounter.


## History

Detroit is actaully a fork of Reap v10, and was called Syckle for a number
of years as it matured. It represents many years of design considerations
(and reconsiderations) that evolved Reap from its simple Rake extension
origins (which pre-date Hoe) to the life-cycle system it is today.


## Legal

Copyright (c) 2007 Rubyworks (GPL-3.0 License)

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

See LICENSE.txt for details.

