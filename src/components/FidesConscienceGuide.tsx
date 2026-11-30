import { useState } from "react";
import { RotateCcw } from "lucide-react";

const EXAMEN = [
  { commandment: "1º · Amar a Deus sobre todas as coisas", reference: "CIC 2084–2141", prompts: ["Dei a Deus o primeiro lugar nas minhas escolhas e no meu tempo?", "Procurei conhecer e viver a fé da Igreja, ou fui indiferente a ela?", "Recorri a superstição, adivinhação ou práticas incompatíveis com a confiança em Deus?"] },
  { commandment: "2º · Não tomar seu santo nome em vão", reference: "CIC 2142–2167", prompts: ["Pronunciei o nome de Deus, de Jesus, de Maria ou dos santos sem respeito?", "Fui fiel às promessas feitas a Deus e às pessoas?", "Usei a religião para justificar vaidade, agressividade ou manipulação?"] },
  { commandment: "3º · Guardar domingos e festas", reference: "CIC 2168–2195", prompts: ["Participei da Missa aos domingos e festas de preceito, salvo impedimento sério?", "Reservei o domingo para Deus, a família, o descanso e a caridade?", "Tratei a Eucaristia com fé, reverência e preparação adequada?"] },
  { commandment: "4º · Honrar pai e mãe", reference: "CIC 2197–2257", prompts: ["Tratei meus pais, familiares e autoridades legítimas com respeito?", "Cumpri com responsabilidade meus deveres familiares e comunitários?", "Cuidei de quem depende de mim e procurei o bem comum?"] },
  { commandment: "5º · Não matar", reference: "CIC 2258–2330", prompts: ["Alimentei ódio, vingança, desprezo ou desejo de prejudicar alguém?", "Fui imprudente com minha saúde, a vida alheia ou a segurança?", "Pratiquei violência verbal, humilhação, escândalo ou omissão diante de quem precisava de ajuda?"] },
  { commandment: "6º · Não pecar contra a castidade", reference: "CIC 2331–2400", prompts: ["Vivi a sexualidade de acordo com minha vocação e com a dignidade das pessoas?", "Procurei conteúdo pornográfico ou cultivei pensamentos e comportamentos que instrumentalizam alguém?", "Respeitei o corpo, a liberdade e os limites do outro?"] },
  { commandment: "7º · Não furtar", reference: "CIC 2401–2463", prompts: ["Fui honesto no trabalho, nos estudos, nos contratos e no uso dos bens?", "Retive o que devia, desperdicei recursos ou causei prejuízo injusto?", "Partilhei com generosidade e considerei as necessidades dos pobres?"] },
  { commandment: "8º · Não levantar falso testemunho", reference: "CIC 2464–2513", prompts: ["Menti, caluniei, difamei ou revelei sem necessidade algo confiado a mim?", "Fui justo ao interpretar as intenções de outras pessoas?", "Usei redes sociais ou conversas para espalhar boatos e ferir a reputação de alguém?"] },
  { commandment: "9º · Não desejar a mulher ou o marido do próximo", reference: "CIC 2514–2533", prompts: ["Cultivei desejos que desrespeitam a fidelidade conjugal e a dignidade do outro?", "Alimentei fantasias ou comparações que enfraquecem a castidade do coração?", "Procurei purificar o olhar e cultivar relações verdadeiras?"] },
  { commandment: "10º · Não cobiçar as coisas alheias", reference: "CIC 2534–2557", prompts: ["Fui dominado pela inveja, ganância ou comparação constante?", "Agradeci pelos bens recebidos e respeitei o que pertence aos outros?", "Pratiquei a simplicidade, a justiça e a generosidade?"] }
];

export function FidesConscienceGuide() {
  const [considered, setConsidered] = useState<string[]>([]);
  function toggle(id: string) {
    setConsidered((current) => current.includes(id) ? current.filter((item) => item !== id) : [...current, id]);
  }
  return (
    <section className="fides-conscience">
      <div className="fides-conscience-intro">
        <span className="fides-overline">PREPARAÇÃO PESSOAL PARA A RECONCILIAÇÃO</span>
        <h2>Exame de consciência.</h2>
        <p>Peça a luz do Espírito Santo. Leia cada ponto com serenidade, sem escrúpulo e sem pressa. As marcações servem apenas para sua reflexão nesta tela: não são salvas, enviadas ou associadas à sua conta.</p>
      </div>
      <div className="fides-conscience-opening">
        <strong>Oração inicial</strong>
        <p>Vinde, Espírito Santo, iluminai minha consciência para que eu reconheça com verdade meus pecados, confie na misericórdia de Deus e me disponha a uma conversão sincera. Amém.</p>
      </div>
      {EXAMEN.map((item) => <article className="fides-conscience-group" key={item.commandment}>
        <div><h3>{item.commandment}</h3><small>{item.reference}</small></div>
        {item.prompts.map((prompt, index) => {
          const id = item.commandment + "-" + index;
          return <label key={id} className={considered.includes(id) ? "is-considered" : ""}>
            <input type="checkbox" checked={considered.includes(id)} onChange={() => toggle(id)} />
            <span>{prompt}</span>
          </label>;
        })}
      </article>)}
      <div className="fides-conscience-ending">
        <strong>Depois do exame</strong>
        <p>Desperte a contrição, procure o sacramento da Reconciliação e confesse com simplicidade e sinceridade os pecados de que se recorda. O exame não substitui a confissão nem a absolvição sacramental.</p>
        <button type="button" className="fides-secondary-button" onClick={() => setConsidered([])}><RotateCcw size={15} /> Apagar marcações desta sessão</button>
      </div>
    </section>
  );
}
