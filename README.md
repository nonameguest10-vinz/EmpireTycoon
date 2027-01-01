# Empire Tycoon

**Start Small. Dream Big. Build Your Empire.**

Empire Tycoon is an Android-first, single-player business management simulator built with **Godot 4.x** and **GDScript**.

## Current prototype — 0.3.0

The current playable foundation covers the first business loop:

- Set a founder name and gender.
- Explore a schematic top-down Nova City map.
- Tap an open street to move the avatar.
- Tap a highlighted property to inspect its district, deposit, daily rent, and demand index.
- Rent one of three storefronts.
- Pay the setup cost and open a restaurant.
- Recruit staff from a starter candidate roster.
- Compare employee role, salary, productivity, experience, and loyalty.
- Advance days to simulate revenue, operating costs, payroll, rent, and profit.
- Save progress locally, with a backup recovery attempt for invalid primary save data.

Property locations have different economics. The lower-rent Cedar Street Shop is easier to start with, while Midtown and Riverside offer stronger demand at higher fixed costs. Employees improve productivity but add daily payroll.

## Product direction

- Modern 2D visual direction and landscape-first Android UI.
- Business management is the primary gameplay; the character is an avatar and business owner.
- Casual, career-based progression from a first small business toward a multi-company holding group.
- Offline-first play with local saves.
- System-generated business opportunities: accept, reject, and later negotiate.
- Planned long-term systems include marriage, optional family/children, infidelity with meaningful consequences, and business succession. These are not part of the current prototype slice.

## Planned MVP businesses

1. **Restaurant:** menu, pricing, ingredients, stock, staff, and customer satisfaction.
2. **Game studio:** development teams, genre, quality, launch, and sales.
3. **Advertising agency:** clients, campaigns, team assignment, delivery, and reputation.

The restaurant is the first implemented business. The other two are follow-up development milestones and will have their own mechanics.

## Open the project

1. Install Godot 4.x (the current CI validation uses Godot 4.3.0).
2. Clone this repository.
3. Import `project.godot` in Godot.
4. Run the project. The game is configured for a 1280×720 landscape viewport.

### Controls

- Tap a property in Nova City to inspect it.
- Tap an open street/area to move the owner avatar toward that point.
- Use arrow keys or the configured UI direction keys when testing on desktop.
- Use the Employees screen to recruit staff after opening the restaurant.
- Use the Dashboard to view business results and advance an in-game day.

## Repository workflow

- `main` is the integration branch.
- Feature work happens on `feature/*` branches.
- Changes are submitted as **Draft Pull Requests** for review and device testing.
- No PR is merged without explicit approval.
- Every version bump must include a changelog entry.
- APKs are only shared after a successful build and artifact verification.

## Project documents

- [Game Design Document — MVP](docs/GDD-MVP.md)
- [Technical Architecture](docs/ARCHITECTURE.md)
- [Changelog](CHANGELOG.md)

## Validation

GitHub Actions runs a headless Godot import and startup check. A passing headless check is not an Android export or a substitute for testing on a physical device. No APK should be considered verified until an Android build is produced and installed successfully.
