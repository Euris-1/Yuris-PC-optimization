import type { Metadata } from "next";
import type { ReactNode } from "react";
import "./globals.css";

export const metadata: Metadata = {
  title: "Cold Tweaks | 3D Optimizer Landing",
  description: "Premium scroll-controlled 3D landing page for the Cold Tweaks optimizer."
};

export default function RootLayout({ children }: Readonly<{ children: ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
