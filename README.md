# RubyPi

RubyPi is a Ruby agent runtime with tool calling, state management, and a unified multi-provider LLM API.

This project is intentionally starting as a minimal SDK gem. Public APIs will be introduced from specifications as the runtime takes shape.

## Installation

Install the gem and add it to your application's Gemfile by executing:

```bash
bundle add ruby_pi
```

If Bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install ruby_pi
```

## Development

RubyPi requires Ruby 4.0 or newer. This repository pins local development to Ruby 4.0.5 via `.ruby-version`.

After checking out the repo, run:

```bash
bin/setup
bundle exec rake
```

The default Rake task runs Minitest and RuboCop.

## Acknowledgements

Huge thanks to the amazing work by the folks behind [Pi](https://github.com/earendil-works/pi), which heavily inspired this project.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/hiasinho/ruby_pi.

## License

The gem is available as open source under the terms of the MIT License.
