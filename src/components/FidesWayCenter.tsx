import { useEffect, useMemo, useState } from "react";
import { BookOpen, ExternalLink, Save, Trash2 } from "lucide-react";

type StageId = "pre-catecumenato" | "catecumenato" | "eleicao" | "liturgia";
type ReadingBook = { id: string; name: string; abbrev: string };
type ReadingChoice = { book: string; chapter: string; verses: string };
type SavedCelebration = {
  id: string;
  title: string;
  date: string;
  type: string;
  stage: StageId;
  readings: Record<string, ReadingChoice>;
  chants: Record<string, string>;
  notes: string;
};

const STORAGE_KEY = "fides:neocatechumenal:celebrations:v1";
const PLAY_STORE = "https://play.google.com/store/apps/details?id=br.org.cn.ressuscitou";
const IOS_STORE = "https://apps.apple.com/br/app/ressuscitou-br/id1531573736";
const INTERNATIONAL_PAGE = "https://neocatechumenaleiter.org/pt-br/evangelizacao/livro-de-cantos-ressuscitou/";

const STAGES: { id: StageId; label: string; url: string }[] = [
  { id: "pre-catecumenato", label: "Pré-catecumenato", url: "https://cn.org.br/portal/ressuscitou-pre-catecumenato/" },
  { id: "catecumenato", label: "Catecumenato", url: "https://cn.org.br/portal/ressuscitou-catecumenato/" },
  { id: "eleicao", label: "Eleição", url: "https://cn.org.br/portal/ressuscitou-eleicao/" },
  { id: "liturgia", label: "Liturgia", url: "https://cn.org.br/portal/ressuscitou-liturgia/" },
];

const SONG_SUGGESTIONS: Record<StageId, string[]> = {
  "pre-catecumenato": [
    "A cabana dos pastores", "A ceifa das nações", "A cordeira de Deus", "A Espada",
    "A marcha é dura", "A ninguém demos ocasião de tropeço", "A ti levanto meus olhos",
    "À vítima pascal", "Abba, Pai", "Abraão", "Aclamai o Senhor", "Akedá",
    "Alegria, Nasceu O Salvador", "Aleluia! Bendizei o Senhor", "Ave Maria I",
    "Bendirei o Senhor em todo tempo", "Benedictus", "Cântico de Ana", "Canto de Moisés",
    "Como a corça", "De profundis", "Este é o dia que fez o Senhor", "Hino da Páscoa",
    "Magnificat", "Não está aqui, ressuscitou", "O Senhor é meu pastor",
    "O Senhor é minha luz e salvação", "Pentecostes", "Ressuscitou", "Salve Rainha",
    "Se hoje escutardes a sua voz", "Vem, Espírito Santo", "Vós sois a luz do mundo",
  ],
  catecumenato: [
    "Como o impulso que sente a ira", "Débora", "Eis que o nosso espelho é o Senhor",
    "Hino à cruz gloriosa", "Jacó", "Não resistais ao mal", "Não sofras pelos malvados",
    "Ninguém pode servir a dois senhores", "O mesmo Deus", "O semeador",
    "Quando dormia", "Senhor, tu me escrutas e conheces",
  ],
  eleicao: [
    "À ceia do cordeiro", "A pomba voou", "Como escorre o mel",
    "Como lírio entre espinhos", "Formosa és, amiga minha",
    "Onde Te Escondeste, Amado", "Roubaste o meu coração",
  ],
  liturgia: [
    "Aclamação Ao Evangelho I", "Aclamação Ao Evangelho II",
    "Aclamações Às Orações Dos Fiéis", "Aleluia Interlecional", "Aleluia Pascal",
    "Aleluia Pascal II", "Amém, amém, amém", "Anáfora do Sal",
    "Antífona – Versículo antes do Evangelho", "Arpejos", "Benção da Água",
    "Benção Penitencial", "Celebração Penitencial", "Cordeiro de Deus", "Credo",
    "Glória a Deus no alto do céu", "Ladainha de todos os Santos",
    "Ladainha Penitencial I", "Ladainha Penitencial II", "Oração Eucarística II",
    "Oração Eucarística IV", "Pai Nosso", "Precônio Pascal", "Prefácio da Páscoa I",
    "Prefácio do Advento I", "Prefácio do Advento II", "Santo 1982", "Santo 1988",
    "Santo Hebraico", "Te Deum",
  ],
};

const READING_GROUPS: { id: string; title: string; books: ReadingBook[] }[] = [
  { id: "historical", title: "Primeira leitura · livros históricos", books: [
    { id: "JOS", name: "Josué", abbrev: "Js" }, { id: "JDG", name: "Juízes", abbrev: "Jz" },
    { id: "RUT", name: "Rute", abbrev: "Rt" }, { id: "1SA", name: "1 Samuel", abbrev: "1Sm" },
    { id: "2SA", name: "2 Samuel", abbrev: "2Sm" }, { id: "1KI", name: "1 Reis", abbrev: "1Rs" },
    { id: "2KI", name: "2 Reis", abbrev: "2Rs" }, { id: "1CH", name: "1 Crônicas", abbrev: "1Cr" },
    { id: "2CH", name: "2 Crônicas", abbrev: "2Cr" }, { id: "EZR", name: "Esdras", abbrev: "Esd" },
    { id: "NEH", name: "Neemias", abbrev: "Ne" }, { id: "TOB", name: "Tobias", abbrev: "Tb" },
    { id: "JDT", name: "Judite", abbrev: "Jt" }, { id: "EST", name: "Ester", abbrev: "Est" },
    { id: "1MA", name: "1 Macabeus", abbrev: "1Mc" }, { id: "2MA", name: "2 Macabeus", abbrev: "2Mc" },
  ]},
  { id: "prophetic", title: "Segunda leitura · livros proféticos", books: [
    { id: "ISA", name: "Isaías", abbrev: "Is" }, { id: "JER", name: "Jeremias", abbrev: "Jr" },
    { id: "LAM", name: "Lamentações", abbrev: "Lm" }, { id: "BAR", name: "Baruc", abbrev: "Br" },
    { id: "EZE", name: "Ezequiel", abbrev: "Ez" }, { id: "DAN", name: "Daniel", abbrev: "Dn" },
    { id: "HOS", name: "Oseias", abbrev: "Os" }, { id: "JOE", name: "Joel", abbrev: "Jl" },
    { id: "AMO", name: "Amós", abbrev: "Am" }, { id: "OBA", name: "Abdias", abbrev: "Abd" },
    { id: "JON", name: "Jonas", abbrev: "Jn" }, { id: "MIC", name: "Miqueias", abbrev: "Mq" },
    { id: "NAH", name: "Naum", abbrev: "Na" }, { id: "HAB", name: "Habacuc", abbrev: "Hab" },
    { id: "ZEP", name: "Sofonias", abbrev: "Sf" }, { id: "HAG", name: "Ageu", abbrev: "Ag" },
    { id: "ZEC", name: "Zacarias", abbrev: "Zc" }, { id: "MAL", name: "Malaquias", abbrev: "Ml" },
  ]},
  { id: "letters", title: "Terceira leitura · cartas apostólicas", books: [
    { id: "ROM", name: "Romanos", abbrev: "Rm" }, { id: "1CO", name: "1 Coríntios", abbrev: "1Cor" },
    { id: "2CO", name: "2 Coríntios", abbrev: "2Cor" }, { id: "GAL", name: "Gálatas", abbrev: "Gl" },
    { id: "EPH", name: "Efésios", abbrev: "Ef" }, { id: "PHP", name: "Filipenses", abbrev: "Fl" },
    { id: "COL", name: "Colossenses", abbrev: "Cl" }, { id: "1TH", name: "1 Tessalonicenses", abbrev: "1Ts" },
    { id: "2TH", name: "2 Tessalonicenses", abbrev: "2Ts" }, { id: "1TI", name: "1 Timóteo", abbrev: "1Tm" },
    { id: "2TI", name: "2 Timóteo", abbrev: "2Tm" }, { id: "TIT", name: "Tito", abbrev: "Tt" },
    { id: "PHM", name: "Filêmon", abbrev: "Fm" }, { id: "HEB", name: "Hebreus", abbrev: "Hb" },
    { id: "JAS", name: "Tiago", abbrev: "Tg" }, { id: "1PE", name: "1 Pedro", abbrev: "1Pd" },
    { id: "2PE", name: "2 Pedro", abbrev: "2Pd" }, { id: "1JN", name: "1 João", abbrev: "1Jo" },
    { id: "2JN", name: "2 João", abbrev: "2Jo" }, { id: "3JN", name: "3 João", abbrev: "3Jo" },
    { id: "JUD", name: "Judas", abbrev: "Jd" },
  ]},
  { id: "gospel", title: "Evangelho", books: [
    { id: "MAT", name: "Mateus", abbrev: "Mt" }, { id: "MRK", name: "Marcos", abbrev: "Mc" },
    { id: "LUK", name: "Lucas", abbrev: "Lc" }, { id: "JHN", name: "João", abbrev: "Jo" },
  ]},
];

const EMPTY_READINGS: Record<string, ReadingChoice> = Object.fromEntries(
  READING_GROUPS.map((group) => [
    group.id,
    { book: group.books[0].id, chapter: "", verses: "" },
  ])
);

function todayInput() {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Sao_Paulo",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(new Date());
  const get = (type: string) => parts.find((part) => part.type === type)?.value ?? "00";
  return get("year") + "-" + get("month") + "-" + get("day");
}

function dateLabel(value: string) {
  const bits = value.split("-").map(Number);
  return new Intl.DateTimeFormat("pt-BR", {
    weekday: "long",
    day: "2-digit",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(new Date(Date.UTC(bits[0], bits[1] - 1, bits[2], 12)));
}

function makeReference(groupId: string, choice: ReadingChoice) {
  const group = READING_GROUPS.find((item) => item.id === groupId);
  const book = group?.books.find((item) => item.id === choice.book);
  if (!book || !choice.chapter.trim()) return "";
  return book.abbrev + " " + choice.chapter.trim() + (choice.verses.trim() ? ":" + choice.verses.trim() : "");
}

export function FidesWayCenter({ onOpenBible }: { onOpenBible: (reference: string) => void }) {
  const [tab, setTab] = useState<"songs" | "planner">("songs");
  const [stage, setStage] = useState<StageId>("pre-catecumenato");
  const [title, setTitle] = useState("Teminha");
  const [eventType, setEventType] = useState("Teminha");
  const [date, setDate] = useState(todayInput);
  const [readings, setReadings] = useState<Record<string, ReadingChoice>>(EMPTY_READINGS);
  const [chants, setChants] = useState<Record<string, string>>({
    entrance: "",
    response1: "",
    response2: "",
    response3: "",
    final: "",
  });
  const [notes, setNotes] = useState("");
  const [saved, setSaved] = useState<SavedCelebration[]>([]);
  const [loaded, setLoaded] = useState(false);

  useEffect(() => {
    try {
      const raw = window.localStorage.getItem(STORAGE_KEY);
      if (raw) {
        const parsed = JSON.parse(raw) as SavedCelebration[];
        if (Array.isArray(parsed)) setSaved(parsed);
      }
    } catch {
      window.localStorage.removeItem(STORAGE_KEY);
    }
    setLoaded(true);
  }, []);

  const currentStage = STAGES.find((item) => item.id === stage) ?? STAGES[0];
  const suggestions = useMemo(() => SONG_SUGGESTIONS[stage], [stage]);
  const chantFields = [
    ["entrance", "Canto de entrada"],
    ["response1", "Canto de resposta · primeira leitura"],
    ["response2", "Canto de resposta · segunda leitura"],
    ["response3", "Canto de resposta · terceira leitura"],
    ["final", "Canto final"],
  ] as const;

  function updateReading(groupId: string, field: keyof ReadingChoice, value: string) {
    setReadings((current) => ({
      ...current,
      [groupId]: { ...current[groupId], [field]: value },
    }));
  }

  function updateChant(key: string, value: string) {
    setChants((current) => ({ ...current, [key]: value }));
  }

  function persist(items: SavedCelebration[]) {
    setSaved(items);
    window.localStorage.setItem(STORAGE_KEY, JSON.stringify(items));
  }

  function saveCelebration() {
    if (!date || !title.trim()) return;
    const item: SavedCelebration = {
      id: "celebration-" + Date.now(),
      title: title.trim(),
      date,
      type: eventType,
      stage,
      readings: { ...readings },
      chants: { ...chants },
      notes: notes.trim(),
    };
    persist([item, ...saved]);
  }

  function removeCelebration(id: string) {
    persist(saved.filter((item) => item.id !== id));
  }

  return (
    <section className="fides-way-center">
      <div className="fides-page-intro">
        <span className="fides-overline">CAMINHO NEOCATECUMENAL</span>
        <h1>Palavra, canto e comunidade.</h1>
        <p>Consulte o catálogo do Ressuscitou e prepare, com sua comunidade, a celebração da Palavra.</p>
      </div>
      <div className="fides-way-tabs" role="tablist" aria-label="Área do Caminho Neocatecumenal">
        <button type="button" role="tab" aria-selected={tab === "songs"} className={tab === "songs" ? "is-active" : ""} onClick={() => setTab("songs")}>Livro de cantos</button>
        <button type="button" role="tab" aria-selected={tab === "planner"} className={tab === "planner" ? "is-active" : ""} onClick={() => setTab("planner")}>Preparar celebração</button>
      </div>

      {tab === "songs" ? (
        <div className="fides-way-catalogue">
          <div className="fides-way-catalogue-copy">
            <span className="fides-overline">RESSUSCITOU · CATÁLOGO OFICIAL</span>
            <h2>Livro de cantos.</h2>
            <p>Os títulos são publicados pelo portal brasileiro do Caminho e agrupados por etapa. Abra o catálogo abaixo para consultar a relação completa e atualizada.</p>
            <div className="fides-way-stage-picker">
              {STAGES.map((item) => (
                <button type="button" key={item.id} className={stage === item.id ? "is-active" : ""} onClick={() => setStage(item.id)}>
                  <strong>{item.label}</strong>
                  <small>Consultar repertório oficial</small>
                </button>
              ))}
            </div>
            <div className="fides-way-store-links">
              <a href={PLAY_STORE} target="_blank" rel="noreferrer">Aplicativo Ressuscitou para Android <ExternalLink size={14} /></a>
              <a href={IOS_STORE} target="_blank" rel="noreferrer">Aplicativo Ressuscitou para iPhone/iPad <ExternalLink size={14} /></a>
              <a href={INTERNATIONAL_PAGE} target="_blank" rel="noreferrer">Página internacional do Caminho <ExternalLink size={14} /></a>
            </div>
          </div>
          <div className="fides-way-portal">
            <div className="fides-way-portal-heading">
              <span>{currentStage.label}</span>
              <a href={currentStage.url} target="_blank" rel="noreferrer">Abrir catálogo oficial <ExternalLink size={14} /></a>
            </div>
            <iframe key={stage} title={"Catálogo Ressuscitou — " + currentStage.label} src={currentStage.url} loading="lazy" referrerPolicy="strict-origin-when-cross-origin" />
          </div>
          <div className="fides-way-rights-note">
            <strong>Sobre letras, cifras e gravações</strong>
            <p>O site oficial informa que o aplicativo Ressuscitou reúne letras, cifras e gravações atualizadas e que o material tem direitos reservados. Por isso, o Fides incorpora o catálogo público por etapa e oferece acesso à fonte autorizada, sem copiar letras ou áudios protegidos.</p>
            <p>O aplicativo oficial orienta que o conteúdo seja consultado para preparação e ensaio, não durante a celebração.</p>
          </div>
        </div>
      ) : (
        <div className="fides-celebration-planner">
          <div className="fides-celebration-planner-intro">
            <span className="fides-overline">PREPARAÇÃO EM COMUNIDADE</span>
            <h2>Roteiro da celebração.</h2>
            <p>Organize a data, quatro leituras e cinco cantos. O roteiro é uma ferramenta de planejamento local, não uma prescrição litúrgica universal.</p>
          </div>

          <div className="fides-celebration-details">
            <label>Nome da celebração
              <input value={title} onChange={(event) => setTitle(event.target.value)} placeholder="Ex.: Teminha — O Bom Pastor" />
            </label>
            <label>Tipo
              <select value={eventType} onChange={(event) => setEventType(event.target.value)}>
                <option>Teminha</option>
                <option>Convivência</option>
                <option>Celebração da Palavra</option>
                <option>Preparação pascal</option>
                <option>Outra celebração</option>
              </select>
            </label>
            <label>Data da celebração
              <input type="date" value={date} onChange={(event) => setDate(event.target.value)} />
            </label>
          </div>

          <div className="fides-celebration-section-heading">
            <span className="fides-overline">A PALAVRA</span>
            <h3>Quatro leituras.</h3>
            <p>Para o roteiro de teminha que você descreveu, os grupos de livros estão separados por tipo. A comunidade define o trecho de cada leitura.</p>
          </div>
          <div className="fides-celebration-readings">
            {READING_GROUPS.map((group, index) => (
              <article className="fides-celebration-reading" key={group.id}>
                <span className="fides-celebration-reading-number">0{index + 1}</span>
                <div className="fides-celebration-reading-main">
                  <h4>{group.title}</h4>
                  <label>Livro
                    <select value={readings[group.id].book} onChange={(event) => updateReading(group.id, "book", event.target.value)}>
                      {group.books.map((book) => <option key={book.id} value={book.id}>{book.name}</option>)}
                    </select>
                  </label>
                  <div className="fides-celebration-reference-fields">
                    <label>Capítulo
                      <input inputMode="numeric" value={readings[group.id].chapter} onChange={(event) => updateReading(group.id, "chapter", event.target.value.replace(/[^0-9]/g, ""))} placeholder="Ex.: 12" />
                    </label>
                    <label>Versículos (opcional)
                      <input value={readings[group.id].verses} onChange={(event) => updateReading(group.id, "verses", event.target.value.replace(/[^0-9,\-]/g, ""))} placeholder="Ex.: 1-8" />
                    </label>
                  </div>
                  {makeReference(group.id, readings[group.id]) && (
                    <button type="button" className="fides-celebration-open-reading" onClick={() => onOpenBible(makeReference(group.id, readings[group.id]))}>
                      Ler {makeReference(group.id, readings[group.id])} na Bíblia <BookOpen size={14} />
                    </button>
                  )}
                </div>
              </article>
            ))}
          </div>

          <div className="fides-celebration-section-heading">
            <span className="fides-overline">RESSUSCITOU</span>
            <h3>Os cantos.</h3>
            <p>Digite ou escolha o título conforme aparece no repertório oficial. As sugestões ajudam a escrever, mas confirme a versão na etapa correta do catálogo.</p>
          </div>
          <label className="fides-celebration-stage">Etapa do repertório
            <select value={stage} onChange={(event) => setStage(event.target.value as StageId)}>
              {STAGES.map((item) => <option key={item.id} value={item.id}>{item.label}</option>)}
            </select>
          </label>
          <datalist id="fides-ressuscitou-suggestions">
            {suggestions.map((song) => <option key={song} value={song} />)}
          </datalist>
          <div className="fides-celebration-chants">
            {chantFields.map(([key, label]) => (
              <label key={key}>{label}
                <input list="fides-ressuscitou-suggestions" value={chants[key]} onChange={(event) => updateChant(key, event.target.value)} placeholder="Título do canto no Ressuscitou" />
              </label>
            ))}
          </div>
          <label className="fides-celebration-notes">Observações para a equipe
            <input value={notes} onChange={(event) => setNotes(event.target.value)} placeholder="Salmista, distribuição das leituras, ensaio..." />
          </label>
          <div className="fides-celebration-save-row">
            <button type="button" className="fides-primary-button" onClick={saveCelebration} disabled={!date || !title.trim()}><Save size={16} /> Salvar roteiro</button>
            <a className="fides-secondary-button" href={currentStage.url} target="_blank" rel="noreferrer">Consultar cantos oficiais <ExternalLink size={15} /></a>
          </div>

          <div className="fides-saved-celebrations">
            <div className="fides-celebration-section-heading"><span className="fides-overline">SEU PLANEJAMENTO</span><h3>Celebrações preparadas.</h3></div>
            {!loaded && <p>Carregando seus roteiros…</p>}
            {loaded && saved.length === 0 && <p className="fides-empty">Ainda não há celebrações salvas neste aparelho.</p>}
            {saved.map((item) => (
              <article className="fides-saved-celebration" key={item.id}>
                <div className="fides-saved-celebration-head">
                  <div><span>{item.type} · {dateLabel(item.date)}</span><h4>{item.title}</h4></div>
                  <button type="button" aria-label="Excluir roteiro" onClick={() => removeCelebration(item.id)}><Trash2 size={16} /></button>
                </div>
                <div className="fides-saved-celebration-grid">
                  <div>
                    <strong>Leituras</strong>
                    {READING_GROUPS.map((group) => {
                      const reference = makeReference(group.id, item.readings[group.id] ?? EMPTY_READINGS[group.id]);
                      return reference ? <button type="button" key={group.id} onClick={() => onOpenBible(reference)}>{reference}</button> : null;
                    })}
                  </div>
                  <div>
                    <strong>Cantos</strong>
                    {chantFields.map(([key, label]) => item.chants[key] ? <p key={key}>{label}: {item.chants[key]}</p> : null)}
                  </div>
                </div>
                {item.notes && <p className="fides-saved-celebration-notes">{item.notes}</p>}
              </article>
            ))}
          </div>
        </div>
      )}
    </section>
  );
}
