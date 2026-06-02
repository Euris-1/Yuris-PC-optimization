"use client";

import { Center, useFBX } from "@react-three/drei";
import { forwardRef, memo, useEffect, useMemo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface QuantumIceCoreProps {
  isMobile: boolean;
}

const modelPath = "/models/quantum-ice-core/Meshy_AI_Icebound_Quantum_Core_0602042932_texture.fbx";

function QuantumIceCoreComponent({ isMobile }: QuantumIceCoreProps, ref: ForwardedRef<THREE.Group>) {
  const fbx = useFBX(modelPath);
  const model = useMemo(() => fbx.clone(true), [fbx]);

  useEffect(() => {
    model.traverse((child) => {
      const mesh = child as THREE.Mesh;

      if (!mesh.isMesh) {
        return;
      }

      mesh.castShadow = true;
      mesh.receiveShadow = true;

      const materials = Array.isArray(mesh.material) ? mesh.material : [mesh.material];
      materials.forEach((material) => {
        material.depthWrite = true;
        material.needsUpdate = true;
      });
    });
  }, [model]);

  return (
    <group ref={ref} position={[0, 0.26, 0]} rotation={[0.04, -0.26, 0]} scale={isMobile ? 0.008 : 0.011}>
      <Center>
        <primitive object={model} />
      </Center>
    </group>
  );
}

export const QuantumIceCore = memo(forwardRef(QuantumIceCoreComponent));
