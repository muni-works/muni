// The checks every public form shares: an email check, the honeypot, Turnstile, and at most 10
// submissions an hour per network (the ip is hashed with a daily salt and kept a day, in `form_hits`).
import { page, type Env } from "./shared";

export const validEmail = (s: string) => s.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(s);
export const now = () => new Date().toISOString();
export const hex = (bytes: Uint8Array) => [...bytes].map((b) => b.toString(16).padStart(2, "0")).join("");
const sha = async (s: string) => hex(new Uint8Array(await crypto.subtle.digest("SHA-256", new TextEncoder().encode(s))));

const turnstile = async (env: Env, token: string, ip: string | null) => {
  if (!env.TURNSTILE_SECRET || !token) return false;
  const form = new FormData();
  form.append("secret", env.TURNSTILE_SECRET);
  form.append("response", token);
  if (ip) form.append("remoteip", ip);
  const res = await fetch("https://challenges.cloudflare.com/turnstile/v0/siteverify", { method: "POST", body: form });
  return ((await res.json()) as { success?: boolean }).success === true;
};

/** Turnstile and the rate limit. Returns an error page, or null when the request may go on. */
export async function guard(req: Request, env: Env, token: string): Promise<Response | null> {
  const ip = req.headers.get("cf-connecting-ip");
  if (!(await turnstile(env, token, ip)))
    return page(403, "One more check", "The check that you're a person didn't pass. Go back, wait for it to finish, and try again.");
  const ipKey = await sha(`${ip ?? "?"}|${now().slice(0, 10)}|${env.TURNSTILE_SECRET}`);
  const hourAgo = new Date(Date.now() - 3600e3).toISOString();
  const recent = await env.DB!.prepare("SELECT count(*) AS n FROM form_hits WHERE ip = ? AND at > ?").bind(ipKey, hourAgo).first<{ n: number }>();
  if ((recent?.n ?? 0) >= 10) return page(429, "Too many from here", "Too many from this network just now. Try again in an hour.");
  await env.DB!.batch([
    env.DB!.prepare("INSERT INTO form_hits (ip, at) VALUES (?, ?)").bind(ipKey, now()),
    env.DB!.prepare("DELETE FROM form_hits WHERE at < ?").bind(new Date(Date.now() - 864e5).toISOString()),
  ]);
  return null;
}
