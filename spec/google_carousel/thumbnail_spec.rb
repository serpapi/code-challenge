# frozen_string_literal: true

RSpec.describe GoogleCarousel::Thumbnail do
  subject(:thumbnail) { described_class.new({ 'inline' => 'data:image/jpeg;base64,INLINE' }) }

  let(:placeholder) { 'data:image/gif;base64,R0lGODlhAQABAIAAAP///////yH5BAEKAAEALAAAAAABAAEAAAICTAEAOw==' }

  def image_for(img_html)
    thumbnail.for(html(img_html).at_css('img'))
  end

  it 'prefers the data URI from the inline scripts' do
    expect(image_for(%(<img id="inline" data-src="https://example.test/a.jpg" src="#{placeholder}">)))
      .to eq('data:image/jpeg;base64,INLINE')
  end

  it 'falls back to the lazy-load URL in data-src' do
    expect(image_for(%(<img id="other" data-src="https://encrypted-tbn0.gstatic.com/images?q=1" src="#{placeholder}">)))
      .to eq('https://encrypted-tbn0.gstatic.com/images?q=1')
  end

  it 'uses a real src' do
    expect(image_for('<img src="data:image/jpeg;base64,/9j/REAL">')).to eq('data:image/jpeg;base64,/9j/REAL')
    expect(image_for('<img src="https://www.gstatic.com/a.png">')).to eq('https://www.gstatic.com/a.png')
  end

  it 'returns nil for the 1x1 placeholder, a saved-page path or no image at all' do
    expect(image_for(%(<img id="lazy" src="#{placeholder}" data-deferred="1">))).to be_nil
    expect(image_for('<img src="./page_files/images">')).to be_nil
    expect(thumbnail.for(nil)).to be_nil
  end
end
