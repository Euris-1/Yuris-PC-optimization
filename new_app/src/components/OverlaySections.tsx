"use client";

import { ArrowUpRight, RotateCcw, ShieldCheck, Zap } from "lucide-react";
import { memo } from "react";
import type { ReactNode } from "react";

const productSteps = [
  "Safe Windows layer",
  "Fortnite max FPS mode",
  "Live session optimizer",
  "One-click restore"
];

function NavBar() {
  return (
    <header className="fixed left-0 right-0 top-0 z-30 px-5 py-5 sm:px-8">
      <nav className="mx-auto flex max-w-7xl items-center justify-between">
        <a className="font-serif text-lg tracking-[-0.04em] text-white" href="#hero">
          Cold Tweaks
        </a>
        <div className="hidden items-center gap-1 rounded-full border border-white/10 bg-black/30 p-1 text-[11px] text-white/70 backdrop-blur-xl sm:flex">
          <a className="rounded-full px-4 py-2 transition hover:bg-white/10 hover:text-white" href="#problem">
            Why
          </a>
          <a className="rounded-full px-4 py-2 transition hover:bg-white/10 hover:text-white" href="#reveal">
            Flow
          </a>
          <a className="rounded-full px-4 py-2 transition hover:bg-white/10 hover:text-white" href="#features">
            Restore
          </a>
        </div>
        <a
          className="inline-flex h-9 items-center gap-2 rounded-full bg-white px-4 text-[11px] font-semibold text-black transition hover:bg-neutral-200"
          href="#cta"
        >
          Launch <ArrowUpRight aria-hidden="true" size={14} />
        </a>
      </nav>
    </header>
  );
}

function SectionShell({
  id,
  eyebrow,
  title,
  body,
  children,
  align = "left",
  large = false
}: {
  id: string;
  eyebrow: string;
  title: string;
  body: string;
  children?: ReactNode;
  align?: "left" | "right" | "center";
  large?: boolean;
}) {
  const alignClass =
    align === "center" ? "mx-auto text-center" : align === "right" ? "ml-auto text-right" : "";
  const titleClass = large
    ? "max-w-5xl font-serif text-[clamp(4.3rem,11vw,10.5rem)] font-normal leading-[0.78] tracking-[-0.055em]"
    : "max-w-4xl font-serif text-[clamp(3.6rem,8vw,8rem)] font-normal leading-[0.82] tracking-[-0.055em]";

  return (
    <section
      className="relative flex min-h-screen items-center px-5 py-28 sm:px-8 lg:px-14"
      data-scene={id}
      id={id}
    >
      <div className={`scene-copy ${alignClass}`} data-scene-copy={id}>
        <p className="mb-6 text-[10px] font-semibold uppercase tracking-[0.36em] text-white/55">{eyebrow}</p>
        <h1 className={`${titleClass} text-white`}>{title}</h1>
        <p className="mt-7 max-w-xl text-sm leading-7 text-white/62 sm:text-base">{body}</p>
        {children}
      </div>
    </section>
  );
}

function OverlaySectionsComponent() {
  return (
    <div className="relative z-10">
      <NavBar />

      <SectionShell
        body="A premium optimizer control center for competitive Fortnite players chasing stable frame pacing on 240Hz, 360Hz, and beyond."
        eyebrow="Gaming Performance System"
        id="hero"
        large
        title="Maximum FPS mode."
      >
        <div className="mt-9 flex items-center gap-3 text-[11px] uppercase tracking-[0.22em] text-white/55">
          <span>Scroll</span>
          <span className="h-px w-16 bg-white/30" />
          <span>Enter the flow</span>
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="Old tweak packs bury customers in files. This experience turns the exact game-day sequence into one clear path."
        eyebrow="The Problem"
        id="problem"
        title="No guessing before a match."
      />

      <SectionShell
        body="The customer chooses the session: apply the safe baseline, install the Fortnite profile, start live optimization, then verify."
        eyebrow="Product Reveal"
        id="reveal"
        title="One control center. One sequence."
      >
        <div className="mt-10 grid max-w-2xl grid-cols-1 gap-2 sm:grid-cols-2">
          {productSteps.map((step, index) => (
            <div
              className="flex min-h-14 items-center justify-between border-t border-white/15 bg-white/[0.025] px-1 py-4 text-sm text-white/78 backdrop-blur-sm"
              key={step}
            >
              <span>{step}</span>
              <span className="font-mono text-xs text-white/35">0{index + 1}</span>
            </div>
          ))}
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="After gaming, the restore path is visible: return paused services, close temporary optimizer processes, restore normal startup behavior, and verify the PC is back to daily mode."
        eyebrow="After Gaming"
        id="features"
        title="Restore mode is part of the product."
      >
        <div className="mt-10 flex justify-end gap-3 text-left">
          <div className="max-w-[12rem] border-t border-white/15 pt-4">
            <RotateCcw aria-hidden="true" className="mb-4 text-white/70" size={20} />
            <p className="text-sm leading-6 text-white/58">Clear end-of-session reset.</p>
          </div>
          <div className="max-w-[12rem] border-t border-white/15 pt-4">
            <ShieldCheck aria-hidden="true" className="mb-4 text-white/70" size={20} />
            <p className="text-sm leading-6 text-white/58">Safe defaults stay protected.</p>
          </div>
        </div>
      </SectionShell>

      <SectionShell
        align="center"
        body="The website should sell the feeling first, then guide the customer into the optimizer flow without confusion."
        eyebrow="Cold Tweaks"
        id="cta"
        title="Built for serious sessions."
      >
        <div className="mt-10 flex justify-center">
          <a
            className="inline-flex h-12 items-center gap-2 rounded-full bg-white px-5 text-sm font-semibold text-black transition hover:bg-neutral-200"
            href="#hero"
          >
            Replay <Zap aria-hidden="true" size={16} />
          </a>
        </div>
      </SectionShell>
    </div>
  );
}

export const OverlaySections = memo(OverlaySectionsComponent);
