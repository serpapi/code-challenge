# frozen_string_literal: true

module GoogleCarousel
  # Google ships the first thumbnails of a page as base64 data URIs inside
  # inline scripts and copies them into the <img> tags with JavaScript:
  #
  #   (function(){var s='data:image/jpeg;base64,...';
  #     var ii=['dimg_xyz_1','_xyz_63'];var r='';_setImagesSrc(ii,s,r);})();
  #
  # This class reads those scripts into a map from <img> id to data URI.
  # Single and double quotes are both accepted, so pages run through a code
  # formatter after saving still work.
  class InlineImages
    CALL = '_setImagesSrc'
    SOURCE = /\bvar s\s*=\s*(['"])(.*?)\1/m
    IDS = /\bvar ii\s*=\s*\[([^\]]*)\]/
    QUOTED = /(['"])(.*?)\1/
    JS_ESCAPE = /\\(?:x(\h{2})|u(\h{4})|(.))/

    def initialize(doc)
      @by_id = doc.xpath("//script[contains(., '#{CALL}')]")
                  .each_with_object({}) { |script, map| read_script(script.text, map) }
    end

    # @return [String, nil] the data URI for the <img> with this id
    def [](id)
      @by_id[id]
    end

    def size
      @by_id.size
    end

    private

    def read_script(code, map)
      source = code[SOURCE, 2]
      ids = code[IDS, 1]
      return unless source && ids

      uri = unescape_js(source)
      ids.scan(QUOTED).map(&:last).each { |id| map[id] = uri }
    end

    # The data URIs are JavaScript string literals, so "=" comes as "\x3d".
    def unescape_js(literal)
      literal.gsub(JS_ESCAPE) do
        hex = Regexp.last_match(1) || Regexp.last_match(2)
        hex ? hex.hex.chr(Encoding::UTF_8) : Regexp.last_match(3)
      end
    end
  end
end
