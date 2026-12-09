# slugify spec

1. Lowercase ASCII letters (`A`–`Z` to `a`–`z`).
2. Replace each run of spaces with one dash.
3. Remove any character that is not a letter from `a` to `z`, a digit `0` to `9`, or a dash `-`.
4. Never emit consecutive dashes (`--`) and never start or end with a dash.

Examples:
- `"Hello, World!"` -> `"hello-world"`
- `"Rust  2024"` -> `"rust-2024"`
- `"  ---Lead & Trail---  "` -> `"lead-trail"`
- `""` -> `""`
