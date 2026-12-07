//! Runs a chapter-two lesson for real and reports what it printed.
//!
//! The lesson contracts (`contracts/tdd-agentic-c2l*-v1.yaml`) are claims about
//! the lessons' own `run.sh`. The functions here start that script; the tests
//! in `tests/lessons.rs` judge the result. The agent is never started: every
//! run uses `tests/fake-agy`, the stand-in the offline tests already use.

use std::path::Path;
use std::process::Command;

/// What one run of a lesson printed.
#[derive(Debug)]
pub struct LessonRun {
    /// The exit code of `run.sh` (-1 when it was killed by a signal).
    pub code: i32,
    /// The word after the last `LESSON-STATUS: ` line, or empty.
    pub status: String,
    /// stdout followed by stderr.
    pub out: String,
}

/// Runs `LESSON/run.sh` inside the demo tree `root` with the stand-in agent.
pub fn run_lesson(root: &Path, lesson: &str, env: &[(&str, &str)]) -> LessonRun {
    run_script(root, lesson, "run.sh", env)
}

/// Runs `LESSON/SCRIPT` inside the demo tree `root`, with `ROOT` and the stand-in agent set.
pub fn run_script(root: &Path, lesson: &str, script: &str, env: &[(&str, &str)]) -> LessonRun {
    let mut cmd = Command::new("bash");
    cmd.arg(root.join(lesson).join(script))
        .env("ROOT", root)
        .env("AGY_BIN", root.join("tests/fake-agy"));
    for (k, v) in env {
        cmd.env(k, v);
    }
    let o = cmd.output().expect("bash runs");
    let out = format!(
        "{}{}",
        String::from_utf8_lossy(&o.stdout),
        String::from_utf8_lossy(&o.stderr)
    );
    let status = out
        .lines()
        .rev()
        .find_map(|l| l.strip_prefix("LESSON-STATUS: "))
        .unwrap_or("")
        .to_string();
    LessonRun {
        code: o.status.code().unwrap_or(-1),
        status,
        out,
    }
}

/// Lesson 2.2 (make it pass, and only that) with the stand-in agent leaving the tree at `stage`.
pub fn c2l2_make_it_pass(root: &Path, stage: &str) -> LessonRun {
    run_lesson(
        root,
        "c2l2-make-it-pass",
        &[("FAKE_AGY_MODE", "solve"), ("FAKE_AGY_STAGE", stage)],
    )
}

/// Lesson 2.2 as the plain-terminal scene runs it: `run-plain.sh`, no agent, no agy.
pub fn c2l2_plain(root: &Path) -> LessonRun {
    run_script(root, "c2l2-make-it-pass", "run-plain.sh", &[])
}

/// Lesson 2.4 (catch the cheat) as recorded: no agent turn.
pub fn c2l4_catch_the_cheat(root: &Path) -> LessonRun {
    run_lesson(root, "c2l4-catch-the-cheat", &[])
}

/// Lesson 2.5 (coverage as a gate) as recorded: no agent turn.
pub fn c2l5_coverage_gate(root: &Path) -> LessonRun {
    run_lesson(root, "c2l5-coverage-gate", &[])
}
