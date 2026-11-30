import { useEffect, useMemo, useState } from "react";
import { CalendarDays, ExternalLink, MoonStar, Sun, Sunset } from "lucide-react";
import { Capacitor } from "@capacitor/core";
import { NativeUpdate } from "@/lib/native-update";

type LiturgicalReading = { id: string; citation: string };
type LiturgicalDay = {
  date: string;
  season: { code: string; name: { "pt-BR": string }; week: number | null };
  celebration: {
    title: { "pt-BR": string };
    rank: { name: { "pt-BR": string } };
    color: string;
  };
  alternatives: { title: { "pt-BR": string }; rank: { name: { "pt-BR": string } } }[];
  status: { text: { "pt-BR": string }; rule?: { name: string; url: string } } | null;
  readings: LiturgicalReading[];
};
type LiturgicalYear = { form: string; calendar: string; year: number; days: LiturgicalDay[] };

const CNBB_LITURGY = "https://www.cnbb.org.br/liturgia-diaria/";
const HOURS_SOURCE = "https://www.liriocatolico.com.br/liturgia_horas/";
const VATICAN_LITURGY = "https://www.vatican.va/content/dam/wss/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_po.html";
const READING_LABELS: Record<string, string> = {
  "first-reading": "Primeira leitura",
  "responsorial-psalm": "Salmo responsorial",
  "second-reading": "Segunda leitura",
  "gospel": "Evangelho",
  "epistle": "Epístola",
  "lesson": "Lição"
};

const HOURS = [
  { name: "Invitatório", time: "Ao despertar", description: "Abre a oração do dia com o convite do Salmo 94 (95).", icon: Sun },
  { name: "Ofício das Leituras", time: "Em qualquer momento", description: "Reúne uma salmodia mais ampla, uma leitura bíblica e uma leitura patrística ou hagiográfica.", icon: MoonStar },
  { name: "Laudes", time: "Ao amanhecer", description: "Consagra a manhã a Deus e culmina no cântico de Zacarias, o Benedictus.", icon: Sun },
  { name: "Hora Média", time: "Terça · Sexta · Nona", description: "Santifica o trabalho e as atividades do dia com pausas de oração.", icon: CalendarDays },
  { name: "Vésperas", time: "Ao cair da tarde", description: "A ação de graças pelo dia, que culmina no cântico de Maria, o Magnificat.", icon: Sunset },
  { name: "Completas", time: "Antes de dormir", description: "Encerra o dia em espírito de entrega e confiança, com o cântico de Simeão.", icon: MoonStar }
];

function localDateString() {
  const values = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Sao_Paulo",
    year: "numeric", month: "2-digit", day: "2-digit"
  }).formatToParts(new Date());
  const part = (type: string) => values.find((item) => item.type === type)?.value ?? "00";
  return part("year") + "-" + part("month") + "-" + part("day");
}

function formatDate(value: string) {
  const bits = value.split("-").map(Number);
  return new Intl.DateTimeFormat("pt-BR", {
    weekday: "long", day: "2-digit", month: "long", year: "numeric", timeZone: "UTC"
  }).format(new Date(Date.UTC(bits[0], bits[1] - 1, bits[2], 12)));
}

function openExternal(url: string) {
  if (Capacitor.isNativePlatform()) {
    void NativeUpdate.openExternalUrl({ url }).catch((error: unknown) => console.error("Não foi possível abrir a fonte litúrgica.", error));
  } else {
    window.open(url, "_blank", "noopener,noreferrer");
  }
}

export function FidesLiturgy({ onOpenBible }: { onOpenBible: () => void }) {
  const today = localDateString();
  const year = Number(today.slice(0, 4));
  const [calendar, setCalendar] = useState<LiturgicalYear | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const day = useMemo(() => calendar?.days.find((item) => item.date === today) ?? null, [calendar, today]);

  useEffect(() => {
    let active = true;
    const file = "/liturgy/ordinary-brazil-" + year + ".json";
    fetch(file, { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("O calendário offline deste ano ainda não está incluído nesta versão.");
        return await response.json() as LiturgicalYear;
      })
      .then((data) => { if (active) setCalendar(data); })
      .catch((cause: unknown) => {
        if (active) setError(cause instanceof Error ? cause.message : "Não foi possível carregar o calendário litúrgico.");
      })
      .finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, [year]);

  function readPassage(citation: string) {
    window.localStorage.setItem("fides:bible:requested-reference", citation);
    onOpenBible();
  }

  return (
    <section className="fides-liturgy">
      <div className="fides-page-intro">
        <span className="fides-overline">A ORAÇÃO DA IGREJA</span>
        <h1>Liturgia.</h1>
        <p>Acompanhe a celebração do dia e a oração pública da Igreja ao longo das horas.</p>
      </div>

      <article className="fides-liturgy-daily">
        <div className="fides-liturgy-daily-mark"><CalendarDays size={22} /></div>
        <div className="fides-liturgy-daily-copy">
          <span className="fides-overline">LITURGIA DIÁRIA · CALENDÁRIO DO BRASIL</span>
          <h2>Liturgia de hoje</h2>
          <p className="fides-liturgy-date">{formatDate(today)}</p>
          {loading && <p>Carregando a celebração do dia…</p>}
          {!loading && error && <p className="fides-liturgy-error">{error}</p>}
          {day && <>
            <h3>{day.celebration.title["pt-BR"]}</h3>
            <div className="fides-liturgy-meta">
              <span>{day.celebration.rank.name["pt-BR"]}</span>
              <span>Tempo: {day.season.name["pt-BR"]}</span>
              <span>Cor litúrgica: {day.celebration.color}</span>
            </div>
            {day.alternatives.length > 0 && <p className="fides-liturgy-alternatives">Memória facultativa: {day.alternatives.map((item) => item.title["pt-BR"]).join("; ")}</p>}
            {day.status && <p className="fides-liturgy-status">{day.status.text["pt-BR"]}</p>}
            <div className="fides-liturgy-readings">
              {day.readings.map((reading, index) => <article className="fides-liturgy-reading" key={reading.id + "-" + index}>
                <div><small>{READING_LABELS[reading.id] ?? "Leitura"}</small><strong>{reading.citation}</strong></div>
                <button type="button" onClick={() => readPassage(reading.citation)}>Ler na Bíblia <ExternalLink size={14} /></button>
              </article>)}
            </div>
            <button type="button" className="fides-primary-button" onClick={() => openExternal(CNBB_LITURGY)}>Conferir a liturgia oficial da CNBB <ExternalLink size={15} /></button>
          </>}
        </div>
      </article>

      <div className="fides-liturgy-offline-note">
        <strong>Leituras disponíveis offline</strong>
        <p>O calendário brasileiro de 2026 e 2027 está incluído no aplicativo. As referências abrem as passagens da Bíblia integrada, na tradução histórica de Matos Soares. Essa tradução não é o Lecionário oficial da CNBB. A numeração dos Salmos desta edição segue a Vulgata e pode diferir da referência do calendário; confira a fonte oficial para a redação litúrgica aprovada e os formulários próprios.</p>
        <small>Calendário de terceiros sob licença MIT; não é publicação oficial da CNBB ou da Santa Sé.</small>
      </div>

      <div className="fides-section-heading fides-liturgy-heading">
        <div><span className="fides-overline">ORAÇÃO DAS HORAS</span><h2>Liturgia das Horas.</h2></div>
      </div>
      <p className="fides-liturgy-intro-copy">A Liturgia das Horas — ou Ofício Divino — é a oração pública e diária da Igreja. Laudes e Vésperas são as duas colunas do Ofício cotidiano; os fiéis leigos também são convidados a participar desta oração.</p>
      <div className="fides-hours-grid">
        {HOURS.map((hour) => {
          const Icon = hour.icon;
          return <article className="fides-hour-card" key={hour.name}>
            <span className="fides-hour-icon"><Icon size={19} /></span>
            <div><small>{hour.time}</small><h3>{hour.name}</h3><p>{hour.description}</p></div>
          </article>;
        })}
      </div>
      <article className="fides-hours-source">
        <span className="fides-overline">EDIÇÃO BRASILEIRA</span>
        <h2>Acompanhar o Ofício do dia</h2>
        <p>Consulte o ofício próprio do dia, com salmos, antífonas, hinos, leituras e preces. A reprodução integral da edição brasileira depende de autorização editorial; por isso, o aplicativo encaminha à fonte que declara disponibilizar essa edição com autorização.</p>
        <button type="button" className="fides-secondary-button" onClick={() => openExternal(HOURS_SOURCE)}>Abrir Liturgia das Horas <ExternalLink size={15} /></button>
      </article>

      <div className="fides-liturgy-source-links">
        <a href={VATICAN_LITURGY} target="_blank" rel="noreferrer">Concílio Vaticano II · Sacrosanctum Concilium, especialmente nn. 84–101</a>
        <a href="https://www.cnbb.org.br/novo-site-da-liturgia-diaria-o-igreja-em-oracao-conta-com-elementos-graficos-modernos-e-mais-intuitivos-para-o-usuario/" target="_blank" rel="noreferrer">CNBB · apresentação do serviço de Liturgia Diária</a>
        <a href="https://github.com/igorlaguiar/ambo-liturgical-calendars" target="_blank" rel="noreferrer">Créditos do calendário brasileiro utilizado</a>
      </div>
    </section>
  );
}
