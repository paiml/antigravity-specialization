# Coursera Labs image for C2: TDD with Google Antigravity (slugify Red-Green-Refactor).
# Digest-pinned stdlib-only Rust crate. It declares no dependencies, so `cargo test --offline`
# needs no network; the build step below only proves the starter and harness compile in the image.
# Learner container ships only starter/ (never solution/); learners run `./check.sh`
# inside the container, while `check.sh --self-test` runs in a repo checkout where
# `lab/solution/` lives.
#
# Tool manifest (all verified present below):
#   - Base image (rust:1.95-slim): sh, bash, cargo, rustc, awk, sha256sum,
#     mktemp, nice, cat, rm, dirname, pwd, chmod, cp, mkdir, printf
#   - The base image digest is an OCI index; `docker buildx imagetools inspect` on it lists
#     linux/amd64 and linux/arm64/v8 manifests, so the same tool loop applies on both arches.
# check.sh is copied root-owned and read-only into a root-owned directory, so the learner
# cannot rewrite the grader or its pinned digests; only starter/ is learner-writable. check.sh
# grades a private copy and refuses cargo config in the cargo home, which the learner can write.
FROM rust:1.95-slim@sha256:e14e87345b4d5964ddcc3491d27ee046a0f23820f340c3c1e24da6880141f7c0

ENV CARGO_TERM_COLOR=never
ENV CARGO_HOME=/home/learner/.cargo

RUN useradd -m -s /bin/bash learner \
    && mkdir -p /home/learner/.cargo \
    && chown -R learner:learner /home/learner/.cargo

# Verify every tool called by lab/check.sh is present in the image.
RUN for tool in sh bash cargo rustc awk sha256sum mktemp nice cat rm dirname pwd chmod cp mkdir printf; do \
      command -v "$tool" >/dev/null 2>&1 || { echo "missing required tool: $tool" >&2; exit 1; }; \
    done \
    && cargo --version && rustc --version

WORKDIR /home/learner/lab

COPY --chown=learner:learner starter/ ./starter/
COPY check.sh ./check.sh
COPY --chown=learner:learner README.md ./README.md
# Coursera Labs VS Code setting to open README.md in markdown preview.
COPY --chown=learner:learner .vscode/ ./.vscode/

RUN chmod 555 /home/learner/lab/check.sh

USER learner

# Compile starter + test harness offline (must succeed; never swallows errors).
RUN cd /home/learner/lab/starter && cargo test --offline --no-run && rm -rf target
