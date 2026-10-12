# Game Jam Repository

Project name: TBD
Game concept: TBD

This repository is a pre-production workspace for a game jam team. It is meant to hold the minimum documentation and collaboration structure we need before the team decides on the game concept, engine, programming language, and platform.

## Status

- Game name: TBD
- Genre: TBD
- Core concept: TBD
- Engine: TBD
- Programming language: TBD
- Target platform: TBD
- Art/audio pipeline: TBD
- License: TBD

Nothing in this repository claims the game is playable, tested, or buildable yet. Those details will be added after the team selects a stack and creates an actual implementation.

## What belongs here

Commit source files, design docs, scripts, configuration, and other project text assets that help the team collaborate.
Do not commit generated builds, caches, temporary files, local editor clutter, or large binary assets unless the team explicitly agrees they should be tracked.

If the chosen engine or toolchain produces large binary assets such as audio, textures, or models, the team should decide later whether Git LFS is needed.

## Quick Start

1. Decide the game concept, engine, language, and target platform.
2. Add the engine-specific setup instructions once that decision is made.
3. Create the first playable slice and keep the scope small.

Engine-specific setup instructions will be added after the technology stack is selected.

## Proposed Workflow

1. Keep `main` stable.
2. Create short-lived feature branches for individual tasks.
3. Make small, descriptive commits.
4. Open pull requests for changes that benefit from review.
5. Assign each task to one owner when possible.
6. Resolve merge conflicts deliberately, especially for binary assets and engine-specific project files.

## How to Work Together

- Use [docs/TEAM_WORKFLOW.md](docs/TEAM_WORKFLOW.md) for the team process.
- Use [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md) to define the playable scope.
- Use [docs/TECHNICAL_DESIGN.md](docs/TECHNICAL_DESIGN.md) once the stack is chosen.
- Use [docs/GAME_JAM_CHECKLIST.md](docs/GAME_JAM_CHECKLIST.md) to stay focused on delivery.
- Use [.github/PULL_REQUEST_TEMPLATE.md](.github/PULL_REQUEST_TEMPLATE.md) for reviewable changes.

## Reporting Bugs or Tasks

Use GitHub issues or an agreed team tracker to report bugs, request tasks, and note blockers.

- Bugs should describe the observed problem, expected behavior, and reproduction steps.
- Tasks should describe the goal, owner, and any deadlines or dependencies.
- If an issue depends on a missing design or technical decision, mark it as TBD instead of guessing.

## License

The license has not been decided yet. Before public release, the team should choose the intended ownership and reuse model, then add a `LICENSE` file if appropriate.

Common options to discuss later:

- All rights reserved, if the team wants to keep full control.
- MIT, if the team wants permissive reuse.
- Apache 2.0, if the team wants permissive reuse with explicit patent terms.

## Repository Map

- [README.md](README.md)
- [CONTRIBUTING.md](CONTRIBUTING.md)
- [docs/GAME_DESIGN.md](docs/GAME_DESIGN.md)
- [docs/TECHNICAL_DESIGN.md](docs/TECHNICAL_DESIGN.md)
- [docs/TEAM_WORKFLOW.md](docs/TEAM_WORKFLOW.md)
- [docs/GAME_JAM_CHECKLIST.md](docs/GAME_JAM_CHECKLIST.md)
