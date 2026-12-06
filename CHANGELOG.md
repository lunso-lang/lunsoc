# Changelog

All notable changes to `lunsoc` are documented in this file.

## [0.7.1] - 2026-12-06

### Added
- **`std.option`**: added methods directly on `Option[T]` (`is_some`, `is_none`, `unwrap`, `expect`, `unwrap_or`, `unwrap_or_else`, `filter`, `or_else`) and `expect`, `unwrap_or_else`, `filter`, `or_else`, `map`, `and_then` combinators.
- **`std.collections`**: added `Vec.is_empty`, `Vec.first`, `Vec.last`, `Vec.retain`, and `StrMap.is_empty`, `StrMap.iter` (`StrMapEntry`, `StrMapIter`); implemented `Iterable` and `Iterator` explicitly on `Vec`, `Stack`, `HashMap`, `StrMap`, and their iterators.
- **`std.slice`**: added `map_into` and `binary_search_ord`.
- **Generic inference**: added `FuncType` (`fun(T): U`) unification in `unify_param_ast` so generic calls with lambda/function-pointer arguments infer parameter and return type arguments automatically.

### Changed
- Updated CI and release workflows to bootstrap from `lunsoc v0.7.0`.

## [0.7.0] - 2026-12-05

### Added
- **Stateless lambdas**: anonymous functions with arrow (`fun(x: i32): bool => x > 0`) and block (`fun(x: i32): i32 { ... }`) bodies, usable as `fun(T): U` function pointers and with `std.slice`.
- **Built-in `Ord` trait**: ordered comparisons (`<`, `<=`, `>`, `>=`) and `.cmp(&other)` for byte slices (`[]u8`/`[]const u8`), auto-derived `struct` / `enum` tagged unions, and custom `cmp` overrides; added `std.slice.sort_ord` and `std.slice.is_sorted_ord`.
- **Built-in `Display` trait**: custom `{}` formatting in `std.fmt` / `io.printfln` via `fmt(self: *const Self, b: *fmt.Builder)` on `struct`, `TaggedUnion`, `enum`, and generic types.
- **Associated types**: `type Name` / `type Name: Bound` declarations in `trait`, `type Name = Type` definitions in `struct` / `enum`, and `Self.Item` / `T.Item` / `C.Iter.Item` type projections.
- **`std.option`**: added `Option[T]` (`Some`, `None`, `is_some`, `is_none`, `unwrap`, `unwrap_or`, `some`).
- **`std.iter` & `for ... in` iterables**: added `Iterator` and `Iterable` traits, `VecIter` / `HashMapEntry` / `HashMapIter` iterators on `Vec`, `Stack`, and `HashMap`, and `for ... in` loop support for any `Iterable` or `Iterator`.
- **`std.collections`**: added `HashMap.is_empty`, `HashMap.keys`, and `HashMap.values`.

### Changed
- **Compiler architecture**: split `src/frontend/sema/core.lunso` into `types.lunso`, `traits.lunso`, and `const_eval.lunso`, and split `expr_stmt.lunso` into `expr.lunso` and `stmt.lunso`.
- Unified `struct` and `enum` trait/method checking in `sema`.

### Fixed
- Distinguished built-in `Eq`/`Hash` from user-defined traits with the same name.

## [0.6.4] - 2026-12-03

### Added
- **Traits**: default trait method implementations (with per-struct override support), supertraits, and diamond method conflict detection.
- **Enums**: methods and custom traits on `enum` / tagged unions.
- **Diagnostics**: enriched trait error reporting (missing methods, signature mismatches, diamond conflicts).
- **Documentation**: added project map to `AGENTS.md`.

### Changed
- **Compiler architecture**: split `src/frontend/sema.lunso` into `src/frontend/sema/{context,core,expr_stmt,check}.lunso` and `src/backend/ir.lunso` into `src/backend/ir/{context,expr,lower,print}.lunso`.
- Removed legacy C bootstrap references.

### Fixed
- Fixed `enum` method receivers and generic method handling.
- Enabled and repaired hidden runtime test coverage in `tests/pass/`.

## [0.6.3] - 2026-11-28

### Added
- `std.mem`: added heap allocator primitives (`alloc_raw`, `realloc_raw`, `free_raw`) and `new_arena()`.
- `std.str`: added heap-backed `String` (`string_new`, `string_from`, `append`, `push`, `str`, `as_slice`, `as_const_slice`, `clear`, `deinit`).
- `std.collections`: added `vec_new()`, `hashmap_new()`, and `deinit()`.
- `std.io`: added `readln()` and `prompt(msg)` returning `str.String`.
- `std.console`: added ANSI color and terminal helpers.
- Compiler diagnostics: added colored errors, token underlines (`^~~~`), definition notes, and Rust-style error layout.
- Driver: auto-detect `std` directory and `std-linux-x86_64.o` relative to the executable.

## [0.6.2] - 2026-11-28

### Added
- `std.collections`: added generic `HashMap[K: Eq + Hash, V]`.

### Changed
- Refactored compiler AST (`AstNode`) from `AstKind` + untyped `a`/`b` fields and 8 side tables to a tagged union (`AstData`, `UnaryOp`, `BinaryOp`).
- Replaced `str.equals` with `==` / `!=` for byte-slice comparisons across `std/` and `src/` (lexer, driver, modules, sema, IR, QBE, native).
- Indexed loaded modules in `Loader` using `HashMap[[]u8, u32]`.
- Updated CI and release workflows to bootstrap from `lunsoc v0.6.1`.

## [0.6.1] - 2026-11-28

### Fixed
- `==` / `!=` now work between `[]u8` values and byte-string literals (sema and IR lowering, including `PointerIndex` element type).
- Parser no longer consumes `(` twice when parsing enum variant payloads.
- Duplicate `match` pattern detection is now tracked per `match`, so nested `match` statements no longer produce false positives.
- CI and release workflows bootstrap from `lunsoc v0.5.1`.

## [0.6.0] - 2026-11-28

### Language & Compiler
- **Tagged unions (extended `enum`)**:
  - `enum` variants can now carry payloads (`enum Value { None, Int(i64), Pair(i32, i32) }`) and generic type parameters (`enum Option[T] { Some(T), None }`).
  - `match` supports destructuring variant payloads (`Value.Int(n) => ...`), `_` wildcards (`Value.Pair(x, _) => ...`), and exhaustiveness checking.
  - Plain enums without `: backing` default to `i32` (`enum Plain { A, B }`).
- **Traits & generic bounds**:
  - Added `trait Name { ... }` declarations and `struct`/`enum` conformance lists (`struct Point : Eq, Hash`, `enum Color : u8, Eq, Hash`, `enum Value : Eq, Hash`).
  - Added generic trait bounds (`[T: Eq]`, `[K: Eq + Hash, V]`), validated on monomorphization.
  - Built-in `Eq` and `Hash` support for primitives (`i8..u64`, `bool`, and `Eq` for floats/pointers), `[]u8`/`[]const u8`, plain enums, and auto-derived `Eq`/`Hash` on structs and tagged unions (with custom `eq`/`hash` method override support).
  - Added `==` / `!=` support for `[]u8`/`[]const u8`, structs, and tagged unions implementing `Eq`.
- Adopted `0.5.1` range loops (`0..n`) and single-symbol `import std.collections.Vec` across `std/` and `src/`.

## [0.5.1] - 2026-11-28

### Breaking Changes
- **`std.collections`**: Merged `std.vec` and `std.map` into `std.collections` (`Vec[T]`, `StrMap[V]`) and removed `std/vec.lunso` and `std/map.lunso`.
- **`std/` error unions**:
  - `std.time`: `now`, `now_realtime`, `now_monotonic`, `sleep_ms` now return `!Instant` / `!void`.
  - `std.rand`: `fill_bytes(buf: []u8)`, `u64_entropy`, `init` now return `!void` / `!u64`.
  - `std.args`: `load(arena)` now returns `![][]u8`.
  - `std.json`: `parse` and `stringify` now return `!JsonValue` / `![]u8`.
  - `std.path`: `from_file_uri` and `to_file_uri` now return `![]u8`.

### Language & Compiler
- **Single-symbol imports**: Added `import mod.Symbol` (and `import mod.Symbol as Alias`) as shorthand for `import mod { Symbol }`.
- **Minimum signed integer literals**: Fixed `-128` (`i8`), `-32768` (`i16`), `-2147483648` (`i32`), and `-9223372036854775808` (`i64`) in expressions.
- **Range bound inference**: `for i in 0..n` now infers the type of `0` from `n` when `n` is typed (`i64`, `u32`, `u64`, etc.).
- Refactored `src/` to adopt `null`, `_`, `pop(null)`, and `for ... in` loops.

### Standard Library
- **`std.parse`**: Added generic `parse[T](s: []const u8): !T` using `match type T` (`bool`, `i8..i64`, `u8..u64`, `f32`, `f64`).
- **`std.collections`**: Added `Stack[T]` (`init`, `push`, `pop`, `peek`, `len`, `is_empty`, `clear`, `as_slice`).
- Modernized `std/` (`null`, `match`, `for ... in`, and implicit `!void` returns).

## [0.5.0] - 2026-11-28

### Breaking Changes
- **`std.fs`**: `read_file`, `write_file`, `copy_file`, `create_dir`, `create_dir_all`, `remove_file`, `remove_dir`, `read_dir`, `rename`, and `remove_all` now return `!T` / `!void` error unions instead of `i64` status codes with out-parameters. (`exists`, `is_dir`, and `is_file` remain `bool`.)
- **`std.process`**: `cwd`, `chdir`, `Command.init`, `Command.arg`, `Command.run`, and `Command.output` now return `!T` / `!void` error unions.
- **Unused `!T` / `!void` results**: Expression statements that evaluate to an unhandled error union now produce a compile-time error (`unused error union result; handle it with '?' or 'or'`). Use `_ = expr` to explicitly discard a result.

### Language
- **Compile-time `match type`**: `match type T { ... }` dispatches on types at compile time and type-checks/lowers only the matching arm, allowing type-specific operations inside generic functions.
- **`null` pointer literal**: Added `null` for `*T` and `*const T` pointer types (variables, constants, struct fields, function arguments, returns, casts, and `==`/`!=` comparisons).
- **Variadic `...slice` spread**: Added `...expr` in variadic function and method calls to forward an existing slice or array directly (e.g. `fmt.format(&arena, "{}={}", ...args)`).
- **Discard target `_`**: Added `_` in assignments (`_ = expr`), variable declarations (`var _ = expr`), and `for ... in` loops (`for _, v in items`, `for i, _ in items`, `for _ in 0..5`).
- **Implicit return for `!void`**: Functions returning `!void` no longer require an explicit trailing `return` when control flow reaches the end of the function body.

### Standard Library
- **`std.slice`**: Added generic slice utilities built on function pointers (`sort`, `is_sorted`, `reverse`, `fill`, `find_by`, `any_of`, `all_of`, `count_by`, `index_of`, `contains`).
- **`std/` modernization**: Adopted `Self`, method generic type inference (`arena.alloc_one`), and `for ... in` loops across `std.mem`, `std.vec`, `std.map`, `std.fmt`, `std.process`, and `std.str`.

### Compiler & Tooling
- Refactored `src/frontend` and `src/backend` to use `for ... in` loops over slices, omitted zero-initialized `Vec` fields in struct literals, and removed 454 redundant `as i64` casts in array/slice indexing.
- Added `AGENTS.md` and updated CI/release/README bootstrap target to `v0.4.0`.

## [0.4.0] - 2026-11-27

### Language
- **Error unions (`!T`, `?`, `or`, `fail(...)`)**: Added `!T` / `!void` error union return types, `?` error propagation (with `defer` execution), `or` fallback/handler blocks (`or val`, `or { ... }`, `or err { ... }`), and built-in `fail("...")`.
- **Function pointers**: Added `fun(T, ...): U` function pointer types and indirect calls.
- **Method ergonomics**: Added `Self` type alias inside `struct` methods and generic type inference for struct methods.

### Standard Library & Compiler
- Moved `format` into `std.fmt` and added `io.printf` / `io.printfln`.
- Refactored `src/driver.lunso` to use `for ... in`, `io.printfln`, `std.fs`, `std.path`, and `std.process`.
