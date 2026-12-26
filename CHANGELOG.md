## [1.3.8] - 2026-12-26

### Fixed
- ERB: a tag is left as is when its rewrite would lose or change something: attributes built by ERB (`<div <%= attrs %>>`), tag names built by ERB, character references (`&amp;`), comments, blocks, or any result that is not valid Ruby
- ERB: backslashes, quotes and `#{` found in HTML attributes are escaped in the generated Ruby strings
- ERB: a braced hash passed as a positional argument (the URL options of `link_to`) no longer merges into the keyword arguments when consecutive calls are aligned
- RuboCop `AlignRoutes` no longer erases `**opts`, `InlineMultilineCalls` heredoc bodies, nor `KwargPriorityOrder` comments; `KwargPriorityOrder` leaves hashes with a double splat untouched
- RuboCop `CommentNormalization` keeps `## #{x}`, and `FontAwesomeNormalization` keeps the quotes and escapes of the string it corrects
- JavaScript: the closing lines of commented-out code (`// }`, `// ])`) are no longer dropped
- Markdown: a fence nested in a longer fence no longer closes it, and a table inside a list item keeps its indentation
- `--hook`: always exits with 0 and writes only to stderr, including when bun is missing
- `-p`: the temporary copy is deleted once the file is cleaned
- a gemspec that declares only a Ruby major (`>= 3`) is accepted

## [1.3.7] - 2026-12-22

### Changed
- typescript-eslint bumped to 8.77, TypeScript to 7.1

### Fixed
- RuboCop `Style/CollectionCompact` is disabled: its unsafe correction, applied by our `--autocorrect-all`, rewrote `pairs.reject {|a, b| b.nil? }` as `pairs.compact`, which keeps `[1, nil]` on an array of pairs and lets nils through at runtime

## [1.3.6] - 2026-12-16

### Changed
- ESLint bumped to 10.17, typescript-eslint to 8.76, Prettier to 3.10.3

### Fixed
- Single-file cleaning (direct call, `-p`, `--hook`) skips npm and pnpm lockfiles and minified assets (`.min.js`, `.min.css`), as directory cleaning already did
- `-p`: files listed in `exclude_files` are skipped. The list was compared to the temporary copy, so an excluded file was still cleaned and overwritten

## [1.3.5] - 2026-12-02

### Fixed
- RuboCop `Style/InverseMethods` is disabled: its unsafe correction, applied by our `--autocorrect-all`, rewrote `!(a < b)` as `a >= b`, which flips the condition when `<` is not a total order (on two Sets, "not a proper subset" is not "superset")

## [1.3.4] - 2026-11-30

### Changed
- ESLint bumped to 10.16, typescript-eslint to 8.74, Prettier to 3.10.1, SonarJS to 4.2.3

### Fixed
- ESLint `prefer-arrow-functions`: a function that reads its own `arguments` is no longer reported. An arrow function has no `arguments` binding, so rewriting such a function as an arrow broke it, as with the Google tag snippet `function gtag() { dataLayer.push(arguments) }`. Every other plain function is still reported

## [1.3.3] - 2026-11-11

### Changed
- ESLint bumped to 10.14, typescript-eslint to 8.72.2, Prettier to 3.10

### Fixed
- JS comment normalization: plain `.ts` files are parsed without JSX, so a generic arrow function (`const id = <T>(x: T) => x`) is no longer read as an opening tag, which made parsing fail

## [1.3.2] - 2026-10-26

### Changed
- typescript-eslint bumped to 8.72.1

### Fixed
- RuboCop: `Style/CollectionQuerying` is disabled — its autocorrect rewrote `x.count > 0` / `x.count == 0` to `!x.empty?` / `x.empty?` on objects that have `count` but no `empty?` (a Pagy object), raising NoMethodError at render time

## [1.3.1] - 2026-10-26

### Fixed
- ESLint `align-assignments`: in `.js.erb` files, an ERB output tag ending the last assignment of an aligned group (`el.dataset.id = <%= @resource.id %>`) was replaced by a fragment of the ERB placeholder (`/* eslint-disable */{}`). The rule now locates the operator through tokens rather than regexes and only rewrites the spacing before it, so the rest of the line, ERB tags and comments included, is never touched

## [1.3.0] - 2026-10-19

### Added
- New RuboCop cop `CustomCops/Style/AlignRoutes`: in `config/routes.rb` and `config/routes/*.rb`, consecutive routes are aligned in columns (verb, path, target, then one column per option name, so a route without `:via` still lands its `:as` under its neighbours'). Only whitespace is corrected, gap by gap between tokens; a block whose routes impose opposite option orders is left untouched

## [1.2.4] - 2026-10-17

### Changed
- RuboCop target follows the project of each file: the gemspec `required_ruby_version` minimum, then `.ruby-version`, then the running Ruby, without looking above the project root. A gem accepting Ruby 3.2 cleaned under Ruby 4.0 no longer gets `_1` rewritten into `it` (Ruby 3.4+). The new `ruby_target_version` setting forces a target
- Generated linter configs are named after the target and a fingerprint of the templates, so editing a template regenerates them; they are written atomically for parallel cleaning and no longer packaged in the gem
- ESLint bumped to 10.13

### Fixed
- RuboCop: `Style/HashSlice` and `Style/HashExcept` no longer autocorrect — on an Array of pairs, the rewrite to `slice`/`except` raised at runtime (TypeError or NoMethodError)

## [1.2.3] - 2026-10-13

### Changed
- TypeScript 7 (`@typescript/native`) provides `tsc`, while ESLint and SonarJS keep the TypeScript 6 API through the official `@typescript/typescript6` alias
- RuboCop bumped to 1.92, Prettier to 3.9.10, typescript-eslint to 8.71.2

### Fixed
- Prettier: files without a parser (`bun.lock`, `LICENSE`…) are left untouched instead of failing with "No parser could be inferred"

## [1.2.2] - 2026-10-04

### Changed
- ESLint bumped to 10.12

### Fixed
- Prettier: YAML files holding ERB tags (Rails' `database.yml`, `cable.yml`…) are left as is — Prettier's YAML parser read the Ruby inside the tags as YAML, rewriting `a ? :ci : :personal` into `a ? :ci: :personal` or aborting with "Nested mappings are not allowed"

## [1.2.1] - 2026-10-02

### Fixed
- Repository clean: test code (`test/**/*_test.rb`, Go and JS tests under `test/`) is cleaned like any source file — only `test/fixtures` and `spec/fixtures` are skipped, since YAML fixtures hold ERB and sample files are compared byte for byte. The whole `test/` folder used to be skipped, while a single-file clean formatted the same files

## [1.2.0] - 2026-10-02

### Added
- `--hook` formats OpenAI Codex edits: every file listed in an `apply_patch` payload (`*** Update File:`, `*** Add File:`, `*** Move to:` lines of `tool_input.command`, as a string or an argv array) is cleaned, resolved against `tool_input.workdir` then `cwd`; deleted files and symlinks are skipped
- Per-format documentation in `docs/` (agent hooks, repository clean, JavaScript, Rust and TOML, Go, Shell, Markdown, other formats, Ruby and ERB) and a demo GIF in the README

### Fixed
- ESLint: `.jsx` files are linted — the flat config matched no `.jsx` pattern, so ESLint skipped them ("no matching configuration") and only the comment normalization ran
- Markdown: an escaped pipe (`\|`) stays inside its table cell instead of adding a column to the whole table

## [1.1.0] - 2026-10-02

### Added
- `--hook` CLI mode: `immosquare-cleaner --hook` reads the edited file from the JSON an AI agent pipes on stdin (Claude Code and Gemini CLI `tool_input.file_path`, Kimi Code `tool_input.path`, Grok `toolInput.file_path`, Cursor top-level `file_path`; relative paths resolved against `cwd`). Unsupported or missing files are skipped, linter output goes to stderr, and the exit status is always 0 so the agent is never blocked
- Go processor (`.go` → `gofmt -s`): canonical gofmt output with its simplifications, tab indentation kept since gofmt has no option for it; `go.mod`, `go.work` and `go.sum` are left alone
- `LICENSE` file (MIT), shipped with the gem

### Changed
- Directory clean skips `testdata` folders at any depth (Go test fixtures that must stay as written)
- Gem summary, description and metadata (source code, changelog and issue tracker links) describe the multi-stack, agent-hook use; the description no longer lists Stylelint, which the gem never ran

## [1.0.2] - 2026-09-30

### Changed
- RuboCop: `Naming/PredicateMethod` allows methods whose name is set by a framework or that act and then return a success status (`call`, CarrierWave's `move_to_cache`/`move_to_store`, ActiveModel-style `save`, `check_health`, `elastic_import_with_progressbar`)
- RuboCop: `Style/OptionalBooleanParameter` allows `perform`, since Sidekiq and ActiveJob job arguments stay positional
- RuboCop: `Style/FormatStringToken` runs in conservative mode — only strings passed to `format`/`sprintf`/`%` are checked, so prose that lists `%<x>s` placeholders (e.g. an AI prompt) is no longer rewritten

## [1.0.1] - 2026-09-30

### Fixed
- Rails generator templates (`generators/**/templates/`) are skipped by both the directory and the single-file clean: they are raw ERB behind the target file's extension, and RuboCop, Prettier and the other processors mangled their tags
- ESLint: `align-assignments` is a local fork that reads `context.sourceCode` and knows `||=`, `&&=` and `??=` — the unmaintained npm plugin located the `=` one column off on those operators and its autofix never settled ("Circular fixes detected"); the `eslint-plugin-align-assignments` dependency is removed
- RuboCop: `Gemspec/RequiredRubyVersion` disabled — `TargetRubyVersion` follows the Ruby running the cleaner, so the cop flagged every gemspec

## [1.0.0] - 2026-09-30

### Removed
- **Breaking**: `rake immosquare_cleaner:clean_app` and the Rails railtie that loaded it — use `immosquare-cleaner <directory>` (or `ImmosquareCleaner.clean_directory`) instead, which covers Rails apps and any other repository

### Added
- Directory mode: `immosquare-cleaner <directory>` cleans a whole repository whatever its stack (Rails app, gem, Rust/Tauri app, JS package) — files listed by `git ls-files` so `.gitignore` is honored, nested repositories and submodules walked with their own listing, generated folders excluded, and only files with a processor or a Prettier-supported extension cleaned; `CLEANER_THREADS=N` overrides the thread count
- Rust processor (`.rs` → rustfmt): formats through stdin so child modules are never rewritten, reads the edition from the closest `Cargo.toml` (workspace root included, 2024 by default), honors the project's or the user's `rustfmt.toml`, 2-space indent otherwise
- TOML processor (`.toml` → taplo): aligned `=`, 2-space indent, no wrapping, multi-line arrays kept as written
- `-p` mode reads the project configuration (`Cargo.toml`, `rustfmt.toml`) from the original file location rather than the `/tmp` copy
- erb_lint: `<script type="module">` allowed alongside `text/javascript`

### Fixed
- ESLint: TypeScript files use `@typescript-eslint/no-unused-vars` instead of the core rule, which reported parameter names of function types as unused

### Changed
- CI: `bin/ci` is a portable entry point; the Jenkinsfile is removed and the runner selects Ruby from `.ruby-version`

## [0.1.116] - 2026-08-13

### Fixed
- Markdown: YAML frontmatter emitted verbatim — the list-spacing rule took the opening `---` for a list item and slipped a blank line between the fence and the first key; a list marker now requires a following space, so a thematic break or a leading `*emphasis*` is no longer treated as a list

## [0.1.115] - 2026-08-13

### Added
- CI: Jenkins pipeline running the suite with SimpleCov/LCOV coverage — `bin/ci` (init/test), `Jenkinsfile` and `test/coverage_helper.rb`
- Test suite for the markdown cleaner: table alignment, empty cells, fenced code blocks, list spacing

### Fixed
- Markdown: empty table cells kept in their column — they were dropped, shifting every following cell one column to the left and filing values under the wrong header
- Markdown: trailing whitespace now stripped on the first line of a file, which the early return in `cleaned_line` was skipping

## [0.1.114] - 2026-08-08

### Fixed
- RuboCop: disable autocorrect for `Lint/InterpolationCheck` — it rewrote deliberate `'#{x}'` literals into live interpolation (test fixtures, regex sources, shell/SQL fragments), raising `NameError` or silently interpolating an in-scope variable on save; the offense is still reported

### Changed
- build: refresh Ruby and Node dependencies

## [0.1.113] - 2026-08-04

### Fixed
- ESLint: restore JS/TS linting after the TypeScript 7 upgrade by installing the native compiler as `@typescript/native` while resolving the parser-facing `typescript` dependency to a fixed 6.0.3 tarball that survives `bun update --latest`

### Changed
- build: update `@typescript-eslint/*` to `^8.66` and refresh Ruby and Node dependencies

## [0.1.112] - 2026-07-27

### Fixed
- RuboCop: disable `Style/ArrayIntersect` — its unsafe autocorrect rewrites `MARKERS.any? { |m| some_string.include?(m) }` (and the `none?` form) into `MARKERS.intersect?(some_string)`, which raises `TypeError: no implicit conversion of String into Array` at runtime; fixed upstream in rubocop/rubocop#15439 but unreleased as of RuboCop 1.88.2

### Changed
- build: bump `typescript` to `^7`, `eslint` to `^10.8`, `@typescript-eslint/*` to `^8.65`, `prettier` to `^3.9.6`, `eslint-plugin-sonarjs` to `^4.2` and `@babel/parser` to `^8.0.4`

## [0.1.111] - 2026-07-10

### Added
- erb_lint: exclude `cloudphoto_image_tag` and `wysiwyg_display_content` from `content_tag` conversion (alongside `render`, `image_tag`, `link_to`)

### Changed
- build: constrain `typescript` to `^5` for `typescript-eslint` compatibility, bump `@babel/parser` to `^8`, and update `eslint`, `@typescript-eslint/*`, `prettier` and `eslint-plugin-sonarjs`

## [0.1.110] - 2026-05-18

### Added
- RuboCop: new `InlineMultilineCalls` cop that collapses multi-line `link_to(...)` (and similar) calls into a single line when they fit, skipping calls that contain comments or multi-line strings
- RuboCop: new `KwargPriorityOrder` cop that reorders `link_to` keyword arguments to surface `:remote` then `:method` first (configurable)
- erb_lint: new `CustomAlignConsecutiveCalls` linter that aligns columns of consecutive `link_to` calls (same arity + same kwarg keys) via padding after the comma

## [0.1.109] - 2026-05-08

### Fixed
- erb_lint: isolate `.js.erb` templates from HTML-context linters so JavaScript templates are no longer reformatted as HTML
- RuboCop: disable `Lint/UselessOr` to preserve defensive `|| fallback` patterns
- RuboCop: disable `Style/NestedParenthesizedCalls`

## [0.1.108] - 2026-05-07

### Fixed
- `clean_app` rake task: replace process-global `Dir.chdir` block with `system`'s `:chdir` option so threaded execution no longer aborts files with `conflicting chdir during another chdir block`

## [0.1.107] - 2026-05-07

### Added
- `clean_app` rake task is now parallelized via threads (defaults to `min(nprocessors, 8)`, override with `CLEANER_THREADS=N`); prints elapsed time on completion

### Fixed
- Disable `Layout/LeadingCommentSpace`: it was inserting a space inside `##---##` internal dividers, which then split comment blocks and caused `CommentNormalization` to re-wrap each fragment with its own `##===##` borders

### Changed
- Translate French comments to English in `rubocop.yml`, the custom cops, and the test file

## [0.1.106] - 2026-05-07

### Added
- ESLint config: enable `eslint-plugin-unused-imports` with `no-unused-imports` autofix to strip unused `import` statements on save (unused vars/locals intentionally left untouched)

### Fixed
- Prettier processor: disable ANSI color output so VS Code's "Format on save" no longer surfaces escape sequences in the editor

### Changed
- Document the CLI flags passed to each underlying tool (RuboCop, ERB, Prettier, shfmt) directly inside the corresponding processors
- Refresh `Gemfile.lock`, `bun.lock` and `package.json` dependencies

## [0.1.105] - 2026-05-05

### Changed
- `CommentNormalization` cop now preserves user-authored structure inside `##` blocks: bullet/numbered lists, nested indentation (3+ spaces), pipe raw lines (`## | ...`), fenced code blocks (`` ## ``` ``), and explicit separators (`## ---`). Non-alphanumeric lines are no longer aggressively rewritten as inside separators.

### Fixed
- `CommentNormalization` cop: top border line is now indented along with the rest of the block when the comment lives inside an indented scope (method body, nested module, etc.)

## [0.1.104] - 2026-04-28

### Fixed
- Markdown processor now preserves fenced code blocks (``` and ~~~) verbatim — Ruby snippets containing `|` were previously reformatted as markdown tables
- Escape `file_path` with `Shellwords.escape` in erb, javascript, prettier, ruby and shell processors — paths with spaces or shell metacharacters no longer break the linter chain

### Changed
- Bump Ruby 4.0.2 → 4.0.3
- Update Gemfile.lock, bun.lock and package.json dependencies

## [0.1.103] - 2026-04-21

### Fixed
- ESLint 10 crash (`context.getSourceCode is not a function`) on every JS/TS file — add a Proxy-based compatibility shim around the unmaintained `eslint-plugin-align-assignments` and `eslint-plugin-align-import` plugins

## [0.1.102] - 2026-04-21

### Fixed
- Drop `**options` forwarding in `bin/immosquare-cleaner` — aligns with the current `ImmosquareCleaner.clean(file_path)` signature

## [0.1.101] - 2026-04-20

### Changed
- Dispatch `ImmosquareCleaner.clean` through a Processors registry (`lib/immosquare-cleaner/processors/*.rb`) instead of an inline `if/elsif` chain
- Load `config/initializers/immosquare-cleaner.rb` once on first access to `configuration` instead of on every `clean` call — reduces per-file I/O in hook scenarios

## [0.1.100] - 2026-01-22

### Changed
- Align variable assignments in prevent_concurrent_write block

## [0.1.99] - 2026-01-22

### Added
- Add a -p option to prevent concurrent writes (happens regularly with rubymine)

## [0.1.98] - 2026-01-21

### Changed
- Update bun.lock and package.json
- Migrate to Ruby 4.0.1
- Same presentation rule for `encode` and `new` on Jbuilder

## [0.1.97] - 2026-01-13

### Changed
- Configurer Bun en mode isolated pour éviter les conflits de dépendances transitives
- Migrer vers Ruby 4.0.0
- Mettre à jour les dépendances (eslint, prettier, typescript, etc.)

### Added
- Ajouter CLAUDE.md pour guider Claude Code dans le projet

## [0.1.96] - 2025-12-09
- Add comment normalization for JavaScript files

## [0.1.95] - 2025-12-05
- Skip Sprockets directives (//= link, //= require, etc.) in comment normalization
- Exclude .erb files (.js.erb, .ts.erb) from JavaScript comment normalization

## [0.1.94] - 2025-12-04
- Fix CustomHtmlToContentTag: handle nested tags correctly (only convert innermost)
- Fix CustomHtmlToContentTag: properly exclude yield from conversion
- Fix CustomHtmlToContentTag: preserve quotes in interpolated attribute values
- Fix CustomHtmlToContentTag: handle pure ERB attributes with parentheses instead of interpolation
- Add comprehensive test suite for CustomHtmlToContentTag linter
- Add test command to README
- Exclude font files (.otf, .ttf) from cleaning

## [0.1.93] - 2025-12-04
- exclude db folder from cleaning

## [0.1.92] - 2025-12-04
- Move if/unless modifiers outside content_tag
- Use single quotes for attribute values containing double quotes
- Wrap ambiguous method calls in parentheses
- Use string instead of symbol for tag names with special chars (x-card)

## [0.1.91] - 2025-12-03
- add more methods to excluded methods list

## [0.1.90] - 2025-12-03
- add more methods to excluded methods list

## [0.1.89] - 2025-12-03
- add more methods to excluded methods list

## [0.1.88] - 2025-12-03
- add html, body,  to excluded tags list

## [0.1.87] - 2025-12-03
- add more methods to excluded methods list
- add more methods to AllowedMethods list

## [0.1.86] - 2025-12-03
- add link_to to excluded methods

## [0.1.85] - 2025-12-03
- add JavaScript/TypeScript comment normalization using Babel parser
- normalize `//` comments to bordered format matching Ruby `##` style

## [0.1.84] - 2025-12-03
- CustomHtmlToContentTag: exclude form builder methods (f.input, form.text_field, etc.) by detecting method names instead of variable names
- add image_tag to excluded methods
- clean up rubocop AllowedMethods list (remove invalid/duplicate entries)
- CommentNormalization: preserve single `#` comments (temporary commented code) separate from `##` doc comments

## [0.1.83] - 2025-12-03
- fix CustomHtmlToContentTag to handle if/unless modifiers (render ... if condition)

## [0.1.82] - 2025-12-03
- add EXCLUDED_METHODS to CustomHtmlToContentTag linter

## [0.1.81] - 2025-12-03
- add custom erb_lint linter CustomHtmlToContentTag to convert HTML tags with ERB content to content_tag helpers

## [0.1.80] - 2025-12-03
- enforce parentheses for method calls with arguments (link_to, content_tag, render, redirect_to, etc.)
- add custom erb_lint linter CustomSingleLineIfModifier to convert if/unless blocks to inline modifiers

## [0.1.79] - 2025-09-30
- add Brewfile to the list of supported files
- update packages + gems

## [0.1.78] - 2025-09-11
- config ts support in eslint.config

## [0.1.77] - 2025-09-11
- add typescript support
- update morning script

## [0.1.76] - 2025-08-07
- add new supported formats for shfmt

## [0.1.75] - 2025-08-07
- add shell script formatting support with shfmt

## [0.1.74] - 2025-07-21
- Disable AlignAssignments cop : not ready yet

## [0.1.73] - 2025-07-21
- Add new rubocop rule setting : RescueModifier

## [0.1.72] - 2025-07-21
- Improve AlignAssignments cop

## [0.1.71] - 2025-07-20
- Add new custom cop : AlignAssignments
- Update gems + packages

## [0.1.70] - 2025-04-08
- improve immosquare-cleaner bin script :
  - add -h option to show help
  - allow relative & absolute paths

## [0.1.69] - 2025-03-14
- node-modules folder is dynamically created if it does not exist

## [0.1.68] - 2025-03-14
- missing eslint-plugin-erb in compiled node_modules folder

## [0.1.67] - 2025-03-14
- prevent occasional "invalid byte sequence in US-ASCII" error

## [0.1.66] - 2025-03-13
- add strategy for .js.erb files (erb_lint + eslint)

## [0.1.65] - 2025-03-13
- we use the eslint-plugin-prefer-arrow plugin instead of jscodeshift

## [0.1.64] - 2025-03-13
- Remove some remaining tmp files (bug with htmlbeautifier or erb_lint)
- add new custom cop : font_awesome_normalization

## [0.1.63] - 2025-03-06
- update gems + bundler + packages
- dynamic erb-lint.yml with ruby version

## [0.1.62] - 2025-01-07
- Rewrite MarkdownLinting

## [0.1.61] - 2025-01-06
- Improve CommentNormalization + Update Eslint setting

## [0.1.60] - 2025-01-06
- load config from immosquare-cleaner.rb initializer

## [0.1.59] - 2025-01-06
- Improve CommentNormalization

## [0.1.58] - 2025-01-06
- Improve CommentNormalization

## [0.1.57] - 2024-12-24
- Improve UseCredentialsInsteadOfEnv

## [0.1.56] - 2024-12-23
- erb_lint : Fix Calling `erblint` is deprecated, please call the renamed executable `erb_lint` instead.

## [0.1.55] - 2024-12-23
- Rubocop : Improve CommentNormalization cop

## [0.1.54] - 2024-12-22
- Rubocop : Add new custom cop : CommentNormalization to normalize comments in the codebase

## [0.1.53] - 2024-12-20
- Rubocop : Add new custom cop : UseCredentialsInsteadOfEnv to replace ENV variables with Rails.credentials

## [0.1.52] - 2024-11-27
- Update rubocop version + Prettier (https://prettier.io/blog/2024/11/26/3.4.0.html)

## [0.1.51] - 2024-10-24
- Add new rule setting for Style/CombinableLoops

## [0.1.50] - 2024-10-18
- Update packges + gems

## [0.1.49] - 2024-10-15
- Revert Rubocop Improve rule for Style/ConditionalAssignment:

## [0.1.48] - 2024-10-15
- Rubocop Improve rule for Style/ConditionalAssignment:

## [0.1.47] - 2024-09-20
- Update dig rule for Rubocop

## [0.1.46] - 2024-09-02
- Update rubocop version

## [0.1.45] - 2024-08-26
- Update eslint-plugin-sonarjs (1.x => 2.x)

## [0.1.44] - 2024-08-14
- Update jscodeshift version

## [0.1.43] - 2024-08-02
- Update erblint & eslint

## [0.1.42] - 2024-07-26
- Improve rubocop rules for rails (AllCops:ActiveSupportExtensionsEnabled)

## [0.1.41] - 2024-07-15
- Update eslint, prettier & rubocop versions

## [0.1.40] - 2024-06-25
- Update eslint, prettier & jscodeshift versions

## [0.1.39] - 2024-06-04
- Upgrade eslint + prettier

## [0.1.38] - 2024-05-31
- Improve arrow functions parser (jscodeshift)

## [0.1.37] - 2024-05-20
- Add jscodeshift processor (+ eslint upgrade 9.2 => 9.3)

## [0.1.36] - 2024-05-16
- Fix for eslint v9

## [0.1.35] - 2024-05-16
- Update eslint Config files for v9

## [0.1.34] - 2024-05-10
- setup MinNameLength to 1 in rubocop.yml

## [0.1.33] - 2024-05-09
- bump to eslint v9.x

## [0.1.32] - 2024-03-20
- add missing require JSON

## [0.1.31] - 2024-03-18
- add missing require YAML

## [0.1.30] - 2024-03-14
- bump immosquare-yaml gem version

## [0.1.29] - 2024-03-14
- bump immosquare-exentension gem version

## [0.1.28] - 2024-02-06
- bump immosquare-exentension gem version

## [0.1.27] - 2024-02-05
- bump immosquare gems to the most recent versions

## [0.1.26] - 2024-02-05
- File.normalize_last_line from immosquare-extensions gem

## [0.1.25] - 2024-02-02
- Fix spec.files for linters subfolders

## [0.1.24] - 2024-02-02
- Jbuilder Custom Style

## [0.1.23] - 2024-01-15
- Bump Prettier Version

## [0.1.22] - 2024-01-15
- Bump Rubocop Version

## [0.1.21] - 2023-12-01
- Fix issue with css/scss files

## [0.1.20] - 2023-12-01
- Bump Rubocop Version

## [0.1.19] - 2023-12-01
- Bump Rubocop Version

## [0.1.18] - 2023-11-26
- Dynamic RubVersion for Rubocop

## [0.1.17] - 2023-11-25
- Update rubocop min version

## [0.1.16] - 2023-10-10
- Add support for html file

## [0.1.15] - 2023-10-10
- Update dependencies

## [0.1.14] - 2023-10-04
- Update dependencies

## [0.1.13] - 2023-10-01
- Style/FormatStringToken : template

## [0.1.12] - 2023-10-01
- Add vendor folder into task

## [0.1.11] - 2023-09-29
- Add custom Mardown cleaner

## [0.1.10] - 2023-09-29
- Change JSON dumper

## [0.1.9] - 2023-09-29
- Rubocop : Naming/FileName: false

## [0.1.8] - 2023-09-29
- fix Tasks

## [0.1.7] - 2023-09-29
- Add node_modules./bin +  package.json into the build

## [0.1.6] - 2023-09-29
- Test export node_modules

## [0.1.5] - 2023-09-29
- Add new linters for JS & JSON

## [0.1.4] - 2023-09-29
- Improve rails Task

## [0.1.3] - 2023-09-29
- Fix for erb_lint --config

## [0.1.0] - 2023-09-29
- Initial release
