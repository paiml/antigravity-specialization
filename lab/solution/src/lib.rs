//! C2 lab reference solution: complete `slugify` obeying `SPEC.md`.

/// Turn `text` into a URL-safe slug obeying `SPEC.md`:
/// lowercase, spaces to dashes, keep only `a-z`/`0-9`/`-`,
/// collapse consecutive dashes, and trim dashes from both ends.
pub fn slugify(text: &str) -> String {
    let lowered = text.to_ascii_lowercase();
    let dashed = lowered.replace(' ', "-");
    let clean: String = dashed
        .chars()
        .filter(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || *c == '-')
        .collect();
    let mut collapsed = String::with_capacity(clean.len());
    for c in clean.chars() {
        if c == '-' && collapsed.ends_with('-') {
            continue;
        }
        collapsed.push(c);
    }
    collapsed.trim_matches('-').to_string()
}
