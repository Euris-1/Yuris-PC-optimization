"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";
import { FrozenRing } from "@/three/FrozenRing";

interface FrozenRingOuterProps {
  isMobile: boolean;
}

function FrozenRingOuterComponent({ isMobile }: FrozenRingOuterProps, ref: ForwardedRef<THREE.Group>) {
  return <FrozenRing isMobile={isMobile} ref={ref} variant="outer" />;
}

export const FrozenRingOuter = memo(forwardRef(FrozenRingOuterComponent));
