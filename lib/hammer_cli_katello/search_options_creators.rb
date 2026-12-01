require 'hammer_cli_katello/foreman_search_options_creators'

module HammerCLIKatello
  module SearchOptionsCreators
    include HammerCLIKatello::ForemanSearchOptionsCreators

    def create_flatpak_remotes_search_options(options, _mode = nil)
      name = options[HammerCLI.option_accessor_name('name')]
      organization_id = options[HammerCLI.option_accessor_name("organization_id")] ||
                        organization_id(scoped_options('organization', options, :single))

      search_options = {}
      search_options['name'] = name if name
      if options['option_flatpak_remote_name'] || name
        search_options['organization_id'] = organization_id
      end
      search_options
    end

    def create_repository_sets_search_options(options, mode = nil)
      create_search_options(options, api.resource(:repository_sets), mode).merge(
        'product_id' => options[HammerCLI.option_accessor_name('product_id')],
        'organization_id' => options[HammerCLI.option_accessor_name('organization_id')]
      )
    end

    def create_module_streams_search_options(options, mode = nil)
      create_search_options_without_katello_api(options, api.resource(:module_streams), mode)
        .merge(create_search_options(options, api.resource(:module_streams), mode))
    end

    def create_file_units_search_options(options, mode = nil)
      create_search_options_without_katello_api(options, api.resource(:file_units), mode)
        .merge(create_search_options(options, api.resource(:file_units), mode))
    end

    def create_content_view_filter_rules_search_options(options, mode = nil)
      create_search_options_without_katello_api(
        options, api.resource(:content_view_filter_rules), mode)
    end

    def create_repositories_search_options(options, _mode = nil)
      name = options[HammerCLI.option_accessor_name("name")]
      names = options[HammerCLI.option_accessor_name("names")]
      product_id = options[HammerCLI.option_accessor_name("product_id")]

      search_options = {}
      if names
        search_options['names'] = names
      elsif name
        search_options['name'] = name
      end
      search_options['product_id'] = product_id if product_id
      search_options
    end

    def create_content_views_search_options(options, _mode = nil)
      name = options[HammerCLI.option_accessor_name('name')]
      organization_id = options[HammerCLI.option_accessor_name("organization_id")] ||
                        organization_id(scoped_options('organization', options, :single))

      search_options = {}
      search_options['name'] = name if name
      if options['option_content_view_name'] || name
        search_options['organization_id'] = organization_id
      end
      search_options
    end

    def create_content_view_environments_search_options(options, mode = nil)
      name_key = HammerCLI.option_accessor_name('name')
      names_key = HammerCLI.option_accessor_name('names')
      scoped_name_key = HammerCLI.option_accessor_name('content_view_environment_name')

      label = options[name_key] || options[scoped_name_key]
      labels = options[names_key]

      search_options = {}
      if label && [:single, nil].include?(mode)
        search_options['search'] = content_view_environment_label_search(label)
      elsif labels && [:multi, nil].include?(mode)
        search_options['search'] = labels.map { |value|
          content_view_environment_label_search(value)
        }.join(' or ')
      end

      org_id = options[HammerCLI.option_accessor_name('organization_id')]
      if org_id.nil? && content_view_environment_organization_lookup?(options)
        org_id = organization_id(scoped_options('organization', options, :single))
      end
      search_options['organization_id'] = org_id if org_id
      search_options
    end

    def create_lifecycle_environments_search_options(options, mode = nil)
      search_options = {}
      if mode != :multi
        name = options[HammerCLI.option_accessor_name("name")] ||
               options[HammerCLI.option_accessor_name("environment_name")]

        search_options['name'] = name if name
      end
      organization_id = organization_id(scoped_options('organization', options, :single))

      if options['option_lifecycle_environment_names'] || name
        search_options['organization_id'] = organization_id
      end
      search_options
    end

    def create_content_view_versions_search_options(options, _mode = nil)
      environment_id = options[HammerCLI.option_accessor_name("environment_id")]
      content_view_id = options[HammerCLI.option_accessor_name("content_view_id")]
      version = options[HammerCLI.option_accessor_name("version")]
      versions = options[HammerCLI.option_accessor_name("versions")]

      search_options = {}

      if versions
        search_options.merge!(
          create_search_options_without_katello_api(options, api.resource(:content_view_versions))
        )
      end

      search_options['content_view_id'] = content_view_id if content_view_id
      search_options['environment_id'] = environment_id if environment_id && content_view_id
      search_options['version'] = version if version
      search_options
    end

    def create_host_collections_search_options(options, mode = nil)
      options[HammerCLI.option_accessor_name("organization_id")] ||= organization_id(
        scoped_options("organization", options, :single)
      )
      search_options = create_search_options_with_katello_api(
        options, api.resource(:host_collections), mode
      ) || {}
      search_options['organization_id'] ||= options['option_organization_id']
      search_options
    end

    def create_search_options_with_katello_api(options, resource, mode = nil)
      search_options = {}
      searchables(resource).each do |s|
        value = options[HammerCLI.option_accessor_name(s.name.to_s)]
        values = options[HammerCLI.option_accessor_name(s.plural_name.to_s)]
        if value && [:single, nil].include?(mode)
          search_options.update(s.name.to_s => value.to_s)
        elsif values && [:multi, nil].include?(mode)
          values.each { |v| search_options.update(s.name.to_s => v.to_s) }
        end
      end
      search_options
    end

    private

    def content_view_environment_label_search(label)
      %(label = "#{escape_scoped_search_value(label)}")
    end

    def escape_scoped_search_value(value)
      value.to_s.gsub('"', '\"')
    end

    def content_view_environment_organization_lookup?(options)
      %w[
        organization_id organization_name organization_label organization_title
        content_view_environment_name content_view_environment_names
      ].any? do |name|
        !options[HammerCLI.option_accessor_name(name)].nil?
      end
    end
  end # module SearchOptionsCreators
end # module HammerCLIKatello
