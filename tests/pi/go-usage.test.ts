import assert from "node:assert/strict";
import { test } from "node:test";
import { fetchGoUsage, parseGoUsage } from "../../home/.pi/agent/extensions/lib/go-usage.ts";

function usageResponse() {
	return {
		usage: {
			rolling: { status: "ok", percent: 23, resetsAt: "2026-12-05T15:00:00.000Z" },
			weekly: { status: "rate-limited", percent: 100, resetsAt: "2026-12-07T00:00:00.000Z" },
			monthly: { status: "ok", percent: 12, resetsAt: "2027-01-05T00:00:00.000Z" },
		},
	};
}

test("official usage response preserves all three shared quota meters", () => {
	assert.deepEqual(parseGoUsage(usageResponse()), {
		fiveHour: { status: "ok", percent: 23, resetAt: 1796482800 },
		weekly: { status: "rate-limited", percent: 100, resetAt: 1796601600 },
		monthly: { status: "ok", percent: 12, resetAt: 1799107200 },
	});
});

test("invalid or incomplete quota data is not reported as zero usage", () => {
	for (const raw of [null, {}, { usage: {} }, { usage: { rolling: usageResponse().usage.rolling } }]) {
		assert.equal(parseGoUsage(raw), null);
	}
	for (const percent of [-1, 101, NaN, Infinity, "23", null]) {
		const raw = usageResponse();
		assert.equal(parseGoUsage({ usage: { ...raw.usage, rolling: { ...raw.usage.rolling, percent } } }), null);
	}
	for (const patch of [{ status: "unknown" }, { resetsAt: "not-a-date" }, { resetsAt: null }]) {
		const raw = usageResponse();
		assert.equal(parseGoUsage({ usage: { ...raw.usage, monthly: { ...raw.usage.monthly, ...patch } } }), null);
	}
});

test("fetch uses the official API with Bearer auth and parses its response", async (t) => {
	t.mock.method(globalThis, "fetch", async (url: string, init: RequestInit) => {
		assert.equal(url, "https://opencode.ai/inference/go/v1/usage");
		assert.deepEqual(init.headers, { Authorization: "Bearer test-key" });
		assert.equal(init.redirect, "error");
		assert.ok(init.signal instanceof AbortSignal);
		return Response.json(usageResponse());
	});
	const result = await fetchGoUsage({ apiKey: "test-key", signal: new AbortController().signal });
	assert.equal(result.kind, "ready");
	if (result.kind === "ready") assert.equal(result.usage.weekly.percent, 100);
});

test("API failures are distinguishable from usage and never leak credentials or response bodies", async (t) => {
	const options = { apiKey: "secret-test-key", signal: new AbortController().signal };
	for (const status of [401, 403, 429, 500]) {
		t.mock.method(globalThis, "fetch", async () => new Response("private response", { status }));
		assert.deepEqual(await fetchGoUsage(options), { kind: "error", reason: `HTTP ${status}` });
	}
	t.mock.method(globalThis, "fetch", async () => Response.json({ usage: {} }));
	assert.deepEqual(await fetchGoUsage(options), { kind: "error", reason: "invalid response" });
	t.mock.method(globalThis, "fetch", async () => { throw new Error("secret-test-key"); });
	assert.deepEqual(await fetchGoUsage(options), { kind: "error", reason: "network/timeout" });
});
