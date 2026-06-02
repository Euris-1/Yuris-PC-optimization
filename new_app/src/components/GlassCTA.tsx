"use client";

import type { ReactNode } from "react";

interface GlassCTAProps {
  children: ReactNode;
  href: string;
  external?: boolean;
  primary?: boolean;
  ariaLabel?: string;
}

const base =
  "inline-flex min-h-12 items-center justify-center gap-2 rounded-full px-5 text-sm font-semibold transition focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-cyan-200 active:scale-[0.98]";

export function GlassCTA({ children, href, external = false, primary = false, ariaLabel }: GlassCTAProps) {
  const className = primary
    ? `${base} bg-white text-black shadow-[0_0_44px_rgba(0,213,255,0.14)] hover:bg-cyan-100`
    : `${base} border border-white/14 bg-white/[0.055] text-white/80 backdrop-blur-xl hover:border-cyan-200/35 hover:bg-cyan-200/10 hover:text-white`;

  return (
    <a
      aria-label={ariaLabel}
      className={className}
      href={href}
      rel={external ? "noreferrer" : undefined}
      target={external ? "_blank" : undefined}
    >
      {children}
    </a>
  );
}
