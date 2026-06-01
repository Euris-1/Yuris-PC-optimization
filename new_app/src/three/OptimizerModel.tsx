"use client";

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
  const ribCount = isMobile ? 42 : 92;

  const ribTransforms = useMemo(() => {
    return Array.from({ length: ribCount }, (_, index) => {
      const progress = index / (ribCount - 1);
      const sweep = progress * Math.PI * 2.1 - Math.PI * 0.95;
      const radius = isMobile ? 2.25 : 3.35;
      const x = Math.sin(sweep) * radius;
      const y = Math.cos(progress * Math.PI * 1.35) * (isMobile ? 0.6 : 0.95);
      const z = (progress - 0.5) * (isMobile ? 5.6 : 8.4);
      const scaleX = isMobile ? 1.45 : 2.35;
      const scaleY = isMobile ? 0.74 : 1.08;
      const scalePulse = 1 + Math.sin(progress * Math.PI * 4) * 0.16;
      return {
        position: new THREE.Vector3(x, y, z),
        rotation: new THREE.Euler(
          Math.PI / 2 + Math.sin(progress * Math.PI * 2) * 0.22,
          sweep + Math.PI / 2,
          Math.sin(progress * Math.PI * 3.2) * 0.34
        ),
        scale: new THREE.Vector3(scaleX * scalePulse, scaleY, 1)
      };
    });
  }, [isMobile, ribCount]);

  const finTransforms = useMemo(() => {
    const count = isMobile ? 28 : 56;
    return Array.from({ length: count }, (_, index) => {
      const progress = index / (count - 1);
      const sweep = progress * Math.PI * 2.2 - Math.PI * 0.8;
      const radius = isMobile ? 2.65 : 3.95;
      return {
        position: new THREE.Vector3(
          Math.sin(sweep) * radius,
          Math.sin(progress * Math.PI * 1.8) * (isMobile ? 0.42 : 0.78),
          (progress - 0.5) * (isMobile ? 5.9 : 8.9)
        ),
        rotation: new THREE.Euler(
          Math.sin(progress * Math.PI * 2) * 0.34,
          sweep,
          Math.PI / 2 + Math.cos(progress * Math.PI * 2) * 0.28
        ),
        scale: new THREE.Vector3(isMobile ? 0.82 : 1.2, isMobile ? 1.9 : 3.25, 1)
      };
    });
  }, [isMobile]);

  const ribMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: "#151515",
        emissive: "#050505",
        emissiveIntensity: 0.22,
        metalness: 0.92,
        roughness: 0.24,
        transparent: true,
        opacity: 0.96
      }),
    []
  );

  const finMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: "#0b0b0b",
        emissive: "#020202",
        emissiveIntensity: 0.1,
        metalness: 0.75,
        roughness: 0.34,
        transparent: true,
        opacity: 0.62,
        side: THREE.DoubleSide
      }),
    []
  );

  const coreMaterial = useMemo(
    () =>
      new THREE.MeshStandardMaterial({
        color: "#d8d8d2",
        emissive: "#4a4a45",
        emissiveIntensity: 0.08,
        metalness: 0.82,
        roughness: 0.2
      }),
    []
  );

  const dustGeometry = useMemo(() => {
    const count = isMobile ? 260 : 680;
    const positions = new Float32Array(count * 3);
    for (let i = 0; i < count; i += 1) {
      positions[i * 3] = (Math.random() - 0.5) * 16;
      positions[i * 3 + 1] = (Math.random() - 0.5) * 9;
      positions[i * 3 + 2] = (Math.random() - 0.5) * 14;
    }
    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute("position", new THREE.BufferAttribute(positions, 3));
    return geometry;
  }, [isMobile]);

  const tempObject = useMemo(() => new THREE.Object3D(), []);

  const configureInstances = (
    mesh: THREE.InstancedMesh | null,
    transforms: Array<{ position: THREE.Vector3; rotation: THREE.Euler; scale: THREE.Vector3 }>
  ) => {
    if (!mesh) {
      return;
    }

    transforms.forEach((transform, index) => {
      tempObject.position.copy(transform.position);
      tempObject.rotation.copy(transform.rotation);
      tempObject.scale.copy(transform.scale);
      tempObject.updateMatrix();
      mesh.setMatrixAt(index, tempObject.matrix);
    });

    mesh.instanceMatrix.needsUpdate = true;
  };

  return (
    <group ref={modelRef} scale={isMobile ? 0.78 : 1}>
      <group ref={shellRef} rotation={[0.08, 0.18, -0.08]}>
        <instancedMesh
          args={[undefined, undefined, ribCount]}
          castShadow={!isMobile}
          frustumCulled={false}
          material={ribMaterial}
          ref={(mesh) => configureInstances(mesh, ribTransforms)}
          receiveShadow={!isMobile}
        >
          <torusGeometry args={[1, 0.025, 10, 96]} />
        </instancedMesh>

        <instancedMesh
          args={[undefined, undefined, finTransforms.length]}
          frustumCulled={false}
          material={finMaterial}
          ref={(mesh) => configureInstances(mesh, finTransforms)}
        >
          <planeGeometry args={[0.035, 1]} />
        </instancedMesh>
      </group>

      <mesh material={coreMaterial} position={[0, 0.02, 0.4]} scale={isMobile ? 0.5 : 0.72}>
        <sphereGeometry args={[0.44, 32, 32]} />
      </mesh>

      {!reducedMotion && (
        <points geometry={dustGeometry}>
          <pointsMaterial
            color="#f5f1e8"
            depthWrite={false}
            opacity={isMobile ? 0.28 : 0.38}
            size={isMobile ? 0.011 : 0.008}
            sizeAttenuation
            transparent
          />
        </points>
      )}
    </group>
  );
}

export const OptimizerModel = memo(OptimizerModelComponent);
