import { describe, expect, it } from "vitest";
import { findLatestMoradosUpdate, type MoradosRelease } from "./morados-updates";

const digest = "a".repeat(64);
const release = (tag: string, options: { draft?: boolean; prerelease?: boolean; name?: string; sha?: string } = {}): MoradosRelease => ({
  tag_name: tag,
  name: options.name ?? tag,
  draft: options.draft ?? false,
  prerelease: options.prerelease ?? false,
  assets: [{
    name: "Morados-Android.apk",
    browser_download_url: `https://github.com/cainalo/namoro-com-ia/releases/download/${tag}/Morados-Android.apk`,
    digest: `sha256:${options.sha ?? digest}`,
  }],
});

describe("findLatestMoradosUpdate", () => {
  it("ignores Fides releases even when they are newer", () => {
    const result = findLatestMoradosUpdate([
      release("fides-et-oratio-capacitor-436"),
      release("morados-capacitor-380"),
    ], 379);
    expect(result?.build).toBe(380);
  });

  it("selects the newest stable Morados release above the installed build", () => {
    const result = findLatestMoradosUpdate([
      release("morados-capacitor-381"),
      release("morados-capacitor-390"),
      release("morados-capacitor-389", { prerelease: true }),
      release("morados-capacitor-400", { draft: true }),
    ], 380);
    expect(result?.build).toBe(390);
    expect(result?.url).toContain("morados-capacitor-390/Morados-Android.apk");
    expect(result?.sha256).toBe(digest);
  });

  it("does not offer the installed build again", () => {
    expect(findLatestMoradosUpdate([release("morados-capacitor-380")], 380)).toBeNull();
  });

  it("rejects APKs hosted outside the exact Morados release asset", () => {
    const item = release("morados-capacitor-381");
    if (item.assets?.[0]) item.assets[0].browser_download_url = "https://example.com/Morados-Android.apk";
    expect(findLatestMoradosUpdate([item], 380)).toBeNull();
  });
  it("rejects a release without an APK digest", () => {
    const item = release("morados-capacitor-381");
    if (item.assets?.[0]) item.assets[0].digest = null;
    expect(findLatestMoradosUpdate([item], 380)).toBeNull();
  });
});