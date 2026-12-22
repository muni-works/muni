import { catalogJson } from "../lib/machine";
export const GET = () => new Response(JSON.stringify(catalogJson(), null, 2), { headers: { "content-type": "application/json" } });
