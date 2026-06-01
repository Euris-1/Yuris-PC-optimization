import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";
import type { Group, PerspectiveCamera, PointLight } from "three";

export type SceneKey = "hero" | "problem" | "reveal" | "features" | "cta";

export interface SceneHandle {
  camera: PerspectiveCamera;
  model: Group;
  shell: Group;
  keyLight: PointLight;
  rimLight: PointLight;
}

export interface TimelineOptions {
  container: HTMLElement;
  scene: SceneHandle;
  isMobile: boolean;
  reducedMotion: boolean;
}

const sceneOrder: SceneKey[] = ["hero", "problem", "reveal", "features", "cta"];

function setOverlayOpacity(key: SceneKey, opacity: number) {
  gsap.to(`[data-scene-copy="${key}"]`, {
    autoAlpha: opacity,
    duration: 0.35,
    ease: "power2.out",
    overwrite: true
  });
}

function setStaticScene({ scene, isMobile }: Pick<TimelineOptions, "scene" | "isMobile">) {
  scene.camera.position.set(0, isMobile ? 0.9 : 0.65, isMobile ? 8.6 : 7);
  scene.camera.lookAt(0, 0, 0);
  scene.model.rotation.set(-0.08, -0.55, 0.12);
  scene.model.scale.setScalar(isMobile ? 0.9 : 1.18);
  scene.shell.rotation.set(0.08, 0.18, -0.08);
  scene.keyLight.intensity = isMobile ? 4.6 : 7.8;
  scene.rimLight.intensity = isMobile ? 2.6 : 4.6;
}

export function createScrollTimeline(options: TimelineOptions) {
  const { container, scene, isMobile, reducedMotion } = options;

  gsap.registerPlugin(ScrollTrigger);
  ScrollTrigger.getAll().forEach((trigger) => trigger.kill());

  sceneOrder.forEach((key) => setOverlayOpacity(key, key === "hero" ? 1 : 0.18));
  setStaticScene({ scene, isMobile });

  if (reducedMotion) {
    return () => ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  }

  const distance = isMobile ? "+=3600" : "+=5200";
  const timeline = gsap.timeline({
    defaults: { ease: "none" },
    scrollTrigger: {
      trigger: container,
      start: "top top",
      end: distance,
      scrub: 0.8,
      pin: false,
      invalidateOnRefresh: true
    }
  });

  // Camera positions and scene timings live here. Tweak these numbers first.
  // The goal is one continuous cinematic move around the ribbed sculpture.
  timeline
    .to(scene.camera.position, { x: 0, y: isMobile ? 0.9 : 0.65, z: isMobile ? 8.4 : 6.8, duration: 1 }, 0)
    .to(scene.model.rotation, { x: -0.08, y: -0.25, z: 0.12, duration: 1 }, 0)
    .to(scene.model.scale, { x: isMobile ? 0.92 : 1.2, y: isMobile ? 0.92 : 1.2, z: isMobile ? 0.92 : 1.2, duration: 1 }, 0)
    .to(scene.keyLight, { intensity: isMobile ? 4.8 : 8.4, duration: 1 }, 0)
    .call(() => setOverlayOpacity("hero", 1), [], 0)
    .call(() => setOverlayOpacity("problem", 0.18), [], 0)

    .to(scene.camera.position, { x: -2.45, y: isMobile ? 0.75 : 0.55, z: isMobile ? 7.6 : 5.65, duration: 1 }, 1)
    .to(scene.model.rotation, { x: 0.16, y: 1.15, z: -0.18, duration: 1 }, 1)
    .to(scene.shell.rotation, { x: 0.28, y: -0.35, z: 0.24, duration: 1 }, 1)
    .to(scene.rimLight, { intensity: isMobile ? 3.1 : 6.2, duration: 1 }, 1)
    .call(() => {
      setOverlayOpacity("hero", 0.12);
      setOverlayOpacity("problem", 1);
    }, [], 1)

    .to(scene.camera.position, { x: 0.35, y: isMobile ? 0.38 : 0.18, z: isMobile ? 5.8 : 3.75, duration: 1 }, 2)
    .to(scene.model.rotation, { x: -0.28, y: 2.85, z: 0.22, duration: 1 }, 2)
    .to(scene.model.scale, { x: isMobile ? 1.05 : 1.42, y: isMobile ? 1.05 : 1.42, z: isMobile ? 1.05 : 1.42, duration: 1 }, 2)
    .to(scene.keyLight, { intensity: isMobile ? 5.8 : 11.5, duration: 1 }, 2)
    .call(() => {
      setOverlayOpacity("problem", 0.12);
      setOverlayOpacity("reveal", 1);
    }, [], 2)

    .to(scene.camera.position, { x: 2.7, y: isMobile ? 0.95 : 0.82, z: isMobile ? 6.9 : 4.95, duration: 1 }, 3)
    .to(scene.model.rotation, { x: 0.1, y: 4.35, z: 0.36, duration: 1 }, 3)
    .to(scene.shell.rotation, { x: -0.24, y: 1.35, z: -0.34, duration: 1 }, 3)
    .to(scene.rimLight, { intensity: isMobile ? 3.4 : 6.8, duration: 1 }, 3)
    .call(() => {
      setOverlayOpacity("reveal", 0.12);
      setOverlayOpacity("features", 1);
    }, [], 3)

    .to(scene.camera.position, { x: 0.1, y: isMobile ? 1.15 : 1.05, z: isMobile ? 8.7 : 7.25, duration: 1 }, 4)
    .to(scene.model.rotation, { x: -0.04, y: 6.1, z: 0.08, duration: 1 }, 4)
    .to(scene.model.scale, { x: isMobile ? 0.94 : 1.16, y: isMobile ? 0.94 : 1.16, z: isMobile ? 0.94 : 1.16, duration: 1 }, 4)
    .to(scene.keyLight, { intensity: isMobile ? 4.2 : 7.2, duration: 1 }, 4)
    .call(() => {
      setOverlayOpacity("features", 0.12);
      setOverlayOpacity("cta", 1);
    }, [], 4);

  return () => {
    timeline.kill();
    ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  };
}
