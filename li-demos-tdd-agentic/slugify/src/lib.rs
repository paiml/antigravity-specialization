//! slugify: turn a title into a url-safe slug, as SPEC.md says.
//!
//! Provable contract: the output holds only a-z, 0-9 and single dashes,
//! never starts or ends with a dash, and slugify is idempotent
//! (see tests/contracts.rs).

/// Lowercase the text, replace each run of spaces with one dash, drop every
/// character outside a-z, 0-9 and dash, and trim dashes at both ends.
pub fn slugify(text: &str) -> String {
    let lowered = lowercase(text);
    let dashed = spaces_to_dashes(&lowered);
    let clean = keep_allowed(&dashed);
    let collapsed = collapse_dashes(&clean);
    trim_dashes(&collapsed)
}

fn lowercase(text: &str) -> String {
    text.to_lowercase()
}

fn spaces_to_dashes(text: &str) -> String {
    text.replace(' ', "-")
}

fn keep_allowed(text: &str) -> String {
    text.chars()
        .filter(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || *c == '-')
        .collect()
}

fn collapse_dashes(text: &str) -> String {
    let mut out = String::with_capacity(text.len());
    for c in text.chars() {
        if c == '-' && out.ends_with('-') {
            continue;
        }
        out.push(c);
    }
    out
}

fn trim_dashes(text: &str) -> String {
    text.trim_matches('-').to_string()
}

/// Runs the chapter-two lessons for real (see contracts/tdd-agentic-c2l*-v1.yaml).
pub mod lessons;
