import { useEffect, useMemo, useState } from "react";
import { BookOpen, CalendarDays, ExternalLink, MoonStar, Sun, Sunset } from "lucide-react";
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
type PsalmVerse = { v: number; t: string };
type PsalmBook = { id: string; chapters: Record<string, PsalmVerse[]> };
type BibleVolume = { books: PsalmBook[] };

type Hour = {
  id: string;
  name: string;
  shortName: string;
  time: string;
  description: string;
  icon: typeof Sun;
  psalms: { chapter: number; label: string; antiphon: string }[];
  canticle?: { title: string; reference: string; note: string };
  reading: { reference: string; title: string };
  hymn: string[];
  prayer: string;
};

const CNBB_LITURGY = "https://www.cnbb.org.br/liturgia-diaria/";
const VATICAN_LITURGY = "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_po.html";
const READING_LABELS: Record<string, string> = {
  "first-reading": "Primeira leitura", "responsorial-psalm": "Salmo responsorial",
  "second-reading": "Segunda leitura", gospel: "Evangelho", epistle: "Epístola", lesson: "Leitura"
};

const HOURS: Hour[] = [
  {
    id: "invitatory", name: "Invitatório", shortName: "Invitatório", time: "Ao despertar",
    description: "A Igreja inicia o dia convidando todos a louvar o Senhor e a escutar sua voz.",
    icon: Sun, psalms: [{ chapter: 94, label: "Salmo 94 (95)", antiphon: "Vinde, exultemos no Senhor; aclamemos a Rocha que nos salva." }],
    reading: { reference: "Hb 3:7-11", title: "Hoje, se ouvirdes a sua voz, não endureçais o coração" },
    hymn: ["Abre, Senhor, nossos lábios à tua presença;", "desperta em nós o louvor que vem da fé.", "Que este dia seja recebido como dom", "e vivido na tua paz."],
    prayer: "Senhor nosso Deus, que nos chamais à tua presença no começo deste dia, concede-nos um coração atento à tua Palavra. Que nossa vida seja hoje louvor, serviço e esperança. Por Cristo, nosso Senhor. Amém."
  },
  {
    id: "readings", name: "Ofício das Leituras", shortName: "Leituras", time: "Em qualquer momento",
    description: "Um tempo mais amplo para escutar a Escritura e aprofundar a fé da Igreja.",
    icon: MoonStar, psalms: [
      { chapter: 1, label: "Salmo 1", antiphon: "Feliz quem encontra sua alegria na lei do Senhor." },
      { chapter: 2, label: "Salmo 2", antiphon: "O Senhor é refúgio para os que nele confiam." },
      { chapter: 3, label: "Salmo 3", antiphon: "Tu, Senhor, és meu escudo e minha glória." }
    ],
    reading: { reference: "Cl 3:1-4", title: "Buscai as coisas do alto" },
    hymn: ["A tua Palavra é lâmpada para os nossos passos", "e luz que ilumina o caminho.", "Faz de nós ouvintes perseverantes", "e testemunhas da verdade."],
    prayer: "Deus de sabedoria, abre nossa inteligência à compreensão das Escrituras e une nosso coração à fé transmitida pelos Apóstolos. Que a leitura se transforme em oração e a oração em caridade. Por Cristo, nosso Senhor. Amém."
  },
  {
    id: "lauds", name: "Laudes", shortName: "Laudes", time: "Ao amanhecer",
    description: "A oração da manhã consagra a Deus o início do dia e celebra a luz de Cristo ressuscitado.",
    icon: Sun, psalms: [
      { chapter: 62, label: "Salmo 62 (63)", antiphon: "Ó Deus, desde a aurora vos procuro; minha alma tem sede de vós." },
      { chapter: 148, label: "Salmo 148", antiphon: "Tudo o que existe louve o nome do Senhor." }
    ],
    canticle: { title: "Benedictus — Cântico de Zacarias", reference: "Lc 1:68-79", note: "O cântico evangélico que encerra tradicionalmente as Laudes." },
    reading: { reference: "2Cor 1:3-4", title: "Deus nos consola em nossas tribulações" },
    hymn: ["Cristo, luz que rompe as trevas,", "renova hoje a criação.", "Recebe o trabalho e o encontro,", "faz de nós sinais da tua paz."],
    prayer: "Senhor, neste começo de dia, faze resplandecer em nós a luz de Cristo. Guia nossas palavras, nossas decisões e nosso trabalho, para que tudo seja vivido na tua presença. Por Cristo, nosso Senhor. Amém."
  },
  {
    id: "terce", name: "Hora Média", shortName: "Hora Média", time: "Terça · Sexta · Nona",
    description: "Pequenas pausas de oração santificam o trabalho e recordam a presença de Deus durante o dia.",
    icon: CalendarDays, psalms: [
      { chapter: 119, label: "Salmo 119 (120)", antiphon: "Na minha angústia, clamei ao Senhor e ele me ouviu." },
      { chapter: 120, label: "Salmo 120 (121)", antiphon: "O meu auxílio vem do Senhor, que fez o céu e a terra." }
    ],
    reading: { reference: "Rm 8:22-27", title: "O Espírito vem em auxílio da nossa fraqueza" },
    hymn: ["No ritmo simples de nossas tarefas,", "permanece conosco, Senhor.", "Sustenta o que é frágil em nós", "e orienta tudo para o teu amor."],
    prayer: "Deus fiel, acompanha o trabalho deste dia. Livra-nos da pressa sem sentido, ensina-nos a servir com justiça e conserva em nós a memória de tua presença. Por Cristo, nosso Senhor. Amém."
  },
  {
    id: "vespers", name: "Vésperas", shortName: "Vésperas", time: "Ao entardecer",
    description: "A oração da tarde agradece os dons recebidos e oferece a Deus o trabalho e os encontros do dia.",
    icon: Sunset, psalms: [
      { chapter: 109, label: "Salmo 109 (110)", antiphon: "O Senhor sustenta o seu Ungido e conduz a história à plenitude." },
      { chapter: 112, label: "Salmo 112 (113)", antiphon: "Do nascer ao pôr do sol, louvado seja o nome do Senhor." }
    ],
    canticle: { title: "Magnificat — Cântico de Maria", reference: "Lc 1:46-55", note: "Com Maria, a Igreja agradece as maravilhas que Deus realiza em favor dos pequenos." },
    reading: { reference: "1Pd 5:6-11", title: "Confiai a Deus todas as vossas preocupações" },
    hymn: ["Ao declinar da luz do dia,", "nós te damos graças, Senhor.", "Recebe o que fizemos e o que faltou;", "permanece conosco na noite."],
    prayer: "Senhor, recebe a ação de graças deste dia. Perdoa o que fizemos de modo contrário ao Evangelho e aperfeiçoa o bem que tua graça começou em nós. Por Cristo, nosso Senhor. Amém."
  },
  {
    id: "compline", name: "Completas", shortName: "Completas", time: "Antes de dormir",
    description: "A oração da noite entrega a vida a Deus, pede perdão e repousa na confiança filial.",
    icon: MoonStar, psalms: [
      { chapter: 4, label: "Salmo 4", antiphon: "Em paz me deito e logo adormeço, porque só vós me fazeis repousar tranquilo." },
      { chapter: 89, label: "Salmo 89 (90)", antiphon: "Senhor, fostes nosso refúgio de geração em geração." }
    ],
    canticle: { title: "Nunc dimittis — Cântico de Simeão", reference: "Lc 2:29-32", note: "A Igreja encerra o dia com a esperança de quem viu a salvação do Senhor." },
    reading: { reference: "1Ts 5:23-24", title: "Aquele que vos chama é fiel" },
    hymn: ["Fica conosco, Senhor, nesta noite;", "guarda nosso sono e nosso lar.", "Em tuas mãos entregamos a vida", "e esperamos a manhã da ressurreição."],
    prayer: "Senhor Jesus Cristo, manso e humilde de coração, recebe nossa vida ao terminar este dia. Perdoa nossas faltas, guarda os que amamos e concede-nos repousar na tua paz. Tu que vives e reinas pelos séculos dos séculos. Amém."
  }
];

function localDateString() {
  const values = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Sao_Paulo", year: "numeric", month: "2-digit", day: "2-digit"
  }).formatToParts(new Date());
  const part = (type: string) => values.find((item) => item.type === type)?.value ?? "00";
  return part("year") + "-" + part("month") + "-" + part("day");
}
function formatDate(value: string) {
  const bits = value.split("-").map(Number);
  return new Intl.DateTimeFormat("pt-BR", { weekday: "long", day: "2-digit", month: "long", year: "numeric", timeZone: "UTC" })
    .format(new Date(Date.UTC(bits[0], bits[1] - 1, bits[2], 12)));
}
function openExternal(url: string) {
  if (Capacitor.isNativePlatform()) {
    void NativeUpdate.openExternalUrl({ url }).catch((error: unknown) => console.error("Não foi possível abrir a fonte litúrgica.", error));
  } else window.open(url, "_blank", "noopener,noreferrer");
}
function suggestedHourId() {
  const hour = Number(new Intl.DateTimeFormat("en-US", { timeZone: "America/Sao_Paulo", hour: "2-digit", hourCycle: "h23" }).format(new Date()));
  if (hour < 5 || hour >= 21) return "compline";
  if (hour < 9) return "lauds";
  if (hour < 17) return "terce";
  return "vespers";
}

export function FidesLiturgy({ onOpenBible }: { onOpenBible: (reference: string) => void }) {
  const today = localDateString();
  const year = Number(today.slice(0, 4));
  const [calendar, setCalendar] = useState<LiturgicalYear | null>(null);
  const [calendarError, setCalendarError] = useState("");
  const [psalmBook, setPsalmBook] = useState<PsalmBook | null>(null);
  const [activeHourId, setActiveHourId] = useState(suggestedHourId);
  const [psalmError, setPsalmError] = useState("");
  const day = useMemo(() => calendar?.days.find((item) => item.date === today) ?? null, [calendar, today]);
  const activeHour = HOURS.find((hour) => hour.id === activeHourId) ?? HOURS[2];

  useEffect(() => {
    let active = true;
    fetch("/liturgy/ordinary-brazil-" + year + ".json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("O calendário deste ano ainda não foi incluído nesta versão.");
        return await response.json() as LiturgicalYear;
      })
      .then((data) => { if (active) setCalendar(data); })
      .catch((error: unknown) => { if (active) setCalendarError(error instanceof Error ? error.message : "Não foi possível carregar o calendário."); });
    return () => { active = false; };
  }, [year]);

  useEffect(() => {
    let active = true;
    fetch("/bible/volume-2.json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("Os salmos não puderam ser carregados do acervo offline.");
        return await response.json() as BibleVolume;
      })
      .then((data) => {
        if (active) setPsalmBook(data.books.find((book) => book.id === "PSA") ?? null);
      })
      .catch((error: unknown) => { if (active) setPsalmError(error instanceof Error ? error.message : "Não foi possível abrir os salmos."); });
    return () => { active = false; };
  }, []);

  function readPassage(citation: string) {
    window.localStorage.setItem("fides:bible:requested-reference", citation);
    onOpenBible(citation);
  }

  return (
    <section className="fides-liturgy">
      <div className="fides-page-intro">
        <span className="fides-overline">A ORAÇÃO DA IGREJA</span>
        <h1>Liturgia.</h1>
        <p>A celebração do dia e a oração das horas, reunidas em um só lugar.</p>
      </div>

      <article className="fides-liturgy-daily">
        <div className="fides-liturgy-daily-mark"><CalendarDays size={22} /></div>
        <div className="fides-liturgy-daily-copy">
          <span className="fides-overline">LITURGIA DIÁRIA · CALENDÁRIO DO BRASIL</span>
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
            {day.alternatives.length > 0 && <p className="fides-liturgy-alternatives">Memória facultativa: {day.alternatives.map((item) => item.title["pt-BR"]).join("; ")}</p>}
            {day.status && <p className="fides-liturgy-status">{day.status.text["pt-BR"]}</p>}
            <div className="fides-liturgy-readings">
              {day.readings.map((reading, index) => <article className="fides-liturgy-reading" key={reading.id + "-" + index}>
                <div><small>{READING_LABELS[reading.id] ?? "Leitura"}</small><strong>{reading.citation}</strong></div>
                <button type="button" onClick={() => readPassage(reading.citation)}>Ler na Bíblia <BookOpen size={14} /></button>
              </article>)}
            </div>
            <button type="button" className="fides-primary-button" onClick={() => openExternal(CNBB_LITURGY)}>Conferir a publicação da CNBB <ExternalLink size={15} /></button>
          </>}
        </div>
      </article>

      <div className="fides-liturgy-offline-note">
        <strong>Leitura bíblica integrada</strong>
        <p>As referências acima abrem a passagem correspondente na Bíblia do aplicativo. A redação é a tradução histórica de Matos Soares incluída offline; não é o Lecionário oficial da CNBB, cuja versão deve ser consultada na fonte da Conferência.</p>
      </div>

      <div className="fides-section-heading fides-liturgy-heading">
        <div><span className="fides-overline">ORAÇÃO AO LONGO DO DIA</span><h2>Liturgia das Horas.</h2></div>
      </div>
      <p className="fides-liturgy-intro-copy">Escolha uma Hora e reze aqui mesmo. Os salmos são carregados da Bíblia local; as leituras bíblicas abrem no leitor integrado. O roteiro oferece uma estrutura contínua de oração, sem exigir acesso a outro site.</p>

      <div className="fides-hour-picker" role="tablist" aria-label="Escolher uma hora de oração">
        {HOURS.map((hour) => {
          const Icon = hour.icon;
          return <button type="button" role="tab" aria-selected={activeHourId === hour.id} className={activeHourId === hour.id ? "is-active" : ""} key={hour.id} onClick={() => setActiveHourId(hour.id)}>
            <Icon size={18} /><span>{hour.shortName}</span><small>{hour.time}</small>
          </button>;
        })}
      </div>

      <article className="fides-hours-reader">
        <div className="fides-hours-reader-head">
          <div><span className="fides-overline">{activeHour.time.toLocaleUpperCase("pt-BR")}</span><h2>{activeHour.name}</h2><p>{activeHour.description}</p></div>
          <span className="fides-hours-reader-mark"><MoonStar size={24} /></span>
        </div>
        <section className="fides-office-part">
          <span className="fides-overline">ABERTURA</span>
          <p><strong>V.</strong> Deus, vinde em nosso auxílio.</p>
          <p><strong>R.</strong> Senhor, socorrei-nos e salvai-nos.</p>
          <p>Glória ao Pai, e ao Filho e ao Espírito Santo. Como era no princípio, agora e sempre. Amém.</p>
        </section>
        <section className="fides-office-part fides-office-hymn">
          <span className="fides-overline">HINO · TEXTO PRÓPRIO DO APLICATIVO</span>
          {activeHour.hymn.map((line) => <p key={line}>{line}</p>)}
        </section>
        {activeHour.psalms.map((psalm) => {
          const verses = psalmBook?.chapters[String(psalm.chapter)] ?? [];
          return <section className="fides-office-psalm" key={psalm.chapter}>
            <div className="fides-office-psalm-head"><div><span className="fides-overline">SALMODIA</span><h3>{psalm.label}</h3></div><span>Antífona</span></div>
            <p className="fides-office-antiphon">{psalm.antiphon}</p>
            {psalmError && <p className="fides-liturgy-error">{psalmError}</p>}
            {!psalmBook && !psalmError && <p>Carregando o texto bíblico do salmo…</p>}
            {psalmBook && verses.length > 0 && <div className="fides-office-verses">{verses.map((verse) => <p key={verse.v}><sup>{verse.v}</sup>{verse.t}</p>)}</div>}
            <p className="fides-office-antiphon">{psalm.antiphon}</p>
          </section>;
        })}
        {activeHour.canticle && <section className="fides-office-part fides-office-canticle">
          <span className="fides-overline">CÂNTICO EVANGÉLICO</span>
          <h3>{activeHour.canticle.title}</h3><p>{activeHour.canticle.note}</p>
          <button type="button" className="fides-secondary-button" onClick={() => readPassage(activeHour.canticle!.reference)}>Abrir {activeHour.canticle.reference} na Bíblia <BookOpen size={15} /></button>
        </section>}
        <section className="fides-office-part">
          <span className="fides-overline">LEITURA BREVE</span>
          <h3>{activeHour.reading.title}</h3>
          <button type="button" className="fides-secondary-button" onClick={() => readPassage(activeHour.reading.reference)}>{activeHour.reading.reference} · Ler na Bíblia <BookOpen size={15} /></button>
        </section>
        <section className="fides-office-part fides-office-prayer">
          <span className="fides-overline">ORAÇÃO CONCLUSIVA</span>
          <p>{activeHour.prayer}</p>
        </section>
        <div className="fides-office-ending"><strong>V.</strong> Bendigamos ao Senhor. <strong>R.</strong> Graças a Deus.</div>
      </article>

      <div className="fides-office-note">
        <strong>Nota sobre os textos litúrgicos</strong>
        <p>Este roteiro é uma composição própria de apoio à oração, com salmos bíblicos incluídos no aplicativo e textos devocionais originais. Ele não reproduz integralmente a edição brasileira aprovada da Liturgia das Horas, nem substitui o livro litúrgico oficial. A estrutura de oração do Ofício e o convite aos leigos seguem a Constituição <em>Sacrosanctum Concilium</em>, especialmente os números 83–101.</p>
        <a href={VATICAN_LITURGY} target="_blank" rel="noreferrer">Ler Sacrosanctum Concilium no site do Vaticano <ExternalLink size={14} /></a>
      </div>

      <article className="fides-liturgy-video">
        <div><span className="fides-overline">FORMAÇÃO E ORAÇÃO</span><h2>Rezar com a Igreja</h2><p>Uma celebração da Liturgia das Horas publicada pela Conferência Nacional dos Bispos do Brasil.</p></div>
        <div className="fides-video-frame"><iframe src="https://www.youtube-nocookie.com/embed/zNiVKPEoiJc?rel=0" title="CNBB em oração pelo Sínodo — Liturgia das Horas" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerPolicy="strict-origin-when-cross-origin" allowFullScreen /></div>
        <small>O vídeo depende de conexão com a internet; o roteiro de oração e os salmos permanecem disponíveis offline.</small>
      </article>
    </section>
  );
}
