# Tic Tac Toe

Two players take turns placing their mark on a board. The game is developed from an informal specification, by following the
process of the [assignment](assignment.md).

## Environment

The project uses [Nix](https://nix.dev/install-nix.html) (on Windows: inside WSL2), with its flakes activated. From the main
folder of the project, `nix develop` starts a shell with Python and all packages and tools of the project (`flake.nix`), in
the versions fixed by `flake.lock`. To check that it works:

```
nix develop --command python -c "import sismic; print('Sismic is installed')"
```

## Folder structure

```
├── assignment.md           Assignment: the process to follow (figures in assignment-figures/)
├── AGENTS.md               Rules for coding agents
├── flake.nix, flake.lock   Reproducible environment
├── specs/                  Specification of the application to be built
│   ├── specs-informal.md           informal specification
│   └── specs-detailed.md           detailed specification for the modelling
├── reqs/                   Requirements derived from the informal specification
├── features/               BDD scenarios verifying the requirements
├── models/                 Design models of the application, and their diagrams
│   ├── components/             component diagram: the components and the events they exchange
│   └── statecharts/            executable statecharts, and the diagrams generated from them
├── src/                    Python code of the application
│   ├── core/                   everything that works without a user interface
│   └── ui/                     everything the user sees or types
└── tests/                  Tests and checks
    ├── acceptance/             step definitions executing the scenarios
    ├── unit/                   each statechart or computing component on its own
    ├── integration/            the components connected to each other
    ├── consistency/            traceability of the requirements, and agreement between the artefacts
    └── gui/                    tests of the user interface
```
