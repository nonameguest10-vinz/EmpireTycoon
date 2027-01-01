# Empire Tycoon — Technical Architecture

## Current prototype boundaries

- `GameState` is the authoritative runtime state and coordinates catalogs, business actions, economy calculations, and persistence.
- `EconomySimulation` is stateless. It receives explicit business, location, payroll, and productivity values and returns a result dictionary; it does not read UI nodes or mutate game state.
- `SaveManager` owns local JSON persistence and attempts recovery from the previous save backup when the primary save cannot be parsed.
- `CityMap` is a presentation/input component. It draws the schematic Nova City map, handles tap-to-move and property taps, and emits a property ID. It does not own money or business state.
- Property, business, and employee definitions live in `data/` so balancing can be changed without rewriting the UI.
- Main UI scripts build screens and forward player actions to `GameState`; they should not calculate finances.

## Data flow

1. The player selects a property in the city map.
2. The UI asks `GameState` for the matching property definition.
3. Renting validates availability and cash, deducts the deposit, and persists the selected property.
4. Starting a restaurant validates the selected rental and setup capital.
5. The player recruits staff from the available candidate catalog.
6. The daily economy combines location demand, demand cycle, staff productivity, base operating costs, payroll, and rent.
7. Revenue, costs, and profit update `GameState`; the state is saved and the UI refreshes through a signal.

## Persistence

The save uses a versioned JSON dictionary. Version 2 introduced property rental, location demand, and daily rent. Version 3 adds the hired employee roster and remaining starter candidate IDs.

The loader has a small migration path for prototype 0.1.0 saves that already contain a restaurant but do not have a property ID. A backup of the previous save is retained before writing the next save. If the primary JSON is invalid, the loader tries the backup.

## Economy boundaries

The first restaurant model is intentionally deterministic and transparent:
- Location demand scales expected revenue.
- A small day cycle varies demand.
- A capped team productivity multiplier scales revenue.
- Base operating costs, daily payroll, and daily rent reduce profit.
- Employee hiring fees are paid once at recruitment.

Balance values are placeholders and must be adjusted after playtesting.

## Future systems

The same boundaries can support multiple businesses, employee training and promotions, generated opportunities, acquisitions, family relationships, and succession. Those systems should be modeled as data and simulation services, not embedded in scene scripts.

## Validation status

GitHub Actions performs a headless Godot import and startup check. Android export and real-device testing remain separate validation steps and must not be considered complete until an APK is built and tested.
