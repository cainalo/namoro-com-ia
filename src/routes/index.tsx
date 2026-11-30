import { createFileRoute } from "@tanstack/react-router";
import { FidesEtOratioApp } from "@/components/FidesEtOratioApp";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { title: "Fides et Oratio" },
      { name: "description", content: "Formação católica e oração. Conhecer a fé. Aprender a rezar." },
      { property: "og:title", content: "Fides et Oratio" },
      { property: "og:description", content: "Formação católica e oração. Conhecer a fé. Aprender a rezar." },
      { property: "og:type", content: "website" },
      { name: "theme-color", content: "#1d3428" },
    ],
  }),
  component: FidesEtOratioApp,
});
