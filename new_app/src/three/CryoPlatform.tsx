"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface CryoPlatformProps {
  isMobile: boolean;
}

function CryoPlatformComponent(_props: CryoPlatformProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const CryoPlatform = memo(forwardRef(CryoPlatformComponent));
