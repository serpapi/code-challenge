# frozen_string_literal: true

module GoogleCarousel
  # Reads the visible caption of one carousel entry: its name and the extra
  # lines under it (usually a year), e.g. "The Starry Night" + ["1889"].
  #
  # The caption is the smallest element that holds all text of the entry,
  # and each of its children is one field. Some layouts wrap a long name over
  # several children; there the link's aria-label gives the full name and
  # tells how many leading fields belong to it.
  class Caption
    TEXT_NODES = 'descendant-or-self::text()[not(ancestor::script or ancestor::style)]'

    attr_reader :name, :extensions

    # @param entry [Nokogiri::XML::Element] the element of one carousel entry
    # @param label [String, nil] the aria-label of the entry's link
    def initialize(entry, label: nil)
      fields = caption_fields(entry)
      label = squish(label.to_s)
      if label.empty?
        @name = fields.first
        @extensions = fields.drop(1)
      else
        @name = label
        @extensions = fields.drop(fields_in(label, fields))
      end
    end

    private

    def caption_fields(entry)
      texts = entry.xpath(TEXT_NODES).reject { |text| squish(text.text).empty? }
      return [] if texts.empty?

      caption = texts.map { |text| text.ancestors.to_a }.reduce(:&).first
      caption.children.map { |child| visible_text(child) }.reject(&:empty?)
    end

    def visible_text(node)
      squish(node.xpath(TEXT_NODES).map(&:text).join)
    end

    # How many leading fields spell out the label; 0 when the caption does
    # not show the label at all.
    def fields_in(label, fields)
      (1..fields.size).find { |size| fields.first(size).join(' ') == label } || 0
    end

    def squish(text)
      text.gsub(/[[:space:]]+/, ' ').strip
    end
  end
end
