module Detroit

  # Project metadata read from the project's gemspec. It stands in for
  # Indexer's `.index` metadata, answering the same field names the tools
  # use: `name`, `version`, `title`, `loadpath`, `email`, `homepage`, and
  # so on. A field the gemspec doesn't have answers nil.
  #
  class Metadata

    # Load metadata from a gemspec file.
    def self.from_gemspec(file)
      spec = ::Gem::Specification.load(file.to_s)
      raise "Could not load gemspec #{file}" unless spec
      new(spec)
    end

    # The Gem::Specification, or nil for a project without one.
    attr_reader :gemspec

    def initialize(gemspec=nil, root=Dir.pwd)
      @gemspec = gemspec
      @root    = root
    end

    def name
      gemspec ? gemspec.name : File.basename(@root.to_s)
    end

    def version
      gemspec ? gemspec.version.to_s : '0.0.0'
    end

    # A display name. The gemspec's `metadata['title']` if given, otherwise
    # the name capitalized.
    def title
      (gemspec && gemspec.metadata['title']) ||
        name.split(/[-_]/).map{ |w| w.capitalize }.join(' ')
    end

    def summary
      gemspec && gemspec.summary
    end

    def description
      gemspec && gemspec.description
    end

    def abstract
      description || summary
    end

    def authors
      gemspec ? gemspec.authors : []
    end

    def email
      gemspec && Array(gemspec.email).first
    end

    def homepage
      gemspec && gemspec.homepage
    end

    def loadpath
      gemspec ? gemspec.require_paths : ['lib']
    end

    alias_method :load_path, :loadpath

    # URIs from the gemspec: `homepage` plus its `*_uri` metadata
    # (`source_code_uri` is given as `source`, and so on).
    def resources
      res = {}
      res['home'] = homepage if homepage
      if gemspec
        gemspec.metadata.each do |key, uri|
          next unless key.end_with?('_uri')
          res[key.sub(/(_code)?_uri\z/, '')] = uri
        end
      end
      res
    end

    def to_h
      { 'name'        => name,
        'version'     => version,
        'title'       => title,
        'summary'     => summary,
        'description' => description,
        'authors'     => authors,
        'email'       => email,
        'homepage'    => homepage,
        'loadpath'    => loadpath,
        'resources'   => resources }
    end

    # Fields Indexer had and a gemspec doesn't (`suite`, `organization`,
    # `sitemap`, ...) answer nil, as Indexer did for an unset field.
    def method_missing(name, *args, &block)
      return super unless args.empty? && block.nil?
      return gemspec.public_send(name) if gemspec && gemspec.respond_to?(name)
      nil
    end

    def respond_to_missing?(name, include_private=false)
      true
    end

  end

end
