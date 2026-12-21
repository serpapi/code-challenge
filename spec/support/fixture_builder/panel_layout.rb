# frozen_string_literal: true

module FixtureBuilder
  # Variant "panel layout": every carousel entry is rebuilt like a row of a
  # knowledge panel, where the entity link is an empty overlay.
  #
  # * the link loses its children and points to the title with
  #   aria-labelledby; the title, the thumbnail and the year are siblings
  #   of the link, at other depths, with the title before the image;
  # * the year sits in its own block, outside the title;
  # * 4 of the 8 inline image scripts are removed and those images get a
  #   data-src URL instead (made-up URLs, they only need to be found);
  # * 2 entries lose their data-src, so the page holds no image for them;
  # * a "People also search for" list of entity links without images (with
  #   made-up stick values) is added after the carousel.
  #
  # Expected output: files/expected-array.json with the images of
  # SCRIPT_REMOVED replaced by fallback_url and the images of NO_IMAGE nil.
  class PanelLayout
    SCRIPT_REMOVED = [1, 3, 5, 7].freeze
    NO_IMAGE = [20, 40].freeze
    RELATED = ['Paul Gauguin', 'Claude Monet', 'Pablo Picasso', 'Rembrandt', 'Johannes Vermeer',
               'Henri de Toulouse-Lautrec'].freeze

    # @param index [Integer] 0-based position in the carousel
    def self.fallback_url(index)
      "https://encrypted-tbn0.gstatic.com/images?q=tbn:fixture-panel-#{index}"
    end

    def initialize(doc)
      @doc = doc
    end

    def build
      items = @doc.css(ITEM)
      items.each_with_index { |item, index| rebuild(item, index) }
      items.first.parent.add_next_sibling(related_searches)
    end

    private

    def rebuild(item, index)
      link = item.at_css('a')
      image = link.at_css('img')
      update_image(image, index)
      row = panel_row(link, image, "tsuid_panel_#{index}")
      link.remove
      item << row
    end

    def panel_row(link, image, title_id)
      row = element('div', class: 'BHRICd p7bv')
      row << overlay(link, title_id) << title(link.at_css('.pgNMRc').text, title_id)
      row << thumbnail(image) << year(link.at_css('.cxzHyb').text)
    end

    def update_image(image, index)
      if SCRIPT_REMOVED.include?(index)
        @doc.xpath(IMAGE_SCRIPT).find { |script| script.content.include?("'#{image['id']}'") }.remove
        image['data-src'] = self.class.fallback_url(index)
      elsif NO_IMAGE.include?(index)
        image.remove_attribute('data-src')
      end
    end

    def thumbnail(image)
      element('div', class: 'ESvzac') << (element('div', class: 'uhHOwf', style: 'height:96px;width:96px') << image)
    end

    def overlay(link, title_id)
      element('a', class: 'qrtwm c30Ztd', href: link['href'], 'aria-labelledby' => title_id, tabindex: '0')
    end

    def title(name, title_id)
      heading = element('div', class: 'yVCOtc', role: 'heading', 'aria-level' => '3', id: title_id)
      element('div', class: 'T3Fozb UzglY') << (heading << element('span', name, class: 'Yt787'))
    end

    def year(text)
      element('div', class: 'ellip AqEFvb') << element('span', text)
    end

    def related_searches
      list = element('div', class: 'Wq8Pv')
      RELATED.each do |name|
        href = "/search?gl=us&hl=en&q=#{name.tr(' ', '+')}&stick=H4sIAAAAAAAAAONgFuLQz9U3MDQ&sa=X"
        list << (element('div', class: 'oIk2Cb') << element('a', name, href: href))
      end
      element('div', class: 'kno-fb-ctx') << element('div', 'People also search for', role: 'heading') << list
    end

    def element(name, *content)
      @doc.create_element(name, *content)
    end
  end
end
