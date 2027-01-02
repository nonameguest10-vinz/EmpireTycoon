# Changelog

## Unreleased

## [0.20.0] - 2027-01-02

### Changed
- Rebuilt startup office and Nova City presentation as immersive world-first screens: the play space now fills the available canvas without a persistent desktop sidebar or right-hand inspector.
- Added compact in-world navigation and top status HUD, plus bottom contextual interaction trays for office objects and city locations.
- Moved office capacity and workspace upgrades into a dedicated management screen so they remain accessible without covering the walkable room.
- Preserved office interaction routes, city property selection, and the existing company/team/projects/finance management screens.
- Updated project version to 0.20.0.

### UX guardrails
- Keep the founder, furniture, employees, streets, and buildings as the primary visual focus while exploring.
- Keep routine management one tap away, but present detailed decisions only after the player opens the relevant screen.
- Use original pixel art and UI assets; do not copy proprietary Kairosoft sprites or artwork.


## [0.19.0] - 2027-01-02

### Added
- Replaced the flat vector office and schematic city presentation with original low-resolution pixel-art world rendering.
- Added a character-led startup office with pixel furniture, room details, founder sprite animation, visible team members, recruiter/advisor NPCs, and six preserved approach-and-interact hotspots.
- Added a pixel-art Nova City district with distinct property façades, parks, roads, moving traffic, pedestrians, and a controllable founder sprite.
- Added compact world navigation between the office, Nova City, company overview, team, projects, and finance.

### Changed
- Office and city exploration now hide the persistent management sidebar so the playable world receives the available screen space.
- Cached pixel-art scene textures and render the founder sprite separately to reduce per-frame image generation on Android.
- Updated the visual direction to an original Kairosoft-inspired pixel-art style while retaining Empire Tycoon's own characters, buildings, and art.

### Validation
- Android Debug APK run #35 passed ARM64 export, archive/package/signature verification, and artifact upload for head SHA `ec6320e2e4ba25555b7e228c225908830453bef4`: https://github.com/nonameguest10-vinz/EmpireTycoon/actions/runs/53274339415
- Verified artifact: `empire-tycoon-android-debug`, 24,163,958 bytes, expires 2027-01-16.
- Godot Validation run #414 is still running at the office visual-contract smoke-test step: https://github.com/nonameguest10-vinz/EmpireTycoon/actions/runs/53274339459
- Physical Android layout, touch, and performance checks remain manual gates.


### Fixed
- Fixed a duplicate local variable declaration in the Game Development simulation that prevented Godot from parsing the script.
- Reset sequel launch timestamp and project accounting, publisher-contract, launch/distribution, marketing, review, and daily-sales state so each sequel begins with clean lifecycle ledgers while retaining franchise lineage and game concept.


All notable project changes are documented here.

## [0.18.0] - 2027-01-02

### Added
- Industry-filtered business opportunities for client leads, minority angel investment, and non-dilutive development grants.
- Client-lead acceptance creates an industry-specific project while preserving explicit proposal acceptance for Software House.
- Investor acceptance records an investor ownership share, founder dilution, and financing inflow in the finance ledger; accepted offers are not duplicated after save/load.
- Seven career tiers with transparent revenue, reputation, team-size, and completed-project requirements.
- Data-driven office upgrades: Team Pod increases employee capacity and Professional Meeting Room improves company reputation.
- Growth smoke tests for client leads, ownership dilution, grants, career progression, office upgrades, finance reconciliation, and persistence.
- Android landscape/ARM64 debug export preset and CI workflow for SDK setup, matching Godot templates, APK archive/package/signature verification, and artifact upload.

### Changed
- Project version updated to 0.18.0.
- Enabled ETC2/ASTC texture import for Android export.
- Save schema remains version 4; opportunities, investors, and office-upgrade fields are additive and optional.

### Validation
- Godot Validation run #389 passed all 12 checks, including growth and Android export configuration.
- Android Debug APK run #12 exported and verified the APK and uploaded the debug artifact.
- Physical-device installation and UX/performance testing remain pending.

## [0.17.0] - 2027-01-02

### Added
- Persistent categorized finance ledger with stable transaction IDs, in-game day, source reference, signed cash delta, and resulting cash balance.
- Separate financing inflows from operating income; categorized office deposits/setup, hiring, project setup, scope changes, delivery/project/franchise income, marketing, distribution, project operating costs, office rent, payroll, publisher advances, franchise development, and contract settlements.
- Company Finance screen with cash position, operating income, expenses, financing inflows, category breakdown, recent transactions, and balance reconciliation.
- Explicit opening-balance entry for existing version 4 saves that predate the ledger; historical transactions are not fabricated.
- Isolated save/backup path support in SaveManager for safe persistence testing.
- Full GameState round-trip and corrupted-primary backup-recovery tests for startup, employees, a live Software House project, and finance ledger.
- Finance ledger and persistence smoke tests in GitHub Actions.
- Finance ledger validation for transaction signs, non-decreasing in-game days, and per-entry balance continuity.
- Persistence coverage for a live project simulation day, malformed JSON recovery, and semantically invalid primary-save recovery, including repair of the primary file after fallback.

### Fixed
- Calculate net cash movement from the journal's signed cash deltas rather than assuming transaction amounts are internally consistent.
- Reject semantically invalid startup snapshots before loading them, fall back to the latest valid backup, and restore the repaired snapshot to the primary file.

### Changed
- Project version updated to 0.17.0.
- Save data remains version 4 because finance-ledger fields are additive and optional; existing version 4 saves remain compatible.

## [0.16.0] - 2027-01-02

### Added
- Compact playable 2D startup office with responsive room layout and tap-to-move navigation.
- Keyboard movement, furniture-aware walking bounds, and contextual approach targets for office objects and people.
- Interactive founder desk, project workstation, meeting table, city exit, recruitment partner, and business advisor.
- Three founder outfit presets (Classic Executive, Creative, and Modern), selectable during new-game setup and persisted in version 4 saves.
- Dedicated office interaction smoke tests and CI validation.

### Changed
- Project version updated to 0.16.0.
- Startup navigation now includes a dedicated Office screen while preserving the existing Nova City map.

## [0.15.0] - 2027-01-02

### Added
- AI & Automation project pipeline covering use-case discovery, data readiness, prototyping, validation, and deployment.
- Data-readiness thresholds, accuracy targets, validation retries, adoption forecasts, and prototype iteration tracking.
- Daily compute-cost accounting and one-time deployment cost.
- Implementation-fee revenue on deployment and recurring monthly subscription billing with ongoing compute/support costs.
- AI pipeline UI for data quality, accuracy, adoption, validation attempts, compute spending, deployment, and subscription revenue.
- Dedicated smoke tests for the complete AI pipeline, deployment economics, and recurring subscription billing.

### Changed
- Project version updated to 0.15.0.
- Godot Validation runs the AI & Automation pipeline smoke test.

## [0.14.0] - 2027-01-02

### Added
- Software House client proposal and contract lifecycle with a sample client brief, contract value, deadline, acceptance threshold, and milestone billing.
- Explicit proposal acceptance before client project work begins.
- Minor, standard, and major scope-change requests with additional fees, quality impact, and deadline extensions.
- Daily client project progress, milestone payments, deadline penalties, delivery quality, and client satisfaction.
- Final delivery acceptance and recurring 30-day maintenance billing with daily support costs.
- Software House management UI for proposal review, contract progress, scope changes, delivery acceptance, and maintenance reporting.
- Dedicated smoke tests for proposal transitions, scope changes, milestone revenue, delivery acceptance, and recurring maintenance.

### Fixed
- Updated the shared project smoke test to validate Software House's proposal-pending state separately from generic projects.
- Explicitly typed Software House smoke-test simulation results and project readback values to satisfy Godot 4.3's strict warning handling.

### Changed
- Project version updated to 0.14.0.
- Godot Validation now runs the Software House contract smoke test and accepts pull requests targeting the foundation feature branch.


## [0.13.0] - 2027-01-02

### Added
- Data-driven DLC expansion options with independent development duration, upfront cost, quality bonus, pricing, and returning-player demand.
- DLC development and 14-day sales lifecycle, with platform fees and active publisher revenue share applied to net receipts.
- Franchise product records and aggregate franchise revenue reporting on the original game.
- Sequel creation linked to its parent game, inheriting the franchise concept and review-driven quality baseline while resetting sales, review, publisher, and post-launch lifecycle state.
- Game Studio franchise management UI for DLC progress, product sales, franchise revenue, and sequel creation.
- Smoke tests for invalid DLC/sequel transitions, duplicate active DLC prevention, DLC development/sales accounting, franchise totals, and sequel lineage/reset state.

### Changed
- Project version updated to 0.13.0.
- Existing version 4 saves remain compatible; franchise fields are optional project-level data.


## [0.12.0] - 2027-01-02

### Added
- Data-driven post-launch hotfixes, quality/stability patches, and major updates with time and prepaid costs.
- Released games continue earning sales while updates are being developed.
- Completed updates improve quality, player rating, and company reputation, influencing remaining sales demand.
- Persisted update progress and history with cost, duration, quality/rating/reputation changes, and sales earned during update work.
- Game Studio product reports show active update progress, cumulative spend, and completed update impact.
- Smoke tests cover invalid transitions, update progression, uninterrupted sales, quality/rating/reputation impact, and update history.

### Changed
- Project version updated to 0.12.0.
- Existing version 4 saves remain compatible; update fields are optional project-level data.

## [0.11.0] - 2027-01-01

### Added
- Publisher contract term countdown that advances independently of the initial 30-day sales window.
- Automatic contract expiry and royalty cessation when the agreed term ends.
- Publisher contract renewal using the existing negotiation packages, without issuing a duplicate upfront advance.
- Early termination or post-expiry closure by settling the full outstanding publisher advance buyout.
- Contract history records for signing, renewal, and termination.
- Game Studio UI for remaining term, renewal choices, termination settlement cost, and contract status.
- Smoke tests for contract countdown, automatic expiry, renewal terms, buyout accounting, and post-termination royalty cessation.

### Changed
- Launched products continue advancing in-game time while a publisher contract remains active, even after the initial sales window ends.
- Publisher royalties are accrued only while the publisher agreement is active.
- Project version updated to 0.11.0.


## [0.10.0] - 2027-01-01

### Added
- Three negotiable publisher contract packages: Standard Offer, Lower Royalty, and Marketing Support.
- Contract packages adjust publisher royalty share, upfront advance, visibility contribution, and contract duration.
- Launch forecasts display the selected negotiated package and calculate royalties/recoupment from its effective terms.
- Launched projects persist the selected package and negotiated publisher terms for reporting.
- Game Studio launch UI now includes a publisher contract negotiation selector.
- Smoke tests validate the trade-offs between lower-royalty and marketing-support offers.

### Changed
- Publisher contracts are no longer limited to the publisher's fixed default terms; players can choose a negotiation package before launch.
- Project version updated to 0.10.0.


## [0.9.0] - 2027-01-01

### Added
- Platform-compatible store distribution choices for PC, Mobile, and Console games.
- Direct distribution option with lower platform fees and lower store discoverability.
- PC, mobile, and console storefront options with distinct platform fee rates, listing fees, and visibility multipliers.
- Store compatibility validation based on the game's selected target platform.
- Launch forecasts showing selected store, estimated platform fees, listing fee, total launch cost, and expected studio net sales.
- Daily platform fee deductions before publisher royalties are calculated.
- Separate tracking of platform fees, publisher royalty accrual, advance recoupment, and publisher cash payouts.
- Game Studio sales and final-result UI reporting platform fees independently.
- Smoke tests for store/platform compatibility, listing fees, platform fee deductions, and net revenue reconciliation.

### Changed
- Publisher royalty share is calculated after the platform/store fee is deducted from gross sales.
- Store listing fees are charged at launch alongside the marketing campaign cost.
- Project version updated to 0.9.0.


## [0.8.0] - 2027-01-01

### Added
- Campaign lift forecasts that compare the selected paid campaign against an organic baseline at the same price and publisher terms.
- Forecast incremental units, incremental gross sales, estimated campaign ROI, and estimated cost per incremental unit.
- Per-day campaign performance history with attributed incremental units and incremental gross sales.
- Realized marketing ROI and cost per attributed incremental unit during and after the launch sales window.
- Game Studio UI reporting campaign lift forecasts and realized marketing performance.
- Smoke tests for organic-baseline comparisons, campaign incremental lift, daily campaign history, and realized ROI.

### Changed
- Campaign analytics distinguish total game sales from modeled incremental sales attributed to paid marketing.
- Project version updated to 0.8.0.


## [0.7.0] - 2027-01-01

### Added
- Live player review simulation with positive, neutral, and negative sentiment groups.
- Generated review snippets and category counts stored on each launched Game Studio project.
- Quality-driven live rating updates and review sentiment effects on future daily sales demand.
- Review-driven company reputation changes during the sales lifecycle.
- Publisher contract terms with fixed duration, upfront advance, and recoupable-advance rules.
- Publisher royalty accounting that separates royalties accrued, advance recouped, and cash actually paid to the publisher.
- Forecast calculations that account for advance recoupment and reconcile estimated studio net sales with publisher cash payout.
- UI summaries for recent player review samples, sentiment distribution, publisher advance balance, recouped royalties, and publisher cash payout.
- Smoke tests for high/low review sentiment, rating-driven sales, publisher advance terms, recoupment, and forecast cash reconciliation.

### Changed
- Publisher advances are credited to company cash at launch and tracked separately from sales revenue.
- Publisher royalty share first recoups an outstanding advance; publisher cash payouts begin only after the advance is fully recouped.
- Game Studio sales reports distinguish accrued publisher royalties from cash actually paid.
- Project version updated to 0.7.0.

## [0.6.0] - 2027-01-01

### Added
- Game launch price selection with configurable minimum/maximum price and price elasticity.
- Quality/reputation-based player review rating estimates and review-volume forecasts.
- Organic, community, digital, and major launch campaign choices with upfront marketing costs and demand multipliers.
- Self-publishing, indie publisher, and major publisher distribution choices with visibility multipliers and sales revenue shares.
- Launch forecast for expected units, gross sales, publisher share, studio net revenue, campaign cost, and remaining cash.
- Thirty-day decaying sales curve with daily unit sales, gross revenue, publisher share, net studio revenue, and final sales summary.
- Ongoing daily sales simulation integrated with company rent/payroll and cash flow.
- Market & sales simulation smoke-test coverage for price elasticity, campaigns, publisher terms, invalid launch configuration, and complete sales aggregation.

### Changed
- Game Studio projects continue through a sales window after launch rather than receiving a one-time launch payment.
- Project UI now shows launch strategy, reviews, daily sales performance, and final market results.
- Project version updated to 0.6.0.

## [0.5.0] - 2027-01-01

### Added
- Dedicated Game Studio concept setup for genre, theme, target platform, audience, and project scope.
- Small, Standard, and Ambitious project scope trade-offs across development duration, setup costs, operating costs, and revenue potential.
- Expanded Game Studio candidates for QA, production, sound design, and marketing.
- Separate Game Studio development and QA stages, including bug count, QA days, and specialist-driven bug fixing.
- Manual game launch action after QA passes.
- Launch revenue calculation based on project scope/concept, game quality, and company reputation.
- Project UI for concept selection, development progress, QA, and launch results.
- Game Development gameplay smoke test and CI workflow step.
- Project roadmap and progress checklist in `docs/PROJECT-ROADMAP.md`.

### Changed
- Game Development now uses a dedicated simulation module; other industries continue using the shared starter project loop.
- Updated prototype version to 0.5.0.

## [0.4.0] - 2027-01-01

### Added
- New Game flow for founder profile, five starting technology industries, company name, and compatible startup office selection.
- Data-driven industry setup with starting capital, eligible employee roles, office type, starter project template, and revenue streams.
- Three startup offices with deposit, setup cost, daily rent, and employee capacity.
- Generic startup company state with founder ownership and founder/CEO management appointment.
- Industry-specific starter employee candidates and role eligibility checks.
- Startup dashboard, employee hiring screen, and startup office view on Nova City.
- Save schema version 4 with selected industry, startup office, generic company record, and employee state.
- Legacy mode for version 3 restaurant saves, with an explicit persisted flag so a re-saved version 4 legacy game remains a restaurant save.
- Scrollable main content area for mobile screens.
- Godot CI now validates startup catalogs and project lifecycle logic across all five starting industries.
- Expanded startup smoke test for all five industries, office compatibility, candidate pools, sector catalog, company ownership, and legacy-save mode preservation.
- Five industry-specific starter project templates and a shared project lifecycle simulation.
- Project creation, matching-role employee assignment, daily progress, operating costs, team-based speed/quality, and completion revenue.
- Project management screen with template details, progress bar, project history, and day-advance action.
- Dedicated project simulation smoke test covering all five starting industries.

### Changed
- New games now start as a selectable technology startup instead of the restaurant-first flow.
- Project version updated to 0.4.0; every new-game choice is persisted in the local save.
- Restaurant setup remains only for legacy version 3 saves.
- GDD, architecture, and README reflect the implemented startup foundation and the remaining project-simulation work.

## [0.3.0] - 2027-01-01

### Added
- Starter employee candidate catalog with four distinct roles and stat profiles.
- Employee hiring flow with one-time hiring fee and business capacity limit.
- Daily salary/payroll costs for hired employees.
- Capped staff productivity multiplier that increases restaurant revenue.
- Employees management screen with roster and available candidates.
- Employee roster and remaining candidates persisted in save version 3.

### Changed
- Business dashboard now shows team size and daily payroll/productivity information.
- GitHub Actions validation now installs Godot directly on the runner instead of using a missing container image.

## [0.2.0] - 2027-01-01

### Added
- Schematic Nova City map with three selectable storefront locations.
- Tap-to-move avatar marker and city property interaction.
- Property details including district, deposit, daily rent, and demand index.
- One-property-at-a-time rental flow.
- Restaurant setup after renting a storefront.
- Location demand and daily rent in daily revenue/cost/profit calculations.
- Version 2 local save data with previous-save backup and recovery fallback.
- Basic migration for prototype 0.1.0 saves.
- Technical architecture document and GitHub Actions headless validation workflow.

### Changed
- Dashboard and navigation reorganized around Dashboard and Nova City.
- Restaurant setup is now tied to a rented property.
- Property and restaurant economy values are data-driven.

## [0.1.0] - 2027-01-01

### Added
- Initial Godot 4.x project scaffold.
- Main business dashboard and lightweight player profile.
- First restaurant setup action.
- Basic day-by-day revenue, operating cost, and profit simulation.
- Local JSON save/load foundation.
- MVP Game Design Document.
