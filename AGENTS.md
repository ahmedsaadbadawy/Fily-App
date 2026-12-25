# Project Agent Guidelines — fily

## Graphify

This project has a Graphify code graph at `graphify-out/`.

Before grepping or reading source files for code structure, callers,
dependencies, or change-impact questions:
- `graphify query "<question>"` for a scoped subgraph.
- `graphify path "<A>" "<B>"` for relationships between symbols.
- `graphify explain "<concept>"` for one node and its neighbors.

Use grep only for exact strings (error messages, config keys) or when the graph
has no answer. After modifying code, run `graphify update .` to keep the graph
current.
