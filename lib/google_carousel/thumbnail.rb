# frozen_string_literal: true

module GoogleCarousel
  # Picks the thumbnail the page already holds for an <img>, in this order:
  #
  # 1. the data URI an inline script assigns to the image id;
  # 2. the lazy-load URL in data-src (Google copies it into src on scroll);
  # 3. the src attribute, if it is a real data URI or an http(s) URL. The
  #    1x1 GIF placeholder and the relative paths a browser writes when it
  #    saves a page ("./page_files/...") do not count.
  #
  # Otherwise nil: Google loads that image later with JavaScript. Nothing is
  # ever downloaded here.
  class Thumbnail
    PLACEHOLDER_GIF = %r{\Adata:image/gif;base64,R0lGODlhAQABA}
    REAL_SRC = %r{\A(?:data:image/|https?://)}

    def initialize(inline_images)
      @inline_images = inline_images
    end

    # @param img [Nokogiri::XML::Element, nil]
    # @return [String, nil]
    def for(img)
      return unless img

      @inline_images[img['id']] || img['data-src'] || real_src(img['src'])
    end

    private

    def real_src(src)
      src if src&.match?(REAL_SRC) && !src.match?(PLACEHOLDER_GIF)
    end
  end
end
