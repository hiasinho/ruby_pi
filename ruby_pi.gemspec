# frozen_string_literal: true

require_relative "lib/ruby_pi/version"

Gem::Specification.new do |spec|
  spec.name = "ruby_pi"
  spec.version = RubyPi::VERSION
  spec.authors = ["Mathias Maisberger"]
  spec.email = ["me@hiasinho.com"]

  spec.summary = "Agent runtime for Ruby"
  spec.description = "A Ruby agent runtime with tool calling, state management, and a unified multi-provider LLM API."
  spec.homepage = "https://github.com/hiasinho/ruby_pi"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"
  spec.metadata["allowed_push_host"] = "https://rubygems.org"
  spec.metadata["source_code_uri"] = "https://github.com/hiasinho/ruby_pi"
  spec.metadata["changelog_uri"] = "https://github.com/hiasinho/ruby_pi/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[bin/ Gemfile .gitignore test/ .github/ .rubocop.yml])
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
