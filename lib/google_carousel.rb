# frozen_string_literal: true

require_relative 'google_carousel/inline_images'
require_relative 'google_carousel/thumbnail'
require_relative 'google_carousel/caption'
require_relative 'google_carousel/extractor'

# Extracts the items of a Google knowledge-graph carousel
# (paintings, albums, movies...) from a saved search results page.
module GoogleCarousel
  # @param html [String] the saved results page
  # @return [Array<Hash>] one hash per carousel item
  def self.extract(html)
    Extractor.new(html).items
  end
end
