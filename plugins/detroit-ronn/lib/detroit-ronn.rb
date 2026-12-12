require 'detroit-standard'
require 'shellwords'
require 'time'

module Detroit

  # RONN Tool
  #
  class Ronn < Tool
    include Standard

    # Default manpage directoy.
    DEFAULT_DIRECTORY = 'man'

    # Not that this is necessary, but ...
    #def self.available?(project)
    #  begin
    #    require 'ronn'
    #    true
    #  rescue LoadError
    #    false
    #  end
    #end

    # Name of the manual (top-center).
    attr_accessor :title

    # Published date in YYYY-MM-DD format (bottom-center).
    attr_accessor :date

    # Make sure data is in the YYYY-MM-DD format.
    def date=(date)
      @date = Time.parse(date.to_s).strftime('%Y-%m-%d')
    end

    # Publishing group or individual (bottom-left).
    attr_accessor :organization

    # Alias for #organization.
    alias_accessor :org, :organization

    # Location of `.ronn` files, defaults to `man`.
    attr_accessor :folder

    # Alias for #folder.
    alias_accessor :output, :folder

    # Generate man pages.
    #
    # @todo Can we do this in code instead of shelling out?
    def generate
      files = Dir[File.join(folder, '*.ronn')]
      if files.empty?
        report "No .ronn files in #{folder}."
        return
      end

      argv = ['ronn']
      argv << "--date=#{date}" if date
      argv << "--manual=#{title}" if title
      argv << "--organization=#{organization}" if organization
      argv.concat(files)

      sh argv.shelljoin
    end

    # Mark man pages as out-of-date.
    #
    # TODO: Implement reset.
    #
    #def reset
    #end

    # Remove generated man pages.
    #
    # TODO: Implement clean.
    #
    #def clean
    #end

    #  A S S E M B L Y  M E T H O D S

    # Assemble on `generate` phase.
    def assemble?(station, options={})
      case station
      when :generate then true
      end
    end

    # Generate the man pages on the `generate` station.
    def assemble(station, options={})
      case station
      when :generate then generate
      end
    end

  private

    #
    def initialize_requires
      require 'ronn'
    end

    #
    def initialize_defaults
      @date         = Time.now.strftime('%Y-%m-%d')
      @title        = project.metadata.title
      @organization = project.metadata.organization || project.metadata.authors.first
      @folder       = DEFAULT_DIRECTORY
    end

    #
    def options
      { :title        => title,
        :date         => date,
        :organization => organization,
        :folder       => folder
      }
    end

  end

end

