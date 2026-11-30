import { createFileRoute, Link } from "@tanstack/react-router";
import {
  Apple, ArrowDownToLine, ArrowLeft, ExternalLink, BookOpen,
  Smartphone, Share, Wifi, Cross,
} from "lucide-react";

export const Route = createFileRoute("/download")({
  head: () => ({
    meta: [
      { title: "Instalar Fides et Oratio" },
      { name: "description", content: "Instale Fides et Oratio no Android, iPhone ou iPad." },
      { name: "theme-color", content: "#1D3428" },
    ],
  }),
  component: DownloadPage,
});

function DownloadPage() {
  return (
    <main className="download-page">
      <header className="download-topbar">
        <Link to="/" className="download-brand" aria-label="Fides et Oratio — voltar ao início">
          <span className="download-brand-mark"><BookOpen aria-hidden="true" /></span>
          <span>Fides et Oratio</span>
        </Link>
        <Link to="/" className="download-back"><ArrowLeft aria-hidden="true" /> Voltar ao aplicativo</Link>
      </header>

      <section className="download-hero">
        <div className="download-hero-copy">
          <span className="download-kicker">FIDES ET ORATIO</span>
          <h1>Leve sua jornada de fé <em>com você.</em></h1>
          <p>
            Acesse os estudos sobre a fé católica e suas orações em uma experiência
            preparada para celular, com navegação simples e leitura confortável.
          </p>
          <div className="download-hero-note">
            <Wifi aria-hidden="true" />
            <span>É necessária internet para entrar na conta e sincronizar seu progresso.</span>
          </div>
        </div>
        <div className="download-hero-art" aria-hidden="true">
          <div className="download-orbit download-orbit-one" />
          <div className="download-orbit download-orbit-two" />
          <div className="download-phone">
            <div className="download-phone-speaker" />
            <div className="download-phone-screen">
              <span className="download-mini-mark"><Cross /></span>
              <strong>Fides et Oratio</strong>
              <span>Conhecer a fé. Aprender a rezar.</span>
              <div className="download-mini-arch"><div className="download-mini-heart"><BookOpen /></div></div>
              <i />
              <i />
            </div>
          </div>
          <span className="download-art-star">✦</span>
          <span className="download-art-dot" />
        </div>
      </section>

      <section className="download-platforms" aria-label="Escolha sua plataforma">
        <article className="download-platform-card download-android-card">
          <div className="download-platform-heading">
            <span className="download-platform-icon"><Smartphone aria-hidden="true" /></span>
            <span className="download-platform-label">ANDROID</span>
          </div>
          <h2>Instalar no Android</h2>
          <p className="download-platform-copy">
            Baixe a versão Android nativa, construída com Capacitor. O aplicativo
            abre em tela própria e utiliza sua conta individual.
          </p>
          <a className="download-primary-button" href="https://github.com/cainalo/namoro-com-ia/releases/latest/download/Fides-et-Oratio-Android.apk">
            <ArrowDownToLine aria-hidden="true" />
            Baixar APK para Android
          </a>
          <ol className="download-steps">
            <li><span>1</span> Baixe o arquivo <strong>Fides-et-Oratio-Android.apk</strong>.</li>
            <li><span>2</span> Abra o arquivo e autorize a instalação solicitada pelo Android.</li>
            <li><span>3</span> Conclua a instalação e entre com seu e-mail e sua senha.</li>
          </ol>
          <p className="download-small-note">
            Pacote Android: com.morados.app.capacitor. O identificador foi preservado
            nesta transição para permitir atualização das instalações existentes.
          </p>
        </article>

        <article className="download-platform-card download-ios-card">
          <div className="download-platform-heading">
            <span className="download-platform-icon"><Apple aria-hidden="true" /></span>
            <span className="download-platform-label">IPHONE E IPAD</span>
          </div>
          <h2>Adicionar à Tela de Início</h2>
          <p className="download-platform-copy">
            No iPhone e no iPad, instale o aplicativo web pelo Safari. Ele ganha
            um ícone próprio e abre em uma janela independente.
          </p>
          <a className="download-secondary-button download-safari-button" href="https://morados.netlify.app/">
            <ExternalLink aria-hidden="true" /> Abrir no Safari
          </a>
          <ol className="download-steps">
            <li><span>1</span> Abra o site no <strong>Safari</strong>.</li>
            <li><span>2</span> Toque em <strong>Compartilhar</strong> <Share aria-hidden="true" className="download-inline-icon" />.</li>
            <li><span>3</span> Escolha <strong>Adicionar à Tela de Início</strong>.</li>
            <li><span>4</span> Confirme em <strong>Adicionar</strong>.</li>
          </ol>
          <p className="download-small-note">Esta instalação é uma PWA, não um arquivo IPA da App Store.</p>
        </article>
      </section>

      <section className="download-footnote">
        <span className="download-footnote-icon"><BookOpen aria-hidden="true" /></span>
        <div>
          <strong>Uma conta individual em todos os aparelhos.</strong>
          <p>Entre com seu e-mail para acessar seu progresso e seus itens salvos.</p>
        </div>
      </section>

      <footer className="download-footer">
        <span>Fides et Oratio · Formação católica e oração.</span>
        <Link to="/">Voltar ao Fides et Oratio</Link>
      </footer>
    </main>
  );
}
