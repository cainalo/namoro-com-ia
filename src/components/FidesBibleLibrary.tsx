import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { ArrowLeft, ArrowRight, Bookmark, BookmarkCheck, BookOpen, Search, X } from "lucide-react";

type BibleBookIndex = {
  id: string;
  slug: string;
  name: string;
  abbrev: string;
  testament: "AT" | "NT";
  chaptersCount: number;
  versesCount: number;
  volume: number;
};
type BibleIndex = {
  title: string;
  translator: string;
  approval: string;
  canon: string;
  totalBooks: number;
  totalChapters: number;
  totalVerses: number;
  digitalTextNotice: string;
  volumes: { id: number; file: string; books: number; bookIds: string[] }[];
  books: BibleBookIndex[];
};
type BibleVerse = { v: number; t: string };
type BibleBookData = BibleBookIndex & { chapters: Record<string, BibleVerse[]> };
type BibleVolume = { volume: number; books: BibleBookData[] };
type SearchResult = { bookId: string; chapter: number; verse: number; reference: string; text: string };
type PassageRef = { bookId: string; chapter: number; verse: number };

const LAST_LOCATION_KEY = "fides:bible:last-location";
const REQUESTED_REFERENCE_KEY = "fides:bible:requested-reference";

const BOOK_ALIASES: Record<string, string> = {
  gen:"GEN", genesis:"GEN", genesisbook:"GEN",
  ex:"EXO", exod:"EXO", exodus:"EXO",
  lev:"LEV", leviticus:"LEV",
  num:"NUM", numbers:"NUM",
  deut:"DEU", deuteronomy:"DEU",
  josh:"JOS", joshua:"JOS",
  judg:"JDG", judges:"JDG",
  ruth:"RUT", rut:"RUT",
  "1 sam":"1SA", "1 samuel":"1SA", "1sm":"1SA",
  "2 sam":"2SA", "2 samuel":"2SA", "2sm":"2SA",
  "1 kings":"1KI", "1 kgs":"1KI", "1 rs":"1KI", "1 reis":"1KI",
  "2 kings":"2KI", "2 kgs":"2KI", "2 rs":"2KI", "2 reis":"2KI",
  "1 chr":"1CH", "1 chron":"1CH", "1 cr":"1CH",
  "2 chr":"2CH", "2 chron":"2CH", "2 cr":"2CH",
  ezra:"EZR", ezr:"EZR",
  neh:"NEH", nehemiah:"NEH",
  tob:"TOB", tobit:"TOB",
  jdt:"JDT", judith:"JDT",
  esth:"EST", esther:"EST",
  "1 macc":"1MA", "1 mac":"1MA", "1 mc":"1MA",
  "2 macc":"2MA", "2 mac":"2MA", "2 mc":"2MA",
  job:"JOB",
  ps:"PSA", psa:"PSA", psalm:"PSA", psalms:"PSA",
  prov:"PRO", proverbs:"PRO",
  eccl:"ECC", ecclesiastes:"ECC", qoh:"ECC",
  song:"SNG", cant:"SNG", "song of songs":"SNG", canticles:"SNG",
  wis:"WIS", wisdom:"WIS",
  sir:"SIR", sirach:"SIR", ecclus:"SIR",
  isa:"ISA", isaiah:"ISA",
  jer:"JER", jeremiah:"JER",
  lam:"LAM", lamentations:"LAM",
  bar:"BAR", baruch:"BAR",
  ezek:"EZE", ezekiel:"EZE", eze:"EZE",
  dan:"DAN", daniel:"DAN",
  hos:"HOS", hosea:"HOS",
  joel:"JOE", joe:"JOE",
  amos:"AMO", amo:"AMO",
  obad:"OBA", obadiah:"OBA",
  jonah:"JON", jon:"JON",
  mic:"MIC", micah:"MIC",
  nah:"NAH", nahum:"NAH",
  hab:"HAB", habakkuk:"HAB",
  zeph:"ZEP", zephaniah:"ZEP",
  hag:"HAG", haggai:"HAG",
  zech:"ZEC", zechariah:"ZEC",
  mal:"MAL", malachi:"MAL",
  matt:"MAT", mt:"MAT", matthew:"MAT",
  mark:"MRK", mrk:"MRK", mk:"MRK",
  luke:"LUK", lk:"LUK", luk:"LUK",
  john:"JHN", jn:"JHN", jhn:"JHN",
  acts:"ACT", act:"ACT",
  rom:"ROM", romans:"ROM",
  "1 cor":"1CO", "1 corinthians":"1CO",
  "2 cor":"2CO", "2 corinthians":"2CO",
  gal:"GAL", galatians:"GAL",
  eph:"EPH", ephesians:"EPH",
  phil:"PHP", philippians:"PHP", php:"PHP",
  col:"COL", colossians:"COL",
  "1 thess":"1TH", "1 thessalonians":"1TH",
  "2 thess":"2TH", "2 thessalonians":"2TH",
  "1 tim":"1TI", "1 timothy":"1TI",
  "2 tim":"2TI", "2 timothy":"2TI",
  tit:"TIT", titus:"TIT",
  phlm:"PHM", philemon:"PHM", phm:"PHM",
  heb:"HEB", hebrews:"HEB",
  jas:"JAS", james:"JAS",
  "1 pet":"1PE", "1 peter":"1PE",
  "2 pet":"2PE", "2 peter":"2PE",
  "1 john":"1JN", "1 jn":"1JN", "1 jo":"1JN",
  "2 john":"2JN", "2 jn":"2JN", "2 jo":"2JN",
  "3 john":"3JN", "3 jn":"3JN", "3 jo":"3JN",
  jude:"JUD", jud:"JUD",
  rev:"REV", revelation:"REV", apocalypse:"REV"
};

function normalize(value: string) {
  return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLocaleLowerCase("pt-BR");
}

function normalizeReferenceBook(value: string) {
  return normalize(value).replace(/[.,]/g, "").replace(/\s+/g, " ").trim();
}

function vulgatePsalmNumber(hebrewNumber: number, verse: number) {
  if (hebrewNumber <= 8) return hebrewNumber;
  if (hebrewNumber <= 113) return hebrewNumber - 1;
  if (hebrewNumber <= 115) return 113;
  if (hebrewNumber === 116) return verse >= 10 ? 115 : 114;
  if (hebrewNumber <= 146) return hebrewNumber - 1;
  if (hebrewNumber === 147) return verse >= 12 ? 147 : 146;
  return hebrewNumber;
}

function parsePassageReference(reference: string): PassageRef | null {
  const input = reference.replace(/[–—]/g, "-").trim();
  const match = /^(.+?)\s+(\d+):(\d+)/.exec(input);
  if (!match) return null;
  const key = normalizeReferenceBook(match[1]);
  const bookId = BOOK_ALIASES[key];
  const rawChapter = Number(match[2]);
  const verse = Number(match[3]);
  if (!bookId || !Number.isInteger(rawChapter) || !Number.isInteger(verse)) return null;
  const chapter = bookId === "PSA" ? vulgatePsalmNumber(rawChapter, verse) : rawChapter;
  return { bookId, chapter, verse };
}

export function FidesBibleLibrary({
  favoriteIds,
  onToggleFavorite,
}: {
  favoriteIds: string[];
  onToggleFavorite: (id: string) => void;
}) {
  const [index, setIndex] = useState<BibleIndex | null>(null);
  const [loadError, setLoadError] = useState("");
  const [selectedBookId, setSelectedBookId] = useState("");
  const [selectedChapter, setSelectedChapter] = useState(1);
  const [targetVerse, setTargetVerse] = useState<number | null>(null);
  const [readerOpen, setReaderOpen] = useState(false);
  const [loadedVolumes, setLoadedVolumes] = useState<Record<number, BibleVolume>>({});
  const volumeCache = useRef<Record<number, BibleVolume>>({});
  const [loadingVolume, setLoadingVolume] = useState(false);
  const [testamentFilter, setTestamentFilter] = useState<"AT" | "NT">("AT");
  const [bookSearch, setBookSearch] = useState("");
  const [verseSearch, setVerseSearch] = useState("");
  const [searchResults, setSearchResults] = useState<SearchResult[]>([]);
  const [searching, setSearching] = useState(false);
  const [searchError, setSearchError] = useState("");
  const [searchPanelOpen, setSearchPanelOpen] = useState(false);

  useEffect(() => {
    let active = true;
    fetch("/bible/index.json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("O índice bíblico não está disponível neste aparelho.");
        return await response.json() as BibleIndex;
      })
      .then((data) => {
        if (!active) return;
        setIndex(data);
        const requested = window.localStorage.getItem(REQUESTED_REFERENCE_KEY);
        if (requested) {
          window.localStorage.removeItem(REQUESTED_REFERENCE_KEY);
          const parsed = parsePassageReference(requested);
          if (parsed && data.books.some((book) => book.id === parsed.bookId && parsed.chapter <= book.chaptersCount)) {
            setSelectedBookId(parsed.bookId);
            setSelectedChapter(parsed.chapter);
            setTargetVerse(parsed.verse);
            setReaderOpen(true);
            return;
          }
        }
        const saved = window.localStorage.getItem(LAST_LOCATION_KEY);
        if (saved) {
          const parts = saved.split(":");
          const validBook = data.books.find((book) => book.id === parts[0]);
          const parsedChapter = Number(parts[1]);
          if (validBook && Number.isInteger(parsedChapter) && parsedChapter > 0 && parsedChapter <= validBook.chaptersCount) {
            setSelectedBookId(validBook.id);
            setSelectedChapter(parsedChapter);
            setReaderOpen(true);
          }
        }
      })
      .catch((error: unknown) => {
        if (active) setLoadError(error instanceof Error ? error.message : "Não foi possível abrir o índice bíblico.");
      });
    return () => { active = false; };
  }, []);

  const selectedBook = index?.books.find((book) => book.id === selectedBookId) ?? null;

  const loadVolume = useCallback(async (volumeId: number): Promise<BibleVolume> => {
    const cached = volumeCache.current[volumeId];
    if (cached) return cached;
    if (!index) throw new Error("O índice bíblico ainda está sendo preparado.");
    const metadata = index.volumes.find((volume) => volume.id === volumeId);
    if (!metadata) throw new Error("Este volume bíblico não foi encontrado.");
    setLoadingVolume(true);
    try {
      const response = await fetch(metadata.file, { cache: "force-cache" });
      if (!response.ok) throw new Error("Não foi possível carregar este volume da Bíblia.");
      const volume = await response.json() as BibleVolume;
      volumeCache.current[volumeId] = volume;
      setLoadedVolumes((current) => ({ ...current, [volumeId]: volume }));
      return volume;
    } finally {
      setLoadingVolume(false);
    }
  }, [index]);

  useEffect(() => {
    if (!selectedBook) return;
    void loadVolume(selectedBook.volume).catch((error: unknown) => {
      setLoadError(error instanceof Error ? error.message : "Não foi possível abrir este livro.");
    });
  }, [selectedBook, loadVolume]);

  useEffect(() => {
    if (readerOpen && selectedBookId) {
      window.localStorage.setItem(LAST_LOCATION_KEY, selectedBookId + ":" + selectedChapter);
    }
  }, [readerOpen, selectedBookId, selectedChapter]);

  useEffect(() => {
    if (!readerOpen || targetVerse === null) return;
    const element = document.getElementById("fides-bible-verse-" + targetVerse);
    if (element) element.scrollIntoView({ behavior: "smooth", block: "center" });
  }, [readerOpen, targetVerse, loadedVolumes, selectedChapter]);

  const selectedVolume = selectedBook ? loadedVolumes[selectedBook.volume] : undefined;
  const selectedBookData = selectedVolume?.books.find((book) => book.id === selectedBookId);
  const verses = selectedBookData?.chapters[String(selectedChapter)] ?? [];
  const chapterFavoriteId = selectedBook ? "bible:" + selectedBook.id + "-" + selectedChapter : "";
  const isFavorite = chapterFavoriteId ? favoriteIds.includes(chapterFavoriteId) : false;

  const visibleBooks = useMemo(() => (index?.books ?? []).filter((book) =>
    book.testament === testamentFilter &&
    (!bookSearch.trim() || normalize(book.name + " " + book.abbrev).includes(normalize(bookSearch.trim())))
  ), [index, testamentFilter, bookSearch]);

  async function runVerseSearch() {
    if (!index || verseSearch.trim().length < 2 || searching) return;
    setSearching(true);
    setSearchError("");
    setSearchResults([]);
    try {
      const volumes = await Promise.all(index.volumes.map(async (volume) => {
        const cached = volumeCache.current[volume.id];
        if (cached) return cached;
        const response = await fetch(volume.file, { cache: "force-cache" });
        if (!response.ok) throw new Error("Não foi possível pesquisar todos os livros bíblicos.");
        const data = await response.json() as BibleVolume;
        volumeCache.current[volume.id] = data;
        setLoadedVolumes((current) => ({ ...current, [volume.id]: data }));
        return data;
      }));
      const needle = normalize(verseSearch.trim());
      const results: SearchResult[] = [];
      for (const volume of volumes) {
        for (const book of volume.books) {
          for (const [chapter, entries] of Object.entries(book.chapters)) {
            for (const entry of entries) {
              if (normalize(entry.t).includes(needle)) {
                results.push({
                  bookId: book.id,
                  chapter: Number(chapter),
                  verse: entry.v,
                  reference: book.abbrev + " " + chapter + "," + entry.v,
                  text: entry.t,
                });
                if (results.length >= 80) break;
              }
            }
            if (results.length >= 80) break;
          }
          if (results.length >= 80) break;
        }
        if (results.length >= 80) break;
      }
      setSearchResults(results);
      setSearchPanelOpen(true);
    } catch (error) {
      setSearchError(error instanceof Error ? error.message : "A pesquisa não foi concluída.");
    } finally {
      setSearching(false);
    }
  }

  function openSearchResult(result: SearchResult) {
    setSelectedBookId(result.bookId);
    setSelectedChapter(result.chapter);
    setTargetVerse(result.verse);
    setReaderOpen(true);
    setSearchPanelOpen(false);
  }

  function openBook(book: BibleBookIndex) {
    setSelectedBookId(book.id);
    setSelectedChapter(1);
    setTargetVerse(null);
    setReaderOpen(true);
    setLoadError("");
  }

  function closeReader() {
    setReaderOpen(false);
    setTargetVerse(null);
    setBookSearch("");
    window.localStorage.removeItem(LAST_LOCATION_KEY);
  }

  if (loadError && !index) {
    return <section className="fides-bible"><div className="fides-page-intro"><span className="fides-overline">SAGRADA ESCRITURA</span><h1>Bíblia.</h1><p>{loadError}</p></div></section>;
  }

  if (!index) {
    return <section className="fides-bible"><div className="fides-page-intro"><span className="fides-overline">SAGRADA ESCRITURA</span><h1>Bíblia.</h1><p>Preparando os 73 livros para leitura neste aparelho…</p></div></section>;
  }

  if (readerOpen && selectedBook) {
    return (
      <section className="fides-bible">
        <div className="fides-page-intro fides-bible-intro">
          <span className="fides-overline">SAGRADA ESCRITURA · CÂNON CATÓLICO</span>
          <h1>Bíblia.</h1>
          <p>{index.totalBooks} livros · {index.totalChapters.toLocaleString("pt-BR")} capítulos · {index.totalVerses.toLocaleString("pt-BR")} versículos</p>
          <span className="fides-bible-offline"><span /> Bíblia completa incluída no aplicativo para leitura offline</span>
        </div>
        <div className="fides-bible-reader">
          <div className="fides-bible-reader-tools">
            <button className="fides-back-link" onClick={closeReader}><ArrowLeft size={16} /> Todos os livros</button>
            <button type="button" className={isFavorite ? "fides-icon-button is-saved" : "fides-icon-button"} onClick={() => onToggleFavorite(chapterFavoriteId)} aria-label={isFavorite ? "Remover capítulo dos salvos" : "Salvar capítulo"} title={isFavorite ? "Remover dos salvos" : "Salvar capítulo"}>{isFavorite ? <BookmarkCheck size={19} /> : <Bookmark size={19} />}</button>
          </div>
          <div className="fides-bible-reader-heading">
            <span className="fides-overline">{selectedBook.testament === "AT" ? "ANTIGO TESTAMENTO" : "NOVO TESTAMENTO"}</span>
            <h1>{selectedBook.name}</h1>
            <div className="fides-bible-chapter-row">
              <span>Capítulo</span>
              <select aria-label="Selecionar capítulo" value={selectedChapter} onChange={(event) => { setSelectedChapter(Number(event.target.value)); setTargetVerse(null); }}>
                {Array.from({ length: selectedBook.chaptersCount }, (_, i) => i + 1).map((chapter) => <option key={chapter} value={chapter}>{chapter}</option>)}
              </select>
              <span className="fides-bible-reference">{selectedBook.abbrev} {selectedChapter}</span>
            </div>
          </div>
          {loadingVolume && !verses.length ? <div className="fides-bible-loading">Abrindo capítulo…</div> : <div className="fides-bible-verses">{verses.map((verse) => <p key={verse.v} id={"fides-bible-verse-" + verse.v} className={targetVerse === verse.v ? "is-target" : ""}><sup>{verse.v}</sup>{verse.t}</p>)}</div>}
          {loadError && <p className="fides-bible-error">{loadError}</p>}
          <div className="fides-bible-chapter-nav">
            <button type="button" disabled={selectedChapter <= 1} onClick={() => { setSelectedChapter((value) => value - 1); setTargetVerse(null); }}><ArrowLeft size={16} /> Anterior</button>
            <button type="button" disabled={selectedChapter >= selectedBook.chaptersCount} onClick={() => { setSelectedChapter((value) => value + 1); setTargetVerse(null); }}>Próximo <ArrowRight size={16} /></button>
          </div>
        </div>
        <p className="fides-bible-source-note">Tradução histórica do Pe. Manuel de Matos Soares, a partir da Vulgata Sixto-Clementina. A transcrição digital tem correções de OCR assistidas por IA; confira a nota de edição abaixo.</p>
        <details className="fides-bible-credits"><summary>Sobre esta edição e os créditos</summary><p>{index.digitalTextNotice}</p><a href="https://github.com/bibliacatolica/biblia" target="_blank" rel="noreferrer">Consultar a fonte digital e sua licença</a></details>
      </section>
    );
  }

  return (
    <section className="fides-bible">
      <div className="fides-page-intro fides-bible-intro">
        <span className="fides-overline">SAGRADA ESCRITURA · CÂNON CATÓLICO</span>
        <h1>Bíblia.</h1>
        <p>Os 73 livros da Sagrada Escritura, incluindo os livros deuterocanônicos, organizados para leitura por livro e capítulo.</p>
        <span className="fides-bible-offline"><span /> Bíblia completa incluída no aplicativo para leitura offline</span>
      </div>
      <div className="fides-bible-search">
        <label className="fides-search"><Search size={17} /><input value={verseSearch} onChange={(event) => setVerseSearch(event.target.value)} onKeyDown={(event) => { if (event.key === "Enter") void runVerseSearch(); }} placeholder="Pesquisar uma palavra ou passagem na Bíblia…" /></label>
        <button className="fides-primary-button" type="button" onClick={() => void runVerseSearch()} disabled={searching || verseSearch.trim().length < 2}>{searching ? "Pesquisando…" : "Pesquisar"}</button>
      </div>
      {searchError && <p className="fides-bible-error">{searchError}</p>}
      {searchPanelOpen && (
        <div className="fides-bible-search-results">
          <div className="fides-bible-search-results-head"><strong>Resultados da pesquisa</strong><button type="button" onClick={() => { setSearchPanelOpen(false); setSearchResults([]); }} aria-label="Fechar pesquisa"><X size={17} /></button></div>
          {searchResults.length === 0 ? <p>Nenhum versículo encontrado para esta expressão.</p> : searchResults.map((result, i) => <button key={result.bookId + "-" + result.chapter + "-" + result.verse + "-" + i} type="button" onClick={() => openSearchResult(result)}><strong>{result.reference}</strong><span>{result.text}</span></button>)}
        </div>
      )}
      <div className="fides-bible-book-tools">
        <div className="fides-segmented-row">
          <button className={testamentFilter === "AT" ? "is-selected" : ""} onClick={() => setTestamentFilter("AT")}>Antigo Testamento</button>
          <button className={testamentFilter === "NT" ? "is-selected" : ""} onClick={() => setTestamentFilter("NT")}>Novo Testamento</button>
        </div>
        <label className="fides-search fides-bible-book-search"><Search size={16} /><input value={bookSearch} onChange={(event) => setBookSearch(event.target.value)} placeholder="Encontrar livro…" /></label>
      </div>
      <div className="fides-bible-book-list">
        {visibleBooks.map((book) => <button key={book.id} className="fides-bible-book" type="button" onClick={() => openBook(book)}>
          <span className="fides-bible-book-abbrev">{book.abbrev}</span>
          <span><strong>{book.name}</strong><small>{book.chaptersCount} capítulos · {book.versesCount.toLocaleString("pt-BR")} versículos</small></span>
          <ArrowRight size={17} />
        </button>)}
      </div>
      <details className="fides-bible-credits"><summary>Sobre a tradução e os créditos</summary><p>{index.translator}. Aprovação histórica indicada pela fonte: {index.approval}. A edição digital é uma transcrição independente com correções de OCR assistidas por IA; erros residuais podem existir.</p><a href="https://github.com/bibliacatolica/biblia" target="_blank" rel="noreferrer">Fonte digital e licença CC0</a></details>
    </section>
  );
}
