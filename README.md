# Empire Tycoon

**Start Small. Dream Big. Build Your Empire.**

Empire Tycoon is an Android-first, single-player business management simulation built with **Godot 4.x** and **GDScript**.

## Product direction

- Modern 2D presentation in a single large city.
- Business management is the primary gameplay; the character is an avatar and business owner.
- Casual, career-based progression from a first small business toward a multi-company holding group.
- Offline-first play with local saves.
- System-generated business opportunities: accept, reject, and later negotiate.
- Planned long-term systems include marriage, optional family/children, infidelity with meaningful consequences, and business succession. These are not part of the first MVP slice.

## MVP scope

1. A small playable city foundation and player identity.
2. Property rental and business setup.
3. Three initial business archetypes: restaurant, game studio, and advertising agency.
4. Employees, salaries, training, daily revenue/cost/profit, and career unlocks.
5. Basic competitors, generated opportunities, and reliable local save/load.
6. Android landscape controls and an offline build.

## Repository workflow

- `main` is the protected-quality integration line.
- Feature work happens on `feature/*` branches.
- Changes are submitted as **Draft Pull Requests** for review and device testing.
- No PR is merged without explicit approval.
- Every version bump must include a changelog entry.
- APKs are only shared after a successful build and artifact verification.

## Technology

- Godot 4.x
- GDScript
- Android export (landscape)
- GitHub Actions for repeatable validation/build workflows

See [docs/GDD-MVP.md](docs/GDD-MVP.md) for the product and MVP specification once the foundation branch is available.
