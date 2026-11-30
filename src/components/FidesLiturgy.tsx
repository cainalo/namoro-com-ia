import { useEffect, useMemo, useState } from "react";
import { BookOpen, CalendarDays, ExternalLink } from "lucide-react";
import { Capacitor } from "@capacitor/core";
import { NativeUpdate } from "@/lib/native-update";

type LiturgicalReading = { id: string; citation: string };
type LiturgicalDay = {
  date: string;
  season: { code: string; name: { "pt-BR": string }; week: number | null };
  celebration: { title: { "pt-BR": string }; rank: { name: { "pt-BR": string } }; color: string };
  alternatives: { title: { "pt-BR": string }; rank: { name: { "pt-BR": string } } }[];
  status: { text: { "pt-BR": string }; rule?: { name: string; url: string } } | null;
  readings: LiturgicalReading[];
};
type LiturgicalYear = { form: string; calendar: string; year: number; days: LiturgicalDay[] };

const CNBB_LITURGY = "https://www.cnbb.org.br/liturgia-diaria/";
const READING_LABELS: Record<string, string> = {
  "first-reading": "Primeira leitura",
  "responsorial-psalm": "Salmo responsorial",
  "second-reading": "Segunda leitura",
  gospel: "Evangelho",
  epistle: "Epístola",
  lesson: "Leitura",
};

function localDateString() {
  const values = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Sao_Paulo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(new Date());
  const part = (type: string) => values.find((item) => item.type === type)?.value ?? "00";
  return part("year") + "-" + part("month") + "-" + part("day");
}

function formatDate(value: string) {
  const bits = value.split("-").map(Number);
  return new Intl.DateTimeFormat("pt-BR", {
    weekday: "long",
    day: "2-digit",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(Date.UTC(bits[0], bits[1] - 1, bits[2], 12)));
}

function openExternal(url: string) {
  if (Capacitor.isNativePlatform()) {
    void NativeUpdate.openExternalUrl({ url }).catch((error: unknown) =>
      console.error("Não foi possível abrir a fonte litúrgica.", error)
    );
  } else {
    window.open(url, "_blank", "noopener,noreferrer");
  }
}

export function FidesLiturgy({ onOpenBible }: { onOpenBible: (reference: string) => void }) {
  const today = localDateString();
  const year = Number(today.slice(0, 4));
  const [calendar, setCalendar] = useState<LiturgicalYear | null>(null);
  const [calendarError, setCalendarError] = useState("");
  const day = useMemo(
    () => calendar?.days.find((item) => item.date === today) ?? null,
    [calendar, today]
  );

  useEffect(() => {
    let active = true;
    fetch("/liturgy/ordinary-brazil-" + year + ".json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("O calendário deste ano ainda não foi incluído nesta versão.");
        return await response.json() as LiturgicalYear;
      })
      .then((data) => { if (active) setCalendar(data); })
      .catch((error: unknown) => {
        if (active) setCalendarError(error instanceof Error ? error.message : "Não foi possível carregar o calendário.");
      });
    return () => { active = false; };
  }, [year]);

  function readPassage(citation: string) {
    window.localStorage.setItem("fides:bible:requested-reference", citation);
    onOpenBible(citation);
  }

  return (
    <section className="fides-liturgy">
      <div className="fides-page-intro">
        <span className="fides-overline">CALENDÁRIO LITÚRGICO</span>
        <h1>Liturgia diária.</h1>
        <p>A celebração do dia e as referências da Palavra proclamada na Igreja no Brasil.</p>
      </div>

      <article className="fides-liturgy-daily">
        <div className="fides-liturgy-daily-mark"><CalendarDays size={22} /></div>
        <div className="fides-liturgy-daily-copy">
          <span className="fides-overline">CALENDÁRIO DO BRASIL · {year}</span>
          <h2>Liturgia de hoje</h2>
          <p className="fides-liturgy-date">{formatDate(today)}</p>
          {calendarError && <p className="fides-liturgy-error">{calendarError}</p>}
          {!day && !calendarError && <p>Carregando a celebração do dia…</p>}
          {day && <>
            <h3>{day.celebration.title["pt-BR"]}</h3>
            <div className="fides-liturgy-meta">
              <span>{day.celebration.rank.name["pt-BR"]}</span>
              <span>Tempo: {day.season.name["pt-BR"]}</span>
              <span>Cor litúrgica: {day.celebration.color}</span>
            </div>
            {day.alternatives.length > 0 && (
              <p className="fides-liturgy-alternatives">
                Memória facultativa: {day.alternatives.map((item) => item.title["pt-BR"]).join("; ")}
              </p>
            )}
            {day.status && <p className="fides-liturgy-status">{day.status.text["pt-BR"]}</p>}
            <div className="fides-liturgy-readings">
              {day.readings.map((reading, index) => (
                <article className="fides-liturgy-reading" key={reading.id + "-" + index}>
                  <div>
                    <small>{READING_LABELS[reading.id] ?? "Leitura"}</small>
                    <strong>{reading.citation}</strong>
                  </div>
                  <button type="button" onClick={() => readPassage(reading.citation)}>
                    Ler na Bíblia <BookOpen size={14} />
                  </button>
                </article>
              ))}
            </div>
            <button type="button" className="fides-primary-button" onClick={() => openExternal(CNBB_LITURGY)}>
              Conferir a publicação da CNBB <ExternalLink size={15} />
            </button>
          </>}
        </div>
      </article>

      <div className="fides-liturgy-offline-note">
        <strong>Leitura bíblica integrada</strong>
        <p>
          As referências acima abrem a passagem correspondente na Bíblia do aplicativo. A tradução
          histórica de Matos Soares incluída offline não é o Lecionário oficial da CNBB; para o texto
          litúrgico aprovado, consulte a publicação da Conferência.
        </p>
      </div>
      <div className="fides-liturgy-source">
        <span className="fides-overline">FONTE</span>
        <a href={CNBB_LITURGY} target="_blank" rel="noreferrer">
          Liturgia diária — Conferência Nacional dos Bispos do Brasil <ExternalLink size={14} />
        </a>
        <p>O calendário identifica a celebração e as leituras; não substitui os livros litúrgicos oficiais.</p>
      </div>
    </section>
  );
}
