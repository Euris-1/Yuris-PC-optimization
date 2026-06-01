"use client";

import { AdaptiveDpr, Environment } from "@react-three/drei";
import { Canvas, useFrame, useThree } from "@react-three/fiber";
import { memo, useEffect, useRef } from "react";
import * as THREE from "three";
import type { SceneHandle } from "@/lib/scrollTimeline";
import { OptimizerModel } from "@/three/OptimizerModel";

interface SceneCanvasProps {
  isMobile: boolean;
  reducedMotion: boolean;
  onReady: (handle: SceneHandle) => void;
}

function SceneContent({ isMobile, reducedMotion, onReady }: SceneCanvasProps) {
  const modelRef = useRef<THREE.Group>(null);
  const shellRef = useRef<THREE.Group>(null);
  const keyLightRef = useRef<THREE.PointLight>(null);
  const rimLightRef = useRef<THREE.PointLight>(null);
  const { camera } = useThree();

  useEffect(() => {
    if (!modelRef.current || !shellRef.current || !keyLightRef.current || !rimLightRef.current) {
      return;
    }

    onReady({
      camera: camera as THREE.PerspectiveCamera,
      model: modelRef.current,
      shell: shellRef.current,
      keyLight: keyLightRef.current,
      rimLight: rimLightRef.current
    });
  }, [camera, onReady]);

  useFrame((_, delta) => {
    camera.lookAt(0, 0, 0);

    if (reducedMotion || !shellRef.current || !modelRef.current) {
      return;
    }

    const speed = isMobile ? 0.055 : 0.11;
    shellRef.current.rotation.y += delta * speed;
    modelRef.current.rotation.z += Math.sin(performance.now() * 0.00032) * delta * 0.006;
  });

  return (
    <>
      <color attach="background" args={["#010101"]} />
      <fog attach="fog" args={["#010101", 5.5, 16]} />

      <ambientLight intensity={isMobile ? 0.12 : 0.16} />
      <spotLight
        angle={0.48}
        castShadow={!isMobile}
        color="#f1f0e8"
        intensity={isMobile ? 8 : 12}
        penumbra={0.72}
        position={[0.4, 5.8, 3.6]}
      />
      <pointLight ref={keyLightRef} color="#ffffff" intensity={isMobile ? 4.6 : 7.8} position={[2.8, 2.4, 4.3]} />
      <pointLight ref={rimLightRef} color="#8d969d" intensity={isMobile ? 2.6 : 4.6} position={[-4.8, -0.3, -2.9]} />

      <OptimizerModel
        isMobile={isMobile}
        modelRef={modelRef}
        reducedMotion={reducedMotion}
        shellRef={shellRef}
      />

      <Environment preset="city" environmentIntensity={0.18} />
    </>
  );
}

const MemoSceneContent = memo(SceneContent);

export function SceneCanvas(props: SceneCanvasProps) {
  return (
    <div className="fixed inset-0 z-0">
      <Canvas
        camera={{ fov: props.isMobile ? 45 : 36, position: [0, props.isMobile ? 0.9 : 0.65, props.isMobile ? 8.6 : 7] }}
        dpr={props.isMobile ? [1, 1.4] : [1, 1.8]}
        gl={{ antialias: !props.isMobile, alpha: false, powerPreference: "high-performance" }}
        onCreated={({ gl }) => {
          gl.toneMapping = THREE.ACESFilmicToneMapping;
          gl.toneMappingExposure = 0.92;
        }}
        shadows={!props.isMobile}
      >
        <AdaptiveDpr pixelated />
        <MemoSceneContent {...props} />
      </Canvas>
    </div>
  );
}
