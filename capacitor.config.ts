import type { CapacitorConfig } from "@capacitor/cli";

const config: CapacitorConfig = {
  appId: "com.morados.app.capacitor",
  appName: "Fides et Oratio",
  webDir: "dist-native",
  backgroundColor: "#F4EFE4",
  android: {
    allowMixedContent: false,
  },
  plugins: {
    SplashScreen: {
      launchShowDuration: 0,
      backgroundColor: "#1D3428",
      showSpinner: false,
    },
    SystemBars: {
      style: "DARK",
      hidden: true,
      insetsHandling: "native",
      initialViewportFitValueHint: "cover",
    },
  },
};

export default config;
