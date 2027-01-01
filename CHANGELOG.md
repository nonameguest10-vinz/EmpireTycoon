# Changelog

All notable project changes are documented here.

## [Unreleased] — Technology startup, hybrid gameplay, and empire expansion

### Added
- Data-driven catalog for five starting technology industries, including role pools, startup capital, office type, project template, and revenue streams.
- Long-term business-sector catalog and three startup office property definitions.
- Generic company model with explicit industry, cash, project/staff/property references, ownership shares, and management appointments.
- Startup foundation smoke test for catalog validity, business-sector definitions, office options, and company ownership integrity.
- Long-term cross-industry expansion path covering education, healthcare, hospitality, retail, property, logistics, manufacturing, and energy.
- Optional family-business paths where a spouse's family company remains independently owned unless explicit business decisions change ownership.
- Planned playable-household character switching, with separate character careers, management appointments, and permissions.
- Portfolio architecture for multiple independent companies, subsidiaries, ownership shares, and delegated executives.

### Changed
- Clarified that the starting technology industry is the first company, not a permanent restriction on the player's future business portfolio.
- Expanded family gameplay from relationship-only events to optional business alliances and character-specific company management.

### Changed
- Reframed the game start from a restaurant business to a technology startup.
- Added player choice of initial industry: Game Development, Software House, AI & Automation, Digital Media, or Hardware & IoT.
- Defined hybrid gameplay combining founder avatar movement and contextual office/city interactions with management screens.
- Reworked the GDD and technical architecture around a shared company/finance/employee/project foundation and modular industry systems.
- Replaced the restaurant-first implementation roadmap with startup foundation, hybrid office, shared project engine, industry modules, growth, and Android validation phases.
- Clarified that the 0.3.0 restaurant prototype is a technical baseline, not the intended final starting-business loop.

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
