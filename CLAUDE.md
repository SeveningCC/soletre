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

**`09-soletre.lua`** — the entire runtime. Loads every file in `/sys/autocomplete/` as an autocomplete definition script.

**`package.json`** — EPC package manifest declaring the file as a `startup` type.

### How autocomplete files are loaded

Startup scripts in CC:Tweaked run via `shell.run`, which creates a child shell — `shell` and `require` are not available in `_G`. Soletre uses two techniques to work around this:

1. **`os.queueEvent` + `os.pullEvent`** — yields once so the shell finishes initializing and `shell` becomes available in `_ENV`.
2. **`loadfile(path, "t", _ENV)`** — loads each autocomplete file with Soletre's own environment, giving it access to `shell`, `require`, `fs`, `textutils`, etc.

### Autocomplete file format

Each file in `/sys/autocomplete/` is a plain script that calls `shell.setCompletionFunction` directly. The program key must be the **resolved path**, not the bare filename:

```lua
shell.setCompletionFunction(shell.resolveProgram("myprog") or "myprog.lua",
  function(_, index, text, previous)
    -- return a list of completion suffixes
  end)
```

Using `"myprog.lua"` as the key does not work — the shell resolves the program to its full path (e.g. `/pkgs/myprog.lua`) before looking up the completion function.

## CC:Tweaked API notes

- `fs`, `shell`, `settings`, `textutils` — CC globals, not standard Lua
- `require("cc.completion")` — provides `completion.choice(text, options, add_space)`
- `shell.setCompletionFunction(program, fn)` — registers tab-completion; key must be the resolved path
- `shell.resolveProgram(name)` — returns the full path of a program in PATH
- `textutils.serialize` / `unserialize` — CC's table serialization (not JSON)
