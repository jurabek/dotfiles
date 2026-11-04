// Verifier: after a settled main-agent run that touched files (write/edit/bash), launch the
// `verifier` agent (~/.pi/agent/agents/verifier.md) through pi-subagents' in-process RPC.
// pi-subagents shows its progress (async widget / FleetView) and, when it finishes, hands the
// report to the main agent, which applies the fix instructions; that fix run re-triggers
// verification, up to MAX_CYCLES per user request.
// Commands: /verify [what to check], /verifier on|off.

import { randomUUID } from "node:crypto";
import * as fs from "node:fs";
import * as path from "node:path";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const MAX_CYCLES = 3;
const MUTATING_TOOLS = new Set(["write", "edit", "bash"]);

export default function (pi: ExtensionAPI) {
	// Never verify from inside a subagent child (e.g. the verifier itself in the async runner).
	if (process.env.PI_SUBAGENT_CHILD) return;

	let enabled = true;
	let cycles = 0; // verifier launches for the current user request
	let dirty = false; // main agent ran a possibly-mutating tool since the last launch

	const readLines = (file: string) => {
		try {
			return fs.readFileSync(file, "utf8").split("\n").filter(Boolean);
		} catch {
			return [];
		}
	};
	// Last real user request in the session file, so this survives /reload and resume.
	const lastRequest = (lines: string[]) => {
		for (let i = lines.length - 1; i >= 0; i--) {
			let e: any;
			try {
				e = JSON.parse(lines[i]);
			} catch {
				continue;
			}
			if (e.type !== "message" || e.message?.role !== "user") continue;
			const c = e.message.content;
			const text = typeof c === "string" ? c : (c ?? []).map((p: any) => p.text ?? "").join("\n");
			if (text.trim()) return { line: i + 1, text };
		}
	};

	pi.registerCommand("verifier", {
		description: "Toggle automatic verification after each run: /verifier on|off",
		handler: async (args, ctx) => {
			const a = args.trim();
			enabled = a === "on" || a === "off" ? a === "on" : !enabled;
			ctx.ui.notify(`Auto verifier ${enabled ? "enabled" : "disabled"}`, "info");
		},
	});

	pi.registerCommand("verify", {
		description: "Run the verifier subagent now: /verify (last request) or /verify <what to check> (whole session)",
		handler: async (args, ctx) => {
			cycles = 0;
			launch(ctx, args.trim(), true);
		},
	});

	pi.on("input", (event) => {
		if (event.source !== "extension") cycles = 0; // a new user request
	});

	pi.on("tool_execution_start", (event) => {
		if (MUTATING_TOOLS.has(event.toolName)) dirty = true;
	});

	pi.on("agent_settled", async (event, ctx) => {
		// hasUI: only interactive/RPC sessions. dirty: skip pure Q&A and the turn that just read a passing report.
		if (!enabled || event.aborted || !ctx.hasUI || !dirty) return;
		if (cycles >= MAX_CYCLES) {
			ctx.ui.notify(`Verifier: ${MAX_CYCLES} cycles reached for this request; run /verify to check again.`, "warning");
			return;
		}
		launch(ctx, "", false);
	});

	function launch(ctx: ExtensionContext, what: string, manual: boolean) {
		const file = ctx.sessionManager.getSessionFile();
		if (!file) return ctx.ui.notify("Verifier needs a saved session file.", "warning");
		const lines = readLines(file);
		const req = lastRequest(lines);
		const userPrompt = what || req?.text;
		const startLine = what ? 1 : req?.line;
		if (!userPrompt || !startLine) {
			if (manual) ctx.ui.notify("Verifier: no user request found. Use /verify <what to check>.", "warning");
			return;
		}
		dirty = false;
		cycles++;

		const vars: Record<string, string> = {
			CYCLE: `${cycles}/${MAX_CYCLES}`,
			TIMESTAMP: new Date().toISOString(),
			SESSION_FILE: file,
			SESSION_FILE_START_LINE: String(startLine),
			SESSION_FILE_END_LINE: String(lines.length),
			SESSION_FILE_LIMIT: String(lines.length - startLine + 1),
			USER_PROMPT: userPrompt,
		};
		// Single pass so placeholders inside USER_PROMPT are not re-expanded.
		const task = fs
			.readFileSync(path.join(__dirname, "cycle.md"), "utf8")
			.replace(/<([A-Z_]+)>/g, (m, k) => vars[k] ?? m);

		const requestId = randomUUID();
		const timer = setTimeout(() => {
			off();
			ctx.ui.notify("Verifier: pi-subagents did not answer. Is it installed and loaded?", "error");
		}, 10_000);
		const off = pi.events.on(`subagents:rpc:v1:reply:${requestId}`, (reply: any) => {
			clearTimeout(timer);
			off();
			if (reply?.success) ctx.ui.notify(`Verifier subagent started (cycle ${vars.CYCLE}).`, "info");
			else ctx.ui.notify(`Verifier failed to start: ${reply?.error?.message ?? "unknown error"}`, "error");
		});
		pi.events.emit("subagents:rpc:v1:request", {
			version: 1,
			requestId,
			method: "spawn",
			params: { agent: "verifier", task, context: "fresh", cwd: ctx.cwd },
		});
	}
}
