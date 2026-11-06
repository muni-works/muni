import { readFileSync } from "node:fs";
import { join } from "node:path";
import postsJson from "../../posts.json";

export interface Post {
  slug: string;
  title: string;
  subtitle: string;
  date: string;
  author: string;
  description: string;
  /** cover art id (see components/blog/covers); absent = the solar system */
  cover?: string;
  /** a draft renders under `next dev` only: never listed, never built for production */
  draft?: boolean;
}

const allPosts: Post[] = [...postsJson].sort((a, b) => b.date.localeCompare(a.date));
const showDrafts = process.env.NODE_ENV !== "production";

/** published posts: the index, the sitemap and static params never see drafts */
export const posts: Post[] = allPosts.filter((p) => !p.draft);

/** pages to render: drafts too under `next dev`, so a draft can be read before it is listed */
export const pagePosts: Post[] = showDrafts ? allPosts : posts;


export function getPost(slug: string): Post | undefined {
  return allPosts.find((p) => p.slug === slug && (showDrafts || !p.draft));
}

/** The post body, compiled from Typst by `npm run posts`. Read at build time. */
export function getPostHtml(slug: string): string {
  return readFileSync(join(process.cwd(), "src/content/posts", `${slug}.html`), "utf8");
}

export function formatDate(date: string): string {
  return new Date(`${date}T12:00:00Z`).toLocaleDateString("en-US", { year: "numeric", month: "long", day: "numeric" });
}
