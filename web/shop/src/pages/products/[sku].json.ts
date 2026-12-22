import { products } from "../../lib/products";
import { productJson } from "../../lib/machine";
import type { Product } from "../../lib/products";
export const getStaticPaths = () => products.map((p) => ({ params: { sku: p.sku }, props: { p } }));
export const GET = ({ props }: { props: { p: Product } }) =>
  new Response(JSON.stringify(productJson(props.p), null, 2), { headers: { "content-type": "application/json" } });
