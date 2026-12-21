# frozen_string_literal: true

require 'open3'
require 'rbconfig'

RSpec.describe 'bin/extract' do
  def run_cli(*args)
    Open3.capture3(RbConfig.ruby, File.join(PageHelpers::ROOT, 'bin/extract'), *args, chdir: PageHelpers::ROOT)
  end

  it 'prints the items as a JSON array' do
    out, _err, status = run_cli('files/van-gogh-paintings.html')

    expect(status).to be_success
    expect(JSON.parse(out).first['name']).to eq('The Starry Night')
  end

  it 'can wrap them in a key, which reproduces expected-array.json' do
    out, _err, status = run_cli('--key', 'artworks', 'files/van-gogh-paintings.html')

    expect(status).to be_success
    expect(JSON.parse(out)).to eq(read_json('files/expected-array.json'))
  end

  it 'prints usage and fails without a page' do
    _out, err, status = run_cli

    expect(status).not_to be_success
    expect(err).to include('Usage: bin/extract')
  end
end
