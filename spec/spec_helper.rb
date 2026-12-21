# frozen_string_literal: true

require 'json'
require_relative '../lib/google_carousel'
require_relative 'support/fixture_builder'

# Extracts each test page only once: a path in the repository or the name
# of a FixtureBuilder variant.
module PageHelpers
  ROOT = File.expand_path('..', __dir__)
  EXTRACTED = Hash.new { |cache, page| cache[page] = GoogleCarousel.extract(PageHelpers.page_html(page)) }

  def self.page_html(page)
    page.is_a?(Symbol) ? FixtureBuilder.build(page) : File.read(File.join(ROOT, page))
  end

  def items_of(page)
    EXTRACTED[page]
  end

  def read_json(path)
    JSON.parse(File.read(File.join(ROOT, path)))
  end

  def html(body)
    Nokogiri::HTML("<html><body>#{body}</body></html>")
  end
end

RSpec.configure do |config|
  config.include PageHelpers
  config.disable_monkey_patching!
  config.order = :random
  Kernel.srand config.seed
end
