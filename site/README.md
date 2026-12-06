# Liquify playground and documentation

The site builds the browser playground and
inline example editor from `site/web/playground`.
Jaspr Content generates the documentation from
the Markdown in `pkgs/liquify/doc`.

Use Dart 3.13 for the site build. From the repository root:

```sh
dart pub get --directory=site
bash site/build.sh
dart run dhttpd@ --path site/build/pages --host 127.0.0.1 --port 8083
```

Open `http://127.0.0.1:8083/liquify/docs/` for the documentation or
`http://127.0.0.1:8083/liquify/` for the playground.

## Add an inline example

Use a `liquid-live` code fence. Put an optional `json-live` fence immediately
after it to supply the data. Without it, the example starts with `{}`.
Keep syntax diagrams and non-runnable snippets in ordinary `liquid` fences.
The live example builds with the playground and runs against the same
Liquify checkout in the browser.

For examples that use other templates, add a `files-live` fence after the
Liquid and optional data fences. Supply a JSON object mapping template
paths to source strings. Each file gets its own editor tab and travels with
the example when opened in the playground. The main template is
`index.liquid`.
