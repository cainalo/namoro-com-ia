import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { BIBLE_THEME_TERMS } from "@/lib/fides-biblical-themes";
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
type PassageRef = { bookId: string; chapter: number; verse: number; endVerse?: number };
type BibleStudyNote = {
  id: string; bookId: string; chapter: number; start: number; end: number;
  title: string; comment: string; tradition: string; catechism: string;
  catechismUrl: string; parallels: { label: string; reference: string }[];
};
type LogiaExcerpt = {
  work?: string; author?: string; author_name?: string; title?: string;
  start?: number; end?: number; heading?: string; locus?: string;
  text: string; source?: string; url?: string; status?: string;
};
type LogiaChapter = {
  verses?: { verse: number; ref?: string; excerpts?: string[] }[];
  excerpts?: Record<string, LogiaExcerpt>;
};

const LAST_LOCATION_KEY = "fides:bible:last-location";
const REQUESTED_REFERENCE_KEY = "fides:bible:requested-reference";
const LOGIA_CHAPTER_API = "https://logia.faith/api/v1/chapters/";
const HISTORICAL_CATHOLIC_AUTHORS = [
  "augustine", "john chrysostom", "chrysostom", "basil of caesarea", "cyril of alexandria",
  "gregory the great", "bernard of clairvaux", "thomas aquinas", "robert bellarmine",
  "cornelius a lapide", "george leo haydock", "haydock"
];
const OPENBIBLE_BOOK_NAMES: Record<string, string> = {
  GEN:"Genesis", EXO:"Exodus", LEV:"Leviticus", NUM:"Numbers", DEU:"Deuteronomy",
  JOS:"Joshua", JDG:"Judges", RUT:"Ruth", "1SA":"1 Samuel", "2SA":"2 Samuel",
  "1KI":"1 Kings", "2KI":"2 Kings", "1CH":"1 Chronicles", "2CH":"2 Chronicles",
  EZR:"Ezra", NEH:"Nehemiah", JOB:"Job", PSA:"Psalms", PRO:"Proverbs",
  ECC:"Ecclesiastes", SNG:"Song of Solomon", ISA:"Isaiah", JER:"Jeremiah",
  LAM:"Lamentations", EZE:"Ezekiel", DAN:"Daniel", HOS:"Hosea", JOE:"Joel",
  AMO:"Amos", OBA:"Obadiah", JON:"Jonah", MIC:"Micah", NAH:"Nahum",
  HAB:"Habakkuk", ZEP:"Zephaniah", HAG:"Haggai", ZEC:"Zechariah", MAL:"Malachi",
  MAT:"Matthew", MRK:"Mark", LUK:"Luke", JHN:"John", ACT:"Acts", ROM:"Romans",
  "1CO":"1 Corinthians", "2CO":"2 Corinthians", GAL:"Galatians", EPH:"Ephesians",
  PHP:"Philippians", COL:"Colossians", "1TH":"1 Thessalonians", "2TH":"2 Thessalonians",
  "1TI":"1 Timothy", "2TI":"2 Timothy", TIT:"Titus", PHM:"Philemon", HEB:"Hebrews",
  JAS:"James", "1PE":"1 Peter", "2PE":"2 Peter", "1JN":"1 John", "2JN":"2 John",
  "3JN":"3 John", JUD:"Jude", REV:"Revelation"
};
function isHistoricalCatholicAuthor(name: string) {
  const value = normalize(name);
  return HISTORICAL_CATHOLIC_AUTHORS.some((author) => value.includes(author));
}

const BOOK_ALIASES: Record<string, string> = {
  gn:"GEN", ex:"EXO", lv:"LEV", nm:"NUM", dt:"DEU", js:"JOS", jz:"JDG", rt:"RUT",
  "1 sm":"1SA", "2 sm":"2SA", "1 rs":"1KI", "2 rs":"2KI", "1 cr":"1CH", "2 cr":"2CH",
  esd:"EZR", ne:"NEH", tb:"TOB", jt:"JDT", est:"EST", "1 mc":"1MA", "2 mc":"2MA",
  sl:"PSA", pv:"PRO", ecl:"ECC", ct:"SNG", sb:"WIS", eclo:"SIR", is:"ISA", jr:"JER",
  lm:"LAM", br:"BAR", ez:"EZE", dn:"DAN", os:"HOS", jl:"JOE", am:"AMO", abd:"OBA",
  jn:"JON", mq:"MIC", na:"NAH", hab:"HAB", sf:"ZEP", ag:"HAG", zc:"ZEC", ml:"MAL",
  "1cr":"1CH", "2cr":"2CH", "1mc":"1MA", "2mc":"2MA",
  "1cor":"1CO", "2cor":"2CO", "1ts":"1TH", "2ts":"2TH",
  "1tm":"1TI", "2tm":"2TI", "1pd":"1PE", "2pd":"2PE",
  "1jo":"1JN", "2jo":"2JN", "3jo":"3JN",
  mt:"MAT", mc:"MRK", lc:"LUK", jo:"JHN", at:"ACT", rm:"ROM", "1 cor":"1CO", "2 cor":"2CO",
  gl:"GAL", ef:"EPH", fl:"PHP", cl:"COL", "1 ts":"1TH", "2 ts":"2TH", "1 tm":"1TI",
  "2 tm":"2TI", tt:"TIT", fm:"PHM", hb:"HEB", tg:"JAS", "1 pd":"1PE", "2 pd":"2PE",
  "1 jo":"1JN", "2 jo":"2JN", "3 jo":"3JN", jd:"JUD", ap:"REV",
  gen:"GEN", genesis:"GEN", genesisbook:"GEN",
  exod:"EXO", exodus:"EXO",
  leviticus:"LEV",
  num:"NUM", numbers:"NUM",
  deut:"DEU", deuteronomy:"DEU",
  josh:"JOS", joshua:"JOS",
  judg:"JDG", judges:"JDG",
  ruth:"RUT", rut:"RUT",
  "1 sam":"1SA", "1 samuel":"1SA", "1sm":"1SA",
  "2 sam":"2SA", "2 samuel":"2SA", "2sm":"2SA",
  "1 kings":"1KI", "1 kgs":"1KI", "1 reis":"1KI",
  "2 kings":"2KI", "2 kgs":"2KI", "2 reis":"2KI",
  "1 chr":"1CH", "1 chron":"1CH", "1 crônicas":"1CH",
  "2 chr":"2CH", "2 chron":"2CH", "2 crônicas":"2CH",
  ezra:"EZR", ezr:"EZR", nehemiah:"NEH",
  tob:"TOB", tobit:"TOB", jdt:"JDT", judith:"JDT",
  esth:"EST", esther:"EST", "1 macc":"1MA", "1 mac":"1MA",
  "2 macc":"2MA", "2 mac":"2MA", job:"JOB",
  ps:"PSA", psa:"PSA", psalm:"PSA", psalms:"PSA",
  prov:"PRO", proverbs:"PRO", ecclesiastes:"ECC", qoh:"ECC",
  song:"SNG", cant:"SNG", "song of songs":"SNG", canticles:"SNG",
  wis:"WIS", wisdom:"WIS", sir:"SIR", sirach:"SIR", ecclus:"SIR",
  isa:"ISA", isaiah:"ISA", jer:"JER", jeremiah:"JER", lam:"LAM", lamentations:"LAM",
  bar:"BAR", baruch:"BAR", ezek:"EZE", ezekiel:"EZE", eze:"EZE", dan:"DAN", daniel:"DAN",
  hos:"HOS", hosea:"HOS", joel:"JOE", joe:"JOE", amos:"AMO", amo:"AMO",
  obad:"OBA", obadiah:"OBA", jonah:"JON", jon:"JON", mic:"MIC", micah:"MIC",
  nah:"NAH", nahum:"NAH", habakkuk:"HAB", zeph:"ZEP", zephaniah:"ZEP",
  hag:"HAG", haggai:"HAG", zech:"ZEC", zechariah:"ZEC", mal:"MAL", malachi:"MAL",
  matt:"MAT", matthew:"MAT", mark:"MRK", mrk:"MRK", mk:"MRK",
  luke:"LUK", lk:"LUK", luk:"LUK", john:"JHN", jn:"JHN", jhn:"JHN",
  acts:"ACT", act:"ACT", rom:"ROM", romans:"ROM",
  "1 corinthians":"1CO", "2 corinthians":"2CO", gal:"GAL", galatians:"GAL",
  eph:"EPH", ephesians:"EPH", phil:"PHP", philippians:"PHP", php:"PHP",
  col:"COL", colossians:"COL", "1 thess":"1TH", "1 thessalonians":"1TH",
  "2 thess":"2TH", "2 thessalonians":"2TH", "1 tim":"1TI", "1 timothy":"1TI",
  "2 tim":"2TI", "2 timothy":"2TI", tit:"TIT", titus:"TIT",
  phlm:"PHM", philemon:"PHM", phm:"PHM", heb:"HEB", hebrews:"HEB",
  jas:"JAS", james:"JAS", "1 pet":"1PE", "1 peter":"1PE", "2 pet":"2PE", "2 peter":"2PE",
  "1 john":"1JN", "1 jn":"1JN", "2 john":"2JN", "2 jn":"2JN", "3 john":"3JN", "3 jn":"3JN",
  jude:"JUD", jud:"JUD", rev:"REV", revelation:"REV", apocalypse:"REV"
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


function normalizeThemeWord(value: string) {
  return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLocaleLowerCase("pt-BR");
}
const BIBLE_THEME_BY_TERM = new Map<string, string>();
BIBLE_THEME_TERMS.forEach((theme) => theme.terms.forEach((term) => {
  BIBLE_THEME_BY_TERM.set(normalizeThemeWord(term), theme.id);
}));
function renderBibleVerseText(text: string, onOpenStudy: (id: string) => void) {
  const result: (string | JSX.Element)[] = [];
  const wordPattern = /[\p{L}\p{M}]+/gu;
  let cursor = 0;
  let match: RegExpExecArray | null;
  while ((match = wordPattern.exec(text)) !== null) {
    if (match.index > cursor) result.push(text.slice(cursor, match.index));
    const topicId = BIBLE_THEME_BY_TERM.get(normalizeThemeWord(match[0]));
    if (topicId) result.push(<button type="button" key={match.index} className="fides-bible-theme-link" onClick={() => onOpenStudy(topicId)} title="Abrir o tema na Biblioteca">{match[0]}</button>);
    else result.push(match[0]);
    cursor = match.index + match[0].length;
  }
  if (cursor < text.length) result.push(text.slice(cursor));
  return result;
}

function parsePassageReference(reference: string): PassageRef | null {
  const input = reference.replace(/[–—]/g, "-").trim();
  const match = /^(.+?)\s+(\d+)(?:[:,](\d+)(?:\s*[-–]\s*(\d+))?)?/.exec(input);
  if (!match) return null;
  const key = normalizeReferenceBook(match[1]);
  const bookId = BOOK_ALIASES[key];
  const rawChapter = Number(match[2]);
  const verse = match[3] ? Number(match[3]) : 1;
  if (!bookId || !Number.isInteger(rawChapter) || !Number.isInteger(verse)) return null;
  const chapter = bookId === "PSA" ? vulgatePsalmNumber(rawChapter, verse) : rawChapter;
  const endVerse = match[4] ? Number(match[4]) : undefined;
  return { bookId, chapter, verse, ...(endVerse && endVerse >= verse ? { endVerse } : {}) };
}

export function FidesBibleLibrary({
  favoriteIds,
  onToggleFavorite,
  onOpenStudy,
}: {
  favoriteIds: string[];
  onToggleFavorite: (id: string) => void;
  onOpenStudy: (id: string) => void;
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
  const [studyNotes, setStudyNotes] = useState<BibleStudyNote[]>([]);
  const [selectionStart, setSelectionStart] = useState<number | null>(null);
  const [selectionEnd, setSelectionEnd] = useState<number | null>(null);
  const [logiaChapter, setLogiaChapter] = useState<LogiaChapter | null>(null);
  const [logiaLoading, setLogiaLoading] = useState(false);
  const [logiaError, setLogiaError] = useState("");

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
            setSelectionStart(parsed.verse);
            setSelectionEnd(parsed.endVerse ?? null);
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

  useEffect(() => {
    let active = true;
    fetch("/bible/study-notes.json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) return [] as BibleStudyNote[];
        return await response.json() as BibleStudyNote[];
      })
      .then((notes) => { if (active) setStudyNotes(notes); })
      .catch(() => { if (active) setStudyNotes([]); });
    return () => { active = false; };
  }, []);

  useEffect(() => {
    if (!readerOpen || !selectedBookId) {
      setLogiaChapter(null);
      setLogiaLoading(false);
      return;
    }
    const controller = new AbortController();
    setLogiaChapter(null);
    setLogiaError("");
    setLogiaLoading(true);
    fetch(LOGIA_CHAPTER_API + selectedBookId + "." + selectedChapter + ".json", {
      signal: controller.signal,
      headers: { Accept: "application/json" },
    })
      .then(async (response) => {
        if (!response.ok) throw new Error("Não há comentário público indexado para este capítulo nesta fonte.");
        return await response.json() as LogiaChapter;
      })
      .then((data) => {
        if (!controller.signal.aborted) setLogiaChapter(data);
      })
      .catch((error: unknown) => {
        if (controller.signal.aborted) return;
        setLogiaError(error instanceof Error ? error.message : "Não foi possível consultar a fonte histórica.");
      })
      .finally(() => {
        if (!controller.signal.aborted) setLogiaLoading(false);
      });
    return () => controller.abort();
  }, [readerOpen, selectedBookId, selectedChapter]);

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
  const selectedVerseRange = selectionStart === null ? null : {
    start: Math.min(selectionStart, selectionEnd ?? selectionStart),
    end: Math.max(selectionStart, selectionEnd ?? selectionStart),
  };
  const selectedVerseText = selectedVerseRange
    ? verses
        .filter((verse) => verse.v >= selectedVerseRange.start && verse.v <= selectedVerseRange.end)
        .map((verse) => verse.t)
        .join(" ")
    : "";
  const matchingStudyNotes = useMemo(() => {
    if (!selectedVerseRange) return [];
    return studyNotes.filter((note) =>
      note.bookId === selectedBookId &&
      note.chapter === selectedChapter &&
      note.start <= selectedVerseRange.end &&
      note.end >= selectedVerseRange.start
    );
  }, [studyNotes, selectedBookId, selectedChapter, selectedVerseRange?.start, selectedVerseRange?.end]);

  function selectVerse(verse: number) {
    if (selectionStart === null || selectionEnd !== null) {
      setSelectionStart(verse);
      setSelectionEnd(null);
    } else {
      setSelectionEnd(verse);
    }
  }
  function openParallel(reference: string) {
    const parsed = parsePassageReference(reference);
    if (!parsed) return;
    setSelectedBookId(parsed.bookId);
    setSelectedChapter(parsed.chapter);
    setTargetVerse(parsed.verse);
    setSelectionStart(null);
    setSelectionEnd(null);
    setReaderOpen(true);
    setLoadError("");
  }

  const historicalCommentaries = useMemo(() => {
    if (!selectedVerseRange || !logiaChapter?.verses || !logiaChapter.excerpts) return [];
    return logiaChapter.verses
      .filter((verse) => verse.verse >= selectedVerseRange.start && verse.verse <= selectedVerseRange.end)
      .flatMap((verse) => (verse.excerpts ?? []).map((id) => ({
        verse: verse.verse,
        id,
        excerpt: logiaChapter.excerpts?.[id],
      })))
      .filter((item) =>
        item.excerpt &&
        item.excerpt.status !== "ai_draft" &&
        isHistoricalCatholicAuthor(item.excerpt.author_name ?? item.excerpt.author ?? "")
      )
      .slice(0, 12);
  }, [logiaChapter, selectedVerseRange?.start, selectedVerseRange?.end]);

  const openBibleJerusalemNote = "As notas e os paralelos editoriais da Bíblia de Jerusalém são protegidos por direitos autorais. O Fides não os reproduz nem atribui a outras fontes a identidade de aparato da Bíblia de Jerusalém. As referências públicas abaixo são um recurso auxiliar independente.";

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
              <select aria-label="Selecionar capítulo" value={selectedChapter} onChange={(event) => { setSelectedChapter(Number(event.target.value)); setTargetVerse(null); setSelectionStart(null); setSelectionEnd(null); }}>
                {Array.from({ length: selectedBook.chaptersCount }, (_, i) => i + 1).map((chapter) => <option key={chapter} value={chapter}>{chapter}</option>)}
              </select>
              <span className="fides-bible-reference">{selectedBook.abbrev} {selectedChapter}</span>
            </div>
          </div>
          {loadingVolume && !verses.length ? <div className="fides-bible-loading">Abrindo capítulo…</div> : <div className="fides-bible-verses">{verses.map((verse) => {
            const selected = selectedVerseRange !== null && verse.v >= selectedVerseRange.start && verse.v <= selectedVerseRange.end;
            return <p key={verse.v} id={"fides-bible-verse-" + verse.v}
              className={"fides-bible-verse" + (targetVerse === verse.v ? " is-target" : "") + (selected ? " is-selected" : "")}>
              <button type="button" className="fides-bible-verse-number" aria-pressed={selected}
                onClick={() => selectVerse(verse.v)} title="Selecionar este versículo ou iniciar um intervalo">{verse.v}</button>
              <span>{renderBibleVerseText(verse.t, onOpenStudy)}</span>
            </p>;
          })}</div>}
          {selectedVerseRange && <aside className="fides-bible-study-panel">
            <div className="fides-bible-study-head">
              <div><span className="fides-overline">ANOTAÇÕES E PARALELOS</span><h3>{selectedBook.abbrev} {selectedChapter}:{selectedVerseRange.start}{selectedVerseRange.end > selectedVerseRange.start ? "–" + selectedVerseRange.end : ""}</h3></div>
              <button type="button" onClick={() => { setSelectionStart(null); setSelectionEnd(null); }} aria-label="Limpar seleção">Limpar</button>
            </div>
            <p className="fides-bible-selection-help">{selectionEnd === null ? "Versículo selecionado. Toque em outro versículo para formar um intervalo." : "Intervalo selecionado. As notas abaixo mostram referências que se relacionam com esta passagem."}</p>
            {selectedVerseText && <blockquote className="fides-bible-selected-text">{selectedVerseText}</blockquote>}
            {matchingStudyNotes.map((note) => <article className="fides-bible-study-note" key={note.id}>
              <h4>{note.title}</h4>
              <p>{note.comment}</p>
              <p className="fides-bible-tradition-note">{note.tradition}</p>
              <small>{note.catechism}</small>
              <a href={note.catechismUrl} target="_blank" rel="noreferrer">Aprofundar no Catecismo</a>
              <div className="fides-bible-parallels"><strong>Passagens paralelas editoriais</strong>
                {note.parallels.map((parallel) => <button type="button" key={parallel.reference} onClick={() => openParallel(parallel.reference)}>{parallel.label} <ArrowRight size={13} /></button>)}
              </div>
            </article>)}

            <section className="fides-bible-historical">
              <div className="fides-bible-study-head">
                <div><span className="fides-overline">TRADIÇÃO CRISTÃ · FONTES HISTÓRICAS</span><h4>Comentários de autores antigos</h4></div>
                <span className="fides-bible-source-count">{logiaLoading ? "Consultando acervo…" : historicalCommentaries.length ? historicalCommentaries.length + " comentário(s)" : "Acervo consultado"}</span>
              </div>
              <p className="fides-bible-historical-intro">
                A consulta procura comentários históricos publicamente disponibilizados de autores cristãos antigos e católicos, com identificação do autor e da obra. Os textos são apresentados no idioma da fonte e não representam, por si só, uma definição magisterial.
              </p>
              {historicalCommentaries.length > 0 ? historicalCommentaries.map((item) => {
                const excerpt = item.excerpt!;
                const author = excerpt.author_name ?? excerpt.author ?? "Autor histórico";
                return <article className="fides-bible-historical-excerpt" key={item.id}>
                  <div className="fides-bible-historical-meta">
                    <strong>{author}</strong><span>{selectedBook.abbrev} {selectedChapter}:{item.verse}</span>
                  </div>
                  <h5>{excerpt.title ?? excerpt.work ?? "Comentário histórico"}</h5>
                  {excerpt.locus && <small>{excerpt.locus}</small>}
                  <p>{excerpt.text}</p>
                  {excerpt.source && <a href={excerpt.source} target="_blank" rel="noreferrer">Ver publicação de origem</a>}
                  {excerpt.url && <a href={excerpt.url} target="_blank" rel="noreferrer">Ver transcrição e contexto</a>}
                </article>;
              }) : (
                <div className="fides-bible-note-empty">
                  <strong>{logiaLoading ? "Carregando comentários históricos…" : "Não foi localizada uma nota histórica católica para esta seleção."}</strong>
                  <p>{logiaError || "A coleção pública é parcial. A ausência de um comentário aqui não significa ausência de interpretação na Tradição da Igreja."}</p>
                  <a href="https://logia.faith/open-data/" target="_blank" rel="noreferrer">Ver cobertura, autores e fontes do acervo</a>
                </div>
              )}
            </section>

            {selectedBook && OPENBIBLE_BOOK_NAMES[selectedBook.id] && (
              <div className="fides-bible-crossref-source">
                <strong>Referências cruzadas externas</strong>
                <p>Consulta independente ao repertório público do OpenBible / Treasury of Scripture Knowledge. Não é o aparato da Bíblia de Jerusalém.</p>
                <a
                  href={"https://www.openbible.info/labs/cross-references/search?q=" + encodeURIComponent(OPENBIBLE_BOOK_NAMES[selectedBook.id] + " " + selectedChapter + ":" + selectedVerseRange.start)}
                  target="_blank"
                  rel="noreferrer"
                >
                  Pesquisar paralelos para {selectedBook.abbrev} {selectedChapter}:{selectedVerseRange.start} <ArrowRight size={14} />
                </a>
              </div>
            )}
            <small className="fides-bible-notes-disclaimer">
              {openBibleJerusalemNote}
            </small>
          </aside>}
          {loadError && <p className="fides-bible-error">{loadError}</p>}
          <div className="fides-bible-chapter-nav">
            <button type="button" disabled={selectedChapter <= 1} onClick={() => { setSelectedChapter((value) => value - 1); setTargetVerse(null); setSelectionStart(null); setSelectionEnd(null); }}><ArrowLeft size={16} /> Anterior</button>
            <button type="button" disabled={selectedChapter >= selectedBook.chaptersCount} onClick={() => { setSelectedChapter((value) => value + 1); setTargetVerse(null); setSelectionStart(null); setSelectionEnd(null); }}>Próximo <ArrowRight size={16} /></button>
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
