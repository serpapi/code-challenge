# frozen_string_literal: true

require 'nokogiri'
require 'uri'

module GoogleCarousel
  # Finds the carousel on a results page and turns each entry into a hash.
  #
  # Google renames its CSS classes often, so the carousel is found by
  # structure instead:
  #
  # * every carousel entry has one link that starts a new search for the
  #   entity; Google marks such links with the `stick` parameter;
  # * the entry is the largest element around that link that holds no other
  #   entity link; it holds the thumbnail and the caption too;
  # * entries with an <img> that share a parent form a list;
  # * the carousel is the list that shows the most thumbnails (ties go to the
  #   longer list). This is meant to skip other lists of entity links, such
  #   as "People also search for".
  class Extractor
    GOOGLE_ORIGIN = 'https://www.google.com'
    ENTITY_LINK = 'a[href*="stick="]'
    MIN_ENTRIES = 2

    # @param html [String] the saved page; Google serves it as UTF-8
    def initialize(html)
      @doc = Nokogiri::HTML(html, nil, Encoding::UTF_8.name)
      @thumbnail = Thumbnail.new(InlineImages.new(@doc))
    end

    # @return [Array<Hash>] items with :name, :extensions (only when present),
    #   :link and :image keys, in page order
    def items
      lists = entry_lists.map { |list| list.map { |link, entry| build_item(link, entry) } }
      lists.max_by { |list| [list.count { |item| item[:image] }, list.size] } || []
    end

    private

    # @return [Array<Array<Array(Nokogiri::XML::Element, Nokogiri::XML::Element)>>]
    #   lists of [link, entry] pairs
    def entry_lists
      links = @doc.css(ENTITY_LINK)
      counts = links_per_ancestor(links)
      pairs = links.map { |link| [link, entry_of(link, counts)] }
      pairs.select! { |_link, entry| entry.at_css('img') }
      pairs.group_by { |_link, entry| entry.parent }.values.select { |list| list.size >= MIN_ENTRIES }
    end

    def links_per_ancestor(links)
      links.each_with_object(Hash.new(0).compare_by_identity) do |link, counts|
        element_ancestors(link).each { |node| counts[node] += 1 }
      end
    end

    def entry_of(link, counts)
      element_ancestors(link).take_while { |node| counts[node] == 1 }.last || link
    end

    # Ancestors without the document node, which has no parent.
    def element_ancestors(node)
      node.ancestors.grep(Nokogiri::XML::Element)
    end

    def build_item(link, entry)
      caption = Caption.new(entry, label: link['aria-label'])
      item = { name: caption.name }
      item[:extensions] = caption.extensions unless caption.extensions.empty?
      item[:link] = URI.join(GOOGLE_ORIGIN, link['href']).to_s
      item[:image] = @thumbnail.for(entry.at_css('img'))
      item
    end
  end
end
