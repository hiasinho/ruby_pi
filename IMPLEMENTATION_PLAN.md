# RubyPi AI Implementation Plan

This is the working implementation tracker for Ruby SDK support for Pi's multi-provider LLM API. It is scoped only to normative behavior in `~/src/pi/specs/ai/*.md`: OpenAI Responses, OpenAI-compatible Chat Completions, OpenAI and Together provider/model routing, streaming/complete APIs, replay/tool/usage/cache/reasoning behavior, validation, and spec-backed deterministic/live tests.

## Evidence Baseline

- Current implementation includes the `RubyPi::AI` public API substrate: `stream`, `stream_simple`, `complete`, `complete_simple`, exact model lookup, request-option normalization, model/transport registry hooks, normalized messages/content/tools, stream/events, usage, and assistant results.
- Current deterministic AI tests cover public API/request options plus normalized content, messages, events, usage, and stream finalization in `test/ruby_pi/ai/`.
- Provider transports are not implemented yet: OpenAI Responses, OpenAI-compatible Chat Completions, and Together routing still require provider-specific request builders, serializers, stream parsers, HTTP/SSE/client adapters, live-test gates, and fake provider clients.
- Remaining shared utilities still include abort primitives, replay transformer, validation/coercion, provider-specific parsing, cache/session helpers, overflow/Unicode/partial-JSON utilities, provider ID helpers, and curated model metadata.
- `ruby_pi.gemspec` has no runtime dependencies yet. Any OpenAI/HTTP/SSE/JSON-schema dependency must be selected deliberately and preserve lazy provider loading.
- Ultimate goal: implement `RubyPi::AI` as a spec-compatible multi-provider LLM API for OpenAI Responses, OpenAI-compatible Chat Completions, and Together routing, matching the normative behavior in `~/src/pi/specs/ai/*.md`. `RubyPi::Agent`, session-tree management, and coding-agent harness parity are out of scope for this tracker.

## Priority 0: Core AI SDK Substrate

- [x] Resolved load-order substrate: `RubyPi::Error` is defined before `RubyPi::AI` error classes load during `require "ruby_pi"`.
- [x] Implemented the initial public API substrate with registered transports and deterministic fake-transport tests, intentionally before real provider transports.

- [x] Establish the `RubyPi::AI` namespace and public API surface.
  - Completed: `stream`, `stream_simple`, `complete`, `complete_simple`, exact model lookup entrypoint (`get_model`/`model`), request options, and AI domain error classes are available from `require "ruby_pi"`.
  - Completed: Ruby aliases for spec option names are normalized for `sessionId`/`session_id`, `serviceTier`/`service_tier`, `reasoningEffort`/`reasoning_effort`, `cacheRetention`/`cache_retention`, `toolChoice`/`tool_choice`, `onPayload`/`on_payload`, `maxRetries`/`max_retries`, `maxTokens`/`max_tokens`, and API-key overrides.
  - Completed: nil request options are omitted from serialized request options via `RequestOptions#to_h`, including temperature and optional token/reasoning/cache settings.
  - Files implemented: `lib/ruby_pi.rb`, `lib/ruby_pi/ai.rb`, `lib/ruby_pi/ai/errors.rb`, `lib/ruby_pi/ai/request_options.rb`.
  - Tests implemented: `test/ruby_pi/ai/test_public_api.rb`, `test/ruby_pi/ai/test_request_options.rb`.

- [x] Define normalized AI domain objects before any provider transport.
  - Completed: normalized message and content blocks for text, thinking, image, tool calls, and tool results are implemented and wired into `Message` and `AssistantResult` normalization.
  - Completed: normalized tool definitions/results live in `lib/ruby_pi/ai/tools.rb`, and usage now supports provider-shape normalization plus a cost helper while retaining `input`, `output`, `cache_read`, `cache_write`, and `total_tokens` counters.
  - Completed: assistant replay metadata fields (`provider`, `api`, requested `model`, routed `response_model`, `response_id`, `error_message`) remain distinct; stop reasons are represented as strings and cover substrate values including `stop`, `tool_use`, `error`, and `aborted`.
  - Still pending for later priorities: provider metadata integration, signed-thinking/text signature provider rules (`text_signature`, `thinking_signature`, `thought_signature`), provider-specific parsing, and validation/coercion of the full normalized shape.
  - Files implemented: `lib/ruby_pi/ai/messages.rb`, `lib/ruby_pi/ai/content.rb`, `lib/ruby_pi/ai/tools.rb`, `lib/ruby_pi/ai/events.rb`, `lib/ruby_pi/ai/usage.rb`, `lib/ruby_pi/ai/request_options.rb`.
  - Tests implemented: `test/ruby_pi/ai/test_messages.rb`, `test/ruby_pi/ai/test_content.rb`, `test/ruby_pi/ai/test_events.rb`, `test/ruby_pi/ai/test_usage.rb`.

- [x] Implement the normalized event stream and final-result contract substrate.
  - Completed: `RubyPi::AI::Stream` is enumerable, stores/resolves a final assistant result, `complete` drains `stream`, simple helpers normalize prompts into the same dispatch path, and provider/request failures during top-level dispatch or stream draining produce normalized assistant error results.
  - Completed: event helper constructors and stream lifecycle finalization now cover ordered text, thinking, and tool-call event lifecycles; stream finalization produces assistant content matching emitted lifecycle state.
  - Completed: deterministic stream tests cover text/thinking/tool-call event lifecycle helpers, final assistant content, and `complete` returning the final result produced by `stream`.
  - Still pending for later priorities: provider-specific stream parsing, stable provider tool-call content indexes across real transports, parsed streaming tool-call argument lifecycle from provider deltas, and cancellation/abort primitives.
  - Include abort/cancellation primitives in future work: immediate abort, mid-stream abort with retained partial content, post-stream abort check, provider abort forwarding, and follow-up replay safety for aborted assistant turns.
  - Provider/request failures covered by stream specs should finalize as assistant error results with classifier-safe `error_message` text, not leak raw provider exceptions through normal stream consumption.
  - Files implemented: `lib/ruby_pi/ai/stream.rb`, `lib/ruby_pi/ai/events.rb`.
  - Files to plan: `lib/ruby_pi/ai/cancellation.rb`, provider-specific stream parser files.
  - Tests implemented: `test/ruby_pi/ai/test_stream.rb`, `test/ruby_pi/ai/test_events.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_cancellation.rb`, `test/ruby_pi/ai/test_fake_provider_contract.rb`, provider parser stream tests.

- [x] Deterministic substrate validation completed.
  - Initial targeted AI tests passed: `bundle exec ruby -Itest test/ruby_pi/ai/test_public_api.rb test/ruby_pi/ai/test_request_options.rb` (8 runs, 22 assertions, 0 failures, 0 errors, 0 skips).
  - Initial full test suite passed: `bundle exec rake test` (14 runs, 44 assertions, 0 failures, 0 errors, 0 skips).
  - Initial lint passed: `bundle exec rubocop -a` (18 files inspected, no offenses detected).
  - Latest increment added deterministic tests for normalized content/messages/events/usage/stream in `test/ruby_pi/ai/test_content.rb`, `test_messages.rb`, `test_events.rb`, `test_usage.rb`, and `test_stream.rb`; rerun validation after this increment before provider transport work.

## Priority 1: Routing, Model Metadata, and Lazy Loading

- [ ] Add exact model registry and transport/provider registry.
  - Completed substrate: exact `(provider, model_id)` model lookup exists; transports can be registered/unregistered and dispatch can route via explicit `transport`, explicit `api`, or registered model `api` names such as `openai-responses` and `openai-completions`.
  - Still pending: full provider registry abstraction, dispatch mismatch guards, provider/base URL preservation semantics, built-in provider registrations, and provider transports.
  - Files implemented: `lib/ruby_pi/ai/models.rb`; registry substrate currently lives in `lib/ruby_pi/ai.rb`.
  - Files to plan: `lib/ruby_pi/ai/registry.rb`, `lib/ruby_pi/ai/api_registry.rb`.
  - Tests to plan: expand beyond current substrate coverage in `test/ruby_pi/ai/test_public_api.rb` with `test/ruby_pi/ai/test_models.rb`, `test/ruby_pi/ai/test_registry.rb`, `test/ruby_pi/ai/test_api_registry.rb`.

- [ ] Register built-in providers lazily.
  - Scope: `require "ruby_pi"` must not load concrete provider modules or external SDKs; built-ins register lazy wrappers; concrete OpenAI/Together-compatible code loads only when dispatch invokes that transport.
  - Files to plan: `lib/ruby_pi/ai/providers/register_builtins.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_lazy_loading.rb`.

- [ ] Seed curated in-scope model metadata.
  - Scope: OpenAI Responses and OpenAI-compatible Chat Completions metadata for spec-covered OpenAI models; Together metadata routed through OpenAI-compatible Chat Completions.
  - Minimum OpenAI coverage: `gpt-4o-mini`, `gpt-4o`, `gpt-5`, `gpt-5-mini`, `gpt-5-nano`, `gpt-5.1`, `gpt-5.1-codex-max`, `gpt-5.2`, `gpt-5.2-codex`, `gpt-5.2-pro`, `gpt-5.3-codex`, `gpt-5.4`, `gpt-5.4-mini`, `gpt-5.4-nano`, `gpt-5.4-pro`, `gpt-5.5`, `gpt-5.5-pro`, `gpt-5-pro`.
  - Minimum Together coverage: `moonshotai/Kimi-K2.6`, `openai/gpt-oss-120b`, `deepseek-ai/DeepSeek-V4-Pro`, `MiniMaxAI/MiniMax-M2.7`.
  - Metadata fields: provider, API/transport, base URL, environment key names, context window, max tokens, pricing, modalities, cache compatibility, thinking-level map, OpenAI-compatible request-shape flags.
  - Exact assertions: `gpt-5.4` and `gpt-5.4-mini` route to OpenAI Responses and map `off` to `none`; `gpt-5.5-pro` supports exactly `medium`, `high`, and `xhigh`; `gpt-5-mini` does not support `xhigh`; `gpt-5.1-codex-max` supports `xhigh`; `moonshotai/Kimi-K2.6` uses Together's base URL, context/max-token limits, pricing, image/text modalities, and Together compatibility flags.
  - Add test-only/custom model metadata fixtures for custom base URLs, forced API paths, and routed concrete-model assertions without adding out-of-scope live provider support.
  - Tests to plan: `test/ruby_pi/ai/providers/test_together_models.rb`, `test/ruby_pi/ai/test_supported_thinking_levels.rb`, `test/ruby_pi/ai/test_custom_model_metadata.rb`.

- [ ] Add environment API-key lookup.
  - Scope: explicit API key overrides plus provider env lookup; Together must use only `TOGETHER_API_KEY`; OpenAI must use the OpenAI key path used by provider dispatch.
  - Tests that mutate `ENV` must restore original values, especially `TOGETHER_API_KEY` and `PI_CACHE_RETENTION`.
  - Files to plan: `lib/ruby_pi/ai/env_api_keys.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_env_api_keys.rb`.

- [ ] Implement supported thinking-level and reasoning-option resolution.
  - Scope: canonical ordering `off`, `minimal`, `low`, `medium`, `high`, `xhigh`; omit nil mappings; models without reasoning expose only `off`; capture OpenAI Responses default-reasoning maps for off-as-`none` versus off-as-nil models; pass `xhigh` through to providers and normalize unsupported-provider errors.
  - Tests to plan: `test/ruby_pi/ai/test_supported_thinking_levels.rb`, `test/ruby_pi/ai/providers/test_openai_responses_defaults.rb`, provider-specific xhigh tests after transports exist.

## Priority 2: Shared Utilities

- [ ] Add cache retention and session-affinity helpers.
  - Scope: explicit `cache_retention` wins; `PI_CACHE_RETENTION=long` fallback; default short; `none` disables prompt-cache fields and generated affinity headers; prompt-cache key clamp to 64 characters; caller headers override generated headers.
  - Transport gates: short retention omits `prompt_cache_retention`; long retention sends `"24h"` only when compatibility permits; incompatible custom-base Chat Completions omits both key and retention; Responses compatibility may suppress only `session_id`, not generated `x-client-request-id`.
  - Files to plan: `lib/ruby_pi/ai/cache.rb`, `lib/ruby_pi/ai/headers.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_cache.rb`, `test/ruby_pi/ai/test_headers.rb`.

- [ ] Add usage, total-token, pricing, and service-tier cost helpers.
  - Completed substrate: `Usage` exposes normalized counters, provider-shape normalization, `total_tokens == input + output + cache_read + cache_write`, and a basic cost helper in `lib/ruby_pi/ai/usage.rb`, covered by `test/ruby_pi/ai/test_usage.rb`.
  - Still pending: OpenAI Chat Completions cache read/write normalization, OpenAI Responses usage normalization, provider metadata pricing integration, component cost calculation beyond substrate inputs, Responses `flex`, default `priority`, and `gpt-5.5` priority multipliers.
  - Abort semantics: OpenAI Responses and OpenAI Completions aborts before a final usage event keep zero counters; Together may preserve positive usage/cost if emitted before abort finalization.
  - Files implemented: `lib/ruby_pi/ai/usage.rb`.
  - Files to plan: `lib/ruby_pi/ai/costs.rb`.
  - Tests implemented: `test/ruby_pi/ai/test_usage.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_costs.rb`, `test/ruby_pi/ai/test_tokens_on_abort.rb`.

- [ ] Add deterministic edge-case utilities.
  - Scope: public context-overflow classifier, Unicode surrogate sanitizer, partial JSON parser, data URL builder, deterministic short hash, provider ID sanitizers, text signature parsing.
  - Split overflow into a pure classifier plus provider/live handling. The pure classifier covers OpenAI/OpenAI-compatible/Together context-window errors and negative exclusions for rate limits, HTTP 429, throttling, service unavailable, generic crashes, and length stops with generated output or clearly below-window usage.
  - Unicode sanitizer must remove unpaired high/low surrogates, preserve valid non-BMP characters, tolerate malformed Ruby test data without raising, and be applied to all text-bearing request fields in Responses and Chat Completions.
  - Files to plan: `lib/ruby_pi/ai/overflow.rb`, `lib/ruby_pi/ai/unicode.rb`, `lib/ruby_pi/ai/partial_json.rb`, `lib/ruby_pi/ai/data_url.rb`, `lib/ruby_pi/ai/ids.rb`, `lib/ruby_pi/ai/signatures.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_overflow.rb`, `test/ruby_pi/ai/test_unicode.rb`, `test/ruby_pi/ai/test_partial_json.rb`, `test/ruby_pi/ai/test_data_url.rb`, `test/ruby_pi/ai/test_ids.rb`.

- [ ] Add tool schema support and tool-call argument validation/coercion.
  - Scope: validate normalized provider `toolCall` blocks against tool definitions by name; plain JSON-schema-like Ruby hashes; no dynamic code generation requirement; primitive coercion for number/integer/boolean/string/null; union preservation before coercion; `anyOf`/`oneOf` handling where feasible; nested object/array support where feasible; invalid coercions fail with `Validation failed` and tool name.
  - Cover invalid boolean, null, and integer coercions explicitly.
  - Files to plan: `lib/ruby_pi/ai/validation.rb`, `lib/ruby_pi/ai/tool_argument_validator.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_validation.rb`.

## Priority 3: Shared Replay Normalization

- [ ] Implement shared provider-safe message transformation before provider conversion.
  - Scope: skip aborted/error assistant turns; synthesize `No result provided` error tool results for orphaned assistant tool calls before later user turns or end of context; remap tool-call IDs and matching tool results; downgrade unsupported images; keep provider converters from duplicating replay repair logic.
  - Synthetic orphan results must preserve original tool-call ID and tool name, carry an error marker, and contain exact text `No result provided`.
  - Transformer must also apply unsupported-image placeholders, empty-thinking omission, redacted/signed-thinking compatibility decisions, thought-signature stripping on foreign tool calls, and consistent ID remaps before provider serializers run.
  - Files to plan: `lib/ruby_pi/ai/message_transformer.rb`.
  - Tests to plan: `test/ruby_pi/ai/test_message_transformer.rb`.

- [ ] Implement thinking/reasoning replay rules.
  - Scope: same-provider/API/model signed thinking is preserved for OpenAI Responses replay; different-model OpenAI Responses thinking becomes ordinary assistant text; aborted/error assistant turns are omitted; foreign `fc_` function-call item IDs are removed when reasoning is not replayed.
  - Include Chat Completions thinking-as-text replay: same-model thinking becomes sanitized ordered text parts and thinking-only assistant messages are retained when compatibility requires text replay.
  - Tests to plan: thinking preservation, same-provider different-model downgrade, aborted/error omission, Chat Completions thinking-as-text replay, and foreign function-call item ID cases in `test/ruby_pi/ai/test_message_transformer.rb`.

- [ ] Implement provider-specific replay ID helpers used by the transformer and serializers.
  - Chat Completions rules: pipe-separated Responses IDs reduce to sanitized/truncated call IDs; overlong non-pipe IDs truncate for provider `openai`; matching tool-result IDs must match exactly.
  - Responses rules: preserve valid signed message IDs, hash overlong IDs, generate unique `msg_pi_*` fallback IDs, convert foreign pipe item IDs to bounded `fc_<hash>` IDs, keep call/result pairing.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_completions_ids.rb`, `test/ruby_pi/ai/providers/test_openai_responses_ids.rb`.

## Priority 4: Provider Transport Boundary

- [ ] Decide and isolate the provider HTTP/SSE/client dependency.
  - Requirements: lazy load, injectable fake clients, OpenAI Responses and Chat Completions support, base URL override, explicit/env API keys, retries, timeouts, headers, abort forwarding, streaming parser hooks, payload/header capture for tests.
  - Files to plan: `lib/ruby_pi/ai/http_adapter.rb`, `lib/ruby_pi/ai/providers/openai_transport.rb` or equivalent adapter.
  - Do not add runtime dependencies to `ruby_pi.gemspec` until this decision is made.

- [ ] Add fake provider/client support for deterministic provider tests.
  - Scope: independent payload capture, header capture, request-options capture, payload hook capture, fake streaming chunks/events, and fake abort behavior without live network calls.
  - Fake Chat streams must support null/non-object chunks, chunk-level and choice-level usage, differing/missing/empty chunk models, indexed tool-call deltas, reasoning deltas, truncated streams without finish reason, and abort behavior.
  - Fake Responses streams must support response created/completed IDs, text/thinking/tool-call events, partial JSON argument lifecycle, usage/cost events, error events, and abort behavior.
  - Files to plan: `test/support/fake_openai_client.rb`, `test/support/ai_fixtures.rb`.

## Priority 5: OpenAI-Compatible Chat Completions Transport

- [ ] Implement OpenAI-compatible Chat Completions request building for OpenAI and Together.
  - Scope: message conversion, developer/system role selection, empty-message conversion, empty-tools behavior, tool-history `tools: []`, function tools, `tool_choice`, default/omitted strict metadata, max-token field selection, retry options with default `max_retries: 0`, prompt-cache fields, session-affinity headers, Anthropic cache-control markers, thinking-as-text replay, user images, tool-result image batching.
  - Acceptance details: omit `tools` when no current tools exist except replayed tool history emits `tools: []`; omit both max-token fields by default; direct OpenAI explicit `max_tokens` serializes as `max_completion_tokens` only; pass retry options separately with default SDK retries disabled; Together must not assume store, developer role, strict schemas, or long cache retention; Anthropic cache markers apply to first instruction, last tool, and last user/assistant conversation message and are suppressed by cache retention `none`.
  - Files to plan: `lib/ruby_pi/ai/providers/openai_completions.rb` plus splits if needed for messages/request building.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_completions_payload.rb`, `test/ruby_pi/ai/providers/test_openai_completions_empty_tools.rb`, `test/ruby_pi/ai/providers/test_openai_completions_retry.rb`, `test/ruby_pi/ai/providers/test_openai_completions_prompt_cache.rb`, `test/ruby_pi/ai/providers/test_openai_completions_cache_control.rb`, `test/ruby_pi/ai/providers/test_openai_completions_tool_choice.rb`, `test/ruby_pi/ai/providers/test_openai_completions_thinking_as_text.rb`, `test/ruby_pi/ai/providers/test_openai_completions_tool_result_images.rb`, `test/ruby_pi/ai/providers/test_together_completions.rb`.

- [ ] Implement OpenAI-compatible Chat Completions stream parsing.
  - Scope: ignore null/non-object chunks; capture first non-empty chunk ID as response ID; keep requested model while exposing first non-empty differing routed chunk model as response model; accumulate text, reasoning, and parallel/indexed tool-call deltas independently; coalesce tool-call deltas by index or stable ID; parse/finalize arguments; remove scratch fields; map finish reasons; error when stream ends without finish reason; normalize usage/cache tokens; abort finalization; surface provider/request errors through normalized error results.
  - Reasoning deltas for direct OpenAI-compatible models use `thinking_signature: "reasoning"`; usage may come from stream chunk or choice; reasoning tokens must not be double-counted.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_completions_stream.rb`, `test/ruby_pi/ai/providers/test_openai_completions_response_model.rb`, `test/ruby_pi/ai/providers/test_openai_completions_retry.rb`, `test/ruby_pi/ai/providers/test_openai_completions_usage.rb`.

## Priority 6: OpenAI Responses Transport

- [ ] Implement OpenAI Responses request option normalization and client invocation.
  - Scope: API/env key resolution, base URL, request headers, abort forwarding, `on_payload` hook before sending, payload/request option capture, and `client.responses.create(...).withResponse()` or equivalent adapter call shape.
  - Files to plan: `lib/ruby_pi/ai/providers/openai_responses.rb`, `lib/ruby_pi/ai/providers/openai_responses/client_adapter.rb`.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_responses_client.rb`, `test/ruby_pi/ai/providers/test_openai_responses_payload_hook.rb`.

- [ ] Implement OpenAI Responses input/message conversion.
  - Scope: empty-message conversion, user images, tools, `function_call`, `function_call_output`, text/image tool-result arrays, completed assistant message conversion, completed message ID preservation/hashing/fallback generation, and foreign tool-call ID conversion.
  - Tool-result images remain inside one `function_call_output` array with `input_text` and `input_image` data URLs; they are not moved to later user messages. Non-image-capable fallback uses text or `(see attached image)`.
  - Files to plan: `lib/ruby_pi/ai/providers/openai_responses/messages.rb` plus shared converter splits if needed.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_responses_payload.rb`, `test/ruby_pi/ai/providers/test_openai_responses_message_id.rb`, `test/ruby_pi/ai/providers/test_openai_responses_foreign_toolcall_id.rb`, `test/ruby_pi/ai/providers/test_openai_responses_tool_result_images.rb`.

- [ ] Implement OpenAI Responses reasoning/cache/service-tier request building.
  - Scope: reasoning defaults from model metadata, `xhigh` pass-through, thinking-disable behavior, prompt-cache key, cache-affinity headers, caller-header override, `service_tier`, and cache retention compatibility.
  - Default-reasoning tests must cover off-as-`none` models sending `reasoning: { effort: "none" }`, off-as-nil models omitting `reasoning`, `gpt-5.4-mini` not requesting summaries/encrypted reasoning when no reasoning was requested, and unsupported `xhigh` normalized errors containing `xhigh`.
  - Files to plan: `lib/ruby_pi/ai/providers/openai_responses/request_builder.rb`.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_responses_defaults.rb`, `test/ruby_pi/ai/providers/test_openai_responses_cache.rb`, `test/ruby_pi/ai/providers/test_openai_responses_xhigh.rb`.

- [ ] Implement OpenAI Responses stream parsing.
  - Scope: response IDs from `response.created` and `response.completed`; text/thinking/tool-call events; completed reasoning signatures; function-call IDs; partial JSON argument accumulation and cleanup; `toolcall_end` emits the same finalized object stored in assistant content; usage/cost parsing; service-tier cost adjustment; error and abort finalization; surface provider/request errors through normalized error results.
  - Partial JSON tests must assert transient scratch cleanup, `.done` trailing-delta emission, and Ruby object identity between `toolcall_end.tool_call` and the assistant content block.
  - Tests to plan: `test/ruby_pi/ai/providers/test_openai_responses_stream.rb`, `test/ruby_pi/ai/providers/test_openai_responses_partial_json.rb`, `test/ruby_pi/ai/providers/test_openai_responses_reasoning_replay.rb`.

## Priority 7: Deterministic and Live Spec Tests

- [ ] Add deterministic integration coverage before live provider coverage.
  - Scope: cross-provider replay with fixture payloads, orphan tool-call repair, Unicode-safe replay, empty-message conversion, context-overflow classification, overflow error preservation, usage totals, response IDs, abort follow-up safety, cache behavior, xhigh handling, and partial JSON cleanup.
  - Provider serializers and stream parsers must be validated with fake clients before credentialed E2E tests are added.
  - Tests to plan: `test/ruby_pi/ai/integration/test_cross_provider_handoff.rb`, `test/ruby_pi/ai/integration/test_tool_call_without_result.rb`, `test/ruby_pi/ai/integration/test_unicode_replay.rb`, `test/ruby_pi/ai/integration/test_empty_messages.rb`, `test/ruby_pi/ai/integration/test_context_overflow.rb`, `test/ruby_pi/ai/integration/test_abort_followup.rb`.

- [ ] Add opt-in live tests gated by an explicit live-test flag plus API keys and skipped in default credential-free runs.
  - Gates: explicit live-test enable flag plus `OPENAI_API_KEY` for OpenAI cases and `TOGETHER_API_KEY` for Together cases; skip and failure messages must not print credential values. The explicit live flag is RubyPi harness policy layered on top of spec key gates.
  - Scope: basic stream/complete, tool calls, abort, token usage on abort, total tokens, response IDs, OpenAI Responses cache affinity with `gpt-5.4` and fixed session ID, thinking-disable, xhigh success/unsupported cases, reasoning replay, cross-provider handoff, image tool results, empty messages, Unicode replay, Together Kimi K2.6 paths, and context overflow.
  - Tests to plan: `test/ruby_pi/ai/live/test_stream_live.rb`, `test_abort_live.rb`, `test_response_id_live.rb`, `test_total_tokens_live.rb`, `test_cache_affinity_live.rb`, `test_reasoning_live.rb`, `test_cross_provider_handoff_live.rb`, `test_image_tool_result_live.rb`, `test_empty_messages_live.rb`, `test_unicode_live.rb`, `test_overflow_live.rb`.

## Priority 8: Documentation, Packaging, and Public Surface Hardening

- [ ] Update README after the API stabilizes.
  - Scope: model lookup, `complete`, `stream`, `stream_simple`, tool calls, tool results, cache-affinity session ID options, reasoning levels, live-test flag and environment variables, supported in-scope providers, and provider-family exclusions from the AI spec index.
  - Files to plan: `README.md`.

- [ ] Update packaging and changelog after implementation lands.
  - Scope: runtime dependencies, lazy-loading expectations, generated/tracked files included by `git ls-files`, first AI API changelog entry.
  - Files to plan: `ruby_pi.gemspec`, `CHANGELOG.md`.

- [ ] Validate implementation when code exists.
  - Expected checks: `bundle exec rake test`, `bundle exec rubocop -a`, `bundle exec rake`, `bundle exec gem build ruby_pi.gemspec`.

## Explicitly Out of Scope For This Tracker

- Any behavior not specified by `~/src/pi/specs/ai/*.md`.
- `RubyPi::Agent`, tree-style sessions, JSONL session storage, session managers, compaction, skills/resources loading, and system prompt formatting.
- Coding-agent harness parity, including tool execution loops, execution environments, shell/truncation utilities, steering queues, and harness runtime features.
- Rails generators, migrations, ActiveRecord persistence, and Rails-specific integration.
- Provider families outside the current Pi AI spec scope unless a future spec pass brings them in.
- Model metadata generation pipeline before curated in-scope metadata proves the runtime shape; curated metadata must still satisfy generated-model invariants named by the AI specs.
- UI/TUI/session picker/share/export features.
