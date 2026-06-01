"use client";

import { AdaptiveDpr, Environment, Sparkles } from "@react-three/drei";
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

    const speed = isMobile ? 0.18 : 0.34;
    shellRef.current.rotation.y += delta * speed;
    modelRef.current.rotation.z += Math.sin(performance.now() * 0.00045) * delta * 0.015;
  });

  return (
    <>
      <color attach="background" args={["#03060c"]} />
      <fog attach="fog" args={["#03060c", 8, 22]} />

      <ambientLight intensity={isMobile ? 0.22 : 0.3} />
      <pointLight ref={keyLightRef} color="#79f4ff" intensity={3.2} position={[3.4, 3.2, 4.6]} />
      <pointLight ref={rimLightRef} color="#2f8cff" intensity={2.1} position={[-4.2, -1.4, -2.8]} />

      <OptimizerModel
        isMobile={isMobile}
        modelRef={modelRef}
        reducedMotion={reducedMotion}
        shellRef={shellRef}
      />

      {!isMobile && !reducedMotion && (
        <Sparkles color="#7bf4ff" count={48} opacity={0.5} scale={[7, 3.2, 7]} size={1.4} speed={0.22} />
      )}

      <Environment preset="night" />
    </>
  );
}

const MemoSceneContent = memo(SceneContent);

export function SceneCanvas(props: SceneCanvasProps) {
  return (
    <div className="fixed inset-0 z-0">
      <Canvas
        camera={{ fov: 38, position: [0, props.isMobile ? 1.3 : 1.1, props.isMobile ? 8.8 : 7.4] }}
        dpr={props.isMobile ? [1, 1.4] : [1, 1.8]}
        gl={{ antialias: !props.isMobile, alpha: false, powerPreference: "high-performance" }}
        shadows={!props.isMobile}
      >
        <AdaptiveDpr pixelated />
        <MemoSceneContent {...props} />
      </Canvas>
    </div>
  );
}
