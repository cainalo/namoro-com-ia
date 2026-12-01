import { registerPlugin } from "@capacitor/core";

export interface NativeUpdatePlugin {
  downloadAndInstall(options: { url: string; sha256: string }): Promise<{
    permissionRequired?: boolean;
    launched?: boolean;
  }>;
}

export const NativeUpdate = registerPlugin<NativeUpdatePlugin>("NativeUpdate");