# Empire Tycoon — Technical Architecture

## Product direction

Empire Tycoon is an Android-first hybrid technology-business tycoon. The founder avatar can move around the office and Nova City and interact with contextual objects/NPCs. Business decisions remain primarily in management screens. The first company is a technology startup selected by the player at new-game creation.

The architecture must support multiple industries without embedding industry rules in UI scripts or the core company state.

## Architecture principles

- **Shared core, modular industries:** finance, employees, properties, time, reputation, persistence, and progression are shared services. Product/project rules are industry modules.
- **Data-driven catalogs:** industries, roles, products, project templates, properties, costs, and opportunities are defined in data files.
- **Simulation separate from presentation:** simulation services accept explicit data and return results; they do not read UI nodes.
- **Hybrid UI:** world scenes handle movement and contextual interaction; management screens handle detailed operations.
- **Offline-first:** all core game state and simulation run locally.
- **Save compatibility:** schema changes are versioned, with explicit migration and backup recovery.

## Proposed module boundaries

### Core state and services

- `GameState`: authoritative runtime state and command coordinator. Holds founder, selected industry, company portfolio, cash/ledger, employees, projects, properties, day, reputation, and progression.
- `FinanceLedger`: append-only cash journal with stable transaction IDs, in-game day, category, transaction type, amount, signed cash delta, resulting balance, description, and optional reference ID. Financing inflows remain separate from operating income; validation enforces transaction-sign consistency, chronological days, and per-entry balance continuity before category summaries reconcile against current cash.
- `CompanyModel`: company identity, industry ID, status, reputation, valuation, cash references, and owned assets.
- `TimeSimulation`: advances day/week and dispatches scheduled simulation steps.
- `FinanceSimulation`: calculates revenue, operating costs, payroll, rent, project expenses, cash flow, and profit. Industry modules provide their own revenue/cost inputs.
- `EmployeeService`: recruitment, role eligibility, payroll, capacity, training, and promotions.
- `ProjectSimulation`: shared project creation, matching-role team assignment input, progress, daily operating cost, quality, completion, and outcome for starter projects. `SoftwareHouseSimulation`: proposal acceptance, client contract milestones, deadline penalties, paid scope changes, delivery acceptance, and recurring maintenance billing. `AIAndAutomationSimulation`: use-case discovery, data readiness, prototype iterations, accuracy validation, deployment economics, and recurring subscriptions.
- `GameDevelopmentSimulation`: Game Studio concept validation, scope trade-offs, development, QA/bug fixing, launch forecast, price elasticity, review generation/sentiment, review-driven sales weighting, publisher advance/royalty recoupment, daily sales allocation, contract countdown/expiry, negotiated renewal, advance-buyout termination, post-launch update scheduling/progression/impact, DLC product creation and sales, sequel lineage, and franchise revenue aggregation.
- `OpportunityService`: creates data-driven, industry-filtered client leads, equity-investment offers, and grants; tracks expiry/resolution and prevents accepted opportunities from regenerating on load. Repeatable offers require explicit template configuration.
- `CareerProgression`: derives the founder's current career tier and progress to the next tier from lifetime revenue, reputation, employee count, and completed projects.
- Office upgrades are data-driven and purchased through GameState; the team pod changes employee capacity and the meeting room adds company reputation. Both post categorized finance-ledger expenses.
- `PortfolioService`: tracks multiple companies, ownership shares, subsidiaries, appointed executives, and consolidated portfolio reporting.
- `FamilyService` (post-MVP): models relationships, family-business affiliations, family events, and explicit ownership/management agreements.
- `HouseholdCharacterService` (post-MVP): tracks playable household characters, active character, career roles, and character-specific permissions.
- `SaveManager`: versioned JSON persistence, backup, recovery, and migrations. Supports explicit primary/backup paths so persistence tests can run against isolated save files without touching a player's real save.

### Game Studio franchise lifecycle\n\n`GameFranchiseSimulation` owns serializable franchise product records. DLC records have their own development countdown, quality, price, demand, 14-day sales window, and net receipts. Sequel creation clones the original game concept and parent lineage but resets all independent project lifecycle data so the sequel must complete development, QA, and launch on its own. The parent project stores DLC products and franchise-level revenue aggregation. Active DLC products continue advancing after the original game sales window ends.\n\n### Software House client contract lifecycle\n\n`SoftwareHouseSimulation` initializes a data-driven client brief and proposal, then requires explicit acceptance before development. Contract revenue is paid in three progress-based milestones. Paid scope changes add fee, work duration, and deadline allowance. Deadline overruns accrue a transparent penalty and short extension. Delivery is accepted only when quality meets the client threshold; acceptance settles remaining contract value and activates a recurring 30-day maintenance cycle with daily support cost.\n\n### AI & Automation solution lifecycle\n\n`AIAndAutomationSimulation` models a serializable pipeline from use-case discovery through data readiness, prototype, validation, and deployment. Validation combines data readiness and solution quality into an accuracy score and adoption forecast, with bounded rework attempts when the target is missed. Deployment charges a one-time deployment cost and recognizes an implementation fee. Deployed solutions remain active for subscription billing, while daily compute and support costs continue to accrue.\n\n### Industry modules

Each industry module implements a narrow contract and owns its catalog and product-specific simulation. Suggested initial modules:

- `GameDevelopmentModule`: game concept, genre/theme/platform, team fit, development, QA, launch, sales curve, DLC/royalties.
- `SoftwareHouseModule`: client brief, proposal, estimate, development, QA, delivery, maintenance, project fees.
- `AIAndAutomationModule`: use case, prototype, validation, deployment, compute/operating cost, licensing/subscriptions.
- `DigitalMediaModule`: content planning, production, publishing, reach, engagement, advertising/subscriptions.
- `HardwareIoTModule`: design, prototype, component/BOM cost, testing, manufacturing, inventory, sales, warranty.

Industry modules must not directly manipulate scene nodes. They receive serializable inputs and return simulation results.

## Initial data foundation

The first data-only implementation slice defines:
- `data/industries/starting_industries.json`: five selectable starting technology industries with starting capital, office profile, eligible roles, starter project template, and revenue streams.
- `data/business_sectors/business_sectors.json`: technology plus future expansion families including education, healthcare, hospitality, retail, property, transport, industrial/energy, professional services, and finance/investment.
- `data/properties/startup_offices.json`: initial office choices with deposit, rent, setup cost, capacity, and office type.
- `data/projects/industry_project_templates.json`: one starter project template per starting industry.
- `data/employees/technology_candidates.json`: role-tagged candidate pools for the five starting industries, including dedicated Game Studio QA, production, marketing, and sound roles.
- `data/game_development/game_design_options.json`: genre, theme, platform, audience, and scope options for the Game Studio concept screen.
- `data/game_development/market_options.json`: pricing bounds/elasticity, sales-window settings, marketing campaigns, review sentiment thresholds/text samples, publisher visibility, base publisher terms, negotiable contract packages, recoupable advance amounts, and DLC expansion offers.
- `IndustryCatalog`: loads and validates starting industry definitions.
- `CompanyModel`: creates and validates a generic startup company record with explicit ownership and management appointment data.
- `ProjectSimulation`: calculates project progress, daily operating costs, team-driven speed/quality, and completion revenue.

The catalogs are loaded by the live `GameState`. The New Game UI creates a generic startup from the selected industry and compatible office, and employee candidates are filtered by the selected industry's role pool. The project template catalog is also loaded at runtime. The shared `ProjectSimulation` creates a project record, assigns hired specialists whose role IDs match the template, advances progress from productivity/experience, applies daily project cost, calculates quality, and pays completion revenue for the four non-game starter loops. Game Development is delegated to `GameDevelopmentSimulation`, which adds concept/scope data, a dedicated development stage, QA and bug fixing, launch forecasts, pricing elasticity, live positive/neutral/negative player reviews, review-driven sales weighting and reputation deltas, marketing costs, campaign lift forecasting and realized ROI attribution, platform-compatible store distribution, platform fee/listing cost accounting, and publisher contract terms. Store fees are deducted from gross sales before publisher royalty share is accrued. Publisher advances are credited to company cash at launch; the publisher's accrued royalty share first recoups the advance, and only the remaining royalty amount is paid out in cash. The simulation persists accrued royalties, recouped advance, unrecouped balance, and cash payouts separately. Sales are advanced through the shared project command path; `GameState` aggregates studio net sales, office rent, payroll, and project expenses into daily cash/profit. The project UI exposes launch decisions, recent review samples, contract balances, daily/final market results, and post-launch update controls/history. Post-launch updates are data-driven, prepaid, and progress in parallel with the released game's remaining sales days. Completion adjusts quality and rating, returns a reputation delta to shared company state, and records sales earned during update development. Three data-driven publisher negotiation packages adjust revenue share, advance, visibility, and term multipliers; the selected package and effective terms are persisted on the launched project. Clause-by-clause negotiation, contract renewal/termination, and detailed business-sector modules remain future work.

## Data model direction

Use stable string IDs rather than display labels.

- `industry_id`: e.g. `game_dev`, `software_house`, `ai_automation`, `digital_media`, `hardware_iot`.
- `company_id`: stable unique company identifier.
- `employee_id`, `property_id`, `project_id`, `opportunity_id`: stable identifiers.
- `project_type_id`: industry-specific template identifier.
- Employee roles and skills are tagged; industry catalogs determine role eligibility and recommended specialties.

A company should reference its industry by ID. Display name, descriptions, icons, starting budgets, available roles, project templates, and revenue model should come from industry data rather than hardcoded UI conditionals.

## Data flow

1. New-game UI collects founder identity and selected industry ID.
2. `GameState` validates the industry catalog entry and creates the founder and startup company.
3. Startup setup assigns starting cash, initial office/property, reputation, and available hiring candidates from the selected industry definition.
4. The player moves the avatar in the office/city scene and triggers contextual interactions.
5. Management UI sends commands to `GameState` (hire, rent, create project, assign staff, set budget, launch/deliver).
6. Shared services validate and execute commands.
7. The selected industry module calculates project-specific progress, quality, and revenue/outcome.
8. `FinanceSimulation` applies the resulting income and costs; `TimeSimulation` advances the calendar.
9. `GameState` emits state-change signals, saves, and the UI refreshes.

## Hybrid presentation boundaries

- `CityMap` owns schematic city rendering, property hit testing, and city movement presentation.
- `OfficeInterior` owns compact office rendering, tap-to-move/keyboard movement, walkable bounds, interactable hotspots, approach targets, and interaction-ready signals. It does not mutate company state.
- Main UI routes office interaction IDs to existing dashboard, project, employee, or city screens; business simulation remains in `GameState` and industry services.
- A player movement controller owns navigation behavior; it does not own company finances.
- Contextual interactables emit IDs/actions (e.g. `computer_terminal`, `meeting_room`, `property_001`).
- Main UI routes actions to `GameState` and opens relevant management screens.
- Routine management actions must remain possible from menus; avatar movement should add immersion and discovery, not become a repetitive prerequisite.

## Finance and simulation boundaries

Shared finance categories include:
- Revenue and other income.
- Payroll and hiring costs.
- Office rent, property, and utilities.
- Equipment and capital expenditure.
- Research/development and project expenses.
- Production, hosting, compute, component, inventory, or support costs.
- Marketing, taxes, financing (including publisher advances), and maintenance.

Industry modules provide industry-specific inputs; shared finance code handles ledger posting and totals. Avoid restaurant-only assumptions such as food inventory or customer table throughput in generic finance code.

## Save and migration strategy

The existing prototype uses versioned JSON with a previous-save backup and recovery fallback. The primary snapshot is checked for JSON readability and, when loaded into GameState, valid industry/office references and finance-ledger reconciliation. A malformed or semantically invalid primary snapshot falls back to the latest valid backup, which is also written back to repair the primary file before future saves.

The version 4 schema retains the legacy version 3 fields for compatibility and adds:
- Founder profile.
- Selected industry ID.
- Generic company record.
- Generic property/office reference.
- Employee roster and candidate IDs.
- Project/product records.
- Finance ledger and time state.
- Reputation and progression.

Migration policy:
- Never silently reinterpret restaurant-only data as a technology company.
- Preserve the original save backup before migration.
- If a legacy restaurant save is loaded, either migrate it as a clearly labeled legacy company with its old business type retained, or present a safe new-game/legacy-save choice.
- Unknown industry IDs or malformed project records must fail safely with a recoverable message.
- Test both successful migration and backup recovery.

## Testing strategy

- Unit/smoke tests for industry catalog validity and unique IDs.
- New-game tests for all five industry selections.
- Shared finance tests for payroll, rent, project expenses, revenue, and profit.
- Employee eligibility/capacity tests for industry-specific roles.
- Project lifecycle tests across all five starter templates: create, assign, advance, charge costs, calculate quality, and complete with revenue.
- Industry module tests proving distinct outputs and mechanics.
- Game Studio market tests for price elasticity, campaign cost, live review sentiment, rating-driven sales, publisher contract terms, advance recoupment, royalty cash payouts, daily sales decay, post-launch update costs/progression, uninterrupted sales, quality/rating/reputation impact, update history, and exact forecast/revenue aggregation.
- Save/load round-trip tests for selected industry, employees, projects, company, and finance ledger.
- Corrupted-primary recovery tests for malformed JSON and semantically invalid startup references, verifying the latest valid backup restores the full startup/team/project/ledger snapshot.
- Ledger invariant tests for signed cash deltas, monotonic in-game days, balance continuity, and reconciliation after every posted transaction.
- Business-growth tests for client leads, investor equity dilution, grants, office-upgrade effects, career thresholds, ledger reconciliation, and save/load opportunity deduplication.
- Android export configuration tests for landscape orientation, ARM64 architecture, package identity, and ETC2/ASTC texture-import requirements.
- Continue expanding migration/recovery coverage across legacy version 3 saves and all industry-specific project lifecycle states.
- Headless Godot import/startup in CI.
- Android export configuration, APK creation, artifact validation, and physical-device testing are separate gates; do not claim completion until each is verified.

## Incremental implementation order

1. Audit current restaurant-first prototype and identify reusable systems.
2. Define industry/company/project schemas and catalogs.
3. Add new-game industry selection and generic company creation.
4. Replace restaurant-first startup/property assumptions with a startup office.
5. Add shared project engine and finance integration.
6. Add Game Development module with concept, scope, QA, launch, and market/sales lifecycle.
7. Add Software House as a contrasting client-project module.
8. Add hybrid office interactions and improve avatar movement.
9. Add remaining industry modules, opportunities, competitors, and expansion.
10. Validate Android build and physical-device behavior.

## Current implementation status

The 0.18.0 growth milestone adds a data-driven opportunity board for client leads, minority equity investment, and grants; investor acceptance updates company ownership and financing records, while client leads create an industry-specific project that retains any existing proposal-acceptance workflow. Seven career tiers are calculated from measurable business milestones. Two office upgrades affect team capacity or reputation and are recorded as expenses. The Android project is configured for landscape/ETC2-ASTC/ARM64 debug export with a CI pipeline for archive, package identity, and signature validation; physical-device installation remains a separate gate. The 0.17.0 finance milestone adds a persistent categorized cash ledger and semantic save recovery. The 0.16.0 milestone adds the playable office interior. The save schema remains version 4 for additive compatibility.

## Cross-industry portfolio and family-business architecture

The starting industry identifies the first company only. The portfolio model must allow additional companies from unrelated sectors, such as education, healthcare, hospitality, retail, property, logistics, manufacturing, and energy. Each sector uses a business module/catalog that provides its own roles, operating inputs, facilities, revenue model, and simulation rules.

A portfolio contains company references and ownership records; a company remains an independent entity with its own cash, employees, obligations, executives, and reputation. A holding company may consolidate reporting and allocate capital, but must not collapse subsidiary books into one mutable cash balance. Acquisitions, investments, joint ventures, and family-business connections create explicit ownership/management relationships.

### Family businesses and playable household (post-MVP)

Model these concepts separately:
- `Character`: identity, skills, career history, relationships, and active location.
- `Relationship`: type, status, trust, family links, and event history.
- `CompanyOwnership`: shareholder/owner ID, company ID, share percentage, and effective dates.
- `ManagementAppointment`: character ID, company ID, role, authority scope, and appointment status.
- `FamilyBusinessLink`: family/group relationship to a business; it does not imply equity ownership.

`HouseholdCharacterService` manages the active playable character and validates whether the selected character can perform an action. Switching from founder to spouse changes the controlled avatar and management perspective only. It must not transfer assets, company cash, ownership shares, or decision rights. A spouse may manage a family-owned hospital while the founder manages a technology company, provided each has an explicit appointment or authority. Non-active companies continue operating through their managers/CEOs and scheduled simulation.

Marriage may unlock introductions, investment discussions, board opportunities, or family-company management paths. It must never grant automatic ownership. Inheritance, divorce, infidelity, and succession are event-driven and depend on ownership agreements and legal/business decisions modeled by the game.

## Non-goals for the current MVP

Do not implement detailed household needs, mandatory daily routines, full city crowds, advanced stock-market simulation, complex multiplayer, family relationship simulation, character switching, or full holding-company succession in the first MVP. Keep multi-company portfolio expansion as a planned progression system, and marriage/family/infidelity/succession as optional modular post-MVP systems.
