---
name: ruby_pi
last_updated: 2026-06-04
---

# ruby_pi Strategy

## Target problem

Ruby and Rails developers building agentic systems are blocked by the lack of a good embeddable agent harness SDK in Ruby. Existing gems do not cover modern multi-provider needs, OpenAI's Responses API, and the kind of agent functionality they would otherwise have to home-bake.

## Our approach

ruby_pi is a Ruby port of the Pi Coding Agent Harness and multi-provider LLM API. The project prioritizes provider coverage and coding-agent quality, so Ruby developers can get the capabilities of the Pi harness instead of settling for a thin wrapper or app-specific glue code.

## Who it's for

**Primary:** Engineers building agentic systems with Ruby on Rails - They're hiring ruby_pi to power the agentic layer of their applications without having to do the heavy lifting themselves.

## Key metrics

- **Modern provider API coverage** - The SDK can effortlessly use OpenAI's Responses API and comparable modern provider APIs; measured by compatibility coverage in the codebase and examples.
- **Tree-style session management** - Session management is baked in with the tree-style behavior expected from Pi; measured by tests and real usage in your own apps.
- **Pi harness parity** - The Ruby SDK carries the Pi functionality you rely on and love; measured by parity checklist, tests, and dogfooding.
- **Open-source adoption signals** - GitHub stars, forks, downloads, and external issues/PRs; measured in GitHub and gem download stats as secondary signals.

## Tracks

### Multi-provider LLM API

Build the provider abstraction and API coverage needed for modern LLM usage from Ruby.

_Why it serves the approach:_ Provider coverage is one of the two core commitments, and it prevents users from home-baking provider glue.

### Agent harness

Port the proven Pi coding-agent harness concepts into Ruby with the quality and functionality expected from Pi.

_Why it serves the approach:_ Coding-agent quality is the other core commitment, and it is what makes the SDK more than a generic LLM wrapper.

### Rails integration

Prepare the Rails-facing setup layer for later, including generators, migrations, and database table setup.

_Why it serves the approach:_ Rails integration will make the SDK easier to embed once the core SDK is solid, but it follows the harness and provider work.

## Not working on

- Ruby on Rails integration is out of scope for now; the SDK is the primary objective.
