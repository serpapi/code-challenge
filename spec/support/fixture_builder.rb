# frozen_string_literal: true

require 'nokogiri'
require_relative 'fixture_builder/renamed_classes'
require_relative 'fixture_builder/panel_layout'

# Builds the extra test pages from the challenge page.
#
# Google no longer shows this carousel (checked in December 2026), so new
# pages could not be saved. Each variant changes the challenge page the way
# Google's markup changes between pages, and the specs know what the
# extractor must return for it. The build is deterministic: the same input
# always gives the same HTML. `rake fixtures` writes the pages to
# tmp/fixtures/ for a look in a browser or a diff.
module FixtureBuilder
  CHALLENGE_PAGE = File.expand_path('../../files/van-gogh-paintings.html', __dir__)
  # Markup of the challenge page that the builders rely on.
  ITEM = 'div.iELo6'
  IMAGE_SCRIPT = "//script[contains(., 'var ii=')]"
  VARIANTS = { renamed_classes: RenamedClasses, panel_layout: PanelLayout }.freeze

  # @param variant [Symbol] a key of VARIANTS
  # @return [String] the HTML of the variant page
  def self.build(variant)
    doc = Nokogiri::HTML(File.read(CHALLENGE_PAGE), nil, Encoding::UTF_8.name)
    VARIANTS.fetch(variant).new(doc).build
    doc.to_html
  end
end
