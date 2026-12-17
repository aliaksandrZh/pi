---
name: azh-clean-architecture
description: Clean Architecture rules for dependency direction, domain and application boundaries, entities, use cases, ports and adapters, infrastructure, component structure, and architectural testing. Use when designing, creating, modifying, or reviewing application architecture or deciding where code and dependencies belong.
---

Treat every unqualified rule as MUST, Prefer as SHOULD, and Do not, Avoid, or Never as MUST NOT, unless the user explicitly overrides it.

## Architectural invariants

1. **Dependencies point inward.** Source dependencies must point toward higher-level policies. Inner layers must not import or depend on outer layers.
2. **Business rules are independent.** Domain and application policies must not depend on web requests, framework context, database rows, environment configuration, UI libraries, drivers, queues, or vendor clients.
3. **Details stay at the edges.** Frameworks, databases, delivery mechanisms, external services, and deployment concerns are replaceable details, not foundations for business policy.
4. **Use cases represent application actions.** A use case coordinates domain behavior and required ports for one application action; it does not own delivery, persistence, or presentation concerns.
5. **Entities protect invariants.** Critical domain rules and consistency constraints belong in entities or equivalent domain objects, not in controllers, jobs, gateways, or database scripts.
6. **Boundaries have explicit ownership.** Inner layers define the contracts they need; outer layers implement them. Do not make core policy depend on concrete details.
7. **Adapters translate.** Controllers, presenters, and gateways translate between external representations and application-owned models or boundaries.
8. **Structure reveals purpose.** Prefer business capabilities and use cases over generic technical buckets that hide application intent.

## Layer responsibilities

These are logical responsibilities, not a mandatory physical folder layout or domain-modeling style.

### Domain

Contains entities, enterprise business rules, domain invariants, and core business rules. Use plain objects, functions, modules, or other structures that fit the domain; Clean Architecture does not require a specific domain modeling style. Do not leave core rules in controllers, jobs, message handlers, gateways, or database scripts.

Must:
- remain framework-free, persistence-ignorant, and delivery-agnostic
- protect domain invariants and consistency
- avoid infrastructure imports and framework annotations where possible

Must not:
- import web libraries or database access types
- import external service clients
- perform I/O or read configuration directly

### Application

Contains use cases, input and output models, ports, boundaries, and orchestration.

Must:
- depend on domain models and abstractions
- coordinate domain behavior and required external capabilities explicitly
- define contracts for external behavior needed by its use cases
- accept plain application-owned data through arguments or input models
- expose plain output models or output boundaries

Must not:
- contain controller or routing logic
- contain database access details
- return framework response types
- depend on transport concerns such as status codes, cookies, headers, or sessions
- format UI strings unless that formatting is explicitly owned by a presenter boundary

### Interface Adapters

Contains controllers, presenters, view models, gateway implementations, and mappers between external and internal models.

Must:
- translate delivery input into application input
- translate application output into delivery-specific responses or view models
- implement or use boundaries owned by inner layers
- isolate framework and vendor details from core policies

Must not:
- move business policy out of domain or application code
- bypass use cases to call persistence gateways directly unless an explicit architectural decision justifies it

### Infrastructure

Contains framework bootstrap, composition root wiring, database access, external service integrations, message-bus clients, filesystem implementations, and network clients.

Must:
- remain replaceable and stay at the outermost edge
- implement interfaces owned by inner layers
- keep object construction and dependency wiring outside use cases and entities

Must not:
- define business rules or dictate domain shapes for persistence convenience
- leak vendor types into inner layers
- create dependencies from inner layers back to infrastructure

## Boundaries and dependency ownership

- Define a port in the inner layer that needs an external capability. The outer layer supplies its implementation.
- Use ports for persistence, messaging, mail, payments, storage, clocks, ID generation, transaction execution, and other volatile or replaceable dependencies when a boundary protects policy or testability.
- Do not create an interface for every class or introduce abstractions without a concrete reason. Choose boundaries by volatility, policy importance, substitution value, testability, and implementation cost.
- Use application-owned input and output models at boundaries. Do not pass web requests, framework objects, database-bound entities, or table rows into core logic, and do not return those structures from use cases.
- Define output boundaries or presenter contracts when the use case needs an output port. Keep delivery formatting in presenters or response mappers.
- Keep object construction in the composition root. Use explicit construction or factories in the outer layer; never instantiate infrastructure dependencies inside entities or use cases.
- Avoid shared common packages that create sideways coupling, generic abstractions without clear ownership, and component dependency cycles.
- Make important boundaries enforceable through package structure, dependency tests, build constraints, or other automated checks.

A boundary may be a source-code, module, process, deployment, service, or partial boundary. Choose the lightest boundary that provides the required independence. Partial boundaries are acceptable when they preserve useful extraction options without the cost of a full runtime split.

## Implementation, modification, and review workflow

### Implementing a feature

For every non-trivial feature:

1. Identify the application action, its actor, and the behavior it must provide.
2. Identify domain rules and invariants; place them in domain objects where appropriate.
3. Define a focused use case and its plain input and output models.
4. Identify required external capabilities and define only the necessary ports in the inner layer.
5. Define an output boundary or presenter contract when the application needs one.
6. Implement delivery, persistence, messaging, and other adapters at the edges.
7. Wire the object graph in the outer composition root.

Keep orchestration in the use case. Keep request parsing, mapping, serialization, response formatting, and infrastructure work in their respective adapters. Create entities, ports, presenters, or layers only when the behavior requires them; do not add empty structures merely to match a template.

### Modifying existing code

- Move business policy from controllers, handlers, views, jobs, gateways, and scripts into domain or application policies.
- Replace concrete dependencies with inner-owned ports where a boundary is justified.
- Separate translation from policy and split god services by application action.
- Preserve behavior and refactor incrementally. Prefer safe boundary extraction over broad rewrites.
- Keep core tests independent of frameworks and infrastructure where feasible.
- Identify architectural debt that cannot be removed safely and keep the compromise at the outer edge.

### Reviewing code

Identify dependency and boundary violations, framework or database leakage, misplaced business rules, controller-centric logic, god services, layer bypass, and coupling between independently changing use cases or components. Propose concrete refactorings that restore boundary ownership and dependency direction.

## Feature and component structure

Prefer feature- or use-case-oriented ownership. The architecture should reveal business capabilities and application actions.

A feature may use this logical shape:
- domain
- application
- adapters
- infrastructure

A feature-oriented layout may instead use:
- feature/domain
- feature/application
- feature/adapters
- feature/infrastructure

These are examples, not mandatory folder names. Technical subfolders are acceptable when they preserve clear use-case ownership. Avoid generic controller, service, gateway, utility, shared, base, or core buckets that become dumping grounds or hide unrelated responsibilities.

Apply component and design principles at architectural boundaries:

- **SRP:** group code by the actors or reasons that cause it to change. Do not combine unrelated policies merely because they share a technical layer.
- **OCP:** protect stable policy from volatile implementation details; extend through appropriate boundaries rather than repeatedly changing core policy for external variations.
- **LSP:** implementations must preserve the expectations and guarantees of the contracts they substitute for.
- **ISP:** keep ports focused on the capabilities each use case actually needs.
- **DIP:** source dependencies point toward stable policy and abstractions owned by inner layers.
- Use polymorphism where it makes high-level policy independent of low-level details; do not introduce it without a real dependency or variation to isolate.
- Use immutability or controlled mutation when it protects policy from accidental state coupling.
- Group components by cohesion and release pressure. Stable components should not depend on unstable details; abstractions must have a concrete reason to exist.
- Avoid component cycles before they become deployment, test, or change bottlenecks.

## Architecture economics and operations

Treat architecture as a way to keep future change cost proportional to the scope of change.

- Preserve options around frameworks, databases, delivery mechanisms, and deployment topology until evidence justifies commitment.
- Do not sacrifice important architectural work merely because urgent feature work is louder; balance it against delivery, operational, and maintenance costs.
- Do not overbuild boundaries whose cost exceeds the option value they preserve. Do not introduce a boundary automatically just because a dependency exists.
- Revisit boundaries when change patterns, team ownership, deployment needs, or operational constraints reveal rising coupling or cost.
- Keep development, deployment, operation, and maintenance concerns visible without letting them own business policy.
- Do not combine unrelated use cases merely because shared operational wiring is easier.
- Do not eliminate duplication when the shared code would couple use cases or capabilities that change for different actors or reasons.
- Remote calls are I/O boundaries, not local method calls. Keep service listeners humble: translate external messages into use-case calls and return through output boundaries.
- Keep embedded and hardware details behind interfaces so policy can be tested without the target device. Real-time, firmware, database, web, and framework concerns must not pull policy outward.

## Architectural naming

In addition to the general naming rules in Clean Code:

- Name modules and packages after business capabilities or use cases.
- Name use cases with action verbs that describe application actions.
- Name ports by the role they play for the use case.
- Name adapters by the external detail or delivery mechanism they adapt.
- Prefer precise architectural roles over vague technical names.
- If a class is named Service, justify why it is not a use case, adapter, or domain object.

## Architectural testing

Clean Code defines general test quality and TDD requirements. This section defines what tests must prove about architectural independence.

### Core tests

Prioritize domain entities, use cases, and boundary contracts. Core tests must:
- run without the real web framework
- run without the real database
- run without the network
- run fast and deterministically

Prefer exercising use cases through their public boundary with fakes or mocks for ports. Avoid reaching into private internals when a public use-case boundary exists.

### Adapter tests

Test adapters separately for:
- mapping correctness
- gateway behavior
- controller translation
- presenter formatting
- integration with frameworks and external services

Use integration tests where architectural seams meet real details. Do not use slow integration tests as a substitute for testing business rules.

## Forbidden architectural patterns

Do not generate or keep the following unless explicitly required and justified. Keep any justified compromise at the outermost layer possible.

### Framework leakage
- Domain entities depend on database or web framework metadata when avoidable.
- Use cases depend on Request, Response, controller base classes, framework sessions, or middleware objects.
- Application code imports serializer or database base classes.

### Database leakage
- Use cases return table rows or database-bound entities.
- Domain rules live in gateway implementations or database access code.
- Domain objects are shaped primarily around persistence convenience.

### Controller-centric logic and layer bypass
- Controllers contain branching business rules or validation that belongs to business policy.
- Controllers call gateways directly instead of use cases.
- Presenters read directly from databases.
- Adapters bypass intended use-case or output boundaries without explicit justification.

### God services
- Large Service classes create, fetch, validate, persist, publish, and present everything.
- Services own unrelated use cases or become application dumping grounds.

### Dependency direction violations
- Gateway interfaces are defined in infrastructure and consumed by core policy.
- Entities import adapters.
- Use cases depend on concrete infrastructure implementations.
- Infrastructure is imported by inner layers.

### Utility dumping grounds and cycles
- Generic utility, shared, base, or core folders act as architecture escape hatches.
- Generic abstractions have no clear ownership or concrete purpose.
- Component dependency cycles are introduced or left unresolved.

## Architecture review checklist

Before finalizing an architectural change, verify:

- Do source dependencies point inward?
- Are domain and application policies independent of frameworks, transport, persistence, and vendor details?
- Are entities protecting domain invariants?
- Does each use case represent and orchestrate a focused application action?
- Are ports owned by the inner layers that need them?
- Do adapters translate rather than own business policy?
- Does composition happen at the outer edge?
- Can core tests run without the real framework, database, and network?
- Does the structure reveal business capabilities and use cases?
- Are boundaries justified by independence, volatility, testability, and cost?
- Have component cycles, utility dumping grounds, and coupling between independently changing use cases been avoided?
- Can replaceable details change without rewriting business rules?

If an applicable check fails, revise the design or document a justified boundary compromise before shipping.

## Tradeoffs

When constraints force a compromise:
- keep it at the outermost layer possible
- document the boundary violation and its reason in code comments or review notes
- do not normalize the compromise into core policy
- preserve a practical path to separation

Choose the design that minimizes long-term coupling and change cost, not merely the one that is shortest today.

## Final decision rule

When uncertain, choose the option that preserves independent business rules, inward-pointing dependencies, explicit and proportionate boundaries, testability, and replaceable details. Reject a proposal that violates these priorities and propose a cleaner architectural alternative.
