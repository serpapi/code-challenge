# frozen_string_literal: true

RSpec.describe GoogleCarousel::InlineImages do
  subject(:images) { described_class.new(html(scripts)) }

  context 'with Google style scripts' do
    let(:scripts) do
      <<~'HTML'
        <script>(function(){var s='data:image/jpeg;base64,/9j/AB\x3d\x3d';var ii=['dimg_1','_x_63'];var r='';_setImagesSrc(ii,s,r);})();</script>
        <script>(function(){var s='data:image/png;base64,iVBO';var ii=['_x_65'];var r='';_setImagesSrc(ii,s,r);})();</script>
        <script>var s='data:image/png;base64,ZZZ';var ii=['_x_67'];</script>
      HTML
    end

    it 'maps every listed id to the unescaped data URI' do
      expect([images['dimg_1'], images['_x_63']]).to all(eq('data:image/jpeg;base64,/9j/AB=='))
      expect(images['_x_65']).to eq('data:image/png;base64,iVBO')
    end

    it 'ignores scripts that do not call _setImagesSrc' do
      expect(images['_x_67']).to be_nil
      expect(images.size).to eq(3)
    end
  end

  context 'with a script reformatted by a code formatter' do
    let(:scripts) do
      <<~HTML
        <script>
          (function () {
            var s =
              "data:image/webp;base64,UklG";
            var ii = ["dimg_5", "dimg_6"];
            _setImagesSrc(ii, s);
          })();
        </script>
      HTML
    end

    it 'accepts double quotes and line breaks' do
      expect([images['dimg_5'], images['dimg_6']]).to all(eq('data:image/webp;base64,UklG'))
    end
  end
end
