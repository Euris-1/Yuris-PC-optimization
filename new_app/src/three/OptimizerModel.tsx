"use client";

import { Float, Html } from "@react-three/drei";
import type { RefObject } from "react";
import { memo, useMemo } from "react";
import * as THREE from "three";

interface OptimizerModelProps {
  modelRef: RefObject<THREE.Group | null>;
  shellRef: RefObject<THREE.Group | null>;
  isMobile: boolean;
  reducedMotion: boolean;
}

function OptimizerModelComponent({ modelRef, shellRef, isMobile, reducedMotion }: OptimizerModelProps) {
  const nodePositions = useMemo(() => {
    const count = isMobile ? 12 : 22;
    return Array.from({ length: count }, (_, index) => {
      const angle = (index / count) * Math.PI * 2;
      const radius = index % 2 === 0 ? 2.2 : 2.85;
      const y = Math.sin(index * 1.7) * 0.78;
      return new THREE.Vector3(Math.cos(angle) * radius, y, Math.sin(angle) * radius);
    });
  }, [isMobile]);

  const ringMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: "#5cecff",
        emissive: "#0c6d84",
        emissiveIntensity: 0.85,
        metalness: 0.72,
        roughness: 0.18,
        transparent: true,
        opacity: 0.86
      }),
    []
  );

  const coreMaterial = useMemo(
    () =>
      new THREE.MeshPhysicalMaterial({
        color: "#101826",
        emissive: "#164a62",
        emissiveIntensity: 0.48,
        metalness: 0.68,
        roughness: 0.22,
        clearcoat: 0.72,
        clearcoatRoughness: 0.18
      }),
    []
  );

  return (
    <group ref={modelRef}>
      <Float
        floatIntensity={reducedMotion ? 0 : isMobile ? 0.2 : 0.55}
        rotationIntensity={reducedMotion ? 0 : isMobile ? 0.08 : 0.22}
        speed={1.2}
      >
        <mesh castShadow receiveShadow material={coreMaterial}>
          <icosahedronGeometry args={[1.08, 2]} />
        </mesh>

        <group ref={shellRef}>
          <mesh rotation={[Math.PI / 2, 0, 0]} material={ringMaterial}>
            <torusGeometry args={[1.86, 0.025, 16, 144]} />
          </mesh>
          <mesh rotation={[1.1, 0.22, 0.45]} material={ringMaterial}>
            <torusGeometry args={[2.32, 0.018, 16, 144]} />
          </mesh>
          <mesh rotation={[0.35, 1.2, -0.2]} material={ringMaterial}>
            <torusGeometry args={[2.68, 0.014, 16, 144]} />
          </mesh>
        </group>

        {!isMobile &&
          nodePositions.map((position, index) => (
            <mesh key={index} position={position} material={ringMaterial}>
              <boxGeometry args={[0.055, 0.42, 0.055]} />
            </mesh>
          ))}

        <Html
          center
          distanceFactor={8}
          position={[0, -1.8, 0]}
          transform
          wrapperClass="pointer-events-none select-none"
        >
          <div className="rounded-full border border-cyan-300/25 bg-black/45 px-4 py-2 text-[10px] font-semibold uppercase tracking-[0.24em] text-cyan-100 shadow-2xl backdrop-blur-md">
            Optimization Core
          </div>
        </Html>
      </Float>
    </group>
  );
}

export const OptimizerModel = memo(OptimizerModelComponent);
