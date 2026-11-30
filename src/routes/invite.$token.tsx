import { createFileRoute, Link } from "@tanstack/react-router";
import { ArrowRight, BookOpen, ShieldCheck } from "lucide-react";
import "@/styles/fides-et-oratio.css";

export const Route = createFileRoute("/invite/$token")({
  head: () => ({
    meta: [
      { title: "Fides et Oratio" },
      { name: "description", content: "Formação católica e oração em uma conta individual." },
      { name: "referrer", content: "no-referrer" },
    ],
  }),
  component: RetiredInvitationRoute,
});

function RetiredInvitationRoute() {
  return (
    <main className="fides-recovery">
      <section className="fides-recovery-card" aria-labelledby="retired-invite-title">
        <BookOpen size={42} strokeWidth={1.5} />
        <span className="fides-overline">FIDES ET ORATIO</span>
        <h1 id="retired-invite-title">Este convite não está mais ativo.</h1>
        <p>
          O aplicativo agora é uma experiência individual de formação católica
          e oração. Cada pessoa cria sua própria conta, sem pareamento ou
          compartilhamento de acesso.
        </p>
        <p className="fides-local-note"><ShieldCheck size={15} /> Seus dados antigos não são alterados por esta página.</p>
        <Link className="fides-primary-button" to="/">
          Ir para Fides et Oratio <ArrowRight size={17} />
        </Link>
      </section>
    </main>
  );
}
