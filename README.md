# lunsoc

Self-hosted compiler for the Lunso programming language.

## Requirements

- [QBE](https://c9x.me/compile/) (>= 1.3)
- [lunsoc v0.6.3](https://github.com/lunso-lang/lunsoc/releases/tag/v0.6.3)
- C compiler (`cc`), `make`, `python3`

## Build & Test

```sh
make LUNSO=/path/to/lunsoc
make test LUNSO=/path/to/lunsoc
make fuzz LUNSO=/path/to/lunsoc
```

By default `Makefile` uses `lunsoc` from `PATH`. Set `LUNSO=/path/to/lunsoc` to use a specific binary.
