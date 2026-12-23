export const groups = [
  { title: "rhym", items: [
    { href: "/", label: "Overview" },
  ] },
  { title: "Foundations", items: [
    { href: "/color", label: "Color" },
    { href: "/pilot-light", label: "Pilot light" },
    { href: "/type", label: "Type" },
    { href: "/grid", label: "Grid and shape" },
    { href: "/motion", label: "Motion" },
  ] },
  { title: "Components", items: [
    { href: "/components", label: "Overview" },
    { href: "/components/actions", label: "Buttons" },
    { href: "/components/inputs", label: "Inputs" },
    { href: "/components/scales", label: "Scales" },
    { href: "/components/lists", label: "Lists and tables" },
    { href: "/components/overlays", label: "Things that open" },
    { href: "/components/status", label: "Status" },
    { href: "/components/machine", label: "The arm" },
    { href: "/components/pages", label: "For pages" },
    { href: "/components/native", label: "Native" },
    { href: "/screens", label: "Three screens" },
  ] },
  { title: "Media", items: [
    { href: "/identity", label: "Identity" },
    { href: "/web", label: "Web" },
    { href: "/gui", label: "GUI" },
    { href: "/print", label: "Print" },
    { href: "/text", label: "Text" },
    { href: "/pcb", label: "PCB" },
    { href: "/industrial", label: "Industrial" },
    { href: "/3d", label: "3D" },
    { href: "/sound", label: "Video and sound" },
  ] },
] as const;
export const flat = groups.flatMap((g) => g.items.map((i) => ({ ...i, group: g.title })));
