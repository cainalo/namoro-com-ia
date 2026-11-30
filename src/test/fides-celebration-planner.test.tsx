import { fireEvent, render, screen } from "@testing-library/react";
import { beforeEach, describe, expect, it } from "vitest";
import { FidesCelebrationPlanner } from "@/components/FidesWayCenter";

const CURRENT_KEY = "fides:neocatechumenal:celebrations:v2";
const LEGACY_KEY = "fides:neocatechumenal:celebrations:v1";

describe("preparação da celebração", () => {
  beforeEach(() => {
    window.localStorage.clear();
  });

  it("accepts text and reading input and saves a complete plan", async () => {
    render(<FidesCelebrationPlanner onOpenBible={() => undefined} />);

    fireEvent.change(screen.getByLabelText("Nome do teminha ou celebração"), {
      target: { value: "Teminha — A Aliança" },
    });
    fireEvent.change(screen.getAllByLabelText("Capítulo")[0], {
      target: { value: "12" },
    });
    fireEvent.change(screen.getAllByLabelText("Versículos")[0], {
      target: { value: "1-8" },
    });

    expect(screen.getByRole("button", { name: /salvar roteiro/i })).toBeEnabled();
    fireEvent.click(screen.getByRole("button", { name: /salvar roteiro/i }));

    expect(await screen.findByText("Teminha — A Aliança")).toBeInTheDocument();
    const stored = JSON.parse(window.localStorage.getItem(CURRENT_KEY) ?? "[]") as Array<{
      title: string;
      readings: Record<string, { book: string; chapter: string; verses: string }>;
    }>;
    expect(stored[0].title).toBe("Teminha — A Aliança");
    expect(stored[0].readings.historical).toMatchObject({
      book: "GEN",
      chapter: "12",
      verses: "1-8",
    });
  });

  it("loads incomplete legacy plans without breaking the editor", async () => {
    window.localStorage.setItem(
      LEGACY_KEY,
      JSON.stringify([
        {
          id: "legacy-plan",
          title: "Roteiro antigo",
          date: "2026-01-10",
          type: "Teminha",
          stage: "pre-catecumenato",
          monitions: {},
          readings: {},
          chants: {},
          notes: "",
        },
      ]),
    );

    render(<FidesCelebrationPlanner onOpenBible={() => undefined} />);

    expect(await screen.findByText("Roteiro antigo")).toBeInTheDocument();
    expect(screen.getAllByPlaceholderText("Nome da pessoa").length).toBeGreaterThan(0);
    expect(screen.getAllByLabelText("Capítulo").length).toBe(4);
  });
});
