"use client";

import { useEffect } from "react";

// Marks a post figure `is-in-view` the first time it scrolls into view, so post.css can
// start a figure's one-shot motion then instead of at page load. Nothing else.
export function FigureInView() {
  useEffect(() => {
    const io = new IntersectionObserver(
      (entries) => {
        for (const e of entries) {
          if (!e.isIntersecting) continue;
          e.target.classList.add("is-in-view");
          io.unobserve(e.target);
        }
      },
      { threshold: 0.4 },
    );
    document.querySelectorAll(".post figure[id]").forEach((f) => io.observe(f));
    return () => io.disconnect();
  }, []);
  return null;
}
