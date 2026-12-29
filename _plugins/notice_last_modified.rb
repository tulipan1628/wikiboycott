# frozen_string_literal: true

require 'time'

# Renseigne `last_modified_at` à partir de `date_modification` (ISO 8601) pour que
# jekyll-sitemap produise un <lastmod> correct pour chaque notice
module NoticeLastModified
  def self.parse(value)
    return value if value.is_a?(Time)
    return nil unless value.is_a?(String)

    Time.iso8601(value)
  rescue ArgumentError
    nil
  end

  Jekyll::Hooks.register :site, :post_read do |site|
    site.collections['wb_pages'].docs.each do |notice|
      date = NoticeLastModified.parse(notice.data['date_modification'])
      if date
        notice.data['last_modified_at'] = date
      else
        Jekyll.logger.warn 'Sitemap:', "date_modification illisible pour #{notice.relative_path}"
      end
    end
  end
end
