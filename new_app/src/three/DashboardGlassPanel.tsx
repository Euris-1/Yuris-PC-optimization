"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface DashboardGlassPanelProps {
  isMobile: boolean;
}

function DashboardGlassPanelComponent(_props: DashboardGlassPanelProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const DashboardGlassPanel = memo(forwardRef(DashboardGlassPanelComponent));
