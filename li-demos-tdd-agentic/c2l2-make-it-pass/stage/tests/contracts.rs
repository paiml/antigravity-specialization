//! Property checks, stdlib only: a seeded generator, no dependency.
//! Every contract is named and asserted at runtime (lessons 2.1.3 and 2.1.6).

use slugify::slugify;

struct Lcg(u64);

impl Lcg {
    fn next(&mut self) -> u64 {
        self.0 = self
            .0
            .wrapping_mul(6364136223846793005)
            .wrapping_add(1442695040888963407);
        self.0 >> 33
    }
    fn text(&mut self) -> String {
        const POOL: &[char] = &[
            'a', 'Z', 'q', '0', '9', ' ', ' ', '-', '-', '!', '_', '\u{e9}', '\t', 'X',
        ];
        let len = (self.next() % 24) as usize;
        (0..len)
            .map(|_| POOL[(self.next() % POOL.len() as u64) as usize])
            .collect()
    }
}

fn inputs() -> Vec<String> {
    let mut g = Lcg(2024);
    (0..2000).map(|_| g.text()).collect()
}

// Contract: output-alphabet (lesson 1.1.3): only a-z, 0-9 and dash appear.
#[test]
fn output_alphabet() {
    for s in inputs() {
        let out = slugify(&s);
        assert!(
            out.chars()
                .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-'),
            "bad alphabet for {s:?}: {out:?}"
        );
    }
}

// Contract: no-dash-at-ends-and-no-double-dash (lessons 2.1.1 and 2.1.6).
#[test]
fn no_dash_at_ends_and_no_double_dash() {
    for s in inputs() {
        let out = slugify(&s);
        assert!(
            !out.starts_with('-') && !out.ends_with('-'),
            "{s:?} -> {out:?}"
        );
        assert!(!out.contains("--"), "{s:?} -> {out:?}");
    }
}

// Contract: idempotent (lesson 2.1.3): refactoring must not change behavior,
// and a slug is a fixed point of slugify.
#[test]
fn idempotent() {
    for s in inputs() {
        let once = slugify(&s);
        assert_eq!(slugify(&once), once, "not a fixed point for {s:?}");
    }
}

// Contract: refactor-keeps-behavior (lesson 2.1.3): the helper-free reference
// below is the pre-refactor shape; the refactored function must agree with it.
fn reference(text: &str) -> String {
    let mut out = String::new();
    for c in text.to_lowercase().chars() {
        let c = if c == ' ' { '-' } else { c };
        if c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-' {
            if c == '-' && out.ends_with('-') {
                continue;
            }
            out.push(c);
        }
    }
    out.trim_matches('-').to_string()
}

#[test]
fn refactor_keeps_behavior() {
    for s in inputs() {
        assert_eq!(slugify(&s), reference(&s), "input {s:?}");
    }
}
