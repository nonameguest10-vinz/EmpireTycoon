# Empire Tycoon — Game Design Document

**Document version:** 0.3.0  
**Game version:** 0.3.0  
**Platform:** Android first  
**Engine:** Godot 4.x / GDScript  
**Orientation:** Landscape  
**Mode:** Single-player, offline-first  
**Visual direction:** Modern 2D  
**Difficulty:** Casual

## 1. High concept

Build a business empire in one growing city. Start with limited capital and one small business, then recruit employees, improve operations, unlock industries, acquire competitors, and eventually manage a portfolio of companies.

**Business management is the main game (approximately 80–90% of the experience).** The player character is an avatar and business owner, not a character-needs simulator.

## 2. Design pillars

1. **Business first:** revenue, costs, people, properties, customers, opportunities, and expansion drive progression.
2. **Easy to understand:** concise dashboards, clear financial feedback, and low-friction mobile controls.
3. **Meaningful choices:** location, hiring, pricing, and automatically generated opportunities have visible trade-offs.
4. **Long-term growth:** career progression from one small business to a multi-industry holding company.
5. **Offline ownership:** core simulation and local save/load work without an internet connection.

## 3. Player and character

The player creates a lightweight avatar with a name, gender, face, hair, skin tone, clothing, and accessories. Visual customization can expand over time.

Business skills are the character's main progression layer:

- **Leadership:** employee productivity and team cohesion.
- **Finance:** cost control and financial efficiency.
- **Marketing:** customer demand and sales.
- **Negotiation:** contract and acquisition terms.
- **Management:** overall business performance.
- **Networking:** quality and frequency of business opportunities.

Skills improve through business activity, milestones, projects, and events. There are no mandatory hunger, thirst, sleep, gym, hobby, or daily-routine meters.

## 4. World and city

The long-term world is Nova City, with these planned districts:

- Residential Edge
- Commercial District
- Downtown / Financial District
- Entertainment District
- Industrial Zone
- Technology Park

The city is one connected place. The player can move around, inspect rentable properties, visit owned businesses, interact with NPCs, and encounter opportunities. Non-owned interiors can use simplified views; owned businesses can receive richer interiors.

### City controls

- Tap-to-move and touch interaction on the city map.
- Keyboard direction input for desktop testing.
- Management menus for the business layer.

## 5. Property system

Property is a strategic business decision, not only a visual location.

Each property defines its deposit, daily rent, district, demand multiplier, setup cost, suggested business name, and map position.

The first prototype limits the player to one rented property and one active restaurant. Multi-branch ownership is planned later.

### Current Nova City locations

| Property | District | Deposit | Daily rent | Demand index |
|---|---|---:|---:|---:|
| Cedar Street Shop | Residential Edge | Rp 2.000.000 | Rp 120.000 | 0.95× |
| Midtown Corner Unit | Commercial District | Rp 3.800.000 | Rp 210.000 | 1.22× |
| Riverside Food Lot | Entertainment District | Rp 5.000.000 | Rp 320.000 | 1.48× |

These are prototype balancing values, not real-world property estimates. Higher demand is paired with higher fixed cost; the best location depends on the player's available cash and risk tolerance.

## 6. Business system

### Planned MVP business types

| Type | Main gameplay loop | Distinctive mechanics |
|---|---|---|
| Restaurant | Rent space → set up → serve customers → manage profit | Menu, price, ingredients, stock, staff, satisfaction |
| Game studio | Recruit developers → create a game → launch → earn sales/royalties | Genre, theme, team skill, quality, marketing, sales curve |
| Advertising agency | Acquire clients → assign team → deliver campaigns → earn fees | Contracts, deadlines, campaign quality, client retention |

The restaurant is the first implemented business. The other two are planned MVP milestones and must have their own gameplay loops rather than being simple reskins.

### Core business metrics

- Revenue, operating costs, payroll, rent, net profit, and cash.
- Employees, salary, productivity, and capacity.
- Reputation and customer satisfaction.
- Market demand, location, price, quality, trends, and seasonality.

The first restaurant economy uses a transparent daily model: base revenue is modified by location demand, a small demand cycle, and a capped staff productivity multiplier. Daily costs combine base operating costs, employee salaries, and property rent.

## 7. Employees

Employees have a role, specialty, experience, productivity, loyalty, and salary.

Planned roles: Staff, Specialist, Supervisor, Manager, Director, and CEO.

Current starter roster:
- Service Crew
- Kitchen Staff
- Shift Supervisor
- Cashier

The current prototype supports recruiting candidates, paying a one-time hiring fee, respecting the business employee capacity, and applying daily payroll. A capped productivity bonus increases revenue. Employee training, promotion, salary adjustment, dismissal, resignation, and more advanced workforce management are later milestones.

## 8. Business opportunity offers

The game—not the player—generates business opportunities based on reputation, wealth, industries, skills, relationships, city development, and progression.

Potential sources include investors, entrepreneurs, consultants, existing partners, family businesses, and competitors. The player can accept or reject opportunities in the first iteration; negotiation is a later extension.

## 9. Career progression and economy

Career tiers:

1. Beginner
2. Small Entrepreneur
3. Established Owner
4. Business Executive
5. Business Tycoon
6. Industrial Magnate
7. Conglomerate Owner

Unlocks consider revenue, reputation, valuation, employees, branches, and achievements.

Competitor companies can enter markets, expand, change prices, win contracts, and struggle financially. Their behavior should remain understandable and forgiving at casual difficulty.

## 10. Marriage, family, infidelity, and legacy (post-MVP)

Marriage and family are optional. Players are never required to marry or have children.

Potential partners have backgrounds, personalities, social status, family connections, and possible family businesses. Marriage can create introductions and business opportunities; it does not automatically transfer ownership of a partner's assets.

An optional infidelity system may create secret relationships and discovery events. If discovered, consequences can include reduced trust, relationship instability, separation or divorce, family reputation loss, legal/asset costs, weakened business partnerships, and changed family succession dynamics. Consequences depend on the characters and circumstances rather than triggering all at once.

Players choose whether to have children and how many. Adult children can join companies, become directors or CEOs, inherit businesses, or be considered as successors. Alternatives include professional successors, splitting the portfolio, or selling businesses.

Family systems are event-driven mechanics, not a daily household simulator. They should not introduce mandatory needs meters or constant chores.

## 11. UI and visual direction

Primary navigation: Dashboard, City, Employees, Business, Finance, Career, and Profile.

The UI should use readable financial figures, consistent Rupiah formatting, large touch targets, and a calm modern palette. The current build uses vector-drawn placeholder city art; character sprites, animated NPCs, detailed building art, interiors, and final visual assets are future polish work.

## 12. MVP scope and acceptance

MVP target:
- One compact, explorable city.
- One playable avatar with basic identity setup.
- Tap-to-move and city interaction.
- Rentable properties with different deposits, rent, and demand.
- Three business types: restaurant, game studio, and advertising agency.
- Recruitment, employee development, and business roles.
- Revenue, costs, payroll, profit, and day simulation.
- Career levels and unlocks.
- Basic competitor simulation and generated opportunities.
- Reliable local save/load and offline play.
- Android-friendly UI and controls.

Acceptance checks:
- Player can create an identity and start a new game.
- Player can explore the city and select a property.
- Player can rent an affordable property and start the first business.
- Location demand and daily rent affect financial results.
- Player can hire candidates up to the business capacity.
- Payroll reduces daily profit and staff productivity affects revenue.
- At least three business types have distinct gameplay loops.
- Progress survives normal app close/reopen; corrupt primary save attempts backup recovery.
- Core game loop works offline.
- Android interaction is usable in landscape orientation.

## 13. Current prototype implementation (0.3.0)

Implemented:
- Godot project scaffold and landscape main scene.
- Dashboard and lightweight player identity form.
- Schematic Nova City map with three interactive storefronts.
- Tap-to-move avatar marker and property selection.
- Property deposit and one-property-at-a-time rental flow.
- Restaurant setup after rental.
- Location demand multiplier and daily property rent in the economy calculation.
- Starter employee roster with four candidates.
- Candidate recruitment with hiring fees and employee capacity.
- Daily employee payroll and capped staff productivity effect on revenue.
- Daily revenue, operating costs, rent, salary, and profit summary.
- Version 3 local JSON save with previous-save backup and basic 0.1.0 save migration.
- GitHub Actions headless validation workflow.

Not yet verified:
- Godot editor/runtime startup after the latest employee changes.
- Android export, install, and real-device input/layout.
- Save recovery and employee persistence on an actual device.

## 14. Next development milestones

1. Validate project through GitHub Actions and correct any parser/runtime errors.
2. Add employee training, promotion, and salary management.
3. Add menus, inventory, stock, and customer satisfaction to the restaurant loop.
4. Add more spatial city detail, character sprite, camera, and building interactions.
5. Build the game studio and advertising agency gameplay loops.
6. Add generated opportunities, career unlocks, and simple competitors.
7. Add Android export configuration and verify APK on a physical device.

## 15. Deferred scope

Marriage, infidelity, children, inheritance, holding-company operations, full city simulation, and advanced competitor AI are intentionally outside the current prototype slice. The architecture should keep these systems separable so they can be introduced without turning the game into a daily household-management simulator.
