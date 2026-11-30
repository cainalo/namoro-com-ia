import { useEffect, useMemo, useState, type FormEvent } from "react";
import { FIDES_BIBLICAL_THEMES } from "@/lib/fides-biblical-themes";
import {
  ArrowLeft, ArrowRight, BookOpen, Bookmark, BookmarkCheck, BookText,
  CalendarDays, ChevronRight, Cross, Home, LogOut, Mail, Menu,
  MoonStar, Search, ShieldCheck, UserRound, Users, X, Eye, EyeOff,
} from "lucide-react";
import type { Session } from "@supabase/supabase-js";
import { Capacitor } from "@capacitor/core";
import { NativeAuth } from "@/lib/native-auth";
import { FidesBibleLibrary } from "@/components/FidesBibleLibrary";
import { FidesLiturgy } from "@/components/FidesLiturgy";
import { FidesUpdateNotice } from "@/components/FidesUpdateNotice";
import { FidesDailyCarousel } from "@/components/FidesDailyCarousel";
import { FidesRosaryGuide } from "@/components/FidesRosaryGuide";
import { FidesConscienceGuide } from "@/components/FidesConscienceGuide";
import { FidesCelebrationPlanner } from "@/components/FidesWayCenter";
import { supabase } from "@/integrations/supabase/client";
import "@/styles/fides-et-oratio.css";

type Area = "today" | "bible" | "study" | "liturgy" | "prayers" | "celebration" | "journey";
type Reading = { kind: "study" | "prayer"; id: string };
type Progress = {
  favorites: string[];
};

type Study = {
  id: string;
  title: string;
  category: string;
  duration: string;
  reference: string;
  summary: string;
  sections: { heading: string; body: string }[];
  source: string;
  sourceLabel?: string;
  video?: { id: string; title: string; source: string; note: string };
};

type Prayer = {
  id: string;
  title: string;
  category: string;
  duration: string;
  summary: string;
  text: string[];
  note?: string;
  source?: string;
  sourceLabel?: string;
  latinText?: string[];
};

const CATECHISM_HOME = "https://www.vatican.va/archive/cathechism_po/index_new/prima-pagina-cic_po.html";
const STUDIES: Study[] = FIDES_BIBLICAL_THEMES;

const PRAYERS: Prayer[] = [
  { id: "sign-of-cross", title: "Sinal da Cruz", category: "Orações essenciais", duration: "1 min", summary: "Começar e concluir a oração invocando a Santíssima Trindade.", text: ["Em nome do Pai, e do Filho, e do Espírito Santo. Amém."], latinText: ["In nomine Patris, et Filii, et Spiritus Sancti. Amen."] },
  { id: "our-father", title: "Pai-Nosso", category: "Orações essenciais", duration: "1 min", summary: "A oração que Jesus ensinou aos seus discípulos.", text: ["Pai nosso, que estais nos céus, santificado seja o vosso nome; venha a nós o vosso Reino; seja feita a vossa vontade, assim na terra como no céu.", "O pão nosso de cada dia nos dai hoje; perdoai-nos as nossas ofensas, assim como nós perdoamos a quem nos tem ofendido; e não nos deixeis cair em tentação, mas livrai-nos do mal. Amém."], latinText: ["Pater noster, qui es in caelis, sanctificetur nomen tuum; adveniat regnum tuum; fiat voluntas tua, sicut in caelo, et in terra. Panem nostrum quotidianum da nobis hodie; et dimitte nobis debita nostra, sicut et nos dimittimus debitoribus nostris; et ne nos inducas in tentationem, sed libera nos a malo. Amen."] },
  { id: "hail-mary", title: "Ave-Maria", category: "Orações marianas", duration: "1 min", summary: "Oração que saúda a Virgem Maria e pede sua intercessão.", text: ["Ave Maria, cheia de graça, o Senhor é convosco; bendita sois vós entre as mulheres, e bendito é o fruto do vosso ventre, Jesus.", "Santa Maria, Mãe de Deus, rogai por nós, pecadores, agora e na hora de nossa morte. Amém."], latinText: ["Ave, Maria, gratia plena, Dominus tecum. Benedicta tu in mulieribus, et benedictus fructus ventris tui, Iesus.", "Sancta Maria, Mater Dei, ora pro nobis peccatoribus, nunc et in hora mortis nostrae. Amen."] },
  { id: "glory-be", title: "Glória ao Pai", category: "Orações essenciais", duration: "1 min", summary: "Doxologia de louvor à Santíssima Trindade.", text: ["Glória ao Pai, e ao Filho e ao Espírito Santo.", "Como era no princípio, agora e sempre. Amém."], latinText: ["Gloria Patri, et Filio, et Spiritui Sancto.", "Sicut erat in principio, et nunc, et semper, et in saecula saeculorum. Amen."] },
  { id: "apostles-creed", title: "Símbolo dos Apóstolos", category: "Profissão de fé", duration: "2 min", summary: "A profissão de fé batismal usada tradicionalmente na oração da Igreja.", text: ["Creio em Deus Pai todo-poderoso, criador do céu e da terra; e em Jesus Cristo, seu único Filho, nosso Senhor; que foi concebido pelo poder do Espírito Santo; nasceu da Virgem Maria; padeceu sob Pôncio Pilatos, foi crucificado, morto e sepultado; desceu à mansão dos mortos; ressuscitou ao terceiro dia; subiu aos céus; está sentado à direita de Deus Pai todo-poderoso, donde há de vir a julgar os vivos e os mortos.", "Creio no Espírito Santo; na Santa Igreja Católica; na comunhão dos santos; na remissão dos pecados; na ressurreição da carne; na vida eterna. Amém."] },
  { id: "hail-holy-queen", title: "Salve-Rainha", category: "Orações marianas", duration: "2 min", summary: "Antífona mariana que pede a intercessão da Mãe de misericórdia.", text: ["Salve, Rainha, Mãe de misericórdia, vida, doçura e esperança nossa, salve!", "A vós bradamos, os degredados filhos de Eva. A vós suspiramos, gemendo e chorando neste vale de lágrimas.", "Eia, pois, advogada nossa, esses vossos olhos misericordiosos a nós volvei; e depois deste desterro mostrai-nos Jesus, bendito fruto do vosso ventre.", "Ó clemente, ó piedosa, ó doce sempre Virgem Maria.", "Rogai por nós, Santa Mãe de Deus, para que sejamos dignos das promessas de Cristo. Amém."], latinText: ["Salve, Regina, mater misericordiae; vita, dulcedo et spes nostra, salve. Ad te clamamus, exsules filii Hevae. Ad te suspiramus, gementes et flentes in hac lacrimarum valle. Eia ergo, advocata nostra, illos tuos misericordes oculos ad nos converte. Et Iesum, benedictum fructum ventris tui, nobis post hoc exsilium ostende. O clemens, o pia, o dulcis Virgo Maria."] },
  {
    id: "rosary",
    title: "Terço do Rosário",
    category: "Rosário",
    duration: "20–30 min",
    summary: "Contemplar os mistérios da vida de Cristo com Maria, percorrendo as dezenas do Rosário.",
    text: [
      "Início: faça o Sinal da Cruz e reze o Símbolo dos Apóstolos (Creio). Em seguida, reze um Pai-Nosso, três Ave-Marias e um Glória ao Pai.",
      "Cada dezena: anuncie o mistério correspondente, medite brevemente e reze um Pai-Nosso, dez Ave-Marias e um Glória ao Pai. A oração de Fátima pode ser acrescentada conforme o costume local.",
      "Ao concluir as cinco dezenas, reze a Salve-Rainha. O Rosário é uma oração cristocêntrica e contemplativa: percorremos os mistérios de Cristo com o olhar e a companhia de Maria.",
      "MISTÉRIOS GOZOSOS — segunda-feira e sábado",
      "1. A Anunciação do Anjo a Maria. 2. A Visitação de Maria a Isabel. 3. O Nascimento de Jesus em Belém. 4. A Apresentação de Jesus no Templo. 5. A Perda e o encontro de Jesus no Templo.",
      "MISTÉRIOS LUMINOSOS — quinta-feira",
      "1. O Batismo de Jesus no Jordão. 2. As Bodas de Caná. 3. O Anúncio do Reino de Deus e o convite à conversão. 4. A Transfiguração de Jesus. 5. A Instituição da Eucaristia.",
      "MISTÉRIOS DOLOROSOS — terça-feira e sexta-feira",
      "1. A Agonia de Jesus no Horto das Oliveiras. 2. A Flagelação de Jesus. 3. A Coroação de espinhos. 4. Jesus carrega a cruz até o Calvário. 5. A Crucifixão e morte de Jesus.",
      "MISTÉRIOS GLORIOSOS — quarta-feira e domingo",
      "1. A Ressurreição de Jesus. 2. A Ascensão de Jesus ao Céu. 3. A Descida do Espírito Santo sobre os Apóstolos. 4. A Assunção de Maria ao Céu. 5. A Coroação de Maria como Rainha do Céu e da Terra.",
    ],
    note: "Os dias indicados seguem a distribuição tradicional apresentada por São João Paulo II. O Rosário é composto por quatro conjuntos de mistérios, e a contemplação deve conduzir sempre a Cristo.",
    source: "https://www.vatican.va/content/john-paul-ii/pt/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html",
    sourceLabel: "Carta apostólica Rosarium Virginis Mariae — São João Paulo II",
  },
  {
    id: "angelus",
    title: "Angelus",
    category: "Orações marianas",
    duration: "3 min",
    summary: "Recordação da Encarnação do Verbo, tradicionalmente rezada de manhã, ao meio-dia e à tarde.",
    text: [
      "O Anjo do Senhor anunciou a Maria. E Ela concebeu do Espírito Santo.",
      "Ave, Maria, cheia de graça, o Senhor é convosco! Bendita sois vós entre as mulheres e bendito é o fruto do vosso ventre, Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, agora e na hora da nossa morte. Amém.",
      "Eis aqui a serva do Senhor. Faça-se em mim segundo a vossa palavra.",
      "Ave-Maria.",
      "E o Verbo se fez carne. E habitou entre nós.",
      "Ave-Maria.",
      "Rogai por nós, Santa Mãe de Deus, para que sejamos dignos das promessas de Cristo.",
      "Oremos: Derramai, ó Deus, a vossa graça em nossos corações, para que, conhecendo pela mensagem do Anjo a Encarnação do vosso Filho, cheguemos, por sua Paixão e Cruz, à glória da Ressurreição. Por Cristo, nosso Senhor. Amém.",
      "Glória ao Pai, ao Filho e ao Espírito Santo. Como era no princípio, agora e sempre. Amém.",
    ],
    note: "Reze uma Ave-Maria após cada uma das três invocações. O Angelus é tradicionalmente substituído pelo Regina Caeli durante o Tempo Pascal.",
    source: "https://www.cnbb.org.br/3751-2/",
    sourceLabel: "Conferência Nacional dos Bispos do Brasil — Angelus",
  },

  {
    id: "come-holy-spirit",
    title: "Vinde, Espírito Santo",
    category: "Orações ao Espírito Santo",
    duration: "2 min",
    summary: "Invocação para pedir a presença, a luz e a consolação do Espírito Santo.",
    text: [
      "Vinde, Espírito Santo, enchei os corações dos vossos fiéis e acendei neles o fogo do vosso amor.",
      "Enviai o vosso Espírito, e tudo será criado, e renovareis a face da terra.",
      "Oremos: Ó Deus, que instruístes os corações dos vossos fiéis com a luz do Espírito Santo, fazei que apreciemos retamente todas as coisas segundo o mesmo Espírito e gozemos sempre da sua consolação. Por Cristo, Senhor nosso. Amém.",
    ],
    note: "A oração pode ser rezada antes da leitura da Sagrada Escritura, de um estudo ou de uma decisão importante, pedindo docilidade ao Espírito Santo.",
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
    sourceLabel: "Catecismo da Igreja Católica — o Espírito Santo",
  },
  {
    id: "act-of-contrition",
    title: "Ato de Contrição",
    category: "Reconciliação",
    duration: "1 min",
    summary: "Uma oração de arrependimento e confiança na misericórdia de Deus.",
    text: [
      "Meu Deus, porque sois infinitamente bom e vos amo de todo o coração, pesa-me de vos ter ofendido; e, com o auxílio da vossa divina graça, proponho firmemente emendar-me e nunca mais vos tornar a ofender. Peço e espero o perdão das minhas culpas pela vossa infinita misericórdia. Amém.",
    ],
    note: "Há fórmulas tradicionais diferentes do Ato de Contrição. Esta é uma forma de oração penitencial; no sacramento da Reconciliação, o arrependimento está unido à confissão dos pecados e à absolvição sacramental.",
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1420-1532_po.html",
    sourceLabel: "Catecismo da Igreja Católica — Penitência e Reconciliação",
  },
  {
    id: "anima-christi",
    title: "Alma de Cristo",
    category: "Orações tradicionais",
    duration: "2 min",
    summary: "Uma antiga oração de súplica a Jesus, especialmente rezada após a Comunhão.",
    text: [
      "Alma de Cristo, santificai-me. Corpo de Cristo, salvai-me. Sangue de Cristo, inebriai-me. Água do lado de Cristo, lavai-me.",
      "Paixão de Cristo, confortai-me. Ó bom Jesus, ouvi-me. Dentro das vossas chagas, escondei-me. Não permitais que me separe de vós.",
      "Do espírito maligno defendei-me. Na hora da morte, chamai-me. E mandai-me ir para vós, para que com os vossos santos vos louve, por todos os séculos dos séculos. Amém.",
    ],
    latinText: ["Anima Christi, sanctifica me. Corpus Christi, salva me. Sanguis Christi, inebria me. Aqua lateris Christi, lava me.", "Passio Christi, conforta me. O bone Iesu, exaudi me. Intra tua vulnera absconde me. Ne permittas me separari a te.", "Ab hoste maligno defende me. In hora mortis meae voca me, et iube me venire ad te, ut cum Sanctis tuis laudem te in saecula saeculorum. Amen."],
    note: "É uma oração tradicional da espiritualidade cristã, frequentemente rezada em ação de graças depois da Comunhão.",
  },
  {
    id: "regina-caeli",
    title: "Regina Caeli",
    category: "Orações marianas",
    duration: "2 min",
    summary: "Antífona pascal de alegria pela Ressurreição de Jesus.",
    text: [
      "Rainha do Céu, alegrai-vos, aleluia.",
      "Porque Aquele que merecestes trazer em vosso seio, aleluia.",
      "Ressuscitou como disse, aleluia.",
      "Rogai a Deus por nós, aleluia.",
      "Exultai e alegrai-vos, ó Virgem Maria, aleluia.",
      "Porque o Senhor ressuscitou verdadeiramente, aleluia.",
      "Oremos: Ó Deus, que enchestes o mundo de alegria pela Ressurreição do vosso Filho, nosso Senhor Jesus Cristo, concedei-nos, por sua Mãe, a Virgem Maria, alcançar as alegrias da vida eterna. Por Cristo, nosso Senhor. Amém.",
    ],
    note: "É rezada no Tempo Pascal e substitui o Angelus nesse período. A tradução pode apresentar pequenas variações conforme o livro litúrgico utilizado.",
  },
  {
    id: "sub-tuum-praesidium", title: "À vossa proteção", category: "Orações marianas", duration: "1 min",
    summary: "Antiquíssima súplica cristã à proteção da Santa Mãe de Deus.",
    text: ["À vossa proteção recorremos, Santa Mãe de Deus. Não desprezeis as nossas súplicas em nossas necessidades, mas livrai-nos sempre de todos os perigos, ó Virgem gloriosa e bendita."],
    latinText: ["Sub tuum praesidium confugimus, Sancta Dei Genetrix; nostras deprecationes ne despicias in necessitatibus, sed a periculis cunctis libera nos semper, Virgo gloriosa et benedicta."]
  },
  {
    id: "memorare", title: "Lembrai-vos", category: "Orações marianas", duration: "1 min",
    summary: "Súplica tradicional à intercessão da Bem-aventurada Virgem Maria.",
    text: ["Lembrai-vos, ó piíssima Virgem Maria, que nunca se ouviu dizer que algum daqueles que recorreram à vossa proteção, imploraram a vossa assistência e reclamaram o vosso socorro fosse por vós desamparado. Animado eu, pois, com igual confiança, a vós, Virgem entre todas singular, como a minha Mãe recorro; de vós me valho e, gemendo sob o peso dos meus pecados, me prostro a vossos pés. Não rejeiteis as minhas súplicas, ó Mãe do Verbo de Deus humanado, mas dignai-vos de as ouvir propícia e de me alcançar o que vos rogo. Amém."],
    latinText: ["Memorare, o piissima Virgo Maria, non esse auditum a saeculo, quemquam ad tua currentem praesidia, tua implorantem auxilia, tua petentem suffragia, esse derelictum. Ego tali animatus confidentia, ad te, Virgo Virginum, Mater, curro, ad te venio, coram te gemens peccator assisto. Noli, Mater Verbi, verba mea despicere; sed audi propitia et exaudi. Amen."]
  },
  {
    id: "saint-michael", title: "São Miguel Arcanjo", category: "Orações tradicionais", duration: "1 min",
    summary: "Súplica tradicional de proteção na luta espiritual.",
    text: ["São Miguel Arcanjo, defendei-nos no combate, sede o nosso refúgio contra as maldades e ciladas do demônio. Ordene-lhe Deus, instantemente o pedimos; e vós, príncipe da milícia celeste, pela virtude divina, precipitai no inferno a Satanás e aos outros espíritos malignos que andam pelo mundo para perder as almas. Amém."],
    latinText: ["Sancte Michael Archangele, defende nos in proelio; contra nequitiam et insidias diaboli esto praesidium. Imperet illi Deus, supplices deprecamur: tuque, Princeps militiae caelestis, Satanam aliosque spiritus malignos, qui ad perditionem animarum pervagantur in mundo, divina virtute in infernum detrude. Amen."]
  },
  {
    id: "examination-of-conscience", title: "Exame de consciência", category: "Vida moral", duration: "10–15 min",
    summary: "Uma preparação serena para reconhecer a verdade diante de Deus e buscar o sacramento da Reconciliação.",
    text: ["Peça a luz do Espírito Santo e percorra os Dez Mandamentos com serenidade. As marcações do exame permanecem apenas nesta sessão e não são enviadas ou salvas na conta."],
    note: "O exame de consciência não substitui a confissão sacramental nem a absolvição."
  },
  {
    id: "ten-commandments-prayer", title: "Os Dez Mandamentos", category: "Vida moral", duration: "5 min",
    summary: "Uma formulação catequética breve para consulta e oração.",
    text: ["1. Amar a Deus sobre todas as coisas.", "2. Não tomar seu santo nome em vão.", "3. Guardar domingos e festas.", "4. Honrar pai e mãe.", "5. Não matar.", "6. Não pecar contra a castidade.", "7. Não furtar.", "8. Não levantar falso testemunho.", "9. Não desejar a mulher ou o marido do próximo.", "10. Não cobiçar as coisas alheias."],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s2cap1_2052-2082_po.html",
    sourceLabel: "Catecismo da Igreja Católica — os Dez Mandamentos"
  },
];

const AREAS: { id: Area; label: string; icon: typeof Home }[] = [
  { id: "today", label: "Início", icon: Home },
  { id: "bible", label: "Bíblia", icon: BookOpen },
  { id: "study", label: "Biblioteca", icon: BookText },
  { id: "liturgy", label: "Liturgia", icon: CalendarDays },
  { id: "prayers", label: "Orações", icon: MoonStar },
  { id: "celebration", label: "Preparar", icon: Users },
  { id: "journey", label: "Salvos", icon: Bookmark },
];

const PRAYER_CATEGORIES = ["Todas", ...Array.from(new Set(PRAYERS.map((item) => item.category)))];


const SCRIPTURE_REF_PATTERN = /\b(?:Gn|Ex|Lv|Nm|Dt|Js|Jz|Rt|1Sm|2Sm|1Rs|2Rs|1Cr|2Cr|Esd|Ne|Tb|Jt|Est|1Mc|2Mc|Jó|Sl|Pr|Ecl|Ct|Sb|Eclo|Is|Jr|Lm|Br|Ez|Dn|Os|Jl|Am|Abd|Jn|Mq|Na|Hab|Sf|Ag|Zc|Ml|Mt|Mc|Lc|Jo|At|Rm|1Cor|2Cor|Gl|Ef|Fl|Cl|1Ts|2Ts|1Tm|2Tm|Tt|Fm|Hb|Tg|1Pd|2Pd|1Jo|2Jo|3Jo|Jd|Ap)\s+\d+[:.]\d+(?:\s*[-–]\s*\d+)?/g;
function renderStudyBody(body: string, onOpenBible: (reference: string) => void) {
  const parts: (string | JSX.Element)[] = [];
  const expression = new RegExp(SCRIPTURE_REF_PATTERN.source, "g");
  let lastIndex = 0;
  let match: RegExpExecArray | null;
  while ((match = expression.exec(body)) !== null) {
    if (match.index > lastIndex) parts.push(body.slice(lastIndex, match.index));
    const reference = match[0].replace(".", ":");
    parts.push(<button type="button" key={match.index} className="fides-scripture-link" onClick={() => onOpenBible(reference)}>{match[0]}</button>);
    lastIndex = match.index + match[0].length;
  }
  if (lastIndex < body.length) parts.push(body.slice(lastIndex));
  return parts;
}

function normalizeSearchText(value: string): string {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLocaleLowerCase("pt-BR");
}

function getPrayerOfTheDay(date = new Date()): Prayer {
  const dailyPrayers = PRAYERS.filter((prayer) =>
    prayer.duration === "1 min" || prayer.duration === "2 min" || prayer.duration === "3 min"
  );
  const dayNumber = Math.floor(
    (Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) - Date.UTC(date.getFullYear(), 0, 1))
      / 86_400_000
  );
  return dailyPrayers[dayNumber % dailyPrayers.length] ?? PRAYERS[0];
}


type ProgressRecord = {
  favorites: string[];
};
type ProgressResult<T> = { data: T | null; error: { message: string } | null };
type ProgressStore = {
  select(columns: string): {
    eq(column: "user_id", value: string): {
      maybeSingle(): PromiseLike<ProgressResult<ProgressRecord>>;
    };
  };
  upsert(
    values: ProgressRecord & { user_id: string },
    options: { onConflict: "user_id" },
  ): PromiseLike<{ error: { message: string } | null }>;
};

function progressStore(): ProgressStore {
  return (supabase as unknown as { from: (table: string) => ProgressStore }).from("fides_user_progress");
}

async function saveProgressToAccount(userId: string, progress: Progress): Promise<void> {
  const { error } = await progressStore().upsert({
    user_id: userId,
    favorites: progress.favorites,
  }, { onConflict: "user_id" });
  if (error) throw new Error(error.message);
}

function readProgress(userId: string): Progress {
  const empty: Progress = { favorites: [] };
  try {
    const raw = window.localStorage.getItem("fides-et-oratio:progress:" + userId);
    if (!raw) return empty;
    const parsed = JSON.parse(raw) as Partial<Progress>;
    return {
      favorites: Array.isArray(parsed.favorites) ? parsed.favorites.filter((id): id is string => typeof id === "string") : [],
    };
  } catch {
    return empty;
  }
}

function FidesMark({ size = 38 }: { size?: number }) {
  return <span className="fides-mark" style={{ width: size, height: size, fontSize: size * 0.68 }} aria-hidden="true">f</span>;
}

function FidesPrayerText({ prayer }: { prayer: Prayer }) {
  const [language, setLanguage] = useState<"pt" | "la">("pt");
  const paragraphs = language === "la" && prayer.latinText ? prayer.latinText : prayer.text;
  return (
    <>
      {prayer.latinText && <div className="fides-language-switch" role="group" aria-label="Idioma da oração">
        <button type="button" className={language === "pt" ? "is-active" : ""} onClick={() => setLanguage("pt")}>Português</button>
        <button type="button" className={language === "la" ? "is-active" : ""} onClick={() => setLanguage("la")}>Latim</button>
      </div>}
      <div className={"fides-prayer-text" + (language === "la" ? " is-latin" : "")}>
        {paragraphs.map((paragraph, index) => <p key={index}>{paragraph}</p>)}
      </div>
    </>
  );
}

export function FidesEtOratioApp() {
  const [session, setSession] = useState<Session | null>(null);

  useEffect(() => {
    if (!Capacitor.isNativePlatform() && "serviceWorker" in navigator) {
      void navigator.serviceWorker.register("/fides-sw.js").catch((error: unknown) => {
        console.warn("Não foi possível ativar o modo offline do Fides et Oratio.", error);
      });
    }
  }, []);
  const [authChecked, setAuthChecked] = useState(false);
  const [passwordRecovery, setPasswordRecovery] = useState(false);

  useEffect(() => {
    let active = true;
    let receivedEvent = false;
    const { data: { subscription } } = supabase.auth.onAuthStateChange((event, nextSession) => {
      receivedEvent = true;
      if (active) {
        if (event === "PASSWORD_RECOVERY") setPasswordRecovery(true);
        if (event === "SIGNED_OUT") setPasswordRecovery(false);
        setSession(nextSession);
        setAuthChecked(true);
      }
    });
    void supabase.auth.getSession().then(({ data, error }) => {
      if (!active) return;
      if (error) console.error("Não foi possível restaurar a sessão.", error);
      if (!receivedEvent) setSession(data.session);
      setAuthChecked(true);
    }).catch((error: unknown) => {
      console.error("Não foi possível verificar a sessão.", error);
      if (active) {
        if (!receivedEvent) setSession(null);
        setAuthChecked(true);
      }
    });
    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, []);

  if (!authChecked) {
    return <main className="fides-loading"><FidesMark size={54} /><span>Fides et Oratio</span><p>Preparando seu caminho de fé…</p></main>;
  }

  if (!session) return <FidesAuth onAuthenticated={setSession} />;
  if (passwordRecovery) return <FidesPasswordRecovery onComplete={() => setPasswordRecovery(false)} />;
  return <FidesWorkspace key={session.user.id} session={session} onSignOut={() => setSession(null)} />;
}

function FidesPasswordRecovery({ onComplete }: { onComplete: () => void }) {
  return Capacitor.isNativePlatform()
    ? <FidesNativePasswordRecovery onComplete={onComplete} />
    : <FidesWebPasswordRecovery onComplete={onComplete} />;
}

function FidesNativePasswordRecovery({ onComplete }: { onComplete: () => void }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [saved, setSaved] = useState(false);

  async function changePassword() {
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const first = await NativeAuth.showTextInputDialog({
        title: "Nova senha",
        description: "Digite uma senha com pelo menos oito caracteres.",
        hint: "Nova senha",
        confirmText: "Continuar",
        maxLength: 128,
        singleLine: true,
        allowEmpty: false,
        inputType: "password",
      });
      if (first.cancelled) return;
      const password = first.text ?? "";
      if (password.length < 8) {
        setError("A nova senha precisa ter pelo menos oito caracteres.");
        return;
      }

      const second = await NativeAuth.showTextInputDialog({
        title: "Confirmar senha",
        description: "Digite novamente a nova senha.",
        hint: "Confirme a nova senha",
        confirmText: "Salvar senha",
        maxLength: 128,
        singleLine: true,
        allowEmpty: false,
        inputType: "password",
      });
      if (second.cancelled) return;
      if (password !== (second.text ?? "")) {
        setError("As senhas não coincidem. Tente novamente.");
        return;
      }

      const { error: updateError } = await supabase.auth.updateUser({ password });
      if (updateError) throw updateError;
      setNotice("Senha atualizada. Você já pode continuar seus estudos e momentos de oração.");
      setSaved(true);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Não foi possível atualizar a senha.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="fides-recovery">
      <div className="fides-recovery-card">
        <FidesMark size={48} />
        <span className="fides-overline">SEGURANÇA DA CONTA</span>
        <h1>Crie uma nova senha.</h1>
        <p>Os campos serão abertos em janelas seguras do Android, sem usar o teclado da página.</p>
        {error && <p className="fides-feedback is-error" role="alert">{error}</p>}
        {notice && <p className="fides-feedback is-notice" role="status">{notice}</p>}
        {!saved
          ? <button className="fides-primary-button" type="button" disabled={busy} onClick={() => void changePassword()}>
              {busy ? "Aguarde…" : "Definir nova senha"}<ArrowRight size={17} />
            </button>
          : <button className="fides-primary-button fides-recovery-return" type="button" onClick={onComplete}>Voltar ao aplicativo<ArrowRight size={17} /></button>}
      </div>
    </main>
  );
}

function FidesWebPasswordRecovery({ onComplete }: { onComplete: () => void }) {
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [saved, setSaved] = useState(false);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    setError("");
    setNotice("");
    if (password.length < 8) {
      setError("A nova senha precisa ter pelo menos 8 caracteres.");
      return;
    }
    if (password !== confirmation) {
      setError("As senhas não coincidem.");
      return;
    }
    setBusy(true);
    try {
      const { error: updateError } = await supabase.auth.updateUser({ password });
      if (updateError) throw updateError;
      setNotice("Senha atualizada. Você já pode continuar seus estudos e orações.");
      setSaved(true);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Não foi possível atualizar a senha.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="fides-recovery">
      <div className="fides-recovery-card">
        <FidesMark size={48} />
        <span className="fides-overline">SEGURANÇA DA CONTA</span>
        <h1>Crie uma nova senha.</h1>
        <p>Escolha uma senha de pelo menos oito caracteres para voltar à sua conta.</p>
        {!saved ? <form className="fides-auth-form" onSubmit={submit}>
          <label>NOVA SENHA
            <input type="password" value={password} onChange={(event) => setPassword(event.target.value)} autoComplete="new-password" minLength={8} required />
          </label>
          <label>CONFIRMAR NOVA SENHA
            <input type="password" value={confirmation} onChange={(event) => setConfirmation(event.target.value)} autoComplete="new-password" minLength={8} required />
          </label>
          {error && <p className="fides-feedback is-error" role="alert">{error}</p>}
          {notice && <p className="fides-feedback is-notice" role="status">{notice}</p>}
          <button className="fides-primary-button" disabled={busy} type="submit">{busy ? "Atualizando…" : "Salvar nova senha"}<ArrowRight size={17} /></button>
        </form> : <button className="fides-primary-button fides-recovery-return" type="button" onClick={onComplete}>Voltar ao aplicativo<ArrowRight size={17} /></button>}
      </div>
    </main>
  );
}

function FidesAuth({ onAuthenticated }: { onAuthenticated: (session: Session | null) => void }) {
  return Capacitor.isNativePlatform()
    ? <FidesNativeAuth onAuthenticated={onAuthenticated} />
    : <FidesWebAuth onAuthenticated={onAuthenticated} />;
}

function FidesNativeAuth({ onAuthenticated }: { onAuthenticated: (session: Session | null) => void }) {
  const [mode, setMode] = useState<"signin" | "signup">("signin");
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  function clearMessages() {
    setError("");
    setNotice("");
  }

  async function openCredentials() {
    if (busy) return;
    setBusy(true);
    clearMessages();
    try {
      // Android usa EditText nativos. Nenhum input HTML é criado nesta tela.
      const credentials = await NativeAuth.showPersonalCredentialsDialog({ mode });
      if (credentials.cancelled) return;

      const email = (credentials.email ?? "").trim().toLowerCase();
      const password = credentials.password ?? "";
      if (!email || !password) {
        setError("Informe seu e-mail e sua senha para continuar.");
        return;
      }

      if (mode === "signin") {
        const { data, error: signInError } = await supabase.auth.signInWithPassword({ email, password });
        if (signInError) throw signInError;
        onAuthenticated(data.session);
      } else {
        if (password.length < 8) {
          setError("A senha precisa ter pelo menos oito caracteres.");
          return;
        }
        const { data, error: signUpError } = await supabase.auth.signUp({
          email,
          password,
          options: {
            data: { full_name: credentials.name?.trim() || undefined },
            emailRedirectTo: window.location.origin,
          },
        });
        if (signUpError) throw signUpError;
        if (data.session) onAuthenticated(data.session);
        else setNotice("Cadastro iniciado. Verifique seu e-mail para confirmar o endereço e depois entre na sua conta.");
      }
    } catch (cause) {
      const message = cause instanceof Error ? cause.message : "";
      if (/invalid login credentials/i.test(message)) setError("E-mail ou senha incorretos.");
      else if (/already registered|user already exists/i.test(message)) setError("Este e-mail já possui uma conta. Entre nela.");
      else if (/email not confirmed/i.test(message)) setError("Confirme seu e-mail antes de entrar.");
      else if (/password should be at least/i.test(message)) setError("A senha precisa ter pelo menos oito caracteres.");
      else if (/network|fetch/i.test(message)) setError("Não foi possível conectar. Verifique sua internet e tente novamente.");
      else setError(message || "Não foi possível concluir o acesso. Tente novamente.");
    } finally {
      setBusy(false);
    }
  }

  async function requestPasswordReset() {
    if (busy) return;
    setBusy(true);
    clearMessages();
    try {
      const result = await NativeAuth.showTextInputDialog({
        title: "Recuperar acesso",
        description: "Digite o e-mail cadastrado para receber as instruções de recuperação.",
        hint: "Seu e-mail",
        confirmText: "Enviar instruções",
        maxLength: 254,
        singleLine: true,
        allowEmpty: false,
        inputType: "email",
      });
      if (result.cancelled) return;
      const email = (result.text ?? "").trim().toLowerCase();
      const { error: resetError } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: window.location.origin,
      });
      if (resetError) throw resetError;
      setNotice("Se houver uma conta associada a esse e-mail, você receberá as instruções para redefinir a senha.");
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Não foi possível enviar as instruções.");
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="fides-auth">
      <section className="fides-auth-visual">
        <div className="fides-brand"><FidesMark size={46} /><span>Fides <i>et</i> Oratio</span></div>
        <div className="fides-auth-copy">
          <span className="fides-overline">FORMAÇÃO · ORAÇÃO · VIDA CRISTÃ</span>
          <h1>Conhecer a fé.<br /><em>Aprender a rezar.</em></h1>
          <p>Um espaço pessoal para aprofundar a fé católica, conhecer o ensinamento da Igreja e cultivar uma vida de oração.</p>
        </div>
        <div className="fides-auth-symbol" aria-hidden="true">
          <div className="fides-window"><div className="fides-window-cross" /><div className="fides-window-book" /></div>
          <span>“Senhor, ensinai-nos a orar.”</span>
          <small>Lc 11, 1</small>
        </div>
        <div className="fides-auth-footer"><ShieldCheck size={15} /> SUA JORNADA, SUA CONTA</div>
      </section>
      <section className="fides-auth-panel">
        <div className="fides-auth-panel-brand"><FidesMark size={32} /><span>Fides <i>et</i> Oratio</span></div>
        <div className="fides-auth-heading">
          <span className="fides-overline">{mode === "signin" ? "BEM-VINDO DE VOLTA" : "UMA CONTA PESSOAL"}</span>
          <h2>{mode === "signin" ? "Volte ao essencial." : "Comece sua jornada."}</h2>
          <p>{mode === "signin" ? "Entre para continuar seus estudos e momentos de oração." : "Crie seu acesso individual com seu e-mail e uma senha."}</p>
        </div>

        <div className="fides-native-entry" aria-label="Campos nativos do Android">
          <span className="fides-native-entry-mark"><ShieldCheck size={20} /></span>
          <p>Seu e-mail e sua senha serão digitados em campos nativos do Android, fora do formulário da página.</p>
        </div>

        {error && <p className="fides-feedback is-error" role="alert">{error}</p>}
        {notice && <p className="fides-feedback is-notice" role="status">{notice}</p>}

        <button className="fides-primary-button fides-native-auth-submit" type="button" disabled={busy} onClick={() => void openCredentials()}>
          {busy ? "Aguardando…" : mode === "signin" ? "Entrar" : "Criar minha conta"}<ArrowRight size={17} />
        </button>

        <div className="fides-auth-switch">
          {mode === "signin"
            ? <><span>Primeira vez?</span><button type="button" onClick={() => { setMode("signup"); clearMessages(); }}>Criar conta</button></>
            : <><span>Já tem uma conta?</span><button type="button" onClick={() => { setMode("signin"); clearMessages(); }}>Entrar</button></>}
        </div>
        {mode === "signin" && <button className="fides-forgot" type="button" disabled={busy} onClick={() => void requestPasswordReset()}>Esqueci minha senha</button>}
        <p className="fides-auth-footnote">Uma conta individual. Seus estudos e orações acompanham você neste dispositivo.</p>
      </section>
    </main>
  );
}

function FidesWebAuth({ onAuthenticated }: { onAuthenticated: (session: Session | null) => void }) {
  const [mode, setMode] = useState<"signin" | "signup" | "reset">("signin");
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    const normalizedEmail = email.trim().toLowerCase();
    try {
      if (mode === "signin") {
        const { data, error: signInError } = await supabase.auth.signInWithPassword({ email: normalizedEmail, password });
        if (signInError) throw signInError;
        onAuthenticated(data.session);
      } else if (mode === "signup") {
        if (password.length < 8) throw new Error("A senha precisa ter pelo menos 8 caracteres.");
        const { data, error: signUpError } = await supabase.auth.signUp({
          email: normalizedEmail,
          password,
          options: { data: { full_name: name.trim() || undefined }, emailRedirectTo: window.location.origin },
        });
        if (signUpError) throw signUpError;
        if (data.session) onAuthenticated(data.session);
        else setNotice("Cadastro iniciado. Verifique sua caixa de entrada para confirmar o e-mail e depois entre na sua conta.");
      } else {
        const { error: resetError } = await supabase.auth.resetPasswordForEmail(normalizedEmail, { redirectTo: window.location.origin });
        if (resetError) throw resetError;
        setNotice("Se houver uma conta associada a esse e-mail, você receberá as instruções para redefinir a senha.");
      }
    } catch (cause) {
      const message = cause instanceof Error ? cause.message : "";
      if (/invalid login credentials/i.test(message)) setError("E-mail ou senha incorretos.");
      else if (/already registered|user already exists/i.test(message)) setError("Este e-mail já possui uma conta. Entre nela.");
      else if (/email not confirmed/i.test(message)) setError("Confirme seu e-mail antes de entrar.");
      else if (/password should be at least/i.test(message)) setError("A senha precisa ter pelo menos 8 caracteres.");
      else setError(message || "Não foi possível concluir a solicitação. Tente novamente.");
    } finally {
      setBusy(false);
    }
  }

  function changeMode(next: "signin" | "signup" | "reset") {
    setMode(next);
    setError("");
    setNotice("");
  }

  const title = mode === "signin" ? "Volte ao essencial." : mode === "signup" ? "Comece sua jornada." : "Recupere seu acesso.";
  return (
    <main className="fides-auth">
      <section className="fides-auth-visual">
        <div className="fides-brand"><FidesMark size={46} /><span>Fides <i>et</i> Oratio</span></div>
        <div className="fides-auth-copy">
          <span className="fides-overline">FORMAÇÃO · ORAÇÃO · VIDA CRISTÃ</span>
          <h1>Conhecer a fé.<br /><em>Aprender a rezar.</em></h1>
          <p>Um espaço pessoal para aprofundar a fé católica, conhecer o ensinamento da Igreja e cultivar uma vida de oração.</p>
        </div>
        <div className="fides-auth-symbol" aria-hidden="true">
          <div className="fides-window"><div className="fides-window-cross" /><div className="fides-window-book" /></div>
          <span>“Senhor, ensinai-nos a orar.”</span>
          <small>Lc 11, 1</small>
        </div>
        <div className="fides-auth-footer"><ShieldCheck size={15} /> SUA JORNADA, SUA CONTA</div>
      </section>
      <section className="fides-auth-panel">
        <div className="fides-auth-panel-brand"><FidesMark size={32} /><span>Fides <i>et</i> Oratio</span></div>
        <div className="fides-auth-heading">
          <span className="fides-overline">{mode === "signin" ? "BEM-VINDO DE VOLTA" : mode === "signup" ? "UMA CONTA PESSOAL" : "ACESSO À SUA CONTA"}</span>
          <h2>{title}</h2>
          <p>{mode === "signin" ? "Entre para continuar seus estudos e momentos de oração." : mode === "signup" ? "Crie seu acesso individual com seu e-mail e uma senha." : "Informe o e-mail cadastrado para receber as instruções."}</p>
        </div>
        <form className="fides-auth-form" onSubmit={submit}>
          {mode === "signup" && <label>SEU NOME<input value={name} onChange={(event) => setName(event.target.value)} autoComplete="name" maxLength={80} placeholder="Como podemos chamar você?" /></label>}
          <label>E-MAIL<div className="fides-auth-input"><Mail size={16} /><input type="email" value={email} onChange={(event) => setEmail(event.target.value)} autoComplete="email" inputMode="email" autoCapitalize="none" required placeholder="voce@exemplo.com" /></div></label>
          {mode !== "reset" && <label>SENHA<div className="fides-auth-input"><input type={showPassword ? "text" : "password"} value={password} onChange={(event) => setPassword(event.target.value)} autoComplete={mode === "signin" ? "current-password" : "new-password"} minLength={mode === "signup" ? 8 : undefined} required placeholder="Sua senha" /><button type="button" aria-label={showPassword ? "Ocultar senha" : "Mostrar senha"} onClick={() => setShowPassword((value) => !value)}>{showPassword ? <EyeOff size={17} /> : <Eye size={17} />}</button></div>{mode === "signup" && <small>Use pelo menos 8 caracteres.</small>}</label>}
          {error && <p className="fides-feedback is-error" role="alert">{error}</p>}
          {notice && <p className="fides-feedback is-notice" role="status">{notice}</p>}
          <button className="fides-primary-button" disabled={busy} type="submit">{busy ? "Aguarde…" : mode === "signin" ? "Entrar" : mode === "signup" ? "Criar minha conta" : "Enviar instruções"}<ArrowRight size={17} /></button>
        </form>
        <div className="fides-auth-switch">
          {mode === "signin" ? <><span>Primeira vez?</span><button onClick={() => changeMode("signup")}>Criar conta</button></> : mode === "signup" ? <><span>Já tem uma conta?</span><button onClick={() => changeMode("signin")}>Entrar</button></> : <button onClick={() => changeMode("signin")}><ArrowLeft size={15} /> Voltar ao login</button>}
        </div>
        {mode === "signin" && <button className="fides-forgot" onClick={() => changeMode("reset")}>Esqueci minha senha</button>}
        <p className="fides-auth-footnote">Uma conta individual. Seus estudos e orações acompanham você neste dispositivo.</p>
      </section>
    </main>
  );
}

function FidesSearchField({
  value,
  onChange,
  placeholder,
}: {
  value: string;
  onChange: (value: string) => void;
  placeholder: string;
}) {
  if (Capacitor.isNativePlatform()) {
    async function openNativeSearch() {
      try {
        const result = await NativeAuth.showTextInputDialog({
          title: "Buscar",
          description: placeholder,
          hint: placeholder,
          initialValue: value,
          confirmText: "Aplicar",
          maxLength: 120,
          singleLine: true,
          allowEmpty: true,
          inputType: "text",
        });
        if (!result.cancelled) onChange(result.text ?? "");
      } catch (cause) {
        console.error("Não foi possível abrir a busca nativa.", cause);
      }
    }

    return (
      <button
        type="button"
        className="fides-search fides-search-native"
        onClick={() => void openNativeSearch()}
        aria-label={placeholder}
        data-empty={!value ? "true" : "false"}
      >
        <Search size={17} />
        <span>{value || placeholder}</span>
      </button>
    );
  }

  return (
    <label className="fides-search">
      <Search size={17} />
      <input value={value} onChange={(event) => onChange(event.target.value)} placeholder={placeholder} />
    </label>
  );
}

function FidesWorkspace({ session, onSignOut }: { session: Session; onSignOut: () => void }) {
  const userId = session.user.id;
  const [area, setArea] = useState<Area>("today");
  const [reading, setReading] = useState<Reading | null>(null);
  const [prayerCategory, setPrayerCategory] = useState("Todas");
  const [search, setSearch] = useState("");
  const [menuOpen, setMenuOpen] = useState(false);
  const [progress, setProgress] = useState<Progress>({ favorites: [] });
  const [progressLoaded, setProgressLoaded] = useState(false);
  


  useEffect(() => {
    let active = true;
    const localProgress = readProgress(userId);
    setProgress(localProgress);

    async function loadAccountProgress() {
      try {
        const { data, error } = await progressStore()
          .select("favorites")
          .eq("user_id", userId)
          .maybeSingle();
        if (error) throw new Error(error.message);

        if (data) {
          if (active) {
            setProgress({
              favorites: Array.isArray(data.favorites) ? data.favorites : [],
            });
          }
        } else if (localProgress.favorites.length) {
          await saveProgressToAccount(userId, localProgress);
        }
      } catch (cause) {
        console.warn("O progresso continuará disponível localmente; a sincronização da conta não respondeu.", cause);
      } finally {
        if (active) setProgressLoaded(true);
      }
    }

    void loadAccountProgress();
    return () => { active = false; };
  }, [userId]);

  useEffect(() => {
    if (!progressLoaded) return;
    try {
      window.localStorage.setItem("fides-et-oratio:progress:" + userId, JSON.stringify(progress));
    } catch (cause) {
      console.warn("Não foi possível salvar o progresso neste dispositivo.", cause);
    }

    const saveTimer = window.setTimeout(() => {
      void saveProgressToAccount(userId, progress).catch((cause: unknown) => {
        console.warn("O progresso está salvo localmente, mas não foi sincronizado com a conta.", cause);
      });
    }, 350);
    return () => window.clearTimeout(saveTimer);
  }, [progress, progressLoaded, userId]);

  const normalizedSearch = normalizeSearchText(search.trim());
  const visibleStudies = useMemo(() => STUDIES.filter((item) => {
    const searchableText = normalizeSearchText([
      item.title, item.category, item.duration, item.reference, item.summary,
      ...item.sections.flatMap((section) => [section.heading, section.body]),
    ].join(" "));
    return !normalizedSearch || searchableText.includes(normalizedSearch);
  }), [normalizedSearch]);
  const visiblePrayers = useMemo(() => PRAYERS.filter((item) => {
    const searchableText = normalizeSearchText([
      item.title, item.category, item.duration, item.summary, item.note ?? "", item.sourceLabel ?? "",
      ...item.text,
    ].join(" "));
    return (prayerCategory === "Todas" || item.category === prayerCategory)
      && (!normalizedSearch || searchableText.includes(normalizedSearch));
  }), [prayerCategory, normalizedSearch]);

  const currentStudy = reading?.kind === "study" ? STUDIES.find((item) => item.id === reading.id) : null;
  const currentPrayer = reading?.kind === "prayer" ? PRAYERS.find((item) => item.id === reading.id) : null;
  const isRosaryOpen = currentPrayer?.id === "rosary";
  const displayName = typeof session.user.user_metadata?.full_name === "string" ? session.user.user_metadata.full_name.split(" ")[0] : "";
  const quickStudies = STUDIES.slice(0, 3);


  function toggleFavorite(id: string) {
    setProgress((current) => ({
      ...current,
      favorites: current.favorites.includes(id) ? current.favorites.filter((item) => item !== id) : [...current.favorites, id],
    }));
  }

  function navigate(next: Area) {
    setArea(next);
    setReading(null);
    setSearch("");
    setMenuOpen(false);
  }

  function toggleReadingFavorite() {
    if (!reading) return;
    toggleFavorite(reading.kind + ":" + reading.id);
  }

  function openBibleReference(reference: string) {
    window.localStorage.setItem("fides:bible:requested-reference", reference);
    navigate("bible");
  }

  const readingIsFavorite = reading ? progress.favorites.includes(reading.kind + ":" + reading.id) : false;

  return (
    <div className={isRosaryOpen ? "fides-app fides-app-rosary" : "fides-app"}>
      <aside className="fides-sidebar">
        <button className="fides-brand fides-sidebar-brand" onClick={() => navigate("today")} aria-label="Fides et Oratio — início"><FidesMark size={42} /><span>Fides <i>et</i> Oratio</span></button>
        <span className="fides-nav-caption">CAMINHO DE FORMAÇÃO</span>
        <nav className="fides-nav" aria-label="Navegação principal">
          {AREAS.map((item) => { const Icon = item.icon; return <button key={item.id} className={area === item.id && !reading ? "is-active" : ""} onClick={() => navigate(item.id)}><Icon size={19} /><span>{item.label}</span></button>; })}
        </nav>
        <div className="fides-sidebar-bottom">
          <div className="fides-sidebar-quote"><Cross size={16} /><p>“Permanecei em mim, e eu permanecerei em vós.”</p><small>Jo 15, 4</small></div>
          <div className="fides-account"><span className="fides-account-avatar"><UserRound size={17} /></span><span className="fides-account-email">{session.user.email}</span><button onClick={() => void supabase.auth.signOut().then(() => onSignOut())} aria-label="Sair da conta" title="Sair"><LogOut size={17} /></button></div>
        </div>
      </aside>

      <div className="fides-main-shell">
        <header className="fides-topbar">
          <button className="fides-mobile-brand" onClick={() => navigate("today")}><FidesMark size={33} /><span>Fides <i>et</i> Oratio</span></button>
          <div className="fides-topbar-context"><span>PALAVRA · LITURGIA · COMUNIDADE</span><span className="fides-topbar-divider">/</span><strong>{reading ? "Leitura" : AREAS.find((item) => item.id === area)?.label}</strong></div>
          <button className="fides-mobile-menu" aria-label="Abrir menu" onClick={() => setMenuOpen((value) => !value)}>{menuOpen ? <X size={21} /> : <Menu size={21} />}</button>
          <div className="fides-topbar-actions"><span className="fides-user-greeting">{displayName ? "Olá, " + displayName : session.user.email}</span><button className="fides-account-button" onClick={() => void supabase.auth.signOut().then(() => onSignOut())} title="Sair da conta" aria-label="Sair da conta"><LogOut size={17} /></button></div>
        </header>

        {menuOpen && <nav className="fides-mobile-menu-panel">{AREAS.map((item) => { const Icon = item.icon; return <button key={item.id} onClick={() => navigate(item.id)}><Icon size={18} />{item.label}</button>; })}<button onClick={() => void supabase.auth.signOut().then(() => onSignOut())}><LogOut size={18} />Sair da conta</button></nav>}

        <main className="fides-content">
          {reading && currentStudy && (
            <article className="fides-reader">
              <button className="fides-back-link" onClick={() => setReading(null)}><ArrowLeft size={16} /> Voltar à biblioteca</button>
              <div className="fides-reader-header"><span className="fides-overline">{currentStudy.category}</span><div className="fides-reader-title-row"><h1>{currentStudy.title}</h1><button className={readingIsFavorite ? "fides-icon-button is-saved" : "fides-icon-button"} onClick={toggleReadingFavorite} aria-label={readingIsFavorite ? "Remover dos salvos" : "Salvar estudo"}>{readingIsFavorite ? <BookmarkCheck size={20} /> : <Bookmark size={20} />}</button></div><div className="fides-reader-meta"><span><BookOpen size={14} /> {renderStudyBody(currentStudy.reference, openBibleReference)}</span></div><p className="fides-reader-summary">{currentStudy.summary}</p></div>
              <div className="fides-reader-body">{currentStudy.sections.map((section) => <section key={section.heading}><div><h2>{section.heading}</h2><p>{renderStudyBody(section.body, openBibleReference)}</p></div></section>)}
                {currentStudy.video && <section className="fides-study-video">
                  <span className="fides-overline">VÍDEO PARA APROFUNDAR · CONTEÚDO EXTERNO</span>
                  <h2>{currentStudy.video.title}</h2>
                  <p>{currentStudy.video.source}. {currentStudy.video.note}</p>
                  <div className="fides-video-frame"><iframe src={"https://www.youtube-nocookie.com/embed/" + currentStudy.video.id + "?rel=0"} title={currentStudy.video.title} loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerPolicy="strict-origin-when-cross-origin" allowFullScreen /></div>
                  <small>O player exige conexão com a internet; o texto deste estudo continua disponível offline.</small>
                  <a href={"https://www.youtube.com/watch?v=" + currentStudy.video.id} target="_blank" rel="noreferrer">Abrir o vídeo no YouTube <ArrowUpRightIcon /></a>
                </section>}
                <div className="fides-source"><span>FONTE PARA CONSULTA</span><p>Este verbete é uma síntese editorial de formação bíblica. Consulte a fonte indicada e confira as referências nas Escrituras e nos documentos da Igreja.</p><a href={currentStudy.source} target="_blank" rel="noreferrer">{currentStudy.sourceLabel ?? "Consultar a fonte de referência"} <ArrowUpRightIcon /></a></div>
              </div>
            </article>
          )}

          {!reading && area === "bible" && (
            <FidesBibleLibrary favoriteIds={progress.favorites} onToggleFavorite={toggleFavorite} onOpenStudy={(id) => { setArea("study"); setSearch(""); setReading({ kind: "study", id }); }} />
          )}

          {!reading && area === "liturgy" && (
            <FidesLiturgy onOpenBible={openBibleReference} />
          )}

          {reading && currentPrayer && currentPrayer.id === "rosary" && (
            <FidesRosaryGuide onOpenBible={openBibleReference} onClose={() => setReading(null)} />
          )}

          {reading && currentPrayer && currentPrayer.id !== "rosary" && (
            <article className="fides-reader fides-prayer-reader">
              <button className="fides-back-link" onClick={() => setReading(null)}><ArrowLeft size={16} /> Voltar às orações</button>
              <div className="fides-prayer-reader-head"><div className="fides-prayer-emblem"><MoonStar size={26} /></div><span className="fides-overline">{currentPrayer.category}</span><div className="fides-reader-title-row"><h1>{currentPrayer.title}</h1><button className={readingIsFavorite ? "fides-icon-button is-saved" : "fides-icon-button"} onClick={toggleReadingFavorite} aria-label={readingIsFavorite ? "Remover dos salvos" : "Salvar oração"}>{readingIsFavorite ? <BookmarkCheck size={20} /> : <Bookmark size={20} />}</button></div><p>{currentPrayer.summary}</p><span className="fides-reader-duration">{currentPrayer.duration}</span></div>
              {currentPrayer.id === "examination-of-conscience"
                ? <FidesConscienceGuide />
                : <FidesPrayerText prayer={currentPrayer} />}
              {currentPrayer.note && currentPrayer.id !== "examination-of-conscience" && <p className="fides-prayer-note">{currentPrayer.note}</p>}
              {currentPrayer.source && <a className="fides-prayer-source" href={currentPrayer.source} target="_blank" rel="noreferrer">Consultar fonte: {currentPrayer.sourceLabel ?? "texto de referência"} <ArrowUpRightIcon /></a>}
              <div className="fides-prayer-invitation"><Cross size={19} /><p>Reze com atenção, fé e recolhimento. Não tenha pressa: este é um momento de encontro com Deus.</p></div>
            </article>
          )}

          {!reading && area === "today" && (
            <section className="fides-today">
              <FidesUpdateNotice />
              <FidesDailyCarousel
                onOpenLiturgy={() => navigate("liturgy")}
                onOpenBible={openBibleReference}
                onOpenPrayer={(id) => { setArea("prayers"); setReading({ kind: "prayer", id }); }}
              />
              <div className="fides-entry-grid">
                <button className="fides-entry-card" onClick={() => navigate("bible")}>
                  <span className="fides-entry-icon"><BookOpen size={20} /></span>
                  <span><strong>Bíblia Sagrada</strong><small>73 livros · leitura offline</small></span>
                  <ChevronRight size={18} />
                </button>
                <button className="fides-entry-card" onClick={() => navigate("liturgy")}>
                  <span className="fides-entry-icon"><CalendarDays size={20} /></span>
                  <span><strong>Liturgia diária</strong><small>Calendário e leituras do dia</small></span>
                  <ChevronRight size={18} />
                </button>
                <button className="fides-entry-card" onClick={() => { navigate("prayers"); setReading({ kind: "prayer", id: "rosary" }); }}>
                  <span className="fides-entry-icon"><MoonStar size={20} /></span>
                  <span><strong>Terço guiado</strong><small>Cinco dezenas · orações completas</small></span>
                  <ChevronRight size={18} />
                </button>
                <button className="fides-entry-card" onClick={() => navigate("celebration")}>
                  <span className="fides-entry-icon"><Users size={20} /></span>
                  <span><strong>Preparar celebração</strong><small>Teminha · monições · leituras · cantos</small></span>
                  <ChevronRight size={18} />
                </button>
              </div>
              <div className="fides-section-heading"><div><span className="fides-overline">TEMAS PARA APROFUNDAR</span><h2>Da Palavra à vida</h2></div><button onClick={() => navigate("study")}>Ver biblioteca <ArrowRight size={15} /></button></div>
              <div className="fides-quick-studies">{quickStudies.map((study, index) => <button className="fides-quick-study" key={study.id} onClick={() => setReading({ kind: "study", id: study.id })}><span className="fides-quick-index">{String(STUDIES.findIndex((item) => item.id === study.id) + 1).padStart(2, "0")}</span><span className="fides-quick-copy"><small>{study.category}</small><strong>{study.title}</strong><span>{study.reference}</span></span><ChevronRight size={18} /></button>)}</div>
            </section>
          )}

          {!reading && area === "study" && (
            <section className="fides-library">
              <div className="fides-page-intro"><span className="fides-overline">VOCABULÁRIO BÍBLICO · FORMAÇÃO NA FÉ</span><h1>Biblioteca.</h1><p>Temas fundamentais da história da salvação, explicados primeiro no Antigo Testamento e depois no Novo, com referências bíblicas para continuar a leitura.</p></div>
              <div className="fides-library-tools"><FidesSearchField value={search} onChange={setSearch} placeholder="Buscar um tema: Aliança, Fé, Cristo, Ressurreição…" /></div>
              <div className="fides-study-list">{visibleStudies.map((study, index) => <article className="fides-study-row" key={study.id}><span className="fides-study-row-index">{String(index + 1).padStart(2, "0")}</span><div className="fides-study-row-main"><span>{study.category}</span><h2>{study.title}</h2><p>{study.summary}</p><small>{renderStudyBody(study.reference, openBibleReference)}</small></div><div className="fides-study-row-actions"><button className={progress.favorites.includes("study:" + study.id) ? "is-saved" : ""} onClick={() => toggleFavorite("study:" + study.id)} aria-label={progress.favorites.includes("study:" + study.id) ? "Remover dos salvos" : "Salvar " + study.title} title={progress.favorites.includes("study:" + study.id) ? "Remover dos salvos" : "Salvar leitura"}>{progress.favorites.includes("study:" + study.id) ? <BookmarkCheck size={17} /> : <Bookmark size={17} />}</button><button onClick={() => setReading({ kind: "study", id: study.id })} aria-label={"Abrir " + study.title} title="Abrir leitura"><ArrowRight size={19} /></button></div></article>)}</div>
              {visibleStudies.length === 0 && <p className="fides-empty">Nenhum estudo encontrado com esses filtros.</p>}
            </section>
          )}

          {!reading && area === "celebration" && (
            <FidesCelebrationPlanner onOpenBible={openBibleReference} />
          )}

          {!reading && area === "prayers" && (
            <section className="fides-library">
              <div className="fides-page-intro fides-prayers-intro"><span className="fides-overline">UM TEMPO COM DEUS</span><h1>Aprender a rezar.</h1><p>Orações tradicionais da Igreja para acompanhar sua vida espiritual.</p></div>
              <div className="fides-library-tools"><FidesSearchField value={search} onChange={setSearch} placeholder="Buscar uma oração…" /><div className="fides-filter-row">{PRAYER_CATEGORIES.map((category) => <button key={category} className={prayerCategory === category ? "is-selected" : ""} onClick={() => setPrayerCategory(category)}>{category}</button>)}</div></div>
              <div className="fides-prayer-list">{visiblePrayers.map((prayer) => <button className="fides-prayer-row" key={prayer.id} onClick={() => setReading({ kind: "prayer", id: prayer.id })}><span className="fides-prayer-row-icon"><MoonStar size={19} /></span><span className="fides-prayer-row-main"><small>{prayer.category}</small><strong>{prayer.title}</strong><span>{prayer.summary}</span></span><span className="fides-prayer-row-end">{progress.favorites.includes("prayer:" + prayer.id) && <BookmarkCheck size={16} />}<ChevronRight size={18} /></span></button>)}</div>
              {visiblePrayers.length === 0 && <p className="fides-empty">Nenhuma oração encontrada com esses filtros.</p>}
            </section>
          )}

          {!reading && area === "journey" && (
            <section className="fides-saved">
              <div className="fides-page-intro"><span className="fides-overline">SEU ACERVO PESSOAL</span><h1>Leituras salvas.</h1><p>Reúna aqui os textos, temas e orações que deseja consultar novamente.</p></div>
              <div className="fides-saved-list">
                {progress.favorites.length === 0
                  ? <div className="fides-saved-empty"><Bookmark size={22} /><p>Ao salvar uma leitura ou oração, ela aparecerá aqui para você voltar a ela quando desejar.</p></div>
                  : progress.favorites.map((id) => {
                    const [kind, itemId] = id.split(":");
                    const study = kind === "study" ? STUDIES.find((item) => item.id === itemId) : null;
                    const prayer = kind === "prayer" ? PRAYERS.find((item) => item.id === itemId) : null;
                    const isBibleChapter = kind === "bible";
                    const item = study ?? prayer;
                    if (!item && !isBibleChapter) return null;
                    const title = item?.title ?? "Passagem bíblica";
                    const detail = study ? study.reference : prayer ? prayer.category : itemId.replace("-", " · capítulo ");
                    return <button key={id} className="fides-saved-item" onClick={() => {
                      if (isBibleChapter) {
                        const parts = itemId.split("-");
                        window.localStorage.setItem("fides:bible:last-location", parts[0] + ":" + parts[1]);
                        navigate("bible");
                      } else {
                        setArea(kind === "study" ? "study" : "prayers");
                        setReading({ kind: kind as "study" | "prayer", id: itemId });
                      }
                    }}>
                      <span className="fides-saved-icon"><BookmarkCheck size={17} /></span>
                      <span><strong>{title}</strong><small>{detail}</small></span>
                      <ChevronRight size={16} />
                    </button>;
                  })}
              </div>
            </section>
          )}
        </main>
        <footer className="fides-footer"><span>Fides et Oratio</span><span>Palavra · Liturgia · Comunidade</span><a href={CATECHISM_HOME} target="_blank" rel="noreferrer">Catecismo da Igreja Católica <ArrowUpRightIcon /></a></footer>
      </div>
      <nav className="fides-bottom-nav" aria-label="Navegação principal para celular">{AREAS.map((item) => { const Icon = item.icon; return <button key={item.id} className={area === item.id && !reading ? "is-active" : ""} onClick={() => navigate(item.id)}><Icon size={19} /><span>{item.label}</span></button>; })}</nav>
    </div>
  );
}

function ArrowUpRightIcon() {
  return <svg width="13" height="13" viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M7 17 17 7M8 7h9v9" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" /></svg>;
}
