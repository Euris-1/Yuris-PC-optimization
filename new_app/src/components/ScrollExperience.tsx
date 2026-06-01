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
      <div className="fixed inset-0 z-[1] bg-[linear-gradient(90deg,rgba(3,6,12,0.86)_0%,rgba(3,6,12,0.2)_48%,rgba(3,6,12,0.84)_100%)] pointer-events-none" />
      <OverlaySections />
    </div>
  );
}
