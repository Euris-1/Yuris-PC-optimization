"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";
import { FrozenRing } from "@/three/FrozenRing";

interface FrozenRingInnerProps {
  isMobile: boolean;
}

function FrozenRingInnerComponent({ isMobile }: FrozenRingInnerProps, ref: ForwardedRef<THREE.Group>) {
  return <FrozenRing isMobile={isMobile} ref={ref} variant="inner" />;
}

export const FrozenRingInner = memo(forwardRef(FrozenRingInnerComponent));
