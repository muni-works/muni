// Live 3D: a baked scene per size in public/scenes/<family>/<size>/scene.json (size is the sku without the
// family prefix), drawn by the vcad viewer in public/viewer/. No viewer or no scene on disk: pictures only.
import { existsSync, readFileSync } from "node:fs";
import type { Product } from "./products";

export interface SceneInfo {
  url: string;
  tools: string[];
  colorways: string[];
  /** the pose the scene was baked in, joint name → degrees, to return to after a chapter moves the arm */
  pose: Record<string, number>;
  /** the camera it was baked with: azimuth, elevation in degrees */
  view: [number, number];
}

const ids = (x: unknown): string[] =>
  Array.isArray(x) ? x.map((v) => String((v as { id?: string })?.id ?? v)) : x && typeof x === "object" ? Object.keys(x) : [];

/** one baked scene by its URL under public/ (another product's, say Lymb Pro's for a tool page) */
export const sceneAt = (url: string): SceneInfo | null => {
  const file = `public${url}`;
  if (!existsSync("public/viewer/viewer.js") || !existsSync(file)) return null;
  const man = JSON.parse(readFileSync(file, "utf8")) as {
    tools?: unknown;
    colorways?: unknown;
    joints?: { name: string; value?: number }[];
    camera?: { azimuth?: number; elevation?: number };
  };
  const pose = Object.fromEntries((man.joints ?? []).map((j) => [j.name.split("_")[0], j.value ?? 0]));
  return { url, tools: ids(man.tools), colorways: ids(man.colorways), pose, view: [man.camera?.azimuth ?? -35, man.camera?.elevation ?? 20] };
};

/** scenes[sku] for each size of the family that has one baked */
export const scenesFor = (members: Product[], family: string): Record<string, SceneInfo> =>
  Object.fromEntries(
    !existsSync("public/viewer/viewer.js")
      ? []
      : members.flatMap((m) => {
          const dir = `scenes/${family}/${m.sku.replace(`${family}-`, "")}`;
          if (!existsSync(`public/${dir}/scene.json`)) return [];
          const man = JSON.parse(readFileSync(`public/${dir}/scene.json`, "utf8")) as {
            tools?: unknown;
            colorways?: unknown;
            joints?: { name: string; value?: number }[];
            camera?: { azimuth?: number; elevation?: number };
          };
          const pose = Object.fromEntries((man.joints ?? []).map((j) => [j.name.split("_")[0], j.value ?? 0]));
          return [[m.sku, { url: `/${dir}/scene.json`, tools: ids(man.tools), colorways: ids(man.colorways), pose, view: [man.camera?.azimuth ?? -35, man.camera?.elevation ?? 20] as [number, number] }]];
        }),
  );
