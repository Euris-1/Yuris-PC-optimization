"use client";

import { ArrowUpRight, ExternalLink, ShieldCheck } from "lucide-react";
import type { ReactNode } from "react";
import { memo, useEffect, useState } from "react";
import { GlassCTA } from "@/components/GlassCTA";
import { PreLandingIntro } from "@/components/PreLandingIntro";

const repoUrl = "https://github.com/Euris-1/Yuris-PC-optimization";

const navButton =
  "inline-flex min-h-9 items-center justify-center rounded-full border border-white/12 bg-white/[0.06] px-4 text-[11px] font-semibold text-white/76 backdrop-blur-xl transition hover:border-cyan-200/30 hover:bg-cyan-200/10 hover:text-white focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-cyan-200 active:scale-[0.98]";

const safetyCards = ["No UAC destruction", "No DNS/proxy corruption", "No random service killing", "Restore path ready"];
const flowSteps = ["Snapshot system state", "Apply gaming preset", "Restore normal behavior"];
const proofItems = ["Average FPS", "1% lows", "Input latency", "Boot impact", "Network stability"];

function NavBar() {
  const [isVisible, setIsVisible] = useState(false);

  useEffect(() => {
    const updateVisibility = () => {
      setIsVisible(window.scrollY > window.innerHeight * 0.72);
    };

    updateVisibility();
    window.addEventListener("scroll", updateVisibility, { passive: true });
    window.addEventListener("resize", updateVisibility);

    return () => {
      window.removeEventListener("scroll", updateVisibility);
      window.removeEventListener("resize", updateVisibility);
    };
  }, []);

  return (
    <header
      className={`fixed top-0 z-30 w-full px-5 py-5 transition duration-500 sm:px-8 ${
        isVisible ? "translate-y-0 opacity-100" : "pointer-events-none -translate-y-4 opacity-0"
      }`}
    >
      <nav className="mx-auto flex max-w-7xl items-center justify-between">
        <a
          className="font-serif text-lg tracking-[-0.04em] text-white/90 transition hover:text-white focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-cyan-200"
          href="#intro"
        >
          Cold Tweaks
        </a>
        <div className="flex items-center gap-2">
          <a className={`${navButton} hidden sm:inline-flex`} href="#safety">
            Safety
          </a>
          <a className={`${navButton} hidden sm:inline-flex`} href="#flow">
            Flow
          </a>
          <a className="inline-flex min-h-9 items-center justify-center rounded-full bg-white px-4 text-[11px] font-semibold text-black shadow-[0_0_30px_rgba(0,213,255,0.12)] transition hover:bg-cyan-100 focus-visible:outline focus-visible:outline-2 focus-visible:outline-offset-4 focus-visible:outline-cyan-200 active:scale-[0.98]" href="#launch">
            Join Early Access
          </a>
        </div>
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
    ? "max-w-5xl font-serif text-[clamp(3.7rem,8.6vw,8.6rem)] font-normal leading-[0.84] tracking-[-0.055em]"
    : "max-w-4xl font-serif text-[clamp(3.2rem,7vw,7rem)] font-normal leading-[0.86] tracking-[-0.055em]";

  return (
    <section
      className="relative flex min-h-screen items-center px-5 py-32 sm:px-8 lg:px-14"
      data-scene={id}
      id={id}
    >
      <div className={`scene-copy ${alignClass}`} data-scene-copy={id}>
        <p className="mb-6 text-[10px] font-semibold uppercase tracking-[0.36em] text-white/46">{eyebrow}</p>
        <h2 className={`${titleClass} text-white`}>{title}</h2>
        <p className="mt-8 max-w-xl text-sm leading-7 text-white/58 sm:text-base">{body}</p>
        {children}
      </div>
    </section>
  );
}

function OverlaySectionsComponent() {
  return (
    <div className="relative z-10">
      <PreLandingIntro />
      <NavBar />

      <SectionShell
        body="Cold Tweaks applies performance-focused presets, protects critical Windows services, and keeps recovery paths ready before and after gaming."
        eyebrow="Main Experience"
        id="hero"
        large
        title="Safe Fortnite optimization without breaking Windows."
      >
        <div className="mt-10 flex flex-wrap gap-3">
          <GlassCTA href="#launch" primary>
            Join Early Access <ArrowUpRight aria-hidden="true" size={16} />
          </GlassCTA>
          <GlassCTA href="#safety">
            View Safety <ShieldCheck aria-hidden="true" size={16} />
          </GlassCTA>
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="Most tweak packs chase FPS by breaking the system. Cold Tweaks is built around controlled changes, reversible presets, and clear recovery."
        eyebrow="Safety"
        id="safety"
        title="Built to avoid dangerous tweak-pack behavior."
      >
        <div className="mt-10 grid max-w-xl gap-3 sm:grid-cols-2">
          {safetyCards.map((card) => (
            <div className="border-t border-white/12 py-4 text-sm text-white/66" key={card}>
              {card}
            </div>
          ))}
        </div>
      </SectionShell>

      <SectionShell
        body="A clean game-day path: capture the current state, apply the gaming preset, then bring the PC back to normal after the session."
        eyebrow="Flow"
        id="flow"
        title="Optimize. Play. Restore."
      >
        <div className="mt-10 max-w-xl divide-y divide-white/12 border-y border-white/12">
          {flowSteps.map((step, index) => (
            <div className="flex items-center justify-between py-4 text-sm text-white/66" key={step}>
              <span>{step}</span>
              <span className="font-mono text-xs text-white/28">0{index + 1}</span>
            </div>
          ))}
        </div>
      </SectionShell>

      <SectionShell
        align="right"
        body="Benchmark data coming soon. Measured results will be added after controlled testing."
        eyebrow="Proof"
        id="proof"
        title="Measured performance, not guesses."
      >
        <div className="mt-10 grid max-w-xl gap-3 sm:grid-cols-2">
          {proofItems.map((item) => (
            <div className="border-t border-white/12 py-4" key={item}>
              <p className="text-sm font-semibold text-white/74">{item}</p>
              <p className="mt-2 text-xs text-white/38">Benchmark data coming soon.</p>
            </div>
          ))}
        </div>
      </SectionShell>

      <SectionShell
        align="center"
        body="Customers should know what gets optimized, what stays protected, and how to return the machine to normal."
        eyebrow="Launch"
        id="launch"
        title="Performance tweaks should be reversible."
      >
        <div className="mt-10 flex flex-wrap justify-center gap-3">
          <GlassCTA href="#launch" primary>
            Join Early Access <ArrowUpRight aria-hidden="true" size={16} />
          </GlassCTA>
          <GlassCTA external href={repoUrl}>
            View GitHub <ExternalLink aria-hidden="true" size={16} />
          </GlassCTA>
        </div>
      </SectionShell>
    </div>
  );
}

export const OverlaySections = memo(OverlaySectionsComponent);
