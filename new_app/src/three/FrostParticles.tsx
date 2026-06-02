"use client";

import { memo, useMemo } from "react";
import * as THREE from "three";
import { sceneColors } from "@/lib/sceneConfig";

interface FrostParticlesProps {
  isMobile: boolean;
  reducedMotion: boolean;
}

function FrostParticlesComponent({ isMobile, reducedMotion }: FrostParticlesProps) {
  const geometry = useMemo(() => {
    const count = reducedMotion ? 0 : isMobile ? 110 : 280;
    const positions = new Float32Array(count * 3);

    for (let index = 0; index < count; index += 1) {
      positions[index * 3] = (Math.random() - 0.5) * 7.8;
      positions[index * 3 + 1] = Math.random() * 3.3 - 0.7;
      positions[index * 3 + 2] = (Math.random() - 0.5) * 6.4;
    }

    const particles = new THREE.BufferGeometry();
    particles.setAttribute("position", new THREE.BufferAttribute(positions, 3));
    return particles;
  }, [isMobile, reducedMotion]);

  const material = useMemo(
    () =>
      new THREE.PointsMaterial({
        color: sceneColors.frost,
        depthWrite: false,
        opacity: isMobile ? 0.18 : 0.24,
        size: isMobile ? 0.012 : 0.009,
        sizeAttenuation: true,
        transparent: true
      }),
    [isMobile]
  );

  if (reducedMotion) {
    return null;
  }

  return <points geometry={geometry} material={material} />;
}

export const FrostParticles = memo(FrostParticlesComponent);
