module Jekyll
  class RelatedPostsGenerator < Generator
    safe true

    LIMIT = 3

    def generate(site)
      @posts = site.posts.docs
      @by_name = @posts.to_h { |post| [post.basename_without_ext, post] }
      @weights = @posts.flat_map { |post| post.data['tags'].uniq }.tally
                       .transform_values { |count| Math.log(@posts.size.to_f / count) }

      @posts.each { |post| post.data['related_posts'] = related_to(post) }
    end

    private

    def related_to(post)
      case post.data['related']
      when false then []
      when nil then by_tags(post)
      else Array(post.data['related']).map { |name| named(name, post) }
      end
    end

    def named(name, post)
      @by_name.fetch(name) do
        raise Errors::FatalException, "Unknown related post '#{name}' in #{post.relative_path}"
      end
    end

    def by_tags(post)
      scores = (@posts - [post]).to_h do |other|
        [other, (post.data['tags'] & other.data['tags']).sum { |tag| @weights[tag] }]
      end
      scores.select { |_, score| score.positive? }
            .max_by(LIMIT) { |other, score| [score, other.date.to_i] }
            .map(&:first)
    end
  end
end
