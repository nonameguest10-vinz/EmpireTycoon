# Empire Tycoon — Game Design Document

**Document version:** 0.6.0 (immersive world-first presentation)
**Current prototype version:** 0.20.0
**Platform:** Android first
**Engine:** Godot 4.x / GDScript
**Orientation:** Landscape
**Mode:** Single-player, offline-first
**Visual direction:** Original Kairosoft-inspired 2D pixel art
**Difficulty:** Casual
**Gameplay style:** World-first hybrid — walkable office/city worlds plus management UI

## 1. High concept

Build a business empire from a small technology startup in Nova City. At the beginning of a new game, the player chooses the startup's initial industry: Game Development, Software House, AI & Automation, Digital Media, or Hardware & IoT. Over time, the player can diversify into education, healthcare, hospitality, retail, property, logistics, manufacturing, energy, and other sectors through new ventures, investment, partnerships, acquisitions, and family-business connections. The endgame is a portfolio of companies—not a technology-only career.

**Business management remains the strategic core, but it must be experienced through a living 2D pixel-art world.** The player directly controls the founder in walkable offices and city districts, sees employees and pedestrians as characters in the world, enters buildings, and uses focused management panels for deeper decisions. Character movement is not merely a decorative menu transition; offices and public spaces are real play spaces.

The game takes high-level inspiration from business and game-development tycoon games, but uses original systems, content, UI, and visual assets.

## 2. Design pillars

1. **Technology-first start:** every new game begins as a technology startup; the player chooses the initial industry rather than being forced into a restaurant or a single fixed business.
2. **Living pixel world:** move the founder around a walkable office and city, see employees working and moving, approach people and objects, and enter accessible buildings.
3. **Hybrid gameplay:** use focused management screens for meaningful business decisions while the explorable world remains the primary visual experience.
4. **One shared business foundation:** finance, staff, projects, reputation, properties, time, and progression are reusable across industries.
5. **Distinct industry loops:** products, production workflows, customers, and revenue models differ by industry; industries must not be simple visual reskins.
6. **Mobile-friendly clarity:** readable dashboards, clear financial feedback, large touch targets, and low-friction controls.
7. **Long-term growth:** progress from a small startup to a multi-company technology group and eventually a diversified holding company.
8. **Offline ownership:** core simulation and local save/load work without an internet connection.

## 2.1 Visual and world presentation

- Use original 2D pixel-art characters, furniture, buildings, props, and environments. The visual target is the readable, colourful, compact character scale and lively office/city presentation associated with classic Kairosoft tycoon games, without copying their proprietary sprites or layouts.
- Use a three-quarter / elevated perspective for room and building art, strong silhouettes, warm floor tiles, readable furniture, small character sprites, and a coherent limited palette.
- Office and city screens are explorable spaces, not schematic diagrams. The founder moves by tap-to-walk and keyboard arrows; tappable objects and people become approach-and-interact hotspots.
- Employees and NPCs should be represented as visible characters in the world. Office population should grow with team size; ambient city pedestrians and traffic make districts feel inhabited.
- World exploration must occupy the primary canvas: hide the desktop sidebar and permanent right-hand inspector while in the office or city. Keep a compact status/navigation strip above the world and a contextual interaction tray at the bottom; show detailed management panels only after the player chooses them.
- Rendering must remain legible on landscape Android devices, use nearest-neighbour scaling for pixel art, and keep touch targets larger than the underlying art.

## 3. New-game flow and starting company

The opening flow should be short and understandable:

1. Create the founder profile (name and basic appearance).
2. Choose one starting industry.
3. Review a concise description of the industry, its early product loop, risk profile, and main revenue sources.
4. Name the startup.
5. Start with limited capital, a small rented office, basic equipment, low reputation, and a small initial team or the ability to recruit the first employees.

Starting capital and balancing values are placeholders until playtesting. Do not hardcode a single industry into the core state model.

### Starting industries

| Industry | Early product / service loop | Main revenue sources | Core specialties |
|---|---|---|---|
| Game Development | Plan, develop, test, market, and launch a game | Sales, royalties, DLC, publishing and contract work | Programmer, game designer, artist, sound designer, QA, producer |
| Software House | Find a client brief, estimate, build, test, deliver, and support software | Project fees, maintenance, licensing, SaaS subscriptions | Software developer, UI/UX designer, QA, analyst, project manager |
| AI & Automation | Identify a use case, prototype, train/configure, validate, deploy, and maintain a solution | Implementation fees, licenses, recurring subscriptions | AI/ML engineer, data specialist, automation developer, QA, consultant |
| Digital Media | Plan, produce, publish, grow an audience, and monetize content or a platform | Advertising, subscriptions, sponsorships, content licensing | Content creator, editor, designer, developer, marketing |
| Hardware & IoT | Design a prototype, source components, test, manufacture, and sell devices | Device sales, service, accessories, software and licensing | Hardware engineer, embedded developer, industrial designer, QA, operations |

The first MVP should make the selection meaningful, but it does not need to fully simulate every industry at launch. Build the shared startup loop first, then implement industry modules in controlled slices. At least two contrasting industry loops should be playable before calling the industry choice fully validated.

## 4. Player and character

The player creates a lightweight avatar with a name, gender, face, hair, skin tone, clothing, and accessories. Visual customization can expand over time.

Business skills are the character's main progression layer:

- **Leadership:** employee productivity and team cohesion.
- **Finance:** cost control and financial efficiency.
- **Marketing:** demand, audience growth, and sales.
- **Negotiation:** contract, partnership, investment, and acquisition terms.
- **Management:** project delivery and overall company performance.
- **Networking:** quality and frequency of business opportunities.

Skills improve through business activity, milestones, projects, and events. There are no mandatory hunger, thirst, sleep, gym, hobby, or daily-routine meters.

## 5. World and hybrid gameplay

The long-term world is Nova City, with these planned districts:

- Residential Edge
- Commercial District
- Downtown / Financial District
- Entertainment District
- Industrial Zone
- Technology Park

The city is a navigable space that supports business play rather than a separate life simulator. The player can move around the office and city, inspect properties, visit owned companies, interact with NPCs, meet clients and investors, and encounter opportunities.

### Hybrid interaction model

- **Character mode:** tap-to-move, touch-to-interact, and simple navigation around the office/city.
- **Management mode:** dashboards and focused screens for company, projects, staff, finance, products, and progression.
- **Context actions:** interacting with a person, desk, meeting room, office upgrade, or property opens the relevant management or dialogue screen.
- **Mobile-first:** avoid precision platforming, tiny controls, or requiring constant manual movement to perform routine management.

The office is the initial safe hub. The current playable slice includes an original pixel-art office interior and a Nova City district; future expansion adds more enterable buildings, richer NPC schedules, and additional districts.

## 6. Property and office system

Property is a strategic business decision, not only a visual location.

Each property defines its deposit or purchase price, rent, district, demand/accessibility modifiers, setup cost, capacity, upgrade options, and map position. Early properties should include small startup offices and flexible commercial units rather than restaurant-specific storefronts.

The first slice limits the player to one rented office and one active company. Multi-office ownership, branches, and property acquisition are later milestones.

Property effects should be industry-neutral where possible. Examples include:
- Office capacity affects the number of employees.
- District/accessibility can influence hiring, client access, networking, or demand depending on industry.
- Equipment and room upgrades unlock project capacity or improve productivity.

## 7. Business and product systems

### Shared company foundation

All industries use a common company model:
- Company identity, industry, reputation, valuation, and status.
- Cash, revenue, operating costs, payroll, rent, and profit.
- Employees, roles, skills, salary, loyalty, and capacity.
- Projects/products, progress, quality, deadlines, and outcomes.
- Marketing, customer/audience demand, and market trends.
- Contracts, opportunities, partners, and investors.
- Office/property ownership and upgrades.

### Industry-specific gameplay modules

| Industry | Main loop | Distinctive mechanics |
|---|---|---|
| Game Development | Concept → team assignment → development → QA/bug fixing → launch → sales | Genre, theme, platform, audience, scope, quality, review estimate, launch price, marketing, publisher visibility/revenue share, a 30-day sales curve, post-launch updates, DLC expansions, sequel projects, and franchise revenue tracking |
| Software House | Lead → proposal → estimate → development → QA → delivery → support | Client requirements, scope, deadline, project fee, change requests, client satisfaction |
| AI & Automation | Use case → prototype → validation → deployment → recurring support | Data readiness, model/solution quality, compute/operating cost, accuracy, adoption, subscription |
| Digital Media | Plan → produce → publish → audience growth → monetize | Content category, consistency, reach, engagement, advertiser fit, subscription |
| Hardware & IoT | Design → prototype → test → production → distribution → support | BOM/component cost, manufacturing capacity, defects, inventory, warranty and unit margin |

### Product/project outcome

Outcomes should be driven by understandable factors:
- Team specialty and skill fit.
- Budget and time allocated.
- Scope and complexity.
- Product quality and testing.
- Marketing and reputation.
- Market demand, trends, competition, and timing.

Avoid opaque random outcomes. Show players a forecast or risk indicator before committing to a major project.

## 8. Employees

Employees have a role, specialty, experience, productivity, loyalty, salary, and skill profile. Hiring should be driven by company needs and project requirements.

Shared career levels: Staff, Specialist, Supervisor, Manager, Director, and CEO.

Initial technology specialties include:
- Programmer / Software Developer
- Game Designer
- 2D / 3D Artist
- Sound Designer / Composer
- QA Tester
- UI/UX Designer
- AI / Data Specialist
- Hardware / Embedded Engineer
- Producer / Project Manager
- Marketing / Publisher / Sales

Not every role is available to every industry. The industry catalog determines relevant roles. Recruitment, payroll, and capacity are shared systems; training, promotion, salary adjustment, dismissal, resignation, and performance reviews can be introduced incrementally.

## 9. Business opportunities, clients, and investors

The game—not the player—generates opportunities based on reputation, wealth, industry, skills, relationships, city development, and progression.

Potential sources include clients, investors, entrepreneurs, consultants, partners, universities, suppliers, family-owned groups, and competitors. Opportunities can introduce businesses outside the founder's original technology industry. The player can accept or reject opportunities in the first iteration; negotiation, equity terms, joint ventures, and partnership structures are later extensions.

### Long-term business sectors

The business catalog is designed to grow beyond technology. Examples include:

| Sector | Example businesses | Distinctive management focus |
|---|---|---|
| Education | School, university, vocational college, training center | Admissions, tuition, educators, curriculum, facilities, accreditation and reputation |
| Healthcare | Clinic, hospital, laboratory, pharmacy network | Medical staff, capacity, equipment, service quality, compliance, patient trust and operating costs |
| Hospitality & Lifestyle | Restaurant, cafe, bakery, hotel, resort, gym, salon | Menu/service mix, occupancy, inventory, staffing, customer satisfaction and location |
| Retail & Commerce | Supermarket, fashion, electronics, e-commerce | Procurement, stock, pricing, logistics, sales channels and margins |
| Property & Infrastructure | Property developer, rental portfolio, mall, construction | Land, projects, financing, occupancy, contractors and asset value |
| Transport & Logistics | Courier, warehouse, taxi, airline, fleet services | Fleet, routes, utilization, maintenance, fuel and delivery performance |
| Industrial & Energy | Manufacturing, technology hardware, energy services | Production capacity, raw materials, quality, supply chain and capital expenditure |

These are long-term catalog families, not a promise that every business is playable in the first release. Each family should get its own focused loop while reusing finance, staff, property, reputation, time, and portfolio systems. The game should prefer opportunity-driven access over rigid level gates: capital, reputation, relevant expertise, licenses/requirements, and available partners determine whether an opportunity is viable.

Opportunities should match the player's industry and current company capability. Cross-industry opportunities can become a path to expansion.

## 10. Career progression and economy

Career tiers:

1. Beginner
2. Small Entrepreneur
3. Established Owner
4. Business Executive
5. Business Tycoon
6. Industrial Magnate
7. Conglomerate Owner

Unlocks consider revenue, reputation, valuation, employees, products, contracts, branches, and achievements.

Core financial categories include payroll, office rent, equipment, research/development, production or hosting costs, marketing, taxes, support, and financing. Revenue differs by industry but flows into the shared company ledger.

Competitor companies can launch products, win clients, change prices, attract employees, expand, and struggle financially. Their behavior should remain understandable and forgiving at casual difficulty.

## 11. UI and visual direction

Exploration is the primary navigation layer: players move between the office and Nova City directly. Compact in-world controls open Company, Team, Projects, and Finance; full management screens provide deeper decisions, opportunities, career progression, and profile settings.

The UI should maintain a clear distinction between:
- **World view:** avatar, office, city, NPCs, and interactive objects.
- **Management view:** information-dense but readable screens with summaries, drill-down details, and clear actions.

Use consistent Rupiah formatting, large touch targets, short labels, contextual help, and confirmation for costly irreversible actions. The current prototype includes original low-resolution pixel-art office and city scenes, a controllable founder sprite, visible employees, ambient pedestrians, traffic, and contextual interaction trays. Further art polish, deeper NPC behaviour, additional interiors, and physical-device layout tuning remain iterative work.

## 12. MVP scope and acceptance

### MVP target

- New-game flow with founder profile and initial industry selection.
- One playable avatar and basic appearance setup.
- Hybrid controls: tap-to-move in a compact office/city and management menus.
- One startup office with rent, capacity, and basic upgrades.
- Shared company state, finance ledger, staff roster, and daily/weekly time simulation.
- Basic project/product workflow with progress, cost, quality, and outcome.
- Industry-specific catalog data and at least two playable, meaningfully different industry loops.
- Recruitment and payroll with industry-relevant employee roles.
- Basic marketing, reputation, demand, and opportunities.
- Reliable local save/load and offline play.
- Android-friendly landscape UI and touch controls.

### Acceptance checks

- Player can create a founder profile and select one of the available starting industries.
- The selected industry persists after save/load and controls the initial catalog and available roles.
- Player can enter the office, move the avatar, and interact with at least one object/NPC.
- Player can open management screens and manage the company without needing to move the avatar for every routine action.
- Player can rent/start with an office, recruit employees, and see payroll affect finances.
- Player can create and complete an industry-appropriate product/project.
- Project outcomes visibly respond to team fit, scope, budget/time, quality, and marketing.
- Revenue, costs, and profit are understandable and update through time simulation.
- At least two industry loops have distinct mechanics rather than only different labels.
- Progress survives normal app close/reopen; corrupt primary save attempts backup recovery.
- Core game loop works offline and is usable in landscape on Android.

## 13. Current prototype implementation (0.18.0)

The 0.20.0 presentation milestone removes the persistent desktop sidebar and right-hand inspector from office/city exploration. The walkable world fills the available play canvas; compact status and navigation remain above it, while selected-object details and actions appear in a contextual tray at the bottom. Office upgrades remain available from a dedicated management screen so this presentation change does not remove existing functionality. The 0.18.0 growth milestone adds a persistent business-opportunity board. Current offers include industry-filtered client leads, a minority angel-investor offer that exchanges funding for an ownership share, and non-dilutive grant opportunities unlocked by reputation and completed work. Accepting a client lead creates an industry-specific starter project and preserves existing manual proposal acceptance for Software House. Investor acceptance adds a shareholder record, reduces the founder's percentage, and posts the cash inflow to the finance ledger; accepting a grant records financing without equity dilution. Accepted offers are not regenerated on save/load. Seven career tiers use lifetime revenue, company reputation, team size, and completed projects, with visible requirements toward the next tier. Two data-driven office upgrades add team capacity or company reputation, and their purchase costs are posted to the finance ledger.

Android setup includes a landscape ARM64 debug export preset, Java 17 and Android SDK setup in CI, matching Godot 4.3 export templates, and the required ETC2/ASTC texture-import setting. CI exports a debug APK and verifies its archive, package identity, and signature before uploading an artifact. Physical-device installation and UX testing remain separate release gates.

The 0.17.0 finance milestone adds a persistent categorized cash ledger and a Company Finance screen. It records initial founder funding, office deposit/setup, hiring, project setup and scope changes, delivery/project/franchise income, marketing and distribution costs, project operating costs, office rent, payroll, publisher advances, franchise development, and contract settlements. Entries retain in-game day, transaction ID, reference, signed cash movement, and resulting balance. Financing is shown separately from operating income. Existing version 4 saves without ledger history receive an opening-balance entry; historical transactions are not fabricated. Finance-ledger validation checks transaction sign, chronological day, per-entry balance continuity, and current-cash reconciliation. Full GameState round-trip tests cover startup, founder appearance, employees, available candidates, a live Software House project day, and ledger persistence. Backup recovery is verified for both malformed JSON and semantically invalid startup references, and successful fallback repairs the primary save file. The save schema remains version 4 because the additional ledger fields are optional and backward-compatible.

The 0.16.0 office milestone adds a compact, playable startup interior with tap-to-move and keyboard movement, interactive desk/workstation/meeting/entrance hotspots, recruitment and business-advisor NPC interactions, and three persistent founder outfit presets. These interactions route into the existing company, project, employee, and city management screens; deeper client/investor opportunity simulation remains future work.

The 0.14.0 Software House module adds a client proposal and brief, explicit contract acceptance, contract value/deadline/acceptance criteria, milestone billing, paid scope changes, deadline penalties, delivery acceptance, and recurring maintenance with daily support costs.

The 0.15.0 AI & Automation module adds use-case discovery, data-readiness scoring, prototype iterations, accuracy validation with bounded rework, adoption forecasting, deployment cost, implementation-fee revenue, and recurring subscription billing with daily compute/support costs.

The 0.10.0 slice extends the Game Studio market loop with live player reviews, sentiment-driven sales, recoupable publisher advances, platform store economics, campaign attribution, and negotiable publisher contract packages. Game Studio, Software House, and AI & Automation now have distinct playable loops; Digital Media and Hardware & IoT still use shared starter project templates.

Implemented in 0.6.0:
- All 0.4.0 New Game, startup company, office, candidate recruitment, and version 4 save features.
- Five industry-specific starter project templates and shared project simulation.
- Game Studio concept setup: genre, theme, target platform, target audience, and project scope.
- Small, Standard, and Ambitious scope trade-offs affecting setup cost, duration, ongoing project costs, and launch revenue potential.
- Game Studio-specific development stage with team-influenced progress and quality.
- Dedicated QA phase with remaining QA days and open bug count.
- QA specialists reduce more bugs per QA day and contribute to quality.
- Manual launch decision after QA passes.
- Configurable launch price with a price-elasticity effect on forecast unit sales.
- Player review score and estimated review count based on game quality and company reputation.
- Organic/community/paid marketing campaign choices with upfront campaign costs and different demand/review-volume multipliers.
- Self-publishing, indie publisher, and major publisher options with different visibility multipliers, revenue shares, and upfront recoupable advances.
- Negotiable Standard Offer, Lower Royalty, and Marketing Support packages that adjust publisher royalty share, advance, visibility contribution, and contract duration.
- Publisher advance credited to company cash at launch; accrued publisher royalties recoup the outstanding advance before any cash royalty payout is made.
- Selected contract package and effective negotiated terms are stored on the launched game and shown in its contract summary.
- Separate tracking for publisher royalty accrual, advance recoupment, outstanding advance, and cash actually paid to the publisher.
- Forecast preview for player rating, estimated units, gross revenue, publisher royalty accrual, royalty cash payout after advance recoupment, studio net sales, publisher advance, campaign cost, and remaining cash.
- A 30-day decaying sales curve with daily units sold, gross sales, publisher share, and studio net revenue.
- Continued daily company simulation during the sales window, including office rent and payroll costs.
- Project UI for concept setup, development, QA, launch strategy, live review samples/sentiment, publisher contract/advance balances, sales progress, and final market results.
- Automated Game Development smoke tests for concept validation, scope trade-offs, development, QA, pricing, campaign/publisher comparisons, live positive/negative review sentiment, review-driven daily sales, recoupable advances, forecast reconciliation, and the complete sales curve.

Retained from the 0.3.0 baseline:
- Godot landscape project scaffold and dashboard/navigation patterns.
- Tap-to-move avatar marker and schematic Nova City map interaction.
- Local JSON save with backup recovery.
- Restaurant economy and hospitality data for legacy-save compatibility only.

Validated in CI:
- Godot 4.3.0 project import and headless startup.
- Existing economy/data smoke test.
- Startup foundation smoke test, including version 3 legacy-save detection and version 4 legacy-mode persistence.
- Shared project simulation smoke test for all five starting industries, including the Game Studio release-to-sales route.
- AI & Automation pipeline smoke test for data readiness, prototype iteration, accuracy validation, deployment, compute costs, implementation revenue, and recurring subscriptions.
- Finance ledger smoke test for categorized totals, financing versus operating income, transaction sign, chronological days, per-entry balance continuity, cash reconciliation, recent-entry ordering, filtering, and opening balances.
- Full save/load smoke test for startup, team, live project progress, finance ledger, malformed/semantic corrupted-primary backup recovery and primary-file repair.
- Business growth smoke test for industry-filtered client leads, investor funding and founder dilution, grants, office upgrade effects, seven career tiers, finance reconciliation, offer deduplication, and growth-state persistence.
- Android export configuration smoke test for landscape orientation, ARM64 architecture, package identity, and ETC2/ASTC texture-import requirements.
- Game Development gameplay smoke test for concept validation, scope trade-offs, development, QA/bug fixing, launch review estimate, live review snippets/sentiment, rating-driven daily sales, price elasticity, marketing spend, publisher contract/advance terms, royalty recoupment, forecast reconciliation, daily sales, and final units/revenue.

Not yet implemented or verified:
- Reviewer identities/profiles, a larger varied review feed, sentiment trend analytics, and more detailed reputation effects.
- Contract renewal/termination, individual clause-by-clause negotiation, deeper store/platform negotiations, and marketing optimization actions.
- Reviewer identities, deeper franchise operations, and cross-title franchise marketing.
- Game Studio, Software House, and AI & Automation are implemented as distinct playable modules; Digital Media and Hardware & IoT still need their deeper specialized mechanics.
- Larger property moves, richer NPC dialogue, repeatable supplier/partnership opportunities, separate new-company ventures, and multi-company portfolio operations.
- Dynamic cross-industry market conditions and competitor companies; only Game Studio currently has its own marketing/sales simulation.
- Broader cross-industry persistence and legacy version 3 save-migration/recovery coverage remains future work.
- Android APK CI export and archive/package/signature verification are in place; artifact installation and physical-device touch/safe-area/performance/offline testing remain manual gates.

## 14. Revised implementation roadmap

### Phase 0 — Design and architecture pivot
- Update GDD, architecture, README, and changelog.
- Define industry identifiers, shared company schema, product/project schema, and industry catalogs.
- Audit existing restaurant-specific code and mark reusable versus replaceable components.
- Keep current Draft PR unmerged until the pivot implementation is tested.

### Phase 1 — Startup foundation
- [x] Define data-driven catalogs for five starting technology industries.
- [x] Define the long-term business-sector catalog and initial startup office options.
- [x] Add a generic company model with explicit ownership and management appointment records.
- [x] Add headless smoke coverage for catalog integrity and company ownership totals.
- [x] Add new-game industry selection and persist the selected industry.
- [x] Introduce the generic company model into live GameState and startup setup flow.
- [x] Replace the new-game restaurant storefront flow with startup office properties.
- [x] Add industry-specific candidate pools and employee capacity checks.
- [x] Keep version 3 restaurant saves in legacy mode without silently converting them.
- [x] Add a unified finance ledger with categorized entries and richer industry-aware daily cash reporting.

### Phase 2 — Hybrid office and city
- [x] Add a compact office interior as the first hub.
- [x] Make the founder avatar controllable by tap-to-move and keyboard.
- [~] Add contextual interactions for desk, computer, meeting area, and NPC; office upgrades and deeper opportunity actions remain.
- [x] Keep dashboard and management screens accessible from navigation at all times.
- [~] Reuse the city/property map; richer city navigation and building interiors remain future work.

### Phase 3 — Shared project and product engine
- [x] Add shared project creation from an industry-specific template.
- [x] Persist project name, industry/template, duration, progress, team assignment, daily operating cost, quality, and completion revenue.
- [x] Simulate project progress and daily project/office/payroll costs independently from UI.
- [x] Calculate initial progress and quality modifiers from assigned employee productivity and experience.
- [x] Add project management UI for starting projects, viewing progress, and advancing a project day.
- [x] Add project lifecycle smoke tests for all five starting industries.
- [x] Add game-specific scope choices with cost/time/revenue trade-offs.
- [x] Add Game Studio QA and bug fixing as a distinct stage before launch.
- [x] Add a launch action and quality/reputation-based initial launch revenue.
- [ ] Expand project choices with budget allocation, milestones, deeper QA/rework, and market conditions.
- [x] Add review score estimates, launch pricing, marketing choices, publisher terms, and a decaying sales curve.
- [x] Add written player review messages, campaign performance analytics, post-launch updates, DLC expansion lifecycle, and sequel/franchise lineage.
- [ ] Add recurring revenue, client support, and repeat projects.

### Phase 4 — Industry modules
- [x] Implement the Game Development loop: concept, scope, development, QA/bug fixing, launch pricing, marketing, publisher terms, and sales curve.
- [~] Add written player reviews, campaign attribution, and three publisher negotiation packages.
- [x] Add contract renewal/termination, post-launch support, updates, DLC, and sequel/franchise foundations.
- Implement Software House as a contrasting client-project module.
- Keep AI & Automation, Digital Media, and Hardware & IoT as selectable industry definitions with clearly disclosed limited MVP depth until their modules are implemented.
- Do not claim all five industries are fully playable until each has a distinct tested loop.

### Phase 5 — Growth and opportunity
- Add clients, investors, contracts, partnerships, and generated opportunities.
- Add marketing, market trends, competitors, and career unlocks.
- Add office upgrades, larger properties, and additional teams.

### Phase 6 — Android validation and polish
- Run automated Godot import/startup and simulation smoke tests.
- Configure Android export and build an APK.
- Verify the APK artifact before sharing it.
- Test touch targets, safe areas, layout, performance, save/load, and offline behavior on a physical device.

## 15. Deferred scope

Advanced multi-company holding operations, advanced competitor AI, acquisitions, marriage, infidelity, children, inheritance, and succession remain post-MVP. The architecture should keep these systems modular so they can be introduced without turning the game into a daily household-management simulator.

## 16. Cross-industry expansion and business portfolio

The player's starting industry is a beginning, not a permanent restriction. New business lines can be entered through:

- Starting a new company with sufficient capital and suitable expertise.
- An opportunity offered by an investor, client, supplier, consultant, or city contact.
- Acquiring an existing company or taking a stake in it.
- Forming a joint venture or strategic partnership.
- A spouse or family connection introducing an independently owned family business.

The player should be able to own several companies across unrelated sectors. A central portfolio/holding-company view summarizes subsidiaries, ownership shares, appointed executives, cash flow, valuation, and risks. Each company retains its own operating team and industry-specific management loop. The player should be able to delegate daily operations to managers/CEOs and intervene in strategic decisions.

Expansion should be paced by readiness rather than arbitrary level locks. Relevant factors include available capital, cash flow, reputation, management capacity, staff expertise, property/facility needs, sector-specific prerequisites, and partner relationships. Some sectors—especially healthcare, education, transport, and energy—can require additional compliance, licenses, qualified personnel, or infrastructure as game mechanics.

## 17. Relationships, family businesses, and playable household

Marriage and family are optional long-term systems. They can create personal storylines and business relationships, but they must not be mandatory for reaching the business endgame.

### Family business relationships

A potential spouse may come from a family that owns one or more businesses, such as a hospital group, restaurant chain, hotel, school, or property company. Relationship progression can create introductions and opportunities to collaborate. Marriage does not automatically transfer ownership. The family business remains a separate legal/ownership entity unless the story and explicit business decisions establish shares, inheritance, a merger, or a management appointment.

Possible roles for the founder include external technology partner, investor, board member, minority shareholder, co-owner, appointed director, or temporary operator. The spouse may also join the founder's company, lead a family company, or pursue an independent career.

### Playable household characters

A later milestone may allow the player to switch control between the founder and an eligible spouse (and, much later, adult heirs). Each playable character has their own:

- Identity, appearance, skills, experience, relationships, and reputation.
- Career, current position, employer/company affiliation, and management authority.
- Active location and current task/context.

Switching characters changes whose avatar and direct-management perspective the player controls. It does not silently transfer company ownership, cash, employee contracts, or authority. Actions available to a character depend on their role, shares, board authority, family agreements, and company permissions. For example, the founder may manage the technology group while the spouse manages the family hospital group; the player can switch between them and oversee both businesses through the portfolio screen.

Character switching should be an optional strategic feature, not a requirement to keep every business alive. Appointed managers and CEOs continue normal operations while a character is focused elsewhere.

### Family conflict and legacy

Optional systems may include trust, disagreements, separation, divorce, infidelity, succession, and inheritance. Consequences should be contextual and understandable. A relationship event must not automatically seize or destroy a company; ownership agreements, legal structures, family decisions, and succession plans determine business outcomes.


## Publisher contract lifecycle (Game Studio)

Publisher agreements have an explicit lifecycle independent of the initial 30-day sales simulation. Each in-game day reduces the remaining contract term; the contract expires automatically when the countdown reaches zero. While active, the publisher royalty share applies to sales. After expiry or termination, new sales no longer accrue publisher royalties.

An expired agreement can be renewed using one of the existing negotiation packages. Renewal changes the royalty share and term but does not issue a second upfront advance. The original outstanding advance remains tracked and can continue to be recouped by future product revenue.

The player may close an active or expired agreement by settling the entire unrecouped advance balance. This buyout is charged immediately, clears the advance liability, and ends future publisher royalty obligations. The game records signed, renewed, and terminated contract events for reporting and future content lifecycle systems.
