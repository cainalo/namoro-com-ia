import type { GitHubReleaseAsset } from "./morados-updates.types";

export type MoradosRelease = {
  tag_name?: string;
  name?: string;
  draft?: boolean;
  prerelease?: boolean;
  assets?: GitHubReleaseAsset[];
};

export type MoradosAvailableUpdate = {
  build: number;
  label: string;
  url: string;
  sha256: string;
};

const RELEASE_TAG = /^morados-capacitor-(\d+)$/;
const APK_NAME = "Morados-Android.apk";
const RELEASE_URL_PREFIX = "https://github.com/cainalo/namoro-com-ia/releases/download/";

export function findLatestMoradosUpdate(
  releases: MoradosRelease[],
  currentBuild: number,
): MoradosAvailableUpdate | null {
  const candidates = releases.flatMap((release) => {
    const match = RELEASE_TAG.exec(release.tag_name ?? "");
    if (!match || release.draft || release.prerelease) return [];

    const build = Number(match[1]);
    if (!Number.isSafeInteger(build) || build <= currentBuild) return [];

    const apk = release.assets?.find((asset) => asset.name === APK_NAME);
    const digest = apk?.digest?.replace(/^sha256:/i, "").toLowerCase() ?? "";
    const expectedUrl = `${RELEASE_URL_PREFIX}${release.tag_name}/${APK_NAME}`;

    if (apk?.browser_download_url !== expectedUrl || !/^[a-f0-9]{64}$/.test(digest)) {
      return [];
    }

    return [{
      build,
      label: release.name?.trim() || `Atualização do Morados · build ${build}`,
      url: expectedUrl,
      sha256: digest,
    }];
  });

  candidates.sort((a, b) => b.build - a.build);
  return candidates[0] ?? null;
}

export async function readInstalledMoradosBuild(): Promise<number> {
  try {
    const response = await fetch("/app-build.json", { cache: "no-store" });
    if (response.ok) {
      const data = await response.json() as { channel?: string; build?: number };
      if (data.channel === "morados" && Number.isSafeInteger(data.build) && (data.build ?? 0) > 0) {
        return data.build as number;
      }
    }
  } catch {
    // Releases anteriores ao manifesto usam o último build conhecido abaixo.
  }

  return 380;
}
