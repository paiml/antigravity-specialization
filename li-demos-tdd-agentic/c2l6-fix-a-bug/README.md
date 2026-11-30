# c2l6-fix-a-bug (lesson 2.1.6)

Bug report #216 (`BUG-REPORT.md`) against the slugify crate as it was before the fix (`stage/`: no dash
collapse, no regression test). `setup.sh WORKDIR` stages it as a git repo. Expected run: the existing
suite is 7/7 green; with the regression test added, `cargo test` fails with `left: "rust---2024"`,
`right: "rust-2024"`; the smallest fix collapses runs of dashes (see `../slugify/src/lib.rs`).
`scene.term.toml` records the narrated take: report, agy writes the test, red, agy fixes, all green, commit.
