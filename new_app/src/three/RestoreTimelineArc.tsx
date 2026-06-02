"use client";

import { forwardRef, memo } from "react";
import type { ForwardedRef } from "react";
import * as THREE from "three";

interface RestoreTimelineArcProps {
  isMobile: boolean;
}

function RestoreTimelineArcComponent(_props: RestoreTimelineArcProps, ref: ForwardedRef<THREE.Group>) {
  return <group ref={ref} />;
}

export const RestoreTimelineArc = memo(forwardRef(RestoreTimelineArcComponent));
