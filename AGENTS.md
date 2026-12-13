# AGENTS.md

Lua implementation of a CSL 1.0.2 citation processor (`citeproc/`) plus an expl3
LaTeX package (`latex/`, `citation-style-language.sty`). Released to CTAN and
LuaRocks. Active development branch: `dev` (`main` currently lags).

## Setup

- Initialize submodules before testing: `git submodule update --init`.
  The fixture suite requires `tests/fixtures/test-suite` and `tests/locales`.
- Requires TeX Live 2022+ with `l3build`, `lualibs`, `luaxml`, `lua-uca`,
  `lua-tinyyaml`, and `url`.
- `citeproc/citeproc-lua.lua` requires LuaTeX (`kpse`) and aborts under plain
  Lua. The library itself supports plain Lua >= 5.3 via LuaRocks.
- `busted` must be installed for Lua 5.3 and be on `LUA_PATH`. If it cannot find
  `busted.runner`, run `eval "$(luarocks path --lua-version 5.3)"` first.

## Commands (run from the repo root)

| Task | Command |
| --- | --- |
| Engine/fixture suite (~850 fixtures, slow) | `make test` (`busted --run=citeproc`) |
| One engine fixture | `busted --run=citeproc --filter=<fixture-name-substring>` |
| All module tests | `busted` |
| One module test | `busted tests/edtf-test.lua --filter=<name>` |
| LaTeX tests | `l3build check --config tests/latex/config-<engine>-<runs> [<test>]` |
| Update expected LaTeX logs | `l3build save --config tests/latex/config-<engine>-<runs> <test>` |
| Update all four LaTeX configs | `make save` (or `bash scripts/l3build-save.sh <test>`) |
| Docs | `l3build doc` or `make doc` |
| Install / uninstall | `make install` / `make uninstall` |

- `make test` runs only the fixture suite; CI also runs plain `busted`, so run
  both before pushing.
- `.busted` runs tests with `texlua`, uses `./citeproc/?.lua`, and only matches
  non-recursive `tests/*-test.lua` (hyphen). The fixture runner is
  `tests/citeproc_test.lua` (underscore) and is selected only by `--run=citeproc`.
- LaTeX configs are `luatex-1`, `luatex-2`, `pdftex-1`, `pdftex-2`. Each `.lvt`
  has four committed `.tlg` references; save all four when output changes.
  LuaLaTeX tests need `--luadebug` (already set in the configs).

## Module loading (non-obvious)

Every file in `citeproc/` has two require paths, selected by
`pcall(require, "kpse")`:

- LuaTeX: flat names (`require("citeproc-engine")`), `luaxml-*`, `lualibs`,
  Unicode via `unicode`.
- Plain Lua: namespaced (`require("citeproc.engine")`), `citeproc.luaxml.*`,
  `dkjson`, `lua-utf8`.

When adding or moving a module, update both branches and the `build.modules`
map in `citeproc-lua-dev-1.rockspec`; a missing entry breaks plain-Lua CI.

## Test data

- Fixtures live in `tests/fixtures/{test-suite,citeproc-js,citeproc-hs,citeproc-rs,local}`.
  A same-named file in `tests/fixtures/overrides/` replaces the original;
  duplicate names across suites are a fatal error.
- Skip unsupported/failing upstream fixtures via `tests/citeproc-test-skip.txt`
  (one filename per line, `#` comments). Do not edit upstream fixtures.
- BibTeX-to-CSL expected JSON is in `tests/bibtex/results/` and can be
  regenerated with `tests/bibtex-save-results.lua`.

## Generated files and versions

- Do not hand-edit `citeproc/citeproc-bibtex-data.lua`,
  `citeproc/citeproc-latex-data.lua`, or `citeproc/citeproc-journal-data.lua`;
  regenerate with `scripts/update_bibtex_data.py`,
  `scripts/update_latex_data.py`, and `scripts/collect_journal_abbrevs.py`.
- `submodules/styles/` is a normal tracked directory despite its name (synced
  by `scripts/update-styles.sh`); the other `submodules/*` entries are git
  submodules.
- Bump versions with `l3build tag x.y.z`, which updates `CHANGELOG.md`,
  `citeproc.__VERSION__`, `\ProvidesExplPackage`, docs, and the man page.
  Releases publish from `v*` tags; do not edit version strings by hand.

## Conventions

- Lua: 2-space indent, double quotes, 118-column limit (`.editorconfig`).
- No lint or typecheck command; CI runs only `busted` and `l3build`.
- LaTeX tests use `regression-test` with `\TEST` blocks (see
  `tests/latex/support/csl-test.tex`).
- Public Lua API is documented in `citeproc/README.md`; `examples/README.md`
  warns that it is not stable.
