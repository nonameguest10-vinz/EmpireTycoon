# Empire Tycoon — Technical Architecture

## Current prototype boundaries

- `GameState` is the authoritative runtime state and coordinates catalogs, economy calculations, and persistence.
- `EconomySimulation` is stateless. It receives explicit values and returns a result dictionary; it does not read UI nodes or mutate game state.
- `SaveManager` owns local JSON persistence and attempts recovery from the previous save backup when the primary save cannot be parsed.
- `CityMap` is a presentation/input component. It draws the schematic Nova City map, handles tap-to-move and property taps, and emits a property ID. It does not own money or business state.
- Property and business definitions live in `data/` so balancing can be changed without rewriting the UI.

## Data flow

1. The player selects a property in the city map.
2. The UI asks `GameState` for the matching property definition.
3. Renting validates availability and cash, deducts the deposit, and persists the selected property.
4. Starting a restaurant validates the selected rental and setup capital.
5. Advancing a day calls `EconomySimulation.calculate_day(...)`.
6. Revenue, operating costs, daily rent, and profit update `GameState`.
7. The state is saved locally and a state-change signal refreshes UI.

## Persistence

The save uses a versioned JSON dictionary. Version 2 introduces property rental, location demand, and daily rent fields. The loader has a small migration path for prototype 0.1.0 saves that already contain a restaurant but do not have a property ID.

A backup of the previous save is retained before writing the next save. If the primary JSON is invalid, the loader tries the backup.

## Future systems

The same boundaries can support multiple businesses, employee teams, generated opportunities, acquisitions, family relationships, and succession. Those systems should be modeled as data and simulation services, not embedded in scene scripts.

## Validation status

The repository includes a GitHub Actions validation workflow using Godot headless mode. Android export and real-device testing remain separate validation steps and must not be considered complete until an APK is built and tested.
