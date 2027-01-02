# Empire Tycoon — Project Roadmap & Progress Checklist

**Current implementation target:** MVP prototype  
**Current project version:** 0.18.0 (business growth, career progression, office upgrades, and Android debug export foundation)  
**Engine:** Godot 4.3.0  
**Platform priority:** Android, landscape, offline-first  
**Last progress review:** 2027-01-02

> Progress percentages are manual milestone estimates, not automated test coverage. A feature is marked complete only when the implementation exists; where automated validation is available, the test must pass. A passing headless CI run does not mean the feature has been verified on an Android device.

## Overall progress

| Scope | Current estimate | Meaning |
|---|---:|---|
| MVP prototype | **71%** | The playable office, finance/persistence foundation, client/investor/grant opportunity loop, seven career tiers, and basic office upgrades are implemented. Android debug export configuration and CI are in validation; physical-device installation, richer market/competitor simulation, and deeper industry modules remain. |
| Full long-term game vision | **28%** | The first industry now includes live market feedback, publisher financing/royalty recoupment, marketing attribution, and platform distribution economics; most additional sectors, portfolio, relationship, and family gameplay is not implemented. |

The MVP estimate weights the major playable pillars: startup creation, hybrid world, shared simulation, industry gameplay, and Android readiness. The full-vision estimate also includes portfolio expansion, acquisitions, family businesses, playable household characters, and long-term succession.

## Status legend

- [x] Implemented and validated in the current repository/CI.
- [~] Partially implemented or implemented only as a basic prototype.
- [ ] Not implemented yet.

## 1. Product direction and technical foundation — 100%

- [x] Define the Technology Startup starting direction.
- [x] Define five starting industries: Game Development, Software House, AI & Automation, Digital Media, and Hardware & IoT.
- [x] Define Hybrid gameplay: founder avatar plus management menus.
- [x] Define long-term cross-industry expansion and opportunity-driven entry.
- [x] Define family-business ownership and playable-household architecture as post-MVP.
- [x] Document the GDD and technical architecture.
- [x] Establish feature-branch and Draft-PR workflow.

## 2. New Game and startup foundation — 95%

- [x] Founder name and basic profile input.
- [x] Initial industry selection.
- [x] Company naming and industry-compatible startup office selection.
- [x] Starting capital, office deposit, setup cost, rent, and capacity.
- [x] Generic startup company record with explicit founder ownership and management appointment.
- [x] Industry-filtered candidate pools and basic recruitment.
- [x] Version 4 startup save schema.
- [x] Preserve version 3 restaurant saves in legacy mode, including after version 4 re-save.
- [x] Automated full GameState save/load round-trip test for startup, employees, a live project day, and finance-ledger state.
- [x] Backup recovery for malformed JSON and semantically invalid startup snapshots.
- [x] Unified finance ledger with categorized transactions, cash-balance reconciliation, and recent transaction reporting.
- [x] Validate transaction signs, chronological days, and per-entry balance continuity before accepting a saved ledger.
- [ ] New-game difficulty and optional starting-condition settings.

## 3. Hybrid office and city — 55%

- [x] Schematic Nova City map.
- [x] Tap-to-move avatar marker and basic property selection.
- [~] Startup office locations shown on the city map.
- [x] Compact playable office interior with readable navigation.
- [~] Contextual interactions for founder desk, project workstation, meeting table, and office entrance; office-upgrade actions remain outstanding.
- [~] NPC interactions for recruitment and basic business guidance; live client, investor, and generated-opportunity workflows remain outstanding.
- [~] Founder appearance presets and improved touch/keyboard movement; deeper face, hair, and clothing customization remains outstanding.
- [ ] Android touch layout and safe-area verification on physical devices.

## 4. Shared project and simulation engine — 78%

- [x] Data-driven starter project templates for all five starting industries.
- [x] Project creation and persistence in the company record.
- [x] Assign hired employees based on project roles.
- [x] Daily progress based on assigned team productivity and experience.
- [x] Charge project operating cost, office rent, and payroll while a project advances.
- [x] Calculate a basic quality score and completion revenue.
- [x] Add a dedicated Game Studio QA and launch transition.
- [x] Add project scope choices with development duration, setup cost, daily cost, and launch revenue trade-offs for Game Studio.
- [ ] Project milestones, budget allocation, and change requests.
- [ ] Dedicated QA/rework mechanics for non-game industries.
- [x] Game Studio launch pricing, marketing spend, publisher visibility/revenue share, and unit/revenue forecast.
- [x] Live player review sentiment, rolling rating, review samples, and review-driven reputation/sales effects.
- [x] Fixed publisher contract terms with upfront recoupable advances.
- [x] Separate royalty accrual, advance recoupment, outstanding balance, and actual publisher cash payout.
- [x] Forecast net sales reconciled against recoupable advance terms.
- [x] Platform-compatible store distribution with visibility multipliers, listing fees, and platform fee accounting.\n- [ ] Cross-industry market conditions and dynamic demand forecasting.
- [ ] Recurring revenue, post-launch support, and repeatable project contracts.
- [~] Live GameState round-trip and corrupted-primary backup recovery are CI-tested for a Software House project; broaden coverage across every industry-specific project lifecycle and legacy-save migration.

## 5. Industry-specific gameplay — 30%

### Game Development / Game Studio — first playable module

- [x] Game concept setup: genre, theme, platform, and target audience.
- [x] Scope selection: Small, Standard, or Ambitious, with cost/time/revenue trade-offs.
- [x] Game-specific development progression.
- [x] Role-aware studio staffing, including programmer, designer, artist, producer, sound, marketing, and QA candidates.
- [x] QA phase with bug count and bug-fixing progression.
- [x] Launch action and quality/reputation-based launch revenue.
- [x] Player rating estimate and review-volume forecast influence launch demand.
- [x] Launch sales curve and unit/price breakdown.
- [x] Marketing campaigns and publisher distribution/revenue-share choices.
- [x] Generated written review samples and positive/neutral/negative sentiment counts.
- [x] Review score and sentiment affect future sales demand and company reputation.
- [x] Fixed publisher contract terms, advances, and recoupment of royalty share.
- [ ] Reviewer identities/profiles, broader review feed, and sentiment trend analytics.
- [x] Three publisher contract negotiation packages with trade-offs across royalty share, advance, visibility, and contract duration.
- [x] Contract-day countdown independent of the sales window, automatic expiry, negotiated renewal without a duplicate advance, and early termination/expiry settlement of the outstanding advance.
- [ ] Clause-by-clause negotiation, contract renewal/termination, and detailed store/platform negotiations.
- [x] Campaign lift forecasts against an organic baseline, incremental sales attribution, realized marketing ROI, and cost per incremental unit.\n- [ ] Marketing optimization actions, budget reallocation, and multi-campaign experiments.
- [x] Post-launch hotfixes, quality/stability patches, and major updates with data-driven time and cost.
- [x] Continue sales while post-launch updates are in progress.
- [x] Apply quality, rating, reputation, and remaining-demand impact when updates complete.
- [x] Persist update history and report duration, cost, quality/rating/reputation changes, and sales during update work.
- [~] Data-driven DLC expansion options with independent cost, duration, quality, price, and demand.
- [~] DLC development and sales lifecycle with platform and active publisher deductions.
- [~] Franchise product history and aggregate revenue reporting.
- [~] Sequel creation linked to the original game with inherited concept and review-informed quality baseline.
- [~] Sequel state reset for independent development, QA, launch, sales, and publisher lifecycle.

### Software House — second module

- [x] Starter client-application project template and candidate roles.
- [x] Data-driven sample client lead and requirements brief.
- [x] Contract estimate, value, deadline, and acceptance criteria.
- [x] Scope changes with fees and deadline extensions, deadline penalties, and client satisfaction.
- [x] Milestone billing, delivery acceptance, and recurring maintenance contract.

### AI & Automation

- [~] Starter automation-project template and candidate roles.
- [x] Use-case discovery, data readiness, prototype iteration, and accuracy validation.
- [x] Accuracy and adoption scoring, compute costs, deployment, implementation fees, and recurring subscriptions.

### Digital Media

- [~] Starter content-channel template and candidate roles.
- [ ] Content calendar, publishing cadence, audience growth, and engagement.
- [ ] Advertising, sponsorship, licensing, and subscriptions.

### Hardware & IoT

- [~] Starter device-prototype template and candidate roles.
- [ ] Bill of materials, suppliers, inventory, manufacturing capacity, and defect rates.
- [ ] Unit sales, warranty, returns, and service revenue.

## 6. Business growth and multi-industry empire — 30%

- [x] Define long-term business-sector catalog (including education, healthcare, hospitality, retail, property, logistics, industrial/energy, professional services, and finance).
- [x] Define company ownership and management-appointment records.
- [~] Add clients, investors, contracts, and generated opportunities: client leads, minority equity offers, and grants are available; supplier/partner pipelines and repeatable contracts remain.
- [~] Add marketing, market trends, competitor companies, and career progression: seven milestone-based career tiers are implemented; dynamic markets and competitor simulation remain.
- [ ] Add new ventures in unrelated industries as separate owned companies.
- [ ] Add portfolio view across independent companies.
- [ ] Add holding company, subsidiaries, board roles, and delegated CEOs.
- [~] Add investment, acquisitions, partnerships, and joint ventures: seed equity investment is implemented; acquisitions, partnerships, and joint ventures remain.
- [ ] Add sector requirements such as licenses, qualified staff, and facilities.
- [~] Add office upgrades and additional team capacity: Team Pod and Meeting Room upgrades are implemented; larger property moves and multiple teams remain.

## 7. Family business and playable household — post-MVP, 0%

- [x] Define separation of marriage/family links from company ownership.
- [x] Define separate character, relationship, ownership, appointment, and family-business-link records in architecture.
- [ ] Implement relationship progression and business introductions.
- [ ] Implement spouse-owned family businesses.
- [ ] Implement explicit management appointments and authority.
- [ ] Implement switching between founder and spouse as playable characters.
- [ ] Continue operating non-active companies through appointed managers.
- [ ] Add optional succession, inheritance, separation, and family-conflict events.

## 8. Android validation and release readiness — 25%

- [x] Godot 4.3.0 headless import/startup in GitHub Actions.
- [x] Automated economy, startup-catalog, legacy-save detection, and project-simulation, office, growth, finance, and persistence checks.
- [x] Configure landscape Android export, ARM64 architecture, package identity, ETC2/ASTC texture import, Java 17/SDK paths, and matching Godot export templates in CI.
- [x] Build and verify ARM64 debug APKs through CI; archive integrity, package identity, signature, and artifact upload passed in runs #12 and #16.
- [ ] Verify the uploaded APK artifact and install it on a physical Android device.
- [ ] Test UI scaling, touch input, save/load, performance, and offline behavior on a physical Android device.
- [ ] Produce a release APK only after successful build, artifact verification, signing setup, and device testing.

## Current implementation milestone

**0.18 target — Business growth and Android debug export foundation**

1. Generate industry-appropriate client leads, minority investor offers, and grant opportunities with expiry and resolution states.
2. Start client projects from accepted leads while preserving explicit contract/proposal acceptance where the industry requires it.
3. Record investor funding and ownership dilution separately from operating revenue; grants remain non-dilutive.
4. Advance through seven career tiers using revenue, reputation, team size, and completed projects.
5. Purchase office upgrades that visibly affect team capacity or company reputation and record the cost in the finance ledger.
6. Configure landscape/ARM64 Android export with ETC2/ASTC texture import and automate debug APK creation and verification in CI.
7. Keep physical device installation, touch/safe-area validation, performance, and offline testing as explicit manual gates.

**0.17 target — Categorized finance ledger and persistence validation**

1. Record initial founder funding separately from operating revenue.
2. Categorize office deposit/setup, hiring, project setup, scope changes, marketing, distribution, rent, payroll, project operating costs, publisher financing, and franchise expenses.
3. Show current cash, operating income, expenses, financing inflows, category totals, and recent transactions in the Finance screen.
4. Reconcile the running cash balance against the persisted journal.
5. Preserve compatibility with existing version 4 saves by adding an opening balance when historical ledger entries do not exist; do not invent historical transactions.
6. Verify full startup, employee, live project, and ledger save/load round-trip plus recovery from malformed and semantically invalid primary saves using the latest valid backup.

**0.15 target — AI & Automation pipeline and recurring subscriptions**

1. Discover and define a practical business automation use case.
2. Improve data readiness and check it against a minimum quality threshold.
3. Build and iterate a prototype using team productivity and experience.
4. Validate model accuracy against a target, with limited rework cycles when the first validation is insufficient.
5. Deploy the solution and charge a one-time implementation fee.
6. Continue daily compute and support costs after deployment.
7. Bill a recurring subscription every 30 simulated days.
8. Validate pipeline transitions, accuracy threshold, compute cost, deployment revenue, and recurring billing.

Version 0.14 adds Software House client contracts and maintenance. Version 0.15 adds a distinct AI solution lifecycle, with accuracy and data readiness as first-class outcomes and subscription economics after deployment.

## Release and review gates

- Keep current MVP implementation on `feature/office-city-0.16.0` in PR #11, targeting `feature/mvp-foundation`, until user testing and approval.
- Keep PR #11 as Draft; never merge without explicit approval.
- Every version bump must include a changelog entry.
- A successful headless CI run is not an Android APK build.
- Share an APK only after the build succeeds and the exact artifact is verified.
- Review this checklist whenever a milestone is completed; distinguish implemented, CI-validated, and Android-device-verified features.
