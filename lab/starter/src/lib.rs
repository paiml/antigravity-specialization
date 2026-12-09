//! C2 lab starter: partial implementation of `slugify` (SPEC.md).
//!
//! Intentionally incomplete: lowercases and replaces spaces with dashes,
//! but does not remove disallowed characters, collapse consecutive dashes,
//! or trim leading/trailing dashes.

/// Turn `text` into a URL-safe slug obeying `SPEC.md`.
pub fn slugify(text: &str) -> String {
    text.to_ascii_lowercase().replace(' ', "-")
}
