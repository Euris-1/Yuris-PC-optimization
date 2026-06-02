"use client";

import { ArrowUpRight, ShieldCheck } from "lucide-react";
import { GlassCTA } from "@/components/GlassCTA";

export function PreLandingIntro() {
  return (
    <section
      className="relative isolate flex min-h-screen items-center justify-center px-5 py-28 text-center sm:px-8"
      id="intro"
    >
      <div className="absolute inset-0 -z-10 bg-[radial-gradient(circle_at_50%_42%,rgba(0,213,255,0.08),transparent_32%),linear-gradient(180deg,rgba(6,13,20,0.74),rgba(0,0,0,0.9))]" />
      <div className="mx-auto max-w-3xl">
        <h1 className="font-serif text-[clamp(4.6rem,12vw,10rem)] font-normal leading-[0.78] tracking-[-0.06em] text-white">
          Cold Tweaks
        </h1>
        <p className="mx-auto mt-7 max-w-2xl text-xl leading-8 text-white/76 sm:text-2xl">
          Cryogenic performance for competitive play.
        </p>
        <p className="mx-auto mt-5 max-w-xl text-sm leading-7 text-white/56 sm:text-base">
          Safe Fortnite optimization without breaking Windows.
        </p>
        <div className="mt-10 flex flex-wrap justify-center gap-3">
          <GlassCTA href="#hero" primary>
            Enter Experience <ArrowUpRight aria-hidden="true" size={16} />
          </GlassCTA>
          <GlassCTA href="#safety">
            View Safety <ShieldCheck aria-hidden="true" size={16} />
          </GlassCTA>
        </div>
      </div>
    </section>
  );
}
