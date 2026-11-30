import { useEffect, useMemo, useRef, useState, type PointerEvent } from "react";
import { BookOpen, CalendarDays, ChevronRight, Sun } from "lucide-react";

type LiturgicalDay = {
  date: string;
  season: { code: string; name: { "pt-BR": string } };
  celebration: { title: { "pt-BR": string }; rank: { name: { "pt-BR": string } }; color: string };
  readings: { id: string; citation: string }[];
};
type LiturgicalYear = { days: LiturgicalDay[] };

const SLIDE_INTERVAL = 7200;
const PRAYER_MOMENTS = [
  { hour: 6, minute: 0 },
  { hour: 12, minute: 0 },
  { hour: 18, minute: 0 }
];

function getBrazilNow() {
  const parts = new Intl.DateTimeFormat("en-CA", {
    timeZone: "America/Sao_Paulo", year: "numeric", month: "2-digit", day: "2-digit",
    hour: "2-digit", minute: "2-digit", hourCycle: "h23"
  }).formatToParts(new Date());
  const value = (type: string) => parts.find((part) => part.type === type)?.value ?? "00";
  return { date: value("year") + "-" + value("month") + "-" + value("day"), hour: Number(value("hour")), minute: Number(value("minute")) };
}
function dateLabel(value: string) {
  const [year, month, day] = value.split("-").map(Number);
  return new Intl.DateTimeFormat("pt-BR", { weekday: "long", day: "numeric", month: "long", timeZone: "UTC" })
    .format(new Date(Date.UTC(year, month - 1, day, 12)));
}
function nextPrayer(now: ReturnType<typeof getBrazilNow>) {
  const current = now.hour * 60 + now.minute;
  const next = PRAYER_MOMENTS.find((item) => item.hour * 60 + item.minute > current) ?? PRAYER_MOMENTS[0];
  return { ...next, tomorrow: current >= 18 * 60 };
}
function isEasterSeason(code: string | undefined) {
  const value = (code ?? "").toLocaleLowerCase("en-US");
  return value.includes("easter") || value.includes("paschal") || value.includes("pascoa");
}

export function FidesDailyCarousel({
  onOpenLiturgy,
  onOpenBible,
  onOpenPrayer
}: {
  onOpenLiturgy: () => void;
  onOpenBible: (reference: string) => void;
  onOpenPrayer: (prayerId: string) => void;
}) {
  const now = getBrazilNow();
  const year = Number(now.date.slice(0, 4));
  const [calendar, setCalendar] = useState<LiturgicalYear | null>(null);
  const [activeIndex, setActiveIndex] = useState(0);
  const [paused, setPaused] = useState(false);
  const [dragging, setDragging] = useState(false);
  const [dragOffset, setDragOffset] = useState(0);
  const pointerStart = useRef<number | null>(null);
  const dragDistance = useRef(0);
  const day = useMemo(() => calendar?.days.find((item) => item.date === now.date) ?? null, [calendar, now.date]);
  const gospel = day?.readings.find((item) => item.id === "gospel") ?? day?.readings[day.readings.length - 1];
  const upcoming = nextPrayer(now);
  const easter = isEasterSeason(day?.season.code);
  const prayerId = easter ? "regina-caeli" : "angelus";
  const prayerName = easter ? "Regina Caeli" : "Angelus";
  const slides = [
    { id: "day", label: "A IGREJA HOJE" },
    { id: "hour", label: "RITMO DE ORAÇÃO" },
    { id: "word", label: "PALAVRA DO DIA" },
    { id: "verse", label: "UM CONVITE À ORAÇÃO" }
  ];

  useEffect(() => {
    let active = true;
    fetch("/liturgy/ordinary-brazil-" + year + ".json", { cache: "force-cache" })
      .then(async (response) => {
        if (!response.ok) throw new Error("Calendário indisponível");
        return await response.json() as LiturgicalYear;
      })
      .then((data) => { if (active) setCalendar(data); })
      .catch(() => undefined);
    return () => { active = false; };
  }, [year]);

  function handlePointerDown(event: PointerEvent<HTMLElement>) {
    if (event.pointerType === "mouse" && event.button !== 0) return;
    pointerStart.current = event.clientX;
    dragDistance.current = 0;
    setDragging(true);
    setPaused(true);
    const originalTarget = event.target as HTMLElement;
    const captureTarget = originalTarget.closest("button") ?? event.currentTarget;
    captureTarget.setPointerCapture(event.pointerId);
  }
  function handlePointerMove(event: PointerEvent<HTMLElement>) {
    if (pointerStart.current === null) return;
    const delta = event.clientX - pointerStart.current;
    dragDistance.current = delta;
    setDragOffset(delta);
  }
  function handlePointerEnd() {
    if (pointerStart.current === null) return;
    const delta = dragDistance.current;
    if (Math.abs(delta) > 52) {
      setActiveIndex((index) => Math.max(0, Math.min(slides.length - 1, index + (delta < 0 ? 1 : -1))));
    }
    pointerStart.current = null;
    dragDistance.current = 0;
    setDragging(false);
    setDragOffset(0);
    setPaused(false);
  }

  useEffect(() => {
    if (paused) return;
    const timer = window.setInterval(() => setActiveIndex((index) => (index + 1) % slides.length), SLIDE_INTERVAL);
    return () => window.clearInterval(timer);
  }, [paused, slides.length]);

  return (
    <section className={"fides-daily-carousel fides-daily-carousel-hero" + (dragging ? " is-dragging" : "")} aria-label="Painel do dia" onMouseEnter={() => setPaused(true)} onMouseLeave={() => setPaused(false)} onFocusCapture={() => setPaused(true)} onBlurCapture={() => setPaused(false)} onPointerDown={handlePointerDown} onPointerMove={handlePointerMove} onPointerUp={handlePointerEnd} onPointerCancel={handlePointerEnd}>
      <div className="fides-daily-carousel-track" style={{ transform: "translate3d(calc(-" + activeIndex * 100 + "% + " + dragOffset + "px),0,0)", transition: dragging ? "none" : undefined }}>
        <article className="fides-daily-slide fides-daily-slide-feast">
          <div className="fides-daily-slide-top"><span>{slides[0].label}</span><CalendarDays size={18} /></div>
          <p className="fides-daily-date">{dateLabel(now.date)}</p>
          <span className="fides-daily-kicker">{day?.season.name["pt-BR"] ?? "Ano litúrgico"}</span>
          <h2>{day?.celebration.title["pt-BR"] ?? "Caminhar com a Igreja"}</h2>
          <p>{day ? day.celebration.rank.name["pt-BR"] + " · Cor litúrgica: " + day.celebration.color : "Acompanhe o calendário litúrgico e a memória celebrada hoje."}</p>
          <button type="button" onClick={onOpenLiturgy}>Ver liturgia de hoje <ChevronRight size={16} /></button>
        </article>
        <article className="fides-daily-slide fides-daily-slide-hours">
          <div className="fides-daily-slide-top"><span>{slides[1].label}</span><Sun size={18} /></div>
          <p className="fides-daily-kicker">
            PRÓXIMO HORÁRIO TRADICIONAL · {String(upcoming.hour).padStart(2, "0")}:{String(upcoming.minute).padStart(2, "0")}{upcoming.tomorrow ? " · AMANHÃ" : ""}
          </p>
          <h2>{prayerName}</h2>
          <p>
            {easter
              ? "No Tempo Pascal, a antífona mariana pascal substitui o Angelus. Reze com a Igreja a alegria da Ressurreição."
              : "Recorde o mistério da Encarnação às 6h, ao meio-dia ou às 18h, unindo sua oração à tradição da Igreja."}
          </p>
          <button type="button" onClick={() => onOpenPrayer(prayerId)}>Rezar agora <ChevronRight size={16} /></button>
          <span className="fides-daily-watermark"><Sun size={110} /></span>
        </article>
        <article className="fides-daily-slide fides-daily-slide-word">
          <div className="fides-daily-slide-top"><span>{slides[2].label}</span><BookOpen size={18} /></div>
          <p className="fides-daily-kicker">LEITURA DO EVANGELHO</p>
          <h2>{gospel?.citation ?? "A Palavra de Deus"}</h2>
          <p>{day ? "A passagem proclamada na liturgia de hoje pode ser lida no texto bíblico integrado ao aplicativo." : "Abra a Bíblia e continue sua leitura na presença de Deus."}</p>
          <button type="button" disabled={!gospel} onClick={() => gospel && onOpenBible(gospel.citation)}>Ler na Bíblia <ChevronRight size={16} /></button>
        </article>
        <article className="fides-daily-slide fides-daily-slide-prayer">
          <div className="fides-daily-slide-top"><span>{slides[3].label}</span><Sun size={18} /></div>
          <p className="fides-daily-kicker">JOÃO 15, 4</p>
          <h2>Permanecei em mim.</h2>
          <p>Reserve um instante de silêncio. A vida cristã nasce da comunhão com Cristo e amadurece na caridade.</p>
          <button type="button" onClick={() => onOpenBible("Jo 15:4")}>Ler a passagem <ChevronRight size={16} /></button>
        </article>
      </div>
      <div className="fides-daily-dots fides-daily-dots-overlay" role="tablist" aria-label="Selecionar conteúdo do painel">
        {slides.map((slide, index) => <button key={slide.id} type="button" role="tab" aria-label={slide.label} aria-selected={index === activeIndex} className={index === activeIndex ? "is-active" : ""} onPointerDown={(event) => event.stopPropagation()} onClick={(event) => { event.stopPropagation(); setActiveIndex(index); }} />)}
      </div>
    </section>
  );
}
