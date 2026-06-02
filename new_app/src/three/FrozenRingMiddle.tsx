"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";
import { FrozenRing } from "@/three/FrozenRing";

interface FrozenRingMiddleProps {
  isMobile: boolean;
}

function FrozenRingMiddleComponent({ isMobile }: FrozenRingMiddleProps, ref: ForwardedRef<THREE.Group>) {
  return <FrozenRing isMobile={isMobile} ref={ref} variant="middle" />;
}

export const FrozenRingMiddle = memo(forwardRef(FrozenRingMiddleComponent));
