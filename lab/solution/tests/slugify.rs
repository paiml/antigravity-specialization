use slugify_lab::slugify;

#[test]
fn lowercases_and_replaces_spaces() {
    assert_eq!(slugify("Hello World"), "hello-world");
}

#[test]
fn strips_punctuation_and_symbols() {
    assert_eq!(slugify("Hello, World!"), "hello-world");
    assert_eq!(slugify("TDD @ 100% #rust"), "tdd-100-rust");
    // Non-ASCII Kelvin sign U+212A is not an ASCII letter and must be stripped.
    assert_eq!(slugify("\u{212A}elvin"), "elvin");
}

#[test]
fn collapses_repeated_spaces_and_dashes() {
    assert_eq!(slugify("Rust   2024"), "rust-2024");
    assert_eq!(slugify("a---b -- c"), "a-b-c");
}

#[test]
fn trims_leading_and_trailing_dashes() {
    assert_eq!(slugify("  ---Lead & Trail---  "), "lead-trail");
    assert_eq!(slugify("---"), "");
}

#[test]
fn handles_empty_and_whitespace_only_input() {
    assert_eq!(slugify(""), "");
    assert_eq!(slugify("     "), "");
}

#[test]
fn contract_only_allowed_characters() {
    for sample in [
        "Hello, World!",
        "Rust  2024",
        "  --AI & Agents--  ",
        "123_456/789",
        "UPPER lower 09",
    ] {
        let out = slugify(sample);
        assert!(
            out.chars()
                .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-'),
            "disallowed char in {out:?} from {sample:?}"
        );
    }
}

#[test]
fn contract_no_double_dash_or_edge_dash() {
    for sample in [
        "---Hello---World---",
        "  a   b   c  ",
        "!!foo!!bar!!",
        "a - - - b",
    ] {
        let out = slugify(sample);
        assert!(!out.contains("--"), "double dash in {out:?}");
        assert!(!out.starts_with('-'), "leading dash in {out:?}");
        assert!(!out.ends_with('-'), "trailing dash in {out:?}");
    }
}

#[test]
fn contract_idempotent() {
    for sample in [
        "Hello, World!",
        "Rust   2024",
        "  ---Lead & Trail---  ",
        "",
        "already-a-slug-1",
    ] {
        let once = slugify(sample);
        let twice = slugify(&once);
        assert_eq!(once, twice, "not idempotent for {sample:?}");
    }
}
