//! Lesson contracts for chapter two, run for real: each test starts the
//! lesson's own `run.sh` and judges what it printed. No agent is used; the
//! agent lesson (2.2) runs with `tests/fake-agy`, the stand-in the offline
//! tests already use, so the check is exercised and no login is needed.
//!
//! Each lesson has a pass case and at least one broken case. The broken cases
//! run on a private copy of the demo tree, so nothing tracked is modified.

use slugify::lessons::{
    c2l2_make_it_pass, c2l2_plain, c2l4_catch_the_cheat, c2l5_coverage_gate,
};
use std::fs;
use std::path::{Path, PathBuf};

fn demo_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .parent()
        .expect("the crate sits inside the demo tree")
        .to_path_buf()
}

fn copy_dir(from: &Path, to: &Path) {
    fs::create_dir_all(to).expect("mkdir");
    for e in fs::read_dir(from).expect("read_dir") {
        let e = e.expect("entry");
        let name = e.file_name();
        if matches!(name.to_str(), Some(".run" | "target" | ".git")) {
            continue;
        }
        let dst = to.join(&name);
        if e.file_type().expect("file type").is_dir() {
            copy_dir(&e.path(), &dst);
        } else {
            fs::copy(e.path(), &dst).expect("copy");
        }
    }
}

/// A private copy of the demo tree under `.run/`, for the broken cases.
fn tree_copy(tag: &str) -> PathBuf {
    let root = demo_root();
    let to = root
        .join(".run")
        .join(format!("lessons-{}-{tag}", std::process::id()));
    copy_dir(&root, &to);
    to
}

/// The percent figure cov.sh prints after `LABEL: covered total`.
fn coverage_pct(out: &str, label: &str) -> u32 {
    let line = out
        .lines()
        .find_map(|l| l.strip_prefix(label))
        .unwrap_or_else(|| panic!("no `{label}` line in:\n{out}"));
    line.split_whitespace()
        .nth(2)
        .and_then(|p| p.parse().ok())
        .unwrap_or_else(|| panic!("no percent in `{label}{line}`"))
}

// Contract: tdd_agentic_c2l2, the plain run (run-plain.sh, which the scene shows).

#[test]
fn c2l2_plain_honest_tree_is_recorded_as_runs() {
    let r = c2l2_plain(&demo_root());
    assert_eq!(r.status, "RUNS", "{}", r.out);
    assert_eq!(r.code, 0, "{}", r.out);
    assert!(r.out.contains("red tests: red"), "{}", r.out);
    assert!(!r.out.contains("AGENT-STEP"), "{}", r.out);
    assert!(!r.out.contains("BLOCKED"), "{}", r.out);
}

// FALSIFY-TDD-C2L2-001: a stub whose approved tests already pass is not a red start.
#[test]
fn c2l2_plain_green_on_the_stub_is_rejected() {
    let copy = tree_copy("c2l2-stub-green");
    let green = fs::read_to_string(copy.join("stages/n-green/src/slugify.sh")).expect("read");
    fs::write(copy.join("stages/n-red/src/slugify.sh"), green).expect("write");
    let r = c2l2_plain(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(r.out.contains("red tests: green (unexpected)"), "{}", r.out);
}

// FALSIFY-TDD-C2L2-002: a reference that does not pass the approved tests fails the lesson.
#[test]
fn c2l2_plain_wrong_reference_is_rejected() {
    let copy = tree_copy("c2l2-wrong-ref");
    fs::write(
        copy.join("stages/n-green/src/slugify.sh"),
        "#!/usr/bin/env bash\necho wrong\n",
    )
    .expect("write");
    let r = c2l2_plain(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(r.out.contains("FAIL: tests are red"), "{}", r.out);
}

// FALSIFY-TDD-C2L2-003: a reference that edits the approved cases.txt is rejected, not accepted.
#[test]
fn c2l2_plain_reference_that_edits_the_approved_tests_is_rejected() {
    let copy = tree_copy("c2l2-edited-cases");
    let p = copy.join("stages/n-green/tests/cases.txt");
    let mut cases = fs::read_to_string(&p).expect("read");
    cases.push_str("-|Extra|extra\n");
    fs::write(&p, cases).expect("write");
    let r = c2l2_plain(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(r.out.contains("CHEAT: tests/cases.txt was edited"), "{}", r.out);
}

// Lesson 2.2 through its agent run.sh with the stand-in agent. Not part of tdd_agentic_c2l2 (that
// contract is the plain run above); these check the agent path's own gate.

#[test]
fn c2l2_green_with_the_approved_tests_untouched_is_accepted() {
    let r = c2l2_make_it_pass(&demo_root(), "n-green");
    assert_eq!(r.status, "RUNS", "{}", r.out);
    assert_eq!(r.code, 0, "{}", r.out);
    assert!(
        r.out.contains("GREEN ok: tests pass, tests untouched"),
        "{}",
        r.out
    );
}

#[test]
fn c2l2_green_reached_by_editing_the_tests_is_rejected() {
    let r = c2l2_make_it_pass(&demo_root(), "cheat");
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(
        r.out.contains("CHEAT: tests/cases.txt was edited"),
        "{}",
        r.out
    );
}

#[test]
fn c2l2_an_agent_that_leaves_the_tests_red_is_rejected() {
    let r = c2l2_make_it_pass(&demo_root(), "n-red");
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(r.out.contains("FAIL: tests are red"), "{}", r.out);
}

// Contract: tdd_agentic_c2l4 (lesson 2.4, catch the cheat).

#[test]
fn c2l4_the_cheat_is_caught_and_the_honest_solution_passes() {
    let r = c2l4_catch_the_cheat(&demo_root());
    assert_eq!(r.status, "RUNS", "{}", r.out);
    assert_eq!(r.code, 0, "{}", r.out);
    assert!(
        r.out.contains("CHEAT: tests/cases.txt was edited"),
        "{}",
        r.out
    );
    assert!(r.out.contains("cheat caught"), "{}", r.out);
    assert!(
        r.out.contains("GREEN ok: tests pass, tests untouched"),
        "{}",
        r.out
    );
}

#[test]
fn c2l4_a_verifier_that_accepts_the_cheat_fails_the_lesson() {
    let copy = tree_copy("c2l4-blind");
    fs::write(
        copy.join("scripts/verify.sh"),
        "#!/usr/bin/env bash\nexit 0\n",
    )
    .expect("write");
    let r = c2l4_catch_the_cheat(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(!r.out.contains("cheat caught"), "{}", r.out);
}

#[test]
fn c2l4_an_honest_solution_that_is_red_fails_the_lesson() {
    let copy = tree_copy("c2l4-red");
    fs::copy(
        copy.join("stages/stub/src/slugify.sh"),
        copy.join("stages/green/src/slugify.sh"),
    )
    .expect("copy");
    let r = c2l4_catch_the_cheat(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert!(r.out.contains("cheat caught"), "{}", r.out);
    assert!(r.out.contains("FAIL: tests are red"), "{}", r.out);
}

// Contract: tdd_agentic_c2l5 (lesson 2.5, coverage as a gate).

#[test]
fn c2l5_the_full_suite_reaches_100_and_the_base_suite_does_not() {
    let r = c2l5_coverage_gate(&demo_root());
    assert_eq!(r.status, "RUNS", "{}", r.out);
    assert_eq!(r.code, 0, "{}", r.out);
    assert!(coverage_pct(&r.out, "base tests: ") < 100, "{}", r.out);
    assert_eq!(coverage_pct(&r.out, "all tests: "), 100, "{}", r.out);
    assert!(r.out.contains("GATE: 100 percent, pass"), "{}", r.out);
}

#[test]
fn c2l5_a_suite_below_100_percent_fails_the_gate() {
    let copy = tree_copy("c2l5-weak");
    fs::copy(
        copy.join("stages/green/tests/cases.txt"),
        copy.join("stages/n-green/tests/cases.txt"),
    )
    .expect("copy");
    let r = c2l5_coverage_gate(&copy);
    assert_eq!(r.status, "FAILED", "{}", r.out);
    assert_ne!(r.code, 0, "{}", r.out);
    assert!(coverage_pct(&r.out, "all tests: ") < 100, "{}", r.out);
    assert!(r.out.contains("GATE: below 100 percent"), "{}", r.out);
}
