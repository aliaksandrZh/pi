---
name: azh-clean-code
description: Code quality rules for naming, functions, modules, comments, error handling, testing, TDD, concurrency, and incremental refactoring. Use when writing, modifying, reviewing, testing, or refactoring code.
---

This file defines mandatory working rules for this repository. Follow these instructions before making any code, test, refactor, review, or documentation change.

## Priority and working principles

- Treat every unqualified rule as `MUST`, `Prefer` as `SHOULD`, and `Do not`, `Avoid`, or `Never` as `MUST NOT`, unless the user explicitly overrides it.
- Prefer readability, maintainability, correctness, and safe change over cleverness or speed hacks.
- Write code primarily for humans. Optimize for the next reader, favor explicit intent, and make local reasoning possible with minimal navigation across files.
- Keep solutions simple, direct, and easy to modify. Avoid surprising behavior and accidental complexity.
- When trade-offs exist, choose the option that reduces long-term complexity and technical debt.
- Apply the Boy Scout Rule: leave touched code cleaner than you found it, while keeping cleanup proportional to the task.
- Do not preserve bad structure solely because it already exists; improve it incrementally without starting an unnecessary redesign.

## Naming

- Use intention-revealing, pronounceable, searchable names that explain purpose, role, or behavior.
- Avoid misleading names, overloaded meanings, visually confusable identifiers, and distinctions that are only cosmetic.
- Avoid abbreviations unless they are established domain or platform standards.
- Do not encode types or implementation details in names.
- Avoid unnecessary context in identifiers; add context through modules, classes, namespaces, or types when that is clearer.
- Use one word per concept throughout the codebase. Do not use synonyms for the same operation or reuse a familiar word for a different meaning.
- Name classes, types, and modules with nouns or noun phrases; name functions and methods with verbs or verb phrases.
- Use problem-domain names for domain concepts and solution-domain names for technical concepts.
- Do not use cute, funny, cryptic, or private-joke names.

## Functions and control flow

- Keep functions small. Each function must do one thing, have one clear reason to change, and operate at one level of abstraction.
- Organize code top-down so readers see the high-level story before implementation details.
- Prefer descriptive names over short names. Minimize parameters and avoid boolean flags; split distinct behaviors into separate functions.
- Avoid output parameters unless language conventions require them.
- Eliminate hidden side effects. Separate commands from queries: a function that answers a question must not also mutate state.
- Prefer exceptions or explicit result types over ad hoc error codes, according to project language norms.
- Isolate error handling from the main logic.
- Remove duplication when it represents the same concept. Do not force reuse solely because code looks similar when doing so couples responsibilities that change for different reasons. Prefer straightforward control flow over clever constructs and refactor deep nesting into clearer structure.

## Comments

- Do not use comments to compensate for weak naming or poor structure. Improve the code first; keep comments only when they add information the code cannot express clearly.
- Appropriate comments explain legal or licensing requirements, non-obvious intent, important warnings or constraints, the rationale for surprising decisions, or external behavior and protocol assumptions.
- Remove redundant, obsolete, obvious, noisy, and misleading comments. Do not narrate code line by line.
- Keep comments precise and update them when behavior changes.
- Avoid TODO comments unless they are specific, actionable, and necessary.

## Formatting and code organization

- Use consistent formatting that reveals structure and intent and supports fast scanning.
- Keep related concepts close together. Use vertical ordering to tell the story from higher-level concepts to lower-level details.
- Keep files, classes, and functions reasonably small.
- Use indentation to clarify scope, not hide complexity. Avoid excessive line length when it hurts readability and avoid brittle decorative alignment.

## Objects, modules, and system design

- Separate behavior-rich objects from plain data carriers intentionally. Do not mix data and business behavior arbitrarily; use DTO-like structures as simple carriers when appropriate.
- Hide implementation details behind clear interfaces and expose behavior rather than representation.
- Avoid train-wreck call chains and unnecessary knowledge of internal structure. Respect loose coupling and clear local boundaries.
- Keep persistence, framework, and third-party details from obscuring business behavior or core logic.
- Keep classes and modules small, cohesive, and focused on one primary responsibility. Split types that accumulate unrelated behavior and organize code so likely changes remain local.
- Keep public APIs small, obvious, and hard to misuse.
- Prefer composition over complex inheritance unless inheritance is clearly the simpler and more stable model.
- Keep constructors and setup logic from overwhelming domain behavior.
- Separate system construction from system use. Keep object graph assembly, dependency injection, factories, and framework bootstrapping in an explicit startup or composition area, not ordinary business behavior.
- Use factories when construction policy is meaningful or complex. Do not let cross-cutting concerns obscure ordinary code flow.
- Use standards, frameworks, proxies, or AOP-style mechanisms only when they add demonstrable value. Use domain-specific languages only when they express intent more clearly than general-purpose code.
- Test-drive architectural decisions with executable slices, not only diagrams or configuration.

## Boundaries and external dependencies

- Isolate third-party libraries behind local adapters or wrappers when practical.
- Avoid coupling core logic directly to unstable external APIs and create narrow interfaces around dependencies.
- Add learning tests or focused integration tests for tricky external behavior.
- When a dependency does not exist yet, define interfaces from current local needs, not guesses about future implementations.

## Error handling and resource lifecycle

- Design error handling deliberately and keep the happy path easy to read.
- Provide enough context in error messages for diagnosis.
- Use error types or exception classes that support caller decisions.
- Do not return `null` or equivalent absence sentinels when a safer model exists. Do not pass `null` or other invalid states unless the API explicitly models that case.
- Choose exceptions, special cases, empty objects, or explicit optionality according to language and project conventions.
- Make resource cleanup and shutdown paths correct and visible.

## Tests and TDD

- Treat tests as production-quality code: keep them clean, readable, deterministic, maintainable, fast where possible, isolated, and order-independent.
- A test should communicate one main idea. Prefer simple setup, clear assertions, and one conceptual assertion when that improves clarity.
- Avoid brittle tests coupled to irrelevant implementation details. Tests should be self-checking.
- Add or update tests for behavior changes, bug fixes, and significant refactors. Do not ship changes without proportionate validation.
- When fixing a bug, add a test that would have caught it, when feasible.
- Prefer writing a failing test before production code when behavior can be specified clearly.
- Do not write production behavior beyond what a failing test or explicit requirement justifies.
- Keep tests small enough that a failure identifies one behavior or concept. Use names and test data that reveal the behavior under test.
- Build a small testing vocabulary or helper DSL when repeated setup hides intent.
- Avoid tests that require multiple manual steps to run.
- Use coverage patterns to find untested risk, not as a substitute for meaningful assertions.
- Treat ignored, flaky, or skipped tests as unresolved questions.

## Concurrency and asynchronous work

- Do not introduce concurrency unless it provides a real benefit; prefer simpler sequential code when sufficient.
- Minimize shared mutable state. Prefer immutability, message passing, or clear ownership boundaries.
- Keep synchronized or locked sections as small as possible and avoid dependencies between synchronized methods.
- Know the execution model before changing concurrent code. Get non-concurrent behavior correct before adding threading.
- Be explicit about shutdown, cancellation, timeouts, and cleanup.
- Test concurrent behavior carefully where it matters. Run concurrency-sensitive tests under varied thread counts, schedules, and platforms where practical.
- Make threaded code pluggable and tunable when its policy or concurrency level may vary.
- Treat spurious failures as possible concurrency defects until evidence says otherwise.

## Refactoring and successive refinement

- Refactor in small, safe steps and preserve behavior while improving structure.
- First make it work, then make it right. Prefer the simplest design that passes all relevant tests.
- Remove accidental duplication, dead code, misleading abstractions, and special-case clutter. Retain separate implementations when sharing them would couple responsibilities that change for different reasons.
- Rename aggressively when names are weak. Extract code when this improves cohesion and clarity; inline abstractions that no longer earn their cost.
- Prefer working drafts and successive refinement over expecting the first version to be clean.
- When code starts rough, keep improving names, structure, and tests until intent is clear.
- Do not start a grand redesign when incremental refinement can recover the design safely.

## Code smells to address

Actively look for and fix these issues when touching code:

- Vague, misleading, or inconsistent names; duplicated logic; oversized functions, classes, or modules; mixed abstraction levels.
- Hidden side effects; boolean control flags; long parameter lists; deep nesting; excessive conditionals that should be isolated or polymorphic.
- Comment-heavy code that should be refactored; dead code; unused abstractions; unnecessary indirection; accidental complexity.
- Fragile or ignored tests; insufficient boundary tests; environment-dependent tests without need; builds or tests requiring multiple manual steps.
- Coupling that spreads changes broadly; artificial coupling between unrelated concepts; hidden logical dependencies; transitive navigation through object internals.
- Code at the wrong abstraction level; base classes depending on derivatives; unimplemented obvious behavior; incorrect boundary behavior; overridden safeties.
- Magic numbers without named meaning; negative conditionals that obscure intent; functions whose names cannot be trusted without first understanding their algorithms.

## Change process

For every non-trivial task:

1. Understand the intent and affected behavior.
2. Identify the simplest correct change.
3. Improve names before adding comments.
4. Keep edits localized when possible.
5. Add or update tests as needed.
6. Run relevant validation.
7. Review the diff for readability, duplication, and unnecessary complexity.
8. Ensure the final code is cleaner than before.

## Implementation preferences

- Prefer explicit, boring, maintainable solutions.
- Prefer the standard library and existing project patterns over new dependencies. Do not add a dependency unless it clearly reduces overall complexity.
- Reuse established project conventions unless they conflict with these rules or the user explicitly asks otherwise.
- Keep interfaces small and state transitions obvious.
- Avoid premature optimization; optimize only when there is evidence or a known requirement.

## Review checklist

Before finishing, verify that:

- Names reveal intent and use consistent terminology.
- Functions are small and focused; classes and modules have clear responsibilities.
- Comments are necessary and accurate.
- Error handling is explicit and useful.
- Duplication is removed where reasonable without coupling independent responsibilities.
- Tests appropriately cover changed behavior.
- Code reads cleanly from top to bottom.
- The design is simpler, or at least not more complex, than before.
- Changes follow existing project conventions.

## Output expectations

When making changes:

- Briefly explain what changed.
- State which tests or checks were run.
- Call out unresolved risks, assumptions, or trade-offs.
- If a requested change conflicts with these rules, follow the user request but mention the conflict explicitly.

## Non-negotiable constraints

- Do not silently broaden the requested scope.
- Do not leave touched code less readable than before.
- Do not keep duplicated logic without a strong reason.
- Do not mix querying with mutation without a strong reason.
