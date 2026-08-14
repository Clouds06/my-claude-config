When work is handed to a sub-agent, or to a long autonomous run, define a **checkable acceptance artifact** before starting — something a human can grade against a source of truth, not a claim of success.

- Name what the artifact is: a per-requirement pass/deviate table, a test run, a screenshot diff, a compliance checklist against a written spec.
- Deviations must be reported as deviations, with the reason. A run that reports "done, looks good" cannot be reviewed and has to be redone.
- If a target exists (a spec, a reference image, an API contract), pass it verbatim rather than paraphrasing it. Paraphrase is where the requirement quietly changes.
- Silent truncation is a defect: if coverage was bounded (top-N only, sampling, retries skipped), say what was dropped.

The failure this prevents: an agent that returns confident prose, and a reviewer who has no way to tell whether it did the work.
