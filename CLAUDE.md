# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

Soletre is an autocomplete manager for [CC:Tweaked](https://tweaked.cc/), a Minecraft mod that adds Lua-programmable computers. The entire program is a single Lua file (`09-soletre.lua`) that runs as a startup script inside the in-game environment.

It is an EPC package (see `SeveningCC/epc`), declared as a `startup` file — meaning EPC installs it to the startup directory so it runs automatically when the computer boots.

## Development

There is no makefile yet. To test, copy `09-soletre.lua` manually into the CC:Tweaked computer's startup folder. Other projects in this workspace (e.g. `sevencc`, `virtual-storage`) use the pattern:

```
cp 09-soletre.lua ~/.local/share/PrismLauncher/instances/Primos\ CCC\ v1.3.0/minecraft/saves/Laboratorio/computercraft/computer/<id>/startup/09-soletre.lua
```

There are no automated tests — all testing is manual inside the game.

## Architecture

**`09-soletre.lua`** — the entire runtime. As a startup script it runs at boot time with full access to the CC:Tweaked environment.

**`package.json`** — EPC package manifest declaring the file as a `startup` type:

```json
{
  "name": "Soletre - Autocomplete manager",
  "version": "0.1.0",
  "description": "A CC:Tweaked autocomplete manager.",
  "dependencies": [],
  "startup": ["09-soletre.lua"]
}
```

## CC:Tweaked API notes

- `fs`, `http`, `shell`, `settings`, `textutils` — CC globals, not standard Lua
- `cc.completion` / `cc.shell.completion` — built-in CC modules for autocomplete helpers
- `shell.setCompletionFunction(program, fn)` — registers tab-completion for a shell program
- `shell.getCompletionFunction(program)` — retrieves an existing completion function
- `textutils.serialize` / `unserialize` — CC's table serialization (not JSON)
- No `require` for external modules unless they are installed as EPC `bin` packages on the path
