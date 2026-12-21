# frozen_string_literal: true

RSpec.shared_examples 'a carousel page' do |count:, inline_images:|
  it "finds #{count} items" do
    expect(items.size).to eq(count)
  end

  it 'gives every item a name and an absolute Google search link' do
    expect(items).to all(include(name: /\S/, link: %r{\Ahttps://www\.google\.com/search\?.*stick=}))
  end

  it 'keeps the key order and leaves out empty extensions' do
    expect(items.map(&:keys)).to all(eq(%i[name extensions link image]).or(eq(%i[name link image])))
    expect(items.filter_map { |item| item[:extensions] }).to all(be_an(Array).and(satisfy(&:any?)))
  end

  it "has #{inline_images} inline base64 thumbnails, all complete" do
    data_uris = items.map { |item| item[:image] }.grep(/\Adata:/)

    expect(data_uris.size).to eq(inline_images)
    # unpack1('m0') is strict base64 decoding: it raises on any bad character.
    data_uris.each { |uri| expect { uri.split(',', 2).last.unpack1('m0') }.not_to raise_error }
  end
end

RSpec.describe GoogleCarousel do
  let(:expected) { read_json('files/expected-array.json').fetch('artworks') }

  describe 'van Gogh paintings (the challenge page)' do
    subject(:items) { items_of('files/van-gogh-paintings.html') }

    it_behaves_like 'a carousel page', count: 47, inline_images: 8

    it 'matches files/expected-array.json exactly' do
      expect(JSON.parse(JSON.generate(items))).to eq(expected)
    end

    it 'writes the same JSON as expected-array.json, key order included' do
      expect(JSON.generate(items)).to eq(JSON.generate(expected))
    end

    it 'uses the data-src URL for paintings without an inline thumbnail' do
      expect(items[8]).to include(name: 'Self-Portrait with Bandaged Ear',
                                  image: %r{\Ahttps://encrypted-tbn0\.gstatic\.com/images\?q=tbn:})
    end

    it 'leaves out extensions for paintings without a year' do
      expect(items.reject { |item| item.key?(:extensions) }.map { |item| item[:name] })
        .to eq(['Sunflowers', 'Mulberry Tree', 'Skull of a Skeleton with Burning Cigarette',
                'Vase with Cornflowers and Poppies'])
    end
  end

  describe 'a page without a carousel' do
    it 'returns an empty array' do
      expect(described_class.extract('<html><body><a href="/search?q=x">x</a></body></html>')).to eq([])
    end
  end
end
