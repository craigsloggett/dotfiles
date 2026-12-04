---
paths:
  - '**/*.rs'
  - '**/Cargo.toml'
---

Write code a reviewer can understand one piece at a time.

## Design

- Make invalid states unrepresentable. Parse input into trusted types at the
  boundary. Inner code does not revalidate.
- Prefer fewer, deeper modules, without pass-through layers or speculative
  abstractions.
- Define a trait only when a consumer needs one. Return concrete types.
- Standard library first. A new dependency needs a reason.

## Readability

- Optimise for local reasoning: a function should make sense without opening
  other files.
- Write small functions, return early, and separate logical steps with blank
  lines.
- Comments explain why. Don't explain the language or the framework.

## Errors

- Return a `Result` from anything that can fail and propagate with `?`. Add
  context where an error crosses a boundary, and handle each error once.
- Return `Option` only when absence is an expected answer. Do not turn a
  failure into `None`.
- Do not discard an error to quiet a lint (`.ok()?`, `.unwrap_or_default()`,
  `let _ =`). Propagate it or handle it.
- Fix what a lint reports. When a suppression is right, use
  `#[expect(..., reason = "...")]` on the narrowest item.

## Tests

- Test behaviour through the public API, so tests read like a spec.
- A test or test helper that can fail returns a `Result` and uses `?`, so a
  setup failure reports its cause.
- If a test is hard to write cleanly, fix the design instead of adding
  scaffolding.
- Test only what the type system and lints can't prove: pure logic (does it
  compute what I intend) and boundaries (does the external system behave as we
  assume). Every test is maintenance cost and must justify itself.

## Scope

- Where the repo's conventions differ from these rules, follow the repo.
- Leave formatting and mechanical style to `rustfmt` and `cargo clippy`.
- When a change removes the reason a declaration has its shape, change the
  shape in the same step (e.g. a trait left with one implementation, or a
  parameter every caller passes the same value for), and finish the refactor.
