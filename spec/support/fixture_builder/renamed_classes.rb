# frozen_string_literal: true

module FixtureBuilder
  # Variant "renamed classes": the same carousel with none of its markup
  # names left. It checks that the extractor uses structure, not names, and
  # maps inline images by id, not by order.
  #
  # * every carousel entry gets one or two extra wrapper <div>s;
  # * the inline image scripts swap places with each other;
  # * every class and id gets a new random-looking name, used consistently
  #   in class/id attributes, aria references, <style> rules and the ids
  #   listed in the image scripts;
  # * the attributes of every element are shuffled.
  #
  # Expected output: files/expected-array.json, unchanged.
  class RenamedClasses
    SEED = 1889
    ALPHABET = [*'a'..'z', *'A'..'Z', *'0'..'9'].freeze
    ID_REFERENCES = %w[aria-labelledby aria-describedby aria-controls aria-owns for].freeze
    CSS_CLASS = /\.(-?[_a-zA-Z][\w-]*)/
    LISTED_IDS = /var ii=\[([^\]]*)\]/
    QUOTED = /'([^']*)'/

    def initialize(doc)
      @doc = doc
      @random = Random.new(SEED)
      @classes = {}
      @ids = {}
      @used = Set.new
    end

    def build
      wrap_items
      swap_image_scripts
      rename_classes
      rename_ids
      shuffle_attributes
    end

    private

    def wrap_items
      @doc.css(ITEM).each do |item|
        node = item
        (1 + @random.rand(2)).times { node = node.wrap('<div class="carousel-cell"></div>').parent }
      end
    end

    def swap_image_scripts
      scripts = @doc.xpath(IMAGE_SCRIPT)
      scripts.zip(scripts.map(&:content).shuffle(random: @random)).each do |script, code|
        script.content = code
      end
    end

    def rename_classes
      rename_attribute('class') { |name| @classes[name] ||= fresh_name(6) }
      @doc.css('style').each do |style|
        style.content = style.content.gsub(CSS_CLASS) do |rule|
          name = @classes[Regexp.last_match(1)]
          name ? ".#{name}" : rule
        end
      end
    end

    def rename_ids
      (['id'] + ID_REFERENCES).each { |attribute| rename_attribute(attribute) { |id| id_for(id) } }
      @doc.xpath(IMAGE_SCRIPT).each { |script| script.content = rename_listed_ids(script.content) }
    end

    def rename_attribute(attribute, &rename)
      @doc.xpath("//*[@#{attribute}]").each do |node|
        node[attribute] = node[attribute].split.map(&rename).join(' ')
      end
    end

    def rename_listed_ids(code)
      code.sub(LISTED_IDS) do
        ids = Regexp.last_match(1).gsub(QUOTED) { "'#{id_for(Regexp.last_match(1))}'" }
        "var ii=[#{ids}]"
      end
    end

    def shuffle_attributes
      @doc.xpath('//*').each do |node|
        attributes = node.attribute_nodes.map { |attribute| [attribute.name, attribute.value] }
        node.attribute_nodes.each(&:unlink)
        attributes.shuffle(random: @random).each { |name, value| node[name] = value }
      end
    end

    def id_for(id)
      @ids[id] ||= "_#{fresh_name(12)}"
    end

    def fresh_name(length)
      loop do
        name = ALPHABET[@random.rand(52)] + Array.new(length - 1) { ALPHABET.sample(random: @random) }.join
        return name if @used.add?(name)
      end
    end
  end
end
