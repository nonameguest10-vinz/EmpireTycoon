# Empire Tycoon — Project Roadmap & Progress Checklist

**Current implementation target:** MVP prototype  
**Current project version:** 0.13.0 (DLC, sequels, and franchise management)  
**Engine:** Godot 4.3.0  
**Platform priority:** Android, landscape, offline-first  
**Last progress review:** 2027-01-02

> Progress percentages are manual milestone estimates, not automated test coverage. A feature is marked complete only when the implementation exists; where automated validation is available, the test must pass. A passing headless CI run does not mean the feature has been verified on an Android device.

## Overall progress

| Scope | Current estimate | Meaning |
|---|---:|---|
| MVP prototype | **59%** | Startup creation, shared project simulation, and the Game Studio concept-to-sales loop now include live review sentiment, publisher advance accounting, campaign analytics, and store distribution fees, negotiated publisher contracts, and contract lifecycle management; office gameplay, deeper industry systems, and Android device validation remain. |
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

## 2. New Game and startup foundation — 80%

- [x] Founder name and basic profile input.
- [x] Initial industry selection.
- [x] Company naming and industry-compatible startup office selection.
- [x] Starting capital, office deposit, setup cost, rent, and capacity.
- [x] Generic startup company record with explicit founder ownership and management appointment.
- [x] Industry-filtered candidate pools and basic recruitment.
- [x] Version 4 startup save schema.
- [x] Preserve version 3 restaurant saves in legacy mode, including after version 4 re-save.
- [ ] Automated full save/load round-trip tests for startup, employee, and project state.
- [ ] Unified finance ledger with categorized transactions and richer reporting.
- [ ] New-game difficulty and optional starting-condition settings.

## 3. Hybrid office and city — 20%

- [x] Schematic Nova City map.
- [x] Tap-to-move avatar marker and basic property selection.
- [~] Startup office locations shown on the city map.
- [ ] Playable office interior with readable navigation.
- [ ] Contextual interactions for desk, computer, meeting room, and office upgrades.
- [ ] NPC interactions for recruitment, clients, investors, and opportunities.
- [ ] Founder appearance customization and improved character movement.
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
- [ ] Comprehensive project persistence and save-recovery tests.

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
- [x] Data-driven DLC expansion options with independent cost, duration, quality, price, and demand.
- [x] DLC development and sales lifecycle with platform and active publisher deductions.
- [x] Franchise product history and aggregate revenue reporting.
- [x] Sequel creation linked to the original game with inherited concept and review-informed quality baseline.
- [x] Sequel state reset for independent development, QA, launch, sales, and publisher lifecycle.

### Software House — second module

- [~] Starter client-application project template and candidate roles.
- [ ] Client leads and requirements brief.
- [ ] Project estimation, pricing, deadline, and acceptance criteria.
- [ ] Scope changes, late delivery, client satisfaction, and penalties.
- [ ] Delivery milestone and recurring maintenance contracts.

### AI & Automation

- [~] Starter automation-project template and candidate roles.
- [ ] Use-case discovery, data readiness, prototype, and validation.
- [ ] Accuracy, adoption, compute costs, deployment, and recurring subscriptions.

### Digital Media

- [~] Starter content-channel template and candidate roles.
- [ ] Content calendar, publishing cadence, audience growth, and engagement.
- [ ] Advertising, sponsorship, licensing, and subscriptions.

### Hardware & IoT

- [~] Starter device-prototype template and candidate roles.
- [ ] Bill of materials, suppliers, inventory, manufacturing capacity, and defect rates.
- [ ] Unit sales, warranty, returns, and service revenue.

## 6. Business growth and multi-industry empire — 5%

- [x] Define long-term business-sector catalog (including education, healthcare, hospitality, retail, property, logistics, industrial/energy, professional services, and finance).
- [x] Define company ownership and management-appointment records.
- [ ] Add clients, investors, contracts, and generated opportunities.
- [ ] Add marketing, market trends, competitor companies, and career progression.
- [ ] Add new ventures in unrelated industries.
- [ ] Add portfolio view across independent companies.
- [ ] Add holding company, subsidiaries, board roles, and delegated CEOs.
- [ ] Add investment, acquisitions, partnerships, and joint ventures.
- [ ] Add sector requirements such as licenses, qualified staff, and facilities.

## 7. Family business and playable household — post-MVP, 0%

- [x] Define separation of marriage/family links from company ownership.
- [x] Define separate character, relationship, ownership, appointment, and family-business-link records in architecture.
- [ ] Implement relationship progression and business introductions.
- [ ] Implement spouse-owned family businesses.
- [ ] Implement explicit management appointments and authority.
- [ ] Implement switching between founder and spouse as playable characters.
- [ ] Continue operating non-active companies through appointed managers.
- [ ] Add optional succession, inheritance, separation, and family-conflict events.

## 8. Android validation and release readiness — 10%

- [x] Godot 4.3.0 headless import/startup in GitHub Actions.
- [x] Automated economy, startup-catalog, legacy-save detection, and project-simulation checks.
- [ ] Configure and verify Android export templates/settings.
- [ ] Build a debug APK.
- [ ] Verify APK artifact exists and installs.
- [ ] Test on a physical Android device for UI scaling, touch input, save/load, performance, and offline behavior.
- [ ] Produce a release APK only after successful build and artifact verification.

## Current implementation milestone

**0.13 target — DLC, sequels, and franchise management**

1. Select a released Game Studio product in either its active sales period or completed-sales state.
2. Choose a Critical Bug Fix, Quality & Stability Patch, or Major Post-Launch Update.
3. Show the upfront cost, per-day cost, total prepaid cost, and duration before starting.
4. Progress update work alongside live sales; never pause or reset the existing sales curve.
5. On completion, apply quality, player-rating, and company-reputation improvements so remaining sales demand can respond.
6. Persist update history and report cost, duration, rating/quality/reputation changes, and sales earned during the update.
7. Validate invalid transitions, duplicate active updates, cost totals, uninterrupted sales, post-update impact, and sales-ended update progress.

The publisher contract lifecycle is implemented in 0.11. Version 0.12 adds post-launch hotfixes and updates with prepaid time/cost, uninterrupted sales, quality/rating/reputation recovery, and persisted impact reporting. The next Game Studio milestones are DLC, sequels, and franchise value. Then build Software House as a contrasting client-contract loop.

## Release and review gates

- Keep all implementation on `feature/mvp-foundation` until user testing and approval.
- Keep PR #1 as Draft; never merge without explicit approval.
- Every version bump must include a changelog entry.
- A successful headless CI run is not an Android APK build.
- Share an APK only after the build succeeds and the exact artifact is verified.
- Review this checklist whenever a milestone is completed; distinguish implemented, CI-validated, and Android-device-verified features.
