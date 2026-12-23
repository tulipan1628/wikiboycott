# frozen_string_literal: true

require 'json'

# Filtre Liquid qui produit les métadonnées Schema.org (JSON-LD) d'une page :
# - la page d'accueil décrit le site (WebSite)
# - une notice décrit la page (WebPage) et le logiciel (SoftwareApplication)
module SchemaOrg
  LANGUES = {
    'Français' => 'fr',
    'English' => 'en',
    'Español' => 'es'
  }.freeze

  # Filtre Liquid : `{{ page | schema_org }}`
  module Filter
    def schema_org(page)
      data = SchemaOrg.for_page(page, @context.registers[:site])
      return '' unless data

      # Empêche le contenu de fermer la balise <script> qui contient le JSON
      JSON.generate(data).gsub('</', '<\/')
    end
  end

  module_function

  def for_page(page, site)
    if page['collection'] == 'notices'
      notice_schema(page, site)
    elsif page['url'] == '/'
      website_schema(site)
    end
  end

  def website_id(site)
    "#{absolute(site, '/')}#website"
  end

  def website_schema(site)
    compact(
      '@context' => 'https://schema.org',
      '@type' => 'WebSite',
      '@id' => website_id(site),
      'name' => site.config['title'],
      'description' => site.config['description'],
      'url' => absolute(site, '/'),
      'inLanguage' => site.config['lang'],
      'publisher' => {
        '@type' => 'Organization',
        'name' => 'Framasoft',
        'url' => 'https://framasoft.org'
      }
    )
  end

  def notice_schema(page, site)
    compact(
      '@context' => 'https://schema.org',
      '@type' => 'WebPage',
      'url' => absolute(site, page['url']),
      'name' => "#{page['nom']} - #{site.config['title']}",
      'inLanguage' => site.config['lang'],
      'isPartOf' => { '@id' => website_id(site) },
      'dateCreated' => date(page['date_creation']),
      'dateModified' => date(page['date_modification']),
      'mainEntity' => software_schema(page, site)
    )
  end

  def software_schema(page, site)
    wikidata = present(page['identifiant_wikidata'])

    compact(
      '@type' => 'SoftwareApplication',
      'name' => page['nom'],
      'description' => present(page['description_courte']),
      'url' => present(page['site_web']),
      'image' => (absolute(site, page['logo']['src']) if page['logo'].is_a?(Hash) && present(page['logo']['src'])),
      'applicationCategory' => application_category(page, site),
      'operatingSystem' => list(page['plateformes']).reject { |plateforme| plateforme == 'Autre' }.join(', '),
      'inLanguage' => list(page['langues']).filter_map { |langue| LANGUES[langue] },
      'license' => list(page['licences']).map { |licence| { '@type' => 'CreativeWork', 'name' => licence } },
      'keywords' => list(page['tags']).join(', '),
      'sameAs' => [
        present(page['lien_wikipedia']),
        ("https://www.wikidata.org/wiki/#{wikidata}" if wikidata)
      ].compact
    )
  end

  # Première catégorie de _data/categories_schema_org.yml dont un tag correspond
  def application_category(page, site)
    tags = list(page['tags']).map(&:downcase)

    Array(site.data['categories_schema_org']).find do |categorie|
      Array(categorie['tags']).any? { |tag| tags.include?(tag.to_s.downcase) }
    end&.fetch('categorie', nil)
  end

  def absolute(site, path)
    Addressable::URI.join(site.config['url'].to_s, site.config['baseurl'].to_s, path.to_s).normalize.to_s
  end

  def date(value)
    value.respond_to?(:iso8601) ? value.iso8601 : present(value)
  end

  def present(value)
    value.is_a?(String) && !value.strip.empty? ? value : nil
  end

  def list(value)
    Array(value).map(&:to_s).map(&:strip).reject(&:empty?)
  end

  # Retire les valeurs vides pour ne pas publier de propriétés sans contenu
  def compact(hash)
    hash.reject { |_, value| value.nil? || (value.respond_to?(:empty?) && value.empty?) }
  end
end

Liquid::Template.register_filter(SchemaOrg::Filter)
