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

task default: %i[spec rubocop]
