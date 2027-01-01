# Empire Tycoon — Game Design Document (MVP)

**Version:** 0.1.0  
**Platform:** Android first  
**Engine:** Godot 4.x / GDScript  
**Orientation:** Landscape  
**Mode:** Single-player, offline-first  
**Visual direction:** Modern 2D  
**Difficulty:** Casual

## 1. High concept

Build a business empire in one growing city. Start with limited capital and a small business, then recruit employees, improve operations, unlock industries, and eventually manage a portfolio of companies.

**Management is the main game (approximately 80–90% of the experience).** The player character is an avatar and business owner, not a character-needs simulator.

## 2. Design pillars

1. **Business first:** revenue, costs, people, properties, customers, opportunities, and expansion drive progression.
2. **Easy to understand:** concise dashboards, clear financial feedback, and low-friction mobile controls.
3. **Meaningful choices:** accept, reject, or later negotiate automatically generated opportunities.
4. **Long-term growth:** career progression from one small business to a multi-industry holding company.
5. **Offline ownership:** core simulation and local save/load work without an internet connection.

## 3. Player and character

The player creates a lightweight avatar with a name, gender, face, hair, skin tone, clothing, and accessories. Visual customization can expand over time.

Business skills are the only required character progression layer:

- Leadership — employee productivity.
- Finance — cost control and financial efficiency.
- Marketing — customer demand and sales.
- Negotiation — contract and acquisition terms.
- Management — overall business performance.
- Networking — quality and frequency of business opportunities.

Skills improve through business activity, milestones, projects, and events. There are no mandatory hunger, thirst, sleep, gym, hobby, or daily-routine meters.

## 4. City and exploration

The long-term world is Nova City, with Downtown, Commercial, Residential, Industrial, Entertainment, Financial, and Technology districts.

The MVP starts with a compact city prototype. The player can move around, inspect rentable properties, visit owned businesses, and access management screens. Non-owned interiors can use simplified views; owned businesses can receive richer interiors later.

## 5. Business system

### MVP business types

| Type | Main gameplay loop | Planned distinctive mechanics |
|---|---|---|
| Restaurant | Rent space → set up → serve customers → manage profit | Menu, price, ingredients, stock, staff, customer satisfaction |
| Game studio | Recruit developers → create a game → launch → earn sales/royalties | Genre, theme, team skill, quality, marketing, sales curve |
| Advertising agency | Acquire clients → assign team → deliver campaigns → earn fees | Contracts, deadlines, campaign quality, client retention |

The first playable slice implements a basic restaurant economy. The other two types are part of the MVP scope and will follow as separate development increments.

Each business is data-driven and can define startup cost, rent, employee capacity, operating costs, revenue model, reputation, and upgrade levels.

### Core business metrics

- Revenue, operating costs, net profit, and cash.
- Employees, salary, productivity, and capacity.
- Reputation and customer satisfaction.
- Market demand, location, price, quality, trends, and seasonality.

## 6. Employees

Employees have role, skills, experience, productivity, loyalty, salary, personality, and potential.

Planned roles: Staff, Specialist, Supervisor, Manager, Director, and CEO.

MVP employee actions: recruit, view basic stats, assign roles, and train. Deep performance and succession tooling can follow after the core loop is stable.

## 7. Business opportunity offers

The game—not the player—generates business opportunities based on reputation, wealth, industries, skills, relationships, city development, and progression.

Potential sources include investors, entrepreneurs, consultants, existing partners, family businesses, and competitors. The player can accept or reject opportunities in the first MVP iteration; negotiation is a later extension.

## 8. Career progression and economy

Career tiers:

1. Beginner
2. Small Entrepreneur
3. Established Owner
4. Business Executive
5. Business Tycoon
6. Industrial Magnate
7. Conglomerate Owner

Unlocks consider revenue, reputation, valuation, employees, branches, and achievements.

Competitor companies can enter markets, expand, change prices, win contracts, and struggle financially. Their behavior should remain understandable and relatively forgiving at the casual difficulty level.

## 9. Marriage, family, infidelity, and legacy (post-MVP)

Marriage and family are optional systems. Players are never required to marry or have children.

Potential partners have backgrounds, personalities, social status, family connections, and possible family businesses. Marriage can create introductions and business opportunities; it does not automatically transfer ownership of a partner's assets.

An optional infidelity system may create secret relationships and discovery events. If discovered, consequences can include reduced trust, relationship instability, separation or divorce, family reputation loss, legal/asset costs, weakened business partnerships, and changed family succession dynamics. Consequences depend on the characters and circumstances rather than triggering all at once.

Players choose whether to have children and how many. Adult children can join companies, become directors or CEOs, inherit businesses, or be considered as successors. Alternatives include professional successors, splitting the portfolio, or selling businesses.

Family systems are designed as event-driven mechanics, not a daily household simulator. They should not introduce mandatory needs meters or constant chores.

## 10. UI and controls

Primary navigation: Home, City, Business, Employees, Finance, Career, and Profile.

The control model is hybrid:
- Direct movement and interaction in the city.
- Management menus for business operations.
- Large touch targets and readable financial summaries for Android landscape.

## 11. MVP scope and acceptance

MVP target:
- One compact city.
- One playable avatar with basic identity setup.
- Character movement and camera.
- Property rental and business setup.
- Restaurant, game studio, and advertising agency.
- Recruitment, basic employee development, and business roles.
- Revenue, costs, profit, and time simulation.
- Career levels and unlocks.
- Basic competitor simulation and generated opportunities.
- Reliable local save/load and offline play.
- Android-friendly UI and controls.

Acceptance checks:
- Player can create an identity and start a new game.
- Player can start at least one business and see financial results change over time.
- Player can recruit/manage employees in the completed MVP.
- At least three business types have distinct gameplay loops.
- Progress survives normal app close/reopen.
- Core game loop works offline.
- Android interaction is usable in landscape orientation.

## 12. Current prototype slice (0.1.0)

- Godot project scaffold and main scene.
- Basic business dashboard UI.
- Lightweight player name/gender profile.
- Start a first restaurant using starting capital.
- Advance the in-game day and calculate simple revenue, costs, and profit.
- Local JSON save/load in the app user-data directory.

Financial figures in the prototype are placeholders for balancing, not final economy targets.

## 13. Deferred scope

Marriage, infidelity, children, inheritance, holding-company operations, all non-restaurant business loops, full city simulation, and advanced competitor AI are intentionally outside the first prototype slice.
