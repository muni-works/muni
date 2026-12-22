// The configurator's rules for the Worker: /products/<family>/configure.json
import { listed, configurable, type Product } from "../../../lib/products";
import { setupOf } from "../../../lib/setup";

export const getStaticPaths = () =>
  listed.filter(configurable).map((p) => ({ params: { sku: p.family ?? p.sku }, props: { p } }));

export const GET = ({ props }: { props: { p: Product } }) =>
  new Response(JSON.stringify(setupOf(props.p), null, 2), { headers: { "content-type": "application/json" } });
