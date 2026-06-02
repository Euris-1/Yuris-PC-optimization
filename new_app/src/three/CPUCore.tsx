"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface CPUCoreProps {
  isMobile: boolean;
}

function CPUCoreComponent(_props: CPUCoreProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const CPUCore = memo(forwardRef(CPUCoreComponent));
