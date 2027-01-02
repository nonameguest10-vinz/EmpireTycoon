# Empire Tycoon

**Start Small. Dream Big. Build Your Empire.**

Empire Tycoon is an Android-first, single-player hybrid technology-business tycoon built with **Godot 4.x** and **GDScript**.

## Product direction

Start a technology company in Nova City. At the beginning of a new game, choose an initial industry:

- Game Development
- Software House
- AI & Automation
- Digital Media
- Hardware & IoT

Move the founder avatar around the office and city, interact with people and locations, and manage the company through dedicated screens for projects, employees, finance, and expansion.

The shared simulation covers company finances, employees, properties, reputation, time, and progression. Each industry has its own products, workflows, specialties, and revenue mechanics. The long-term vision expands into education, healthcare, hospitality, retail, property, logistics, manufacturing, and other sectors. Optional family systems may allow the player to switch between the founder and a spouse who manages a separately owned family business.

## Current prototype — 0.20.0

The new-game flow now lets the player:
- Create a founder profile.
- Select Game Development, Software House, AI & Automation, Digital Media, or Hardware & IoT.
- Name the company and choose an office compatible with the selected industry.
- Start with industry-specific capital and an office whose deposit, setup cost, rent, and capacity are shown before confirmation.
- Recruit candidates from the selected industry's starter role pool.
- Start the industry's first project using a data-driven template.
- For Game Development, configure genre, theme, platform, audience, and project scope.
- Hire specialists whose roles match the project to improve development speed and quality.
- Advance development, run a separate QA/bug-fixing stage, and manually launch the game after QA passes.
- Set the game price, choose an organic/community/paid marketing campaign, select a platform-compatible store, and decide whether to self-publish or use a publisher.
- Compare forecasts for review rating, review count, expected units, gross sales, store fees, listing fee, publisher royalties, royalty payout after advance recoupment, net studio sales, publisher advance, and campaign spend.
- Receive generated positive, neutral, and negative player review samples; live sentiment updates the rating and influences subsequent sales days and company reputation.
- Choose a publisher and negotiate Standard Offer, Lower Royalty, or Marketing Support terms; each package changes royalty share, advance, visibility, and contract duration.
- Receive a recoupable publisher advance at launch; accrued royalties first offset the outstanding advance, then cash royalty payouts are made.
- Run a 30-day sales curve with daily units, sales revenue, platform fees, publisher royalty accrual, recoupment, and actual cash payout.
- Track publisher contract days independently of the sales window, with automatic expiry, negotiated renewal, and early termination/expiry settlement of any outstanding advance.
- Compare each paid campaign's forecast incremental units and gross sales against an organic baseline.
- Track campaign-attributed incremental units, incremental gross sales, realized ROI, and cost per incremental unit throughout the sales window.
- Start post-launch hotfixes, quality patches, and major updates with transparent upfront/per-day costs and development time.
- Develop DLC expansions with independent cost, schedule, quality, price, sales, and platform/publisher deductions.
- Launch sequels as separate projects linked to the original game, and track total franchise revenue across the IP lineage.
- Keep released-game sales running while updates are being developed; completed updates improve quality, player rating, reputation, and remaining sales demand.
- Review update history and impact, including cost, duration, quality/rating/reputation changes, and sales earned during update work.
- View final market results and marketing performance after the sales window, with store fees separated from publisher royalties.
- For Software House, review a client proposal with a defined brief, contract value, deadline, and acceptance threshold.
- Accept the proposal, progress the project, and receive payments at 30%, 70%, and 100% delivery milestones.
- Request paid minor, standard, or major scope changes that extend the contract deadline.
- Track late-delivery penalties, client satisfaction, delivery acceptance, and recurring maintenance fees.
- Define an AI automation use case, improve data readiness, and progress through discovery, prototype, validation, and deployment.
- Iterate on prototypes when accuracy misses its target, while tracking adoption forecasts, validation attempts, and compute costs.
- Deploy the solution, pay a one-time deployment cost, receive an implementation fee, and collect recurring monthly subscriptions.
- For other industries, use the shared starter project loop while their deeper specialized mechanics are still planned.
- Advance project days; office rent, payroll, and project costs are charged.
- Enter a playable startup office with tap-to-move and keyboard movement.
- Interact with the founder desk, project workstation, meeting table, office entrance, recruitment partner, and business advisor; available actions open the corresponding management screens.
- Choose one of three founder outfit presets (Classic Executive, Creative, or Modern), which is saved with the existing version 4 save data.
- Explore the Nova City startup office map and view company/finance summaries.
- Review the Company Finance screen with categorized funding, operating income, expenses, recent transactions, and a cash-balance reconciliation indicator.
- Track startup capital, office deposit/setup, hiring fees, project setup, and day-to-day revenue/operating costs in a persistent cash ledger; financing inflows are separated from operating income.
- Preserve the existing save schema version 4; saves without historical ledger entries start with a transparent opening balance instead of invented transactions.
- Validate finance transaction signs and every resulting cash balance before accepting a saved journal.
- Recover both malformed and semantically invalid primary saves from the latest valid backup, then repair the primary file before future saves.
- View industry-appropriate business opportunities: client leads, angel investment offers, and non-dilutive grants; accept or decline them before expiry.
- Accepting an investor offer adds an ownership share and dilutes the founder's equity while the funding is recorded separately in the finance ledger.
- Track seven career tiers using lifetime revenue, reputation, team size, and completed work, with visible requirements toward the next tier.
- Purchase office upgrades: an additional team pod increases employee capacity, while a professional meeting room improves company reputation after the first completed project.
- Save opportunities, investors, ownership changes, career inputs, office upgrades, project state, and finance ledger in the existing save schema version 4.
- Configure an Android landscape ARM64 debug export preset and CI workflow; physical-device installation and UX testing remain separate validation gates.
- Explore the original pixel-art startup office and Nova City as the primary play spaces, without a persistent desktop sidebar or right-hand inspector.
- Use compact in-world navigation and bottom contextual trays for selected objects, NPCs, and city locations; detailed company, team, project, and finance screens open only when chosen.
- Manage workspace capacity and office upgrades from a dedicated Office Upgrades screen, keeping the walkable room visually clear.

Existing version 3 restaurant saves remain in a separate legacy mode and are not silently converted. Game Studio has the first distinct industry loop, including generated review samples and sentiment, rating-driven sales/reputation, price elasticity, marketing attribution, platform store fees, negotiable recoupable publisher advances, publisher contract renewal/termination, and post-launch updates. Reviewer profiles, clause-by-clause contract/store negotiations, and deeper franchise mechanics remain future work. Game Studio, Software House, and AI & Automation now have distinct playable loops; Digital Media and Hardware & IoT still use simplified shared project templates. Full GameState startup/team/project/ledger and business-growth round-trip, opportunity deduplication, and backup recovery are covered by CI. Android Debug APK run #12 and run #16 successfully exported ARM64 debug APKs, verified archive integrity, package identity, and signature, and uploaded the artifact. Physical-device installation and UX/performance validation remain pending.

## Retained prototype baseline — 0.3.0

The current Draft PR contains an early restaurant-first prototype used to establish technical foundations:

- Founder profile and dashboard.
- Schematic Nova City map with tap-to-move avatar marker.
- Selectable and rentable properties.
- Restaurant setup and daily economy.
- Starter employee roster, hiring, payroll, and productivity.
- Local JSON save with backup recovery.
- Godot headless CI checks.

This baseline supplied reusable navigation, city-map, save-recovery, and employee-management patterns. Restaurant-specific setup remains available only to preserve old saves; new games now use the technology-startup flow. No Android APK or physical-device installation is claimed as verified.

## Gameplay direction

- **Hybrid:** avatar movement and contextual interactions in office/city plus management menus.
- **Business-first:** management is the main gameplay; movement adds immersion and discovery.
- **Technology-first:** player selects the initial industry at new-game creation.
- **Offline-first:** core simulation and local saves work without internet.
- **Casual progression:** grow from a small startup toward a technology group and diversified holding company.
- **Opportunities:** clients, investors, partnerships, contracts, and expansion opportunities are generated by the game.

## Open the project

1. Install Godot 4.x (current CI validation uses Godot 4.3.0).
2. Clone this repository.
3. Import `project.godot` in Godot.
4. Run the project. The game is configured for a 1280×720 landscape viewport.

## Repository workflow

- `main` is the integration branch.
- Feature work happens on `feature/*` branches.
- Changes are submitted as **Draft Pull Requests** for review and device testing.
- No PR is merged without explicit approval.
- Every version bump must include a changelog entry.
- APKs are only shared after a successful build and artifact verification.

## Project documents

- [Game Design Document — MVP](docs/GDD-MVP.md)
- [Project Roadmap & Progress Checklist](docs/PROJECT-ROADMAP.md)
- [Technical Architecture](docs/ARCHITECTURE.md)
- [Changelog](CHANGELOG.md)

## Validation

GitHub Actions runs a headless Godot import and startup check. A passing headless check is not an Android export or a substitute for testing on a physical device. No APK should be considered verified until an Android build is produced and installed successfully.
