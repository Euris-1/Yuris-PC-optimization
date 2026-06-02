"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

type RingVariant = "outer" | "middle" | "inner";

interface FrozenRingProps {
  isMobile: boolean;
  variant: RingVariant;
}

function FrozenRingComponent(_props: FrozenRingProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const FrozenRing = memo(forwardRef(FrozenRingComponent));
