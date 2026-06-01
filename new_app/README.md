# Cold Tweaks 3D Website

Fresh Next.js landing page for the optimizer product.

## Run

Double-click `Start Website.bat`, or run:

```powershell
npm install
npm run dev
```

Then open `http://localhost:3000`.

## Structure

- `src/three`
  - Fixed full-screen React Three Fiber scene.
  - Placeholder geometry only; no external 3D assets yet.

- `src/components`
  - HTML overlay sections above the Canvas.
  - Five scenes: Hero, Problem, Product Reveal, Features, CTA.

- `src/lib/scrollTimeline.ts`
  - GSAP ScrollTrigger timeline.
  - Edit camera positions, model rotation, model scale, light intensity, and section timing here first.

- `.next-build`
  - Generated Next.js output. The project uses this instead of `.next` to avoid OneDrive/Windows locks from old dev sessions.

## Motion Notes

- Mobile uses fewer particles/nodes and lower DPR.
- `prefers-reduced-motion` disables the scrub timeline and leaves a static 3D scene.
- The 3D scene updates through refs, avoiding React re-renders during scroll.
