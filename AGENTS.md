## Build & Run

- Install: `bundle install`
- Console: `bin/console`
- Setup: `bin/setup`

## Validation

Run these after implementing to get immediate feedback:

- Tests: `bundle exec rake test`
- Lint: `bundle exec rubocop -a`
- Full check: `bundle exec rake`
- Build gem: `bundle exec gem build ruby_pi.gemspec`

## Style

- Target Ruby 4.0 and local Ruby 4.0.5 from `.ruby-version`.
- Keep lines at or below 120 characters.
- Keep the public API driven by specs; do not add guessed agent, tool, provider, or persistence structure ahead of the specifications.
