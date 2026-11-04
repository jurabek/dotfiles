Verify the main agent's work (verification cycle <CYCLE>, <TIMESTAMP>).

SESSION_FILE: <SESSION_FILE>
SESSION_FILE_START_LINE: <SESSION_FILE_START_LINE>
SESSION_FILE_END_LINE: <SESSION_FILE_END_LINE>

## Original user request (ground truth)

<USER_PROMPT>

## Instructions

- Read only that slice: `read` with `offset = <SESSION_FILE_START_LINE>`, `limit = <SESSION_FILE_LIMIT>`. If a line is truncated, use `sed -n '<N>p' <file> | jq ...`.
- The slice is JSONL session events: the user request, the main agent's tool calls/results, and its final message. It may also contain earlier verifier reports and the fixes made for them; verify the final state.
- Verify against what the user *asked for*, not just what the main agent *claimed*. Extra unrequested work is not a failure; requested work that was claimed but not done IS.
- If the request was only a question with no checkable claims, report `STATUS: verified`, `CONFIDENCE: VERIFIED`, zero claims.
- Your report goes back to the main agent. If STATUS is failed, it will apply your fix instructions and you will run again.
- End with exactly one `## Report` block.
