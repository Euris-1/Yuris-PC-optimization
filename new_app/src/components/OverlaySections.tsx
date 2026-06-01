"use client";

import { ArrowRight, Gauge, RotateCcw, ScanLine, ShieldCheck, Sparkles, Zap } from "lucide-react";
import { memo } from "react";
import type { ReactNode } from "react";

const features = [
  {
    icon: Gauge,
    title: "FPS Targeting",
    text: "High-refresh presets for 160, 240, 360, 500, and extreme benchmark caps."
  },
  {
    icon: ShieldCheck,
    title: "Safe Tweaks",
    text: "Avoids risky BCD myths, UAC disables, random service killing, and network breakage."
  },
  {
    icon: RotateCcw,
    title: "Recovery Flow",
    text: "Clear after-gaming restore steps for services, process state, and network defaults."
  }
];

function SectionShell({
  id,
  eyebrow,
  title,
  body,
  children,
  align = "left"
}: {
  id: string;
  eyebrow: string;
  title: string;
  body: string;
  children?: ReactNode;
  align?: "left" | "right" | "center";
}) {
  const alignClass =
    align === "center" ? "mx-auto text-center" : align === "right" ? "ml-auto text-right" : "";

  return (
    <section className="relative flex min-h-screen items-center px-6 py-28 sm:px-10 lg:px-16" data-scene={id}>
      <div className={`scene-copy max-w-3xl ${alignClass}`} data-scene-copy={id}>
        <p className="mb-5 text-xs font-semibold uppercase tracking-[0.24em] text-cyan-200/80">{eyebrow}</p>
        <h2 className="font-display text-5xl font-semibold leading-[0.98] tracking-[-0.03em] text-white sm:text-6xl lg:text-8xl">
          {title}
        </h2>
        <p className="mt-7 max-w-2xl text-base leading-8 text-slate-300 sm:text-lg">{body}</p>
        {children}
      </div>
    </section>
  );
}

function OverlaySectionsComponent() {
  return (
    <div className="relative z-10">
      <SectionShell
        body="A cinematic optimizer site for competitive Fortnite players who want high FPS, low latency, and a clear recovery flow after gaming."
        eyebrow="Cold Tweaks Optimizer"
        id="hero"
        title="Performance tuning, made visual."
      >
        <div className="mt-10 flex flex-wrap items-center gap-3">
          <a
            className="inline-flex min-h-12 items-center gap-2 rounded-full bg-cyan-200 px-5 text-sm font-semibold text-slate-950 shadow-[0_0_40px_rgba(103,232,249,0.25)] transition hover:bg-white"
            href="#product"
          >
            Explore system <ArrowRight aria-hidden="true" size={18} />
          </a>
          <a
            className="inline-flex min-h-12 items-center gap-2 rounded-full border border-white/15 px-5 text-sm font-semibold text-white/85 transition hover:border-cyan-200/55 hover:text-white"
            href="#features"
          >
            View features <Sparkles aria-hidden="true" size={17} />
          </a>
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="Most tweak packs feel messy: too many files, unclear run order, unsafe scripts, and no obvious way to restore normal PC behavior after a session."
        eyebrow="The Problem"
        id="problem"
        title="Players should not guess what a tweak did."
      >
        <div className="mt-8 inline-grid gap-3 rounded-[8px] border border-white/10 bg-black/35 p-4 text-left backdrop-blur-md">
          <div className="flex items-center gap-3 text-sm text-slate-300">
            <ScanLine aria-hidden="true" className="text-cyan-200" size={18} />
            Detect old risky leftovers before cleanup
          </div>
          <div className="flex items-center gap-3 text-sm text-slate-300">
            <ShieldCheck aria-hidden="true" className="text-cyan-200" size={18} />
            Keep controller, audio, network, Discord, and security protected
          </div>
        </div>
      </SectionShell>

      <SectionShell
        body="The control center becomes the product: apply safe tweaks, install the Fortnite config, start the live optimizer, verify, then restore after gaming."
        eyebrow="Product Reveal"
        id="reveal"
        title="One premium flow for the full session."
      >
        <div className="mt-9 grid max-w-xl grid-cols-2 gap-3 text-sm text-slate-200">
          <div className="rounded-[8px] border border-cyan-200/15 bg-cyan-200/10 p-4">Apply safe layer</div>
          <div className="rounded-[8px] border border-cyan-200/15 bg-cyan-200/10 p-4">Install config</div>
          <div className="rounded-[8px] border border-cyan-200/15 bg-cyan-200/10 p-4">Start optimizer</div>
          <div className="rounded-[8px] border border-cyan-200/15 bg-cyan-200/10 p-4">Restore session</div>
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="The site sells the experience with motion, but the message stays practical: stable frame pacing, safer changes, and an easy post-game reset."
        eyebrow="Features"
        id="features"
        title="Built for repeatable game days."
      >
        <div className="mt-9 grid gap-3 text-left sm:grid-cols-3">
          {features.map((feature) => (
            <article className="rounded-[8px] border border-white/10 bg-white/[0.055] p-4 backdrop-blur-md" key={feature.title}>
              <feature.icon aria-hidden="true" className="mb-4 text-cyan-200" size={22} />
              <h3 className="text-sm font-semibold text-white">{feature.title}</h3>
              <p className="mt-2 text-sm leading-6 text-slate-400">{feature.text}</p>
            </article>
          ))}
        </div>
      </SectionShell>

      <SectionShell
        align="center"
        body="Next step is swapping placeholder geometry for a real rendered Remotion hero sequence or custom 3D product asset."
        eyebrow="Launch"
        id="cta"
        title="Ready for the cinematic pass."
      >
        <div className="mt-10 flex justify-center">
          <a
            className="inline-flex min-h-12 items-center gap-2 rounded-full bg-white px-5 text-sm font-semibold text-slate-950 transition hover:bg-cyan-100"
            href="#hero"
          >
            Replay experience <Zap aria-hidden="true" size={17} />
          </a>
        </div>
      </SectionShell>
    </div>
  );
}

export const OverlaySections = memo(OverlaySectionsComponent);
