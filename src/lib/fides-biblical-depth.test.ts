import { describe, expect, it } from "vitest";
import { FIDES_BIBLICAL_THEMES } from "./fides-biblical-themes";

describe("catequeses bíblicas do Fides", () => {
  it("preserves the 38 existing topics without introducing new entries", () => {
    expect(FIDES_BIBLICAL_THEMES).toHaveLength(38);
    expect(new Set(FIDES_BIBLICAL_THEMES.map((theme) => theme.id)).size).toBe(38);
  });

  it("organizes every topic through the two testaments", () => {
    for (const theme of FIDES_BIBLICAL_THEMES) {
      expect(theme.sections.map((section) => section.heading), theme.title).toEqual([
        "Antigo Testamento",
        "Novo Testamento",
      ]);
      expect(theme.sections.every((section) => (section.subsections?.length ?? 0) >= 2), theme.title).toBe(true);
      expect(
        theme.sections.every((section) =>
          (section.subsections ?? []).every((subsection) => subsection.body.trim().length >= 350),
        ),
        theme.title,
      ).toBe(true);
    }
  });

  it("includes specific magisterial and patristic sources for every topic", () => {
    for (const theme of FIDES_BIBLICAL_THEMES) {
      expect(theme.magisterium?.length, theme.title).toBeGreaterThan(0);
      expect(theme.tradition?.length, theme.title).toBeGreaterThan(0);
      expect(theme.magisterium?.every((source) => source.reference.trim() && source.url.startsWith("https://")), theme.title).toBe(true);
      expect(theme.tradition?.every((source) => source.reference.trim() && source.url.startsWith("https://")), theme.title).toBe(true);
    }
  });
});
