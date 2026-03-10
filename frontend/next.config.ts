import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  output: "export",
  // Optimize for static export
  staticPageGenerationTimeout: 1000,
};

export default nextConfig;
