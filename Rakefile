# frozen_string_literal: true

require 'rspec/core/rake_task'
require 'rubocop/rake_task'

RSpec::Core::RakeTask.new(:spec)
RuboCop::RakeTask.new(:rubocop)

desc 'Print the carousel items of a saved page as JSON, e.g. rake "extract[files/van-gogh-paintings.html]"'
task :extract, [:page] do |_task, args|
  abort 'Usage: rake "extract[PAGE.html]"' unless args[:page]

  ruby 'bin/extract', args[:page]
end

desc 'Write the generated test pages to tmp/fixtures/ to look at them'
task :fixtures do
  require_relative 'spec/support/fixture_builder'

  mkdir_p 'tmp/fixtures'
  FixtureBuilder::VARIANTS.each_key do |variant|
    path = "tmp/fixtures/#{variant.to_s.tr('_', '-')}.html"
    File.write(path, FixtureBuilder.build(variant))
    puts path
  end
end

task default: %i[spec rubocop]
