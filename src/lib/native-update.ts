import { registerPlugin } from "@capacitor/core";

export interface NativeUpdatePlugin {
  openExternalUrl(options: { url: string }): Promise<void>;
  downloadAndInstall(options: { url: string; sha256: string }): Promise<{ permissionRequired?: boolean; launched?: boolean }>;
}

export const NativeUpdate = registerPlugin<NativeUpdatePlugin>("NativeUpdate");
