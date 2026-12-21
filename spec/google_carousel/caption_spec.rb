# frozen_string_literal: true

RSpec.describe GoogleCarousel::Caption do
  def caption_of(entry_html, label: nil)
    described_class.new(html(entry_html).at_css('body > *'), label: label)
  end

  it 'reads the name and the lines under it' do
    caption = caption_of(<<~HTML)
      <a href="/search?q=x&stick=1"><img alt=""><div><div>The Starry Night</div><div>1889</div></div></a>
    HTML

    expect([caption.name, caption.extensions]).to eq(['The Starry Night', ['1889']])
  end

  it 'gives no extensions when the year line is empty' do
    caption = caption_of('<a><img><div><div>Sunflowers</div><div></div></div></a>')

    expect([caption.name, caption.extensions]).to eq(['Sunflowers', []])
  end

  it 'squeezes whitespace and skips script text' do
    caption = caption_of("<div><div>  The\n Night   Café </div><div>1888<script>var x;</script></div></div>")

    expect([caption.name, caption.extensions]).to eq(['The Night Café', ['1888']])
  end

  context 'when a long name is wrapped over several lines' do
    let(:entry) do
      <<~HTML
        <a aria-label="Monty Python Live at the Hollywood Bowl"><img><div><div>
          <div>Monty Python </div><div>Live at the </div><div>Hollywood Bowl</div>
        </div><div>1982</div></div></a>
      HTML
    end

    it 'takes the name from the aria-label and keeps the year' do
      caption = caption_of(entry, label: 'Monty Python Live at the Hollywood Bowl')

      expect([caption.name, caption.extensions]).to eq(['Monty Python Live at the Hollywood Bowl', ['1982']])
    end

    it 'does not turn the wrapped lines into extensions when there is no year' do
      caption = caption_of(entry.sub('<div>1982</div>', ''), label: 'Monty Python Live at the Hollywood Bowl')

      expect(caption.extensions).to be_empty
    end
  end

  it 'returns no name for an entry without text' do
    caption = caption_of('<a><img></a>')

    expect([caption.name, caption.extensions]).to eq([nil, []])
  end
end
