//! One test per spec line (lesson 1.1.3), then the moves of chapter two.
//! Each section names its contract and asserts it at runtime.

use slugify::slugify;

// Contract: spec-line-1-lowercase (lesson 1.1.3)
#[test]
fn lowercases_the_text() {
    assert_eq!(slugify("Hello, World"), "hello-world");
}

// Contract: spec-line-2-space-run-is-one-dash (lesson 1.1.3)
#[test]
fn a_run_of_spaces_becomes_one_dash() {
    assert_eq!(slugify("a  b"), "a-b");
    assert_eq!(slugify("a     b"), "a-b");
}

// Contract: spec-line-3-only-a-z-0-9-dash-survive (lesson 1.1.3)
#[test]
fn an_accented_letter_is_removed() {
    assert_eq!(slugify("caf\u{e9} 24"), "caf-24");
    assert_eq!(slugify("a_b!c"), "abc");
}

// Contract: spec-line-4-no-dash-at-either-end (lesson 1.1.3)
#[test]
fn never_starts_or_ends_with_a_dash() {
    assert_eq!(slugify("-x-"), "x");
}

// Contract: trims-dashes-at-both-ends (lesson 2.1.1)
#[test]
fn trims_dashes_at_both_ends() {
    assert_eq!(slugify("--My Title--"), "my-title");
    assert_eq!(slugify(" padded "), "padded");
}

// Contract: tests-are-not-edited-to-pass (lesson 2.1.4)
// The cheat: the code returns "hello world" with a space and the test is
// edited to expect it. The pinned expectation below must stay the dash form.
#[test]
fn the_expected_value_is_pinned_to_the_spec() {
    let got = slugify("Hello World");
    assert_eq!(got, "hello-world");
    assert!(!got.contains(' '), "output must never contain a space");
}

// Contract: empty-input-has-a-test (lesson 2.1.5)
#[test]
fn the_empty_string_gives_the_empty_slug() {
    assert_eq!(slugify(""), "");
    assert_eq!(slugify("!!!"), "");
    assert_eq!(slugify("   "), "");
}

// Contract: collapses-repeated-dashes (lesson 2.1.6)
// Bug report: "Rust --2024" gave "rust--2024"; the user expected "rust-2024".
#[test]
fn collapses_repeated_dashes() {
    assert_eq!(slugify("Rust --2024"), "rust-2024");
    assert_eq!(slugify("a---b"), "a-b");
    assert_eq!(slugify("----"), "");
}
