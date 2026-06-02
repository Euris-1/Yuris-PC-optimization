"use client";

import { AdaptiveDpr, Environment } from "@react-three/drei";
import { Canvas, useFrame, useThree } from "@react-three/fiber";
import { memo, Suspense, useEffect, useRef } from "react";
import * as THREE from "three";
import type { SceneHandle } from "@/lib/scrollTimeline";
import { CryoPlatform } from "@/three/CryoPlatform";
import { DashboardGlassPanel } from "@/three/DashboardGlassPanel";
import { FrozenRingInner } from "@/three/FrozenRingInner";
import { FrozenRingMiddle } from "@/three/FrozenRingMiddle";
import { FrozenRingOuter } from "@/three/FrozenRingOuter";
import { QuantumIceCore } from "@/three/QuantumIceCore";
import { RestoreTimelineArc } from "@/three/RestoreTimelineArc";
import { ShieldLayer } from "@/three/ShieldLayer";

interface SceneCanvasProps {
  isMobile: boolean;
  reducedMotion: boolean;
  onReady: (handle: SceneHandle) => void;
}

function SceneObjects({ isMobile, reducedMotion, onReady }: SceneCanvasProps) {
  const rootRef = useRef<THREE.Group>(null);
  const cpuRef = useRef<THREE.Group>(null);
  const platformRef = useRef<THREE.Group>(null);
  const outerRingRef = useRef<THREE.Group>(null);
  const middleRingRef = useRef<THREE.Group>(null);
  const innerRingRef = useRef<THREE.Group>(null);
  const dashboardRef = useRef<THREE.Group>(null);
  const restoreArcRef = useRef<THREE.Group>(null);
  const shieldRef = useRef<THREE.Group>(null);
  const keyLightRef = useRef<THREE.PointLight>(null);
  const rimLightRef = useRef<THREE.PointLight>(null);
  const { camera } = useThree();

  useEffect(() => {
    if (
      !rootRef.current ||
      !cpuRef.current ||
      !platformRef.current ||
      !outerRingRef.current ||
      !middleRingRef.current ||
      !innerRingRef.current ||
      !dashboardRef.current ||
      !restoreArcRef.current ||
      !shieldRef.current ||
      !keyLightRef.current ||
      !rimLightRef.current
    ) {
      return;
    }

    onReady({
      camera: camera as THREE.PerspectiveCamera,
      root: rootRef.current,
      cpu: cpuRef.current,
      platform: platformRef.current,
      outerRing: outerRingRef.current,
      middleRing: middleRingRef.current,
      innerRing: innerRingRef.current,
      dashboard: dashboardRef.current,
      restoreArc: restoreArcRef.current,
      shield: shieldRef.current,
      keyLight: keyLightRef.current,
      rimLight: rimLightRef.current
    });
  }, [camera, onReady]);

  useFrame((_, delta) => {
    camera.lookAt(0, 0.34, 0);

    if (reducedMotion) {
      return;
    }

    if (outerRingRef.current) outerRingRef.current.rotation.z += delta * (isMobile ? 0.012 : 0.018);
    if (middleRingRef.current) middleRingRef.current.rotation.z -= delta * (isMobile ? 0.01 : 0.016);
    if (innerRingRef.current) innerRingRef.current.rotation.z += delta * (isMobile ? 0.008 : 0.012);
    if (cpuRef.current) cpuRef.current.rotation.y += delta * (isMobile ? 0.006 : 0.01);
  });

  return (
    <>
      <color attach="background" args={["#081018"]} />
      <fog attach="fog" args={["#b8c4ce", 7.5, 18]} />

      <ambientLight intensity={isMobile ? 0.28 : 0.34} />
      <spotLight
        angle={0.55}
        castShadow={!isMobile}
        color="#e9fbff"
        intensity={isMobile ? 9 : 13}
        penumbra={0.78}
        position={[0.4, 5.4, 3.8]}
      />
      <pointLight ref={keyLightRef} color="#dff8ff" intensity={isMobile ? 5 : 8.8} position={[2.8, 2.35, 4.2]} />
      <pointLight ref={rimLightRef} color="#38eaff" intensity={isMobile ? 2.2 : 4.2} position={[-4.4, 0.2, -2.8]} />

      <group ref={rootRef} position={[0, -0.1, 0]} scale={isMobile ? 0.82 : 1}>
        <CryoPlatform isMobile={isMobile} ref={platformRef} />
        <Suspense fallback={null}>
          <QuantumIceCore isMobile={isMobile} ref={cpuRef} />
        </Suspense>
        <FrozenRingOuter isMobile={isMobile} ref={outerRingRef} />
        <FrozenRingMiddle isMobile={isMobile} ref={middleRingRef} />
        <FrozenRingInner isMobile={isMobile} ref={innerRingRef} />
        <ShieldLayer isMobile={isMobile} ref={shieldRef} />
        <RestoreTimelineArc isMobile={isMobile} ref={restoreArcRef} />
        <DashboardGlassPanel isMobile={isMobile} ref={dashboardRef} />
      </group>

      <Environment preset="warehouse" environmentIntensity={0.22} />
    </>
  );
}

const MemoSceneObjects = memo(SceneObjects);

export function SceneCanvas(props: SceneCanvasProps) {
  return (
    <div className="fixed inset-0 z-0">
      <Canvas
        camera={{
          fov: props.isMobile ? 46 : 38,
          position: [0, props.isMobile ? 1.3 : 1.05, props.isMobile ? 8.5 : 7.1]
        }}
        dpr={props.isMobile ? [1, 1.35] : [1, 1.75]}
        gl={{ antialias: !props.isMobile, alpha: false, powerPreference: "high-performance" }}
        onCreated={({ gl }) => {
          gl.toneMapping = THREE.ACESFilmicToneMapping;
          gl.toneMappingExposure = 0.88;
        }}
        shadows={!props.isMobile}
      >
        <AdaptiveDpr pixelated />
        <MemoSceneObjects {...props} />
      </Canvas>
    </div>
  );
}
