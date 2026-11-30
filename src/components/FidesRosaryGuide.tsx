import { useMemo, useState } from "react";
import { ArrowLeft, ArrowRight, BookOpen, RotateCcw } from "lucide-react";

type Mystery = { title: string; reflection: string; reference: string };
type Crown = { id: string; label: string; weekday: number[]; mysteries: Mystery[] };
type RosaryStep = {
  id: string;
  title: string;
  instruction: string;
  text?: string;
  scripture?: string;
  bead?: number;
  decade?: number;
};

const OUR_FATHER = "Pai nosso, que estais nos céus, santificado seja o vosso nome; venha a nós o vosso Reino; seja feita a vossa vontade, assim na terra como no céu. O pão nosso de cada dia nos dai hoje; perdoai-nos as nossas ofensas, assim como nós perdoamos a quem nos tem ofendido; e não nos deixeis cair em tentação, mas livrai-nos do mal. Amém.";
const HAIL_MARY = "Ave Maria, cheia de graça, o Senhor é convosco; bendita sois vós entre as mulheres, e bendito é o fruto do vosso ventre, Jesus. Santa Maria, Mãe de Deus, rogai por nós, pecadores, agora e na hora de nossa morte. Amém.";
const GLORY = "Glória ao Pai, e ao Filho e ao Espírito Santo. Como era no princípio, agora e sempre. Amém.";
const FATIMA = "Ó meu Jesus, perdoai-nos, livrai-nos do fogo do inferno; levai as almas todas para o céu e socorrei principalmente as que mais precisarem.";
const CREDO = "Creio em Deus Pai todo-poderoso, criador do céu e da terra; e em Jesus Cristo, seu único Filho, nosso Senhor; que foi concebido pelo poder do Espírito Santo; nasceu da Virgem Maria; padeceu sob Pôncio Pilatos, foi crucificado, morto e sepultado; desceu à mansão dos mortos; ressuscitou ao terceiro dia; subiu aos céus; está sentado à direita de Deus Pai todo-poderoso, donde há de vir a julgar os vivos e os mortos. Creio no Espírito Santo; na Santa Igreja Católica; na comunhão dos santos; na remissão dos pecados; na ressurreição da carne; na vida eterna. Amém.";

const CROWNS: Crown[] = [
  { id: "joyful", label: "Gozosos", weekday: [1, 6], mysteries: [
    { title: "A Anunciação do Anjo a Maria", reference: "Lc 1:26-38", reflection: "Contemplamos a abertura de Maria à Palavra de Deus e o mistério da Encarnação." },
    { title: "A Visitação de Maria a Isabel", reference: "Lc 1:39-56", reflection: "Contemplamos a caridade que se põe a caminho e a alegria do encontro." },
    { title: "O Nascimento de Jesus em Belém", reference: "Lc 2:1-20", reflection: "Contemplamos o Filho de Deus que assume nossa pobreza e entra na história." },
    { title: "A Apresentação de Jesus no Templo", reference: "Lc 2:22-38", reflection: "Contemplamos Jesus, luz para iluminar as nações e glória de Israel." },
    { title: "A perda e o encontro de Jesus no Templo", reference: "Lc 2:41-52", reflection: "Contemplamos a busca de Jesus e sua obediência filial ao Pai." }
  ]},
  { id: "luminous", label: "Luminosos", weekday: [4], mysteries: [
    { title: "O Batismo de Jesus no Jordão", reference: "Mt 3:13-17", reflection: "Contemplamos o Filho amado que se coloca entre os pecadores e é manifestado pelo Pai." },
    { title: "A autorrevelação de Jesus nas Bodas de Caná", reference: "Jo 2:1-12", reflection: "Contemplamos o sinal que manifesta a glória de Cristo e suscita a fé dos discípulos." },
    { title: "O anúncio do Reino de Deus e o convite à conversão", reference: "Mc 1:14-15", reflection: "Contemplamos o Reino que se aproxima e chama a uma mudança concreta de vida." },
    { title: "A Transfiguração do Senhor", reference: "Lc 9:28-36", reflection: "Contemplamos a glória de Cristo e a voz do Pai que manda escutá-lo." },
    { title: "A instituição da Eucaristia", reference: "Lc 22:14-20", reflection: "Contemplamos o dom do Corpo e Sangue de Cristo e o memorial de sua Páscoa." }
  ]},
  { id: "sorrowful", label: "Dolorosos", weekday: [2, 5], mysteries: [
    { title: "A agonia de Jesus no Horto", reference: "Lc 22:39-46", reflection: "Contemplamos a oração de Jesus e sua entrega confiante à vontade do Pai." },
    { title: "A flagelação de Jesus", reference: "Jo 19:1", reflection: "Contemplamos o Servo que sofre por amor e não responde à violência com violência." },
    { title: "A coroação de espinhos", reference: "Jo 19:2-5", reflection: "Contemplamos o Rei humilde, ridicularizado, que revela a verdadeira realeza." },
    { title: "Jesus carrega a cruz", reference: "Lc 23:26-32", reflection: "Contemplamos Cristo que caminha livremente para entregar a vida por nós." },
    { title: "A crucifixão e morte de Jesus", reference: "Jo 19:25-30", reflection: "Contemplamos o amor levado até o fim e a entrega do Filho ao Pai." }
  ]},
  { id: "glorious", label: "Gloriosos", weekday: [0, 3], mysteries: [
    { title: "A Ressurreição de Jesus", reference: "Mt 28:1-10", reflection: "Contemplamos a vitória de Cristo sobre o pecado e a morte." },
    { title: "A Ascensão do Senhor", reference: "At 1:6-11", reflection: "Contemplamos o Senhor glorificado que envia os discípulos em missão." },
    { title: "A descida do Espírito Santo", reference: "At 2:1-13", reflection: "Contemplamos a Igreja reunida e fortalecida pelo dom do Espírito." },
    { title: "A Assunção de Maria", reference: "Ap 12:1-6", reflection: "Contemplamos em Maria o sinal da esperança e da vitória final de Deus." },
    { title: "A coroação de Maria como Rainha", reference: "Ap 12:1", reflection: "Contemplamos Maria na glória de Cristo e a esperança da Igreja." }
  ]}
];

function weekdayNow() {
  const parts = new Intl.DateTimeFormat("en-US", { timeZone: "America/Sao_Paulo", weekday: "short" }).format(new Date());
  return ({ Sun: 0, Mon: 1, Tue: 2, Wed: 3, Thu: 4, Fri: 5, Sat: 6 } as Record<string, number>)[parts] ?? 0;
}
function crownForToday() { return CROWNS.find((crown) => crown.weekday.includes(weekdayNow())) ?? CROWNS[0]; }
function buildSteps(crown: Crown): RosaryStep[] {
  const steps: RosaryStep[] = [
    { id: "cross", title: "Sinal da Cruz", instruction: "Inicie o Rosário invocando a Santíssima Trindade.", text: "Em nome do Pai, e do Filho e do Espírito Santo. Amém." },
    { id: "creed", title: "Creio", instruction: "Professe a fé da Igreja.", text: CREDO },
    { id: "opening-father", title: "Pai-Nosso", instruction: "Na primeira conta grande, reze o Pai-Nosso.", text: OUR_FATHER },
    ...[1, 2, 3].map((number) => ({ id: "opening-hail-" + number, title: "Ave-Maria · " + number + " de 3", instruction: "Peça o crescimento da fé, da esperança e da caridade.", text: HAIL_MARY, bead: number })),
    { id: "opening-glory", title: "Glória ao Pai", instruction: "Conclua a introdução com o louvor à Santíssima Trindade.", text: GLORY }
  ];
  crown.mysteries.forEach((mystery, index) => {
    const decade = index + 1;
    steps.push({ id: "mystery-" + decade, title: decade + "º Mistério " + crown.label, instruction: mystery.title, scripture: mystery.reference, text: mystery.reflection, decade });
    steps.push({ id: "decade-father-" + decade, title: "Pai-Nosso", instruction: "Antes das dez Ave-Marias, reze o Pai-Nosso.", text: OUR_FATHER, decade });
    for (let bead = 1; bead <= 10; bead++) steps.push({
      id: "decade-" + decade + "-hail-" + bead, title: "Ave-Maria · " + bead + " de 10",
      instruction: "Contemple o mistério com Maria e reze sem pressa.", text: HAIL_MARY, bead, decade
    });
    steps.push({ id: "decade-glory-" + decade, title: "Glória ao Pai", instruction: "Ao terminar a dezena, louve a Santíssima Trindade.", text: GLORY, decade });
    steps.push({ id: "decade-fatima-" + decade, title: "Invocação de Fátima", instruction: "Oração tradicional que pode ser acrescentada depois de cada dezena.", text: FATIMA, decade });
  });
  steps.push(
    { id: "salve-regina", title: "Salve-Rainha", instruction: "Conclua o Rosário confiando à intercessão de Maria a vida e a esperança da Igreja.", text: "Salve, Rainha, Mãe de misericórdia, vida, doçura e esperança nossa, salve! A vós bradamos, os degredados filhos de Eva. A vós suspiramos, gemendo e chorando neste vale de lágrimas. Eia, pois, advogada nossa, esses vossos olhos misericordiosos a nós volvei; e depois deste desterro mostrai-nos Jesus, bendito fruto do vosso ventre. Ó clemente, ó piedosa, ó doce sempre Virgem Maria." },
    { id: "closing", title: "Oração final", instruction: "Peça que a contemplação dos mistérios produza frutos na vida.", text: "Oremos: Ó Deus, cujo Filho unigênito, por sua vida, morte e ressurreição, nos mereceu os prêmios da salvação eterna, concedei-nos, nós vos pedimos, que, meditando estes mistérios do Santíssimo Rosário da Bem-aventurada Virgem Maria, imitemos o que contêm e alcancemos o que prometem. Por Cristo, nosso Senhor. Amém." },
    { id: "end", title: "Sinal da Cruz", instruction: "Encerre sua oração.", text: "Em nome do Pai, e do Filho e do Espírito Santo. Amém." }
  );
  return steps;
}

export function FidesRosaryGuide({ onOpenBible }: { onOpenBible: (reference: string) => void }) {
  const [crownId, setCrownId] = useState(crownForToday().id);
  const [stepIndex, setStepIndex] = useState(0);
  const crown = CROWNS.find((item) => item.id === crownId) ?? CROWNS[0];
  const steps = useMemo(() => buildSteps(crown), [crown]);
  const step = steps[stepIndex];
  const progress = Math.round(((stepIndex + 1) / steps.length) * 100);

  function chooseCrown(next: string) {
    setCrownId(next);
    setStepIndex(0);
  }
  function jumpToDecade(value: string) {
    const target = steps.findIndex((item) => item.id === "mystery-" + value);
    if (target >= 0) setStepIndex(target);
  }

  return (
    <section className="fides-rosary-guide">
      <div className="fides-rosary-toolbar">
        <div><span className="fides-overline">ORAÇÃO GUIADA · CINCO DEZENAS</span><h2>Terço do Rosário</h2></div>
        <button type="button" className="fides-rosary-reset" onClick={() => setStepIndex(0)}><RotateCcw size={15} /> Reiniciar</button>
      </div>
      <p className="fides-rosary-intro">A sequência acompanha cada oração. Reze no seu ritmo e avance quando terminar; nenhuma marcação é enviada ou salva na conta.</p>
      <div className="fides-rosary-settings">
        <label>Conjunto de mistérios
          <select value={crownId} onChange={(event) => chooseCrown(event.target.value)}>
            {CROWNS.map((item) => <option key={item.id} value={item.id}>{item.label}</option>)}
          </select>
        </label>
        <label>Ir para
          <select defaultValue="" onChange={(event) => { if (event.target.value) jumpToDecade(event.target.value); }}>
            <option value="">Escolha uma dezena</option>
            {[1, 2, 3, 4, 5].map((number) => <option key={number} value={String(number)}>{number}º mistério</option>)}
          </select>
        </label>
      </div>
      <div className="fides-rosary-progress"><span style={{ width: progress + "%" }} /></div>
      <div className="fides-rosary-count">{stepIndex + 1} de {steps.length} momentos de oração</div>
      <article className="fides-rosary-step">
        {step.decade && <span className="fides-overline">{step.decade}ª DEZENA · {crown.label.toLocaleUpperCase("pt-BR")}</span>}
        <h3>{step.title}</h3>
        <p className="fides-rosary-instruction">{step.instruction}</p>
        {step.bead && <div className="fides-rosary-beads" aria-label={"Conta " + step.bead + " de 10"}>{Array.from({ length: step.decade ? 10 : 3 }, (_, index) => <span key={index} className={index < step.bead! ? "is-current" : ""} />)}</div>}
        {step.scripture && <button type="button" className="fides-rosary-scripture" onClick={() => onOpenBible(step.scripture!)}><BookOpen size={16} /> Ler {step.scripture} na Bíblia</button>}
        {step.text && <blockquote>{step.text}</blockquote>}
      </article>
      <div className="fides-rosary-navigation">
        <button type="button" className="fides-secondary-button" disabled={stepIndex === 0} onClick={() => setStepIndex((value) => Math.max(0, value - 1))}><ArrowLeft size={16} /> Anterior</button>
        <button type="button" className="fides-primary-button" disabled={stepIndex === steps.length - 1} onClick={() => setStepIndex((value) => Math.min(steps.length - 1, value + 1))}>Próxima oração <ArrowRight size={16} /></button>
      </div>
      <div className="fides-rosary-mystery-list">
        <span className="fides-overline">MISTÉRIOS DESTA COROA</span>
        {crown.mysteries.map((mystery, index) => <button key={mystery.reference} type="button" onClick={() => jumpToDecade(String(index + 1))}><span>{index + 1}</span><span><strong>{mystery.title}</strong><small>{mystery.reference}</small></span><ArrowRight size={15} /></button>)}
      </div>
      <p className="fides-rosary-source">A distribuição semanal e a estrutura das cinco dezenas seguem a apresentação do Rosário no documento <em>Rosarium Virginis Mariae</em>, de São João Paulo II. A oração é cristocêntrica e a meditação de cada mistério deve conduzir ao Evangelho.</p>
    </section>
  );
}
