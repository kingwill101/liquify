## 2.0.0-wip.3

### Breaking Changes

- Remove `FSystemRoot`. Use `FileSystemRoot` instead, which now takes a typed `FileSystem` on the web too.
- Replace the `base` parameter of `FileSystemRoot` with the `FileSystemRoot.fromDirectory` constructor. Change `FileSystemRoot(path, fileSystem: fs, base: dir)` to `FileSystemRoot.fromDirectory(dir)`.
- Rename `FileSystemRoot.baseDir` to `baseDirectory`, and `Source.file` to `uri`.
- Remove `Source.root`. Change `Source(uri, content, root)` to `Source(uri, content)`.
- Mark `Source`, `MapRoot`, and `FileSystemRoot` as `final`. To load templates from another source, extend `Root` instead.
- `FileSystemRoot` now treats absolute paths, and paths that climb out of its base directory with `..`, as missing, instead of loading them from anywhere on the file system. To load a template by its absolute path, make the path relative to `baseDirectory` first.
- For a path without an extension, such as `header`, `FileSystemRoot` now tries the path itself before appending extensions, like `MapRoot`.
- `FileSystemRoot` now makes its base directory absolute when it's created, so later changes to the working directory don't affect it. `baseDirectory` and `Source.uri` are now always absolute.
- `MapRoot` and `FileSystemRoot` now treat a path that can only name a directory, such as `''`, `partials/`, or `partials/..`, as missing.
- `MapRoot` and `FileSystemRoot` now throw an `ArgumentError` for an invalid extension, such as `liquid` or `.`, and copy the `extensions` list.
- The `render`, `include`, and `layout` tags now throw a `StateError` when no `Root` is set, instead of a generic `Exception`.

### Bug Fixes

- Templates from `Liquid.parse`, `renderString`, and `renderStringAsync` now load partials from the `Liquid` root, like those from `parseFile`.
- A synchronous `render()` now throws errors from `layout` tags instead of reporting them as uncaught asynchronous errors.
- `MapRoot` now appends extensions to names that start with a `.`, such as `.header`, like `FileSystemRoot`.

## 2.0.0-wip.2

- Rebuild the playground in Jaspr with syntax highlighting and shareable workspace links.
- Publish the documentation alongside the playground, with live examples for all 25 built-in tags, editable partials, and highlighted Dart snippets.
- Add a shared light and dark theme with more readable fonts across the docs and playground.
- Report missing templates and oversized ranges in the playground.
- Apply loop offsets and limits before allocating ranges, and validate range endpoints.

## 2.0.0-wip.1

Prerelease for the upcoming Liquify 2.0.0 release. This release aligns rendering with Shopify Liquid and can change the output of existing templates.

### Breaking Changes

- `divided_by` floors the result when both operands are integers. `default` preserves zero and uses the fallback for empty maps.
- Mixed `and` and `or` expressions group from right to left. `blank` and `empty` use distinct predicates in comparisons.
- Arrays and maps render using Shopify Liquid’s string formats, and `tablerow` emits Shopify-compatible HTML. Update output snapshots that depend on Liquify 1.x formatting.
- `sort_natural` sorts strings case-insensitively in lexicographic order. `find_index` renders empty when no item matches.

### Bug Fixes

- Treat negative `for` and `tablerow` offsets as zero, return empty descending ranges, and accept spaces around `..`.
- Support strings in `first` and `last` filters and dot notation.
- Support integer bit lookup in `has`, honor named `allow_false` in `default`, and improve decimal precision in `minus`.
- Evaluate bare `blank` and `empty` as empty strings in ordinary expressions.
- Preserve whitespace in `capture` and suppress all content inside nested comments.
- Resolve `include` partials with access to outer variables.
- Expose `forloop.name` and make updated counters visible to templates.
- Preserve `tablerow` cell output when a loop breaks and reset column metadata between rows.
- Support `offset: continue` and preserve loop indices after `continue`.
- Render `else` and `elsif` branches in `unless`.
- Align numeric coercion, modulo, and decimal arithmetic with Shopify Liquid.
- Resolve dynamic and negative indices, handle missing properties, and compare strings and maps correctly.
- Support property arguments and Shopify Liquid’s truthiness rules in collection filters.
- Handle partial bindings, seeded counters, `ifchanged`, and empty `tablerow` collections.
- Correct Unicode text filtering, escaping, and whitespace stripping.

## 1.6.1
- fix topic typo

## 1.6.0

### Browser Support
- **Make the package usable from browser builds** - Split the filesystem exports so `webdev`/browser entrypoints no longer pull in `dart:io`, allowing the package to be used more freely in the browser and in the playground.

### Bug Fixes
- **Switch date filter strftime formatting to d4_time_format** - Replaced custom `_applyStrftime()` converter with `d4_time_format` package for standard strftime specifiers. Custom `%P`, `%:z`, `%Z` (timezone name), and `%q` (ordinal suffix) specifiers are preserved via a small shim.

## 1.5.1

### Bug Fixes
- **Fix keyword word boundary parsing** - Keywords `empty`, `true`, `false`, and `nil` no longer incorrectly match prefixes of identifiers (e.g., `empty_title`, `true_value`, `false_flag`, `nil_check` now correctly parse as identifiers)

## 1.5.0

### New Features
- **Custom delimiters support** - Configure alternative template delimiters via `LiquidConfig`
  - Use ERB-style (`<% %>`, `<%= %>`), bracket-style (`[% %]`, `[[ ]]`), or any custom delimiters
  - Built-in presets: `LiquidConfig.erb` for ERB-style templates
  - Custom tags automatically support configured delimiters via `createTagStart()`, `createTagEnd()`, etc.
  - Parser caching ensures performance is not impacted when using multiple configurations

### Performance Improvements
- **92-95% reduction in parser activations** through comprehensive optimization:
  - Lookahead-based element routing (skips tag parsers for plain text)
  - Precedence-based expression parser (eliminates repeated prefix parsing)
  - Pattern-based text(), identifier(), and memberAccess() parsers
  - First-character routing in primaryTerm() (skips impossible alternatives)

### Breaking Changes
- **Custom tags using `{{ }}` syntax must now explicitly declare their delimiter type**
  
  If you have a custom tag that uses variable-style delimiters (`{{ mytag }}`), you must now override `delimiterType`:
  
  ```dart
  class MyCustomTag with CustomTagParser {
    @override
    TagDelimiterType get delimiterType => TagDelimiterType.variable;
    
    @override
    Parser parser() {
      // ... your parser implementation
    }
  }
  ```
  
  Custom tags using standard `{% %}` syntax (the default) require no changes.

### Internal Changes
- Add `TagDelimiterType` enum to distinguish custom tag delimiter styles
- Optimize parser routing based on delimiter lookahead

## 1.4.2
 - Bump dependencies

## 1.4.1
Fix: Add better handling of filtered assignments


## 1.4.0

### Liquid tag improvements
- Treat each non-empty line in `{% liquid %}` blocks as a statement
- Ignore whitespace-only lines inside `{% liquid %}` blocks
- Error on CR-only line endings in `{% liquid %}` blocks for consistent parsing behavior
- Route `{% liquid %}` output through the active buffer (works correctly inside captures)

### Output and scope semantics
- Preserve value types for single-expression tag content so numeric filters (e.g., `times`) behave correctly
- `assign` inside `for` loops now persists after the loop while keeping `forloop` and loop variables local

### Tests
- Add `{% liquid %}` shorthand syntax and whitespace handling tests
- Add capture regression coverage for `{% liquid %}` output routing

## 1.3.1
- Fix string literal parsing to correctly handle escaped quotes and characters
- Add regression tests covering render tag and evaluator behaviour with escaped strings

## 1.3.0
- Correctly check for elsif tags and not elseif
- tablerow - use seperate buffer for each row being rendered
- refactor parsers for if/case/for to better capture content in else branches etc


## 1.2.0

### 🔒 Environment-Scoped Registry
- Add environment-scoped filter and tag registration
- Add strict mode for security sandboxing
- Add `Environment.withStrictMode()` constructor
- Add Template API support for custom environments
- Add environment cloning with local registrations

### 🔧 Parser Improvements
- Fix operators to prevent invalid matches with adjacent words
- Enhance comparison, logical, and unary operator parsing
- Improve operator precedence handling

### 🏷️ Render Tag Fixes
- Fix variable scope isolation in render tags
- Prevent variable leakage to parent scope
- Add comprehensive scope isolation tests

### 📚 Documentation
- Add environment-scoped registry documentation


## 1.1.0

### 📚 Documentation
- **Complete documentation overhaul**: Added comprehensive documentation system
- **Examples documentation**: Added 5 detailed example guides covering basic usage, layouts, custom tags, drop objects, and file system integration
- **Tags documentation**: Complete reference for all 21 tags with usage patterns and examples
- **Filters documentation**: Comprehensive documentation for 68+ filters across 7 categories (array, string, math, date, HTML, URL, misc)
- **API documentation**: Structured documentation hub with cross-references and navigation

### 🧮 Filters
- **NEW**: Add `parse_json` filter for parsing JSON strings into Dart objects
- **Enhancement**: Math filters now handle null values gracefully (null treated as 0, prevents runtime type cast errors)
- **Enhancement**: Complete expression-based filters (where_exp, find_exp, group_by_exp, etc.) with proper Liquid expression evaluation
- **Enhancement**: Add missing array manipulation filters: compact, concat, push, pop, shift, unshift, reject, sum, sort_natural, group_by, has
- **Fix**: Filter arguments now support member access expressions (e.g., `append: features.size`)

### 🏗️ Core Improvements
- **Fix**: Boolean literal parsing in comparison operations (true/false now parsed as literals instead of identifiers)
- **Enhancement**: FileSystemRoot and MapRoot now have extensions and throwOnError support
- **Complete**: 100% filter test coverage with comprehensive regression tests

### 🏷️ Tags
- **NEW**: comment
- **NEW**: doc

### 🧪 Testing
- Complete test coverage for all implemented filters
- Add regression tests for boolean literal parsing
- Enhanced render tag tests

## 1.0.4
- Fix FileSystemRoot to handle null fileSystem argument safely and consistently fallback to LocalFileSystem
- Add tests for FileSystemRoot null fileSystem behavior

## 1.0.3
- Fix contains operator

## 1.0.2
- allow iterating over key value pairs in for tags

## 1.0.1
- Disable internal resolver/analyzer logging

## 1.0.0
- Layout tag support
- Async rendering support

## 1.0.0-dev.2
- **Template Enhancements:**
  - Added layout tag support with title filter.
  - Implemented template analyzer and resolver.

- **Analyzer Improvements:**
  - Initial support for a static analyzer.
  - Extensive testing and improvements in static analysis.
  - Enhanced resolver and analyzer integration.

- **Filter Enhancements:**
  - Enabled dot notation for array filters.

## 1.0.0-dev.1
- layout tag support

## 0.8.2
- Make sure we register all the missing string filters

## 0.8.1
- support elseif tags

## 0.8.0
- Start throwing exceptions when parsing fails

## 0.7.4
- For tag: make sure iterable is not null before assignment

## 0.7.3
- Truthy support for binary operators

 ## 0.7.2
- Array support

## 0.7.1
- array support

## 0.7.0
- Fix parse failure for single { character
- Better whitespace control handling
- Optional tracing and linting

## 0.6.6

- Allow identifiers with hyphens

## 0.6.5

- Member access fix

## 0.6.3

- Filtered assignment fix

## 0.6.2

- Group filters into modules

## 0.6.0

- Empty type
- MapRoot Root implementation

## 0.5.0

- Filesystem lookup
- Render tag

## 0.4.0

- Drop support

## 0.3.0

- Support floating point numbers
- Support negative numbers

## 0.2.0

- Add built in filters
## 0.1.0

- Initial version.
