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
  scene.camera.position.set(0, isMobile ? 1.3 : 1.1, isMobile ? 8.8 : 7.4);
  scene.camera.lookAt(0, 0, 0);
  scene.model.rotation.set(0.16, -0.35, 0);
  scene.model.scale.setScalar(isMobile ? 0.82 : 1);
  scene.shell.rotation.set(0.2, 0.1, 0);
  scene.keyLight.intensity = isMobile ? 2.2 : 3.3;
  scene.rimLight.intensity = isMobile ? 1.4 : 2.4;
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

  const distance = isMobile ? "+=3200" : "+=4400";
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
  timeline
    .to(scene.camera.position, { x: 0, y: 1.1, z: isMobile ? 8.4 : 7.1, duration: 1 }, 0)
    .to(scene.model.rotation, { x: 0.18, y: 0.65, z: 0.04, duration: 1 }, 0)
    .to(scene.model.scale, { x: isMobile ? 0.9 : 1.1, y: isMobile ? 0.9 : 1.1, z: isMobile ? 0.9 : 1.1, duration: 1 }, 0)
    .to(scene.keyLight, { intensity: isMobile ? 2.5 : 3.8, duration: 1 }, 0)
    .call(() => setOverlayOpacity("hero", 1), [], 0)
    .call(() => setOverlayOpacity("problem", 0.18), [], 0)

    .to(scene.camera.position, { x: -1.85, y: 1.45, z: isMobile ? 8.1 : 6.3, duration: 1 }, 1)
    .to(scene.model.rotation, { x: 0.42, y: 1.65, z: -0.18, duration: 1 }, 1)
    .to(scene.shell.rotation, { x: 0.65, y: -0.55, z: 0.26, duration: 1 }, 1)
    .to(scene.rimLight, { intensity: isMobile ? 1.8 : 3.4, duration: 1 }, 1)
    .call(() => {
      setOverlayOpacity("hero", 0.12);
      setOverlayOpacity("problem", 1);
    }, [], 1)

    .to(scene.camera.position, { x: 0.2, y: 0.74, z: isMobile ? 6.6 : 4.65, duration: 1 }, 2)
    .to(scene.model.rotation, { x: -0.04, y: 3.18, z: 0.08, duration: 1 }, 2)
    .to(scene.model.scale, { x: isMobile ? 1.05 : 1.35, y: isMobile ? 1.05 : 1.35, z: isMobile ? 1.05 : 1.35, duration: 1 }, 2)
    .to(scene.keyLight, { intensity: isMobile ? 3.2 : 5.4, duration: 1 }, 2)
    .call(() => {
      setOverlayOpacity("problem", 0.12);
      setOverlayOpacity("reveal", 1);
    }, [], 2)

    .to(scene.camera.position, { x: 2.1, y: 1.25, z: isMobile ? 8.2 : 6.15, duration: 1 }, 3)
    .to(scene.model.rotation, { x: 0.26, y: 4.7, z: 0.22, duration: 1 }, 3)
    .to(scene.shell.rotation, { x: -0.2, y: 1.7, z: -0.22, duration: 1 }, 3)
    .to(scene.rimLight, { intensity: isMobile ? 2 : 3.7, duration: 1 }, 3)
    .call(() => {
      setOverlayOpacity("reveal", 0.12);
      setOverlayOpacity("features", 1);
    }, [], 3)

    .to(scene.camera.position, { x: 0, y: 1.05, z: isMobile ? 8.6 : 7.2, duration: 1 }, 4)
    .to(scene.model.rotation, { x: 0.08, y: 6.2, z: 0, duration: 1 }, 4)
    .to(scene.model.scale, { x: isMobile ? 0.92 : 1.08, y: isMobile ? 0.92 : 1.08, z: isMobile ? 0.92 : 1.08, duration: 1 }, 4)
    .to(scene.keyLight, { intensity: isMobile ? 2.4 : 3.4, duration: 1 }, 4)
    .call(() => {
      setOverlayOpacity("features", 0.12);
      setOverlayOpacity("cta", 1);
    }, [], 4);

  return () => {
    timeline.kill();
    ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  };
}
