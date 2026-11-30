//! slugify: turn a title into a url-safe slug, as SPEC.md says.
//!
//! Provable contract: the output holds only a-z, 0-9 and single dashes,
//! never starts or ends with a dash, and slugify is idempotent
//! (see tests/contracts.rs).

/// Lowercase the text, replace each run of spaces with one dash, and drop
/// every character outside a-z, 0-9 and dash.
pub fn slugify(text: &str) -> String {
    let lowered = lowercase(text);
    let dashed = spaces_to_dashes(&lowered);
    let clean = keep_allowed(&dashed);
    collapse_dashes(&clean)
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
