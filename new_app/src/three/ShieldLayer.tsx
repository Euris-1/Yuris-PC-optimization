"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface ShieldLayerProps {
  isMobile: boolean;
}

function ShieldLayerComponent(_props: ShieldLayerProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const ShieldLayer = memo(forwardRef(ShieldLayerComponent));
