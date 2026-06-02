import gsap from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";
import type { Group, Material, Mesh, Object3D, PerspectiveCamera, PointLight } from "three";

export type SceneKey = "intro" | "hero" | "safety" | "flow" | "proof" | "launch";

export interface SceneHandle {
  camera: PerspectiveCamera;
  root: Group;
  cpu: Group;
  platform: Group;
  outerRing: Group;
  middleRing: Group;
  innerRing: Group;
  dashboard: Group;
  restoreArc: Group;
  shield: Group;
  keyLight: PointLight;
  rimLight: PointLight;
}

export interface TimelineOptions {
  container: HTMLElement;
  scene: SceneHandle;
  isMobile: boolean;
  reducedMotion: boolean;
}

const overlaySceneOrder: Exclude<SceneKey, "intro">[] = ["hero", "safety", "flow", "proof", "launch"];

function setMaterialOpacity(material: Material, opacity: number) {
  material.transparent = true;
  material.opacity = opacity;
  material.needsUpdate = true;
}

function setObjectOpacity(object: Object3D, opacity: number) {
  object.traverse((child) => {
    const mesh = child as Mesh;
    if (!mesh.material) {
      return;
    }

    if (Array.isArray(mesh.material)) {
      mesh.material.forEach((material) => setMaterialOpacity(material, opacity));
      return;
    }

    setMaterialOpacity(mesh.material, opacity);
  });
}

function bindOpacity(timeline: gsap.core.Timeline, object: Object3D, opacity: number, at: number) {
  object.userData.opacity = object.userData.opacity ?? 0;
  return timeline.to(
    object.userData,
    {
      opacity,
      duration: 0.8,
      onUpdate: () => setObjectOpacity(object, object.userData.opacity)
    },
    at
  );
}

function setStaticScene({ scene, isMobile }: Pick<TimelineOptions, "scene" | "isMobile">) {
  scene.camera.position.set(0, isMobile ? 1.3 : 1.05, isMobile ? 8.5 : 7.1);
  scene.camera.lookAt(0, 0.34, 0);
  scene.root.rotation.set(-0.015, -0.1, 0);
  scene.root.scale.setScalar(isMobile ? 0.82 : 1);
  scene.cpu.rotation.set(0, -0.1, 0);
  scene.platform.scale.setScalar(isMobile ? 0.78 : 1);
  scene.outerRing.rotation.set(0.62, 0.06, 0.18);
  scene.middleRing.rotation.set(0.92, -0.22, -0.12);
  scene.innerRing.rotation.set(1.18, 0.18, 0.28);
  scene.keyLight.intensity = isMobile ? 3.9 : 6.8;
  scene.rimLight.intensity = isMobile ? 1.6 : 2.9;

  setObjectOpacity(scene.dashboard, 0);
  setObjectOpacity(scene.restoreArc, 0);
  setObjectOpacity(scene.shield, 0);
}

function buildSectionCrossfades() {
  gsap.set("[data-scene-copy]", { autoAlpha: 0, y: 24 });

  return overlaySceneOrder.map((key) => {
    const copy = document.querySelector(`[data-scene-copy="${key}"]`);
    const trigger = document.getElementById(key);

    if (!copy || !trigger) {
      return null;
    }

    return gsap
      .timeline({
        defaults: { ease: "none" },
        scrollTrigger: {
          trigger,
          start: "top 80%",
          end: "bottom 20%",
          scrub: 1.05,
          invalidateOnRefresh: true
        }
      })
      .fromTo(copy, { autoAlpha: 0, y: 24 }, { autoAlpha: 1, y: 0, duration: 0.42 })
      .to(copy, { autoAlpha: 1, y: 0, duration: 0.18 })
      .to(copy, { autoAlpha: 0, y: -16, duration: 0.4 });
  });
}

export function createScrollTimeline(options: TimelineOptions) {
  const { container, scene, isMobile, reducedMotion } = options;

  gsap.registerPlugin(ScrollTrigger);
  ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  setStaticScene({ scene, isMobile });

  if (reducedMotion) {
    gsap.set("[data-scene-copy]", { autoAlpha: 1, y: 0 });
    setObjectOpacity(scene.dashboard, 0.28);
    setObjectOpacity(scene.restoreArc, 0.48);
    setObjectOpacity(scene.shield, 0.16);
    return () => ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  }

  const sectionTimelines = buildSectionCrossfades();
  const heroElement = document.getElementById("hero") ?? container;

  const timeline = gsap.timeline({
    defaults: { ease: "none" },
    scrollTrigger: {
      trigger: heroElement,
      start: "top top",
      end: isMobile ? "+=5200" : "+=7600",
      scrub: 1.2,
      pin: false,
      invalidateOnRefresh: true
    }
  });

  // Keep this subtle. These values control the premium product movement.
  timeline
    .to(scene.camera.position, { x: 0, y: isMobile ? 1.15 : 0.92, z: isMobile ? 7.2 : 5.8, duration: 1 }, 0)
    .to(scene.root.rotation, { x: -0.015, y: -0.05, z: 0.006, duration: 1 }, 0)
    .to(scene.cpu.rotation, { y: 0.04, duration: 1 }, 0)
    .to(scene.outerRing.rotation, { z: 0.3, duration: 1 }, 0)
    .to(scene.middleRing.rotation, { z: -0.22, duration: 1 }, 0)
    .to(scene.innerRing.rotation, { z: 0.42, duration: 1 }, 0)

    .to(scene.camera.position, { x: -1.1, y: isMobile ? 1.08 : 0.86, z: isMobile ? 6.8 : 5.35, duration: 1 }, 1)
    .to(scene.root.rotation, { x: 0.012, y: 0.1, z: -0.012, duration: 1 }, 1)
    .to(scene.cpu.rotation, { y: 0.1, duration: 1 }, 1)
    .to(scene.rimLight, { intensity: isMobile ? 2.2 : 4.2, duration: 1 }, 1);

  bindOpacity(timeline, scene.shield, 0.22, 1);

  timeline
    .to(scene.camera.position, { x: 0.2, y: isMobile ? 0.94 : 0.66, z: isMobile ? 6.3 : 4.8, duration: 1 }, 2)
    .to(scene.root.rotation, { x: -0.028, y: 0.18, z: 0.012, duration: 1 }, 2)
    .to(scene.cpu.rotation, { y: 0.16, duration: 1 }, 2)
    .to(scene.keyLight, { intensity: isMobile ? 4.6 : 8.2, duration: 1 }, 2);

  bindOpacity(timeline, scene.restoreArc, 0.64, 2);
  bindOpacity(timeline, scene.shield, 0.08, 2);

  timeline
    .to(scene.camera.position, { x: 1.2, y: isMobile ? 1.06 : 0.86, z: isMobile ? 6.7 : 5.15, duration: 1 }, 3)
    .to(scene.root.rotation, { x: 0.006, y: 0.26, z: -0.018, duration: 1 }, 3)
    .to(scene.cpu.rotation, { y: 0.22, duration: 1 }, 3);

  bindOpacity(timeline, scene.dashboard, 0.34, 3);
  bindOpacity(timeline, scene.restoreArc, 0.18, 3);

  timeline
    .to(scene.camera.position, { x: 0, y: isMobile ? 1.18 : 0.96, z: isMobile ? 7.3 : 5.9, duration: 1 }, 4)
    .to(scene.root.rotation, { x: -0.015, y: 0.08, z: 0, duration: 1 }, 4)
    .to(scene.cpu.rotation, { y: 0.08, duration: 1 }, 4)
    .to(scene.keyLight, { intensity: isMobile ? 3.8 : 6.8, duration: 1 }, 4)
    .to(scene.rimLight, { intensity: isMobile ? 1.8 : 3.2, duration: 1 }, 4);

  bindOpacity(timeline, scene.dashboard, 0.08, 4);
  bindOpacity(timeline, scene.restoreArc, 0, 4);
  bindOpacity(timeline, scene.shield, 0, 4);

  return () => {
    timeline.kill();
    sectionTimelines.forEach((sectionTimeline) => sectionTimeline?.kill());
    ScrollTrigger.getAll().forEach((trigger) => trigger.kill());
  };
}
