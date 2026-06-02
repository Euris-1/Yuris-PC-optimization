"use client";

import { useCallback, useEffect, useRef, useState } from "react";
import type { SceneHandle } from "@/lib/scrollTimeline";
import { createScrollTimeline } from "@/lib/scrollTimeline";
import { OverlaySections } from "@/components/OverlaySections";
import { SceneCanvas } from "@/three/SceneCanvas";

function useRuntimePreferences() {
  const [prefs, setPrefs] = useState({ isMobile: false, reducedMotion: false });

  useEffect(() => {
    const mobileQuery = window.matchMedia("(max-width: 760px)");
    const motionQuery = window.matchMedia("(prefers-reduced-motion: reduce)");

    const update = () => {
      setPrefs({
        isMobile: mobileQuery.matches,
        reducedMotion: motionQuery.matches
      });
    };

    update();
    mobileQuery.addEventListener("change", update);
    motionQuery.addEventListener("change", update);

    return () => {
      mobileQuery.removeEventListener("change", update);
      motionQuery.removeEventListener("change", update);
    };
  }, []);

  return prefs;
}

export function ScrollExperience() {
  const containerRef = useRef<HTMLDivElement>(null);
  const sceneRef = useRef<SceneHandle | null>(null);
  const [sceneReady, setSceneReady] = useState(false);
  const { isMobile, reducedMotion } = useRuntimePreferences();

  const handleSceneReady = useCallback((handle: SceneHandle) => {
    sceneRef.current = handle;
    setSceneReady(true);
  }, []);

  useEffect(() => {
    if (!sceneReady || !sceneRef.current || !containerRef.current) {
      return;
    }

    return createScrollTimeline({
      container: containerRef.current,
      scene: sceneRef.current,
      isMobile,
      reducedMotion
    });
  }, [isMobile, reducedMotion, sceneReady]);

  return (
    <div ref={containerRef}>
      <SceneCanvas isMobile={isMobile} onReady={handleSceneReady} reducedMotion={reducedMotion} />
      <div className="pointer-events-none fixed inset-0 z-[1] bg-[radial-gradient(circle_at_50%_38%,rgba(224,248,255,0.1),transparent_30%),linear-gradient(90deg,rgba(0,0,0,0.66)_0%,rgba(0,0,0,0.18)_48%,rgba(0,0,0,0.7)_100%),linear-gradient(180deg,rgba(184,196,206,0.12),rgba(0,0,0,0.64))]" />
      <div className="film-grain pointer-events-none fixed inset-0 z-[2]" />
      <OverlaySections />
    </div>
  );
}
