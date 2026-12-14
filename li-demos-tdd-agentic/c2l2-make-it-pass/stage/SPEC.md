# slugify spec

1. Lowercase the text.
2. Replace each run of spaces with one dash.
3. Remove any character that is not a letter from a to z, a digit or a dash.
4. Never start or end with a dash.

Examples: "Hello, World!" becomes "hello-world". "Rust  2024" becomes "rust-2024".
