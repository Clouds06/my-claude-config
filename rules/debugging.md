When debugging UI/CSS issues, do NOT attempt multiple speculative fixes in sequence. Instead, ask the user to describe or screenshot the exact behavior first, then propose ONE targeted approach before making changes.

When encountering errors, ask the user for clarification about the error source before attempting fixes. Do not assume which command or process caused an error.

Before making any changes, list your top 2-3 hypotheses ranked by likelihood with supporting evidence. Wait for confirmation before investigating.

When debugging unfamiliar modules or complex issues, first use sub-agents to explore the relevant codebase (search for related handlers, patterns, and dependencies), then report findings with file paths and a summary before making any changes.

When multiple hypotheses exist, spawn parallel sub-agents to investigate each hypothesis simultaneously rather than trying them one by one. Each agent reports back evidence and confidence level, then pick the most likely root cause before fixing.

If a fix attempt fails twice, stop and summarize: what has been tried, what was learned, and what the remaining hypotheses are. Re-evaluate the direction with the user before continuing. If the issue turns out to involve multiple files or unfamiliar modules, suggest running /analyze first.
