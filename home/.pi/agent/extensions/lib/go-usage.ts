const GO_USAGE_URL = "https://opencode.ai/inference/go/v1/usage";
const REQUEST_TIMEOUT_MS = 10_000;

export type GoUsageWindow = {
	percent: number;
	resetAt: number;
	status: "ok" | "rate-limited";
};

export type GoUsage = {
	fiveHour: GoUsageWindow;
	weekly: GoUsageWindow;
	monthly: GoUsageWindow;
};

export type GoUsageResult =
	| { kind: "ready"; usage: GoUsage }
	| { kind: "error"; reason: string };

function isRecord(value: unknown): value is Record<string, unknown> {
	return typeof value === "object" && value !== null;
}

function parseWindow(value: unknown): GoUsageWindow | null {
	if (!isRecord(value)) return null;
	const { percent, resetsAt, status } = value;
	if (typeof percent !== "number" || !Number.isFinite(percent) || percent < 0 || percent > 100) return null;
	if (typeof resetsAt !== "string" || (status !== "ok" && status !== "rate-limited")) return null;
	const resetAt = Date.parse(resetsAt) / 1000;
	if (!Number.isFinite(resetAt)) return null;
	return { percent, resetAt, status };
}

export function parseGoUsage(value: unknown): GoUsage | null {
	if (!isRecord(value) || !isRecord(value.usage)) return null;
	const fiveHour = parseWindow(value.usage.rolling);
	const weekly = parseWindow(value.usage.weekly);
	const monthly = parseWindow(value.usage.monthly);
	if (!fiveHour || !weekly || !monthly) return null;
	return { fiveHour, weekly, monthly };
}

export async function fetchGoUsage({ apiKey, signal }: { apiKey: string; signal: AbortSignal }): Promise<GoUsageResult> {
	try {
		const response = await fetch(GO_USAGE_URL, {
			headers: { Authorization: `Bearer ${apiKey}` },
			signal: AbortSignal.any([signal, AbortSignal.timeout(REQUEST_TIMEOUT_MS)]),
			redirect: "error",
		});
		if (!response.ok) return { kind: "error", reason: `HTTP ${response.status}` };
		const raw: unknown = await response.json();
		const usage = parseGoUsage(raw);
		return usage ? { kind: "ready", usage } : { kind: "error", reason: "invalid response" };
	} catch {
		// 認証情報を含みうる例外やレスポンス本文は、フッターにもログにも流さない。
		return { kind: "error", reason: "network/timeout" };
	}
}
