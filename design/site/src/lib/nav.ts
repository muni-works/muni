export const groups = [
  { title: "rhym", items: [
    { href: "/", label: "Overview" },
    { href: "/decisions", label: "Decisions" },
  ] },
  { title: "Foundations", items: [
    { href: "/color", label: "Color" },
    { href: "/pilot-light", label: "Pilot light" },
    { href: "/type", label: "Type" },
    { href: "/grid", label: "Grid and shape" },
    { href: "/motion", label: "Motion" },
    { href: "/components", label: "Components" },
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
