"use client";

import { useEffect, useState } from "react";
import { MuniLogo } from "./MuniLogo";

/** one step of the path after the logo: a link, the page itself (no href), or a switcher between siblings */
export interface Crumb {
  label: string;
  href?: string;
  menu?: { label: string; href: string; note?: string; count?: number; current?: boolean }[];
}

const LINKS = [
  { href: "/research/vision", label: "Vision" },
  { href: "/research", label: "Research" },
  { href: "/products", label: "Shop" },
];

// One row, shared by the Next site and the shop (web/shop), so links are plain <a>, not next/link.
// A page deep in a section passes its path (crumbs) and the section (current); the path sits after the
// logo as muni / Shop / Tools, and its last step can open a switcher to the steps beside it.
export function FloatingHeader({ crumbs = [], current }: { crumbs?: Crumb[]; current?: string } = {}) {
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    function onScroll() {
      setScrolled(window.scrollY > 60);
    }
    window.addEventListener("scroll", onScroll, { passive: true });
    onScroll();
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  return (
    <header className={`site-nav ${scrolled ? "site-nav-scrolled" : ""} ${crumbs.length ? "site-nav-deep" : ""}`}>
      <div className="site-nav-inner">
        <nav className="site-nav-path" aria-label="Path">
          <a href="/" className="site-nav-brand" aria-label="Home">
            <MuniLogo className="site-nav-logo" />
          </a>
          {crumbs.map((c) => (
            <span className="site-nav-step" key={c.label}>
              <span className="site-nav-sep" aria-hidden="true">/</span>
              {c.menu ? (
                <details className="site-nav-switch">
                  <summary className="site-nav-crumb" aria-current={c.href ? undefined : "page"}>
                    {c.label}
                    <svg className="site-nav-chev" viewBox="0 0 10 6" aria-hidden="true">
                      <path d="M1 1l4 4 4-4" />
                    </svg>
                  </summary>
                  <div className="site-nav-menu">
                    {c.menu.map((m) => (
                      <a key={m.href} href={m.href} aria-current={m.current ? "page" : undefined}>
                        <span className="site-nav-menu-name">{m.label}</span>
                        {m.count !== undefined && <span className="site-nav-menu-count">{m.count}</span>}
                        {m.note && <span className="site-nav-menu-note">{m.note}</span>}
                      </a>
                    ))}
                  </div>
                </details>
              ) : c.href ? (
                <a className="site-nav-crumb" href={c.href}>{c.label}</a>
              ) : (
                <span className="site-nav-crumb" aria-current="page">{c.label}</span>
              )}
            </span>
          ))}
        </nav>

        <nav className="site-nav-right" aria-label="Main navigation">
          {LINKS.map((l) => (
            <a key={l.href} href={l.href} className="site-nav-link" aria-current={current === l.label ? "true" : undefined}>
              {l.label}
            </a>
          ))}
          <a href="https://github.com/muni-works/muni" className="site-nav-link" target="_blank" rel="noopener noreferrer">Code</a>
        </nav>
      </div>
    </header>
  );
}
