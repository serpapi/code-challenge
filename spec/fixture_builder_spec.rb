# frozen_string_literal: true

# Checks that the generated test pages really differ from the challenge page
# in the ways they claim to.
RSpec.describe FixtureBuilder do
  let(:original) { Nokogiri::HTML(File.read(FixtureBuilder::CHALLENGE_PAGE)) }

  def page(variant)
    Nokogiri::HTML(PageHelpers.page_html(variant))
  end

  describe 'renamed classes' do
    subject(:doc) { page(:renamed_classes) }

    it 'keeps no class name or id of the challenge page' do
      old_classes = original.xpath('//@class').flat_map { |attribute| attribute.value.split }.uniq
      old_ids = original.xpath('//@id').map(&:value)

      expect(doc.xpath('//@class').flat_map { |attribute| attribute.value.split } & old_classes).to be_empty
      expect(doc.xpath('//@id').map(&:value) & old_ids).to be_empty
    end

    it 'is built the same way every time' do
      first_build = described_class.build(:renamed_classes)

      expect(described_class.build(:renamed_classes)).to eq(first_build)
    end
  end

  describe 'panel layout' do
    subject(:doc) { page(:panel_layout) }

    it 'leaves every carousel link empty, pointing to its title' do
      overlays = doc.css('a[aria-labelledby^="tsuid_panel_"]')

      expect(overlays.size).to eq(47)
      expect(overlays).to all(satisfy { |link| link.children.empty? && doc.at_css("##{link['aria-labelledby']}") })
    end

    it 'removes 4 of the inline image scripts' do
      scripts = ->(page) { page.xpath(FixtureBuilder::IMAGE_SCRIPT).size }

      expect(scripts[original] - scripts[doc]).to eq(4)
    end
  end
end
