xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.urlset "xmlns" => "http://www.sitemaps.org/schemas/sitemap/0.9",
           "xmlns:xhtml" => "http://www.w3.org/1999/xhtml" do
  # Une entrée par page et par langue existante, avec ses versions alternatives
  # (même table que les balises hreflang : LocaleHelper::PAGE_PATHS).
  add_url = lambda do |path, alternates, lastmod = nil|
    xml.url do
      xml.loc absolute_site_url(path)
      xml.lastmod lastmod if lastmod
      if alternates.size > 1
        alternates.each do |locale, alternate_path|
          xml.tag! "xhtml:link", rel: "alternate", hreflang: locale, href: absolute_site_url(alternate_path)
        end
        xml.tag! "xhtml:link", rel: "alternate", hreflang: "x-default", href: absolute_site_url(alternates.fetch("fr"))
      end
    end
  end

  LocaleHelper::PAGE_PATHS.each_value do |alternates|
    alternates.each_value { |path| add_url.call(path, alternates) }
  end

  @sitemap_gites.each do |gite|
    alternates = LocaleHelper::GITE_PATH_PREFIXES.transform_values { |prefix| "#{prefix}/#{gite.to_param}" }
    alternates.each_value { |path| add_url.call(path, alternates, gite.updated_at.iso8601) }
  end
end
