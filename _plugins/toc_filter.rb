# frozen_string_literal: true

require "cgi"

module Jekyll
  module TocFilter
    def toc_only(input)
      items = rendered_headings(input) || markdown_headings(input)

      return "" if items.empty?

      list = items.map do |item|
        title = CGI.escapeHTML(item[:title])
        "<li class=\"toc-level-#{item[:level]}\"><a href=\"##{item[:slug]}\">#{title}</a></li>"
      end.join

      "<ul>#{list}</ul>"
    end

    private

    def rendered_headings(input)
      html = input.to_s
      return nil unless html.match?(/<h[23]\b/i)

      items = html.scan(/<h([23])\b([^>]*)>(.*?)<\/h[23]>/im).filter_map do |level, attributes, inner|
        title = inner.gsub(/<[^>]*>/, "").gsub(/\s+/, " ").strip
        next if title.empty?

        id = attributes[/\bid=["']([^"']+)["']/, 1]
        { level: level.to_i, title: CGI.unescapeHTML(title), slug: id || Jekyll::Utils.slugify(title) }
      end

      items.empty? ? nil : items
    end

    def markdown_headings(input)
      input.to_s.each_line.filter_map do |line|
        match = line.match(/^(#+)\s+(.*)$/)
        next unless match

        level = match[1].length
        next unless level.between?(2, 3)

        title = match[2].strip
        { level: level, title: title, slug: Jekyll::Utils.slugify(title) }
      end
    end
  end
end

Liquid::Template.register_filter(Jekyll::TocFilter)
