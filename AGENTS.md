# lunsoc

Self-hosted compiler for the Lunso programming language (`lunsoc`), written in Lunso and targeting QBE IL + native x86_64 Linux binaries.

## Build, Test & Fuzz

- `make LUNSO=/path/to/lunsoc` — Build `build/std-linux-x86_64.o` and `build/lunsoc` (defaults to `LUNSO=lunsoc` from `PATH`).
- `make test` — Run `python3 tests/run.py` (differential checks vs `LUNSO_BOOT`, runtime tests in `pass/`/`generics/`/`modules/`/`std/`, negative tests in `fail/`, and stage2/stage3 self-host bootstrap).
- `make fuzz` — Build `build/fuzz` from `tests/fuzz.lunso` and run `FUZZ_ITERS` (default `20000`) iterations over `src/` and `tests/pass/`.
- `make clean` — Remove `build/`.

## Project Map

### Compiler (`src/`)

Compilation pipeline: `lexer` -> `parser` -> `modules` -> `sema` -> `ir` -> `qbe` -> `native`.

- `src/main.lunso` — Entry point (`main`). Initializes the root `mem.Arena`, loads CLI args via `args.load`, and calls `driver.run`.
- `src/driver.lunso` — CLI driver (`run`, `run_compile`). Parses flags (`--parse`, `--check`, `--emit-ir`, `--emit-qbe`, `--emit-asm`, `-c`/`--emit-obj`, `--build`, `--run`, `--std`, `-I`, `-o`, `--link`, `-nostdlib`, `-h`/`--help`, `-V`/`--version`), resolves std/include paths, and orchestrates the compiler stages.
- `src/frontend/lexer.lunso` — Lexer (`Lexer`, `Token`, `TokenKind`, `next_token`, `tokenize_all`). Tokenizes source bytes into tokens and lexeme spans.
- `src/frontend/ast.lunso` — Arena-backed AST definitions (`Ast`, `AstNode`, `AstData`, `AstFunction`, `AstStruct`, `AstEnum`, `AstTrait`, `AstConst`, `AstImport`, `AstBinding`) and source offset/line/column conversion helpers (`offset_to_pos`, `pos_to_offset`).
- `src/frontend/parser.lunso` — Recursive-descent parser (`parse`, `parse_append`, `ParseError`). Builds `ast.Ast` nodes from token streams.
- `src/frontend/modules.lunso` — Module loader & diagnostics (`load`, `load_with_overlays`, `ModuleProgram`, `ModuleFile`). Resolves `import`s across project, `-I`, and `--std` paths, merges modules into a single AST, and formats Rust-style caret diagnostics (`report`, `report_note`, `print_rust_header`, `print_caret_styled`).
- `src/frontend/sema.lunso` — Public semantic-analysis model (`Sema`, `SemaType`, `SemaNode`, `SemaError`) and backend-independent type/literal helpers.
- `src/frontend/sema/context.lunso` — Internal checker state, scopes, node metadata, diagnostics, and name/type lookup primitives.
- `src/frontend/sema/types.lunso` — Type resolution and layout, enum member lookup, generic monomorphization, and function signature registration.
- `src/frontend/sema/traits.lunso` — Trait resolution, supertrait inheritance, diamond conflict detection, generic bounds, `Eq`/`Hash`, and struct/enum trait checking.
- `src/frontend/sema/const_eval.lunso` — Compile-time `const` expression evaluation and declaration checking (`eval_const_expr`, `check_const_decl`).
- `src/frontend/sema/expr.lunso` — Expression, call, generic-inference, and lvalue checking (`check_expr`, `check_value`, `infer_function_type_args`).
- `src/frontend/sema/stmt.lunso` — Statement, block, `match` exhaustiveness, `defer`, and control-flow checking (`check_statement`, `check_block`).
- `src/frontend/sema/check.lunso` — Public `check` orchestrator. Preserves the semantic-analysis pass order from initialization through function-body checking.
- `src/backend/ir.lunso` — Public mid-level Lunso IR model (`IrModule`, `IrFunction`, `IrInstruction`, `IrOp`).
- `src/backend/ir/context.lunso` — Internal lowering state (`Lowering`, `IrLoop`), instruction emission, constant lowering, and IR call/hash helpers.
- `src/backend/ir/expr.lunso` — Expression, address, call, and structural `Eq`/`Hash` lowering (`lower_expression`, `lower_call`, `emit_eq_values`, `emit_hash_value`).
- `src/backend/ir/lower.lunso` — Statement/control-flow lowering (`lower_statement`, `lower_if`, `lower_match`, `lower_loop`, `lower_for_in`) and public `lower` orchestrator.
- `src/backend/ir/print.lunso` — IR text formatter (`write`).
- `src/backend/qbe.lunso` — QBE backend (`write`). Emits QBE IL text from `ir.IrModule`.
- `src/backend/native.lunso` — Native toolchain driver (`build`, `run_exe`, `NativeOptions`). Invokes `qbe`, assembler/`cc`, and linker (linking `std-linux-x86_64.o` and any `--link` objects), and executes temporary binaries for `--run`.

### Standard Library (`std/`)

- `std/platform/linux_x86_64.s` — x86_64 Linux syscall wrappers and memory primitives (`lunso_sys_*`, `lunso_mem_map`, etc.), assembled into `build/std-linux-x86_64.o`.
- `std/mem.lunso` — Raw heap helpers (`alloc_raw`, `realloc_raw`, `free_raw`) and `Arena` bump allocator (`init`, `alloc`, `alloc_one`, `alloc_many`, `reset`, `deinit`).
- `std/args.lunso` — CLI argument loader (`load`).
- `std/io.lunso` — Stdin/stdout/stderr I/O and formatted printing (`readln`, `prompt`, `read_line`, `print`, `println`, `eprint`, `eprintln`, `printf`, `printfln`, `eprintf`, `eprintfln`).
- `std/fmt.lunso` — Integer/float/hex buffer formatting, `Builder`, and `{}` string formatting (`format`, `format_args`).
- `std/str.lunso` — Byte-slice string helpers (`equals`, `starts_with`, `ends_with`, `split`, `join`, `replace`, `trim`, `find`, `hash`, `parse_u64`, `parse_i64`) and owned `String`.
- `std/parse.lunso` — Generic `parse[T](s)` for primitive types.
- `std/option.lunso` — Generic `Option[T]` (`Some`, `None`, `is_some`, `is_none`, `unwrap`, `unwrap_or`, `some`).
- `std/iter.lunso` — `Iterator` (`type Item`, `next`) and `Iterable` (`type Iter: Iterator`, `iter`) traits.
- `std/collections.lunso` — Generic containers: `Vec[T]`, `StrMap[V]`, `Stack[T]`, `HashMap[K: Eq + Hash, V]`.
- `std/slice.lunso` — Generic slice algorithms (`sort`, `is_sorted`, `reverse`, `fill`, `find_by`, `any_of`, `all_of`, `count_by`, `index_of`, `contains`).
- `std/file.lunso` — Low-level `File` handle API (`open_read`, `open_write`, `read_into`, `write_to`, `read_all`, `write_all`).
- `std/fs.lunso` — High-level filesystem operations (`read_file`, `write_file`, `copy_file`, `exists`, `is_dir`, `is_file`, `create_dir`, `create_dir_all`, `remove_file`, `remove_dir`, `read_dir`, `rename`, `remove_all`).
- `std/path.lunso` — Path utilities (`join`, `parent`, `basename`, `stem`, `extension`, `normalize`, `from_file_uri`, `to_file_uri`).
- `std/os.lunso` — Low-level OS calls (`exit`, `mkdir`, `remove`, `rmdir`, `getenv`, `run`, `list_dir`, `DirEntry`).
- `std/process.lunso` — Process utilities (`pid`, `ppid`, `cwd`, `chdir`, `run`, `Command`).
- `std/console.lunso` — ANSI color constants and terminal color detection (`is_color_enabled`).
- `std/time.lunso` — Clocks and sleep (`Instant`, `now_realtime`, `now_monotonic`, `monotonic_ns`, `monotonic_ms`, `sleep_ms`).
- `std/rand.lunso` — OS entropy and `Rng` PRNG (`fill_bytes`, `u64_entropy`, `next_u64`, `range_i64`, `range_i32`).
- `std/json.lunso` — JSON parser, `JsonValue` DOM, and serializer (`parse`, `write`, `stringify`).

### Tests (`tests/`)

- `tests/run.py` — Main test suite runner. Uses top-of-file comment directives: `// expect-exit:`, `// expect-stdout:`, `// args:`, `// lunsoc-only` (for positive tests) and `// mode:` (`tokens`/`parse`/`check`), `// expect-stderr:` (for negative tests).
- `tests/fuzz.lunso` — In-process fuzzer exercising lexer, parser, and sema.
- `tests/pass/` — Single-file positive compiler and runtime tests.
- `tests/fail/` — Negative tests asserting lexer, parser, and semantic errors.
- `tests/std/` — Standard library unit/integration tests.
- `tests/generics/`, `tests/modules/` — Multi-file tests (entry point `main.lunso`) for cross-module generics and imports.

## Git Workflow

- Prefer **atomic commits**: each commit should represent a single, self-contained logical change (e.g., one feature, one refactor, or one bug fix with its tests).
- Avoid bundling unrelated changes into a single commit.
- Verify the build and test suite pass before creating each commit.
