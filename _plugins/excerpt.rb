module Jekyll
  module Filters
    def excerpt(content, post_url, link_text = 'Read more...')
      if content =~ /<!--\s*more\s*-->/m
        content.gsub(
          /<!--\s*more\s*-->.*/m,
          "<p><a href=\"#{post_url}\">#{link_text}</a></p>"
        )
      else
        content
      end
    end
  end
end
