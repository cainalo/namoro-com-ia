import { useEffect, useMemo, useState, type FormEvent } from "react";
import {
  ArrowLeft, ArrowRight, BookMarked, BookOpen, Bookmark, BookmarkCheck,
  Check, ChevronRight, Cross, GraduationCap, Home, LogOut, Mail, Menu,
  MoonStar, Search, ShieldCheck, UserRound, X, Eye, EyeOff,
} from "lucide-react";
import type { Session } from "@supabase/supabase-js";
import { Capacitor } from "@capacitor/core";
import { NativeAuth } from "@/lib/native-auth";
import { supabase } from "@/integrations/supabase/client";
import "@/styles/fides-et-oratio.css";

type Area = "today" | "study" | "prayers" | "journey";
type Reading = { kind: "study" | "prayer"; id: string };
type Progress = {
  completedStudies: string[];
  completedPrayers: string[];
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
  reflection: string;
  source: string;
  question?: {
    prompt: string;
    options: string[];
    correctIndex: number;
    explanation: string;
  };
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
};

const CATECHISM_HOME = "https://www.vatican.va/archive/cathechism_po/index_new/prima-pagina-cic_po.html";
const STUDIES: Study[] = [
  {
    id: "revelation",
    title: "Deus se revela ao homem",
    category: "Fundamentos da fé",
    duration: "8 min",
    reference: "Catecismo, 50–73",
    summary: "A iniciativa de Deus: Ele se dá a conhecer e convida o ser humano à comunhão consigo.",
    sections: [
      { heading: "Deus toma a iniciativa", body: "A Revelação não começa com uma descoberta humana sobre Deus. É Deus quem, livremente, se manifesta e chama o ser humano a participar de sua própria vida. A criação, a história de Israel e, de modo definitivo, Jesus Cristo fazem parte dessa história de salvação." },
      { heading: "Jesus Cristo é a plenitude da Revelação", body: "A fé católica reconhece em Jesus Cristo o Mediador e a plenitude de toda a Revelação. Por isso, não se espera uma nova revelação pública que complete aquilo que Deus manifestou em Cristo; cabe à Igreja aprofundar sua compreensão ao longo do tempo." },
      { heading: "A Revelação é transmitida", body: "O que Cristo confiou aos Apóstolos foi transmitido à Igreja. A Sagrada Escritura e a Sagrada Tradição estão intimamente unidas e comunicam o único depósito da Palavra de Deus, confiado à Igreja." },
    ],
    reflection: "O que muda na minha relação com Deus quando compreendo que é Ele quem toma a iniciativa de se aproximar de mim?",
    question: {
      prompt: "Segundo a fé católica, em quem a Revelação divina alcança sua plenitude?",
      options: ["Na soma de todas as experiências religiosas", "Em Jesus Cristo", "Em uma nova revelação pública depois dos Apóstolos"],
      correctIndex: 1,
      explanation: "Jesus Cristo é o Mediador e a plenitude da Revelação. A Igreja aprofunda ao longo do tempo a compreensão do único depósito da fé recebido dos Apóstolos.",
    },
    source: CATECHISM_HOME,
  },
  {
    id: "faith",
    title: "A resposta da fé",
    category: "Fundamentos da fé",
    duration: "7 min",
    reference: "Catecismo, 142–165",
    summary: "Crer é entregar-se a Deus e acolher livremente a verdade que Ele revelou.",
    sections: [
      { heading: "A obediência da fé", body: "Pela fé, o ser humano entrega-se inteira e livremente a Deus, prestando ao Deus que revela a homenagem da inteligência e da vontade e acolhendo a Revelação. A fé é uma resposta pessoal, mas nunca isolada ou inventada por cada indivíduo." },
      { heading: "Uma fé pessoal e eclesial", body: "A Igreja crê primeiro e sustenta a fé de cada batizado. O cristão diz «eu creio» dentro da fé da Igreja, que recebeu dos Apóstolos e transmite de geração em geração." },
      { heading: "A fé atravessa provações", body: "A fé pode ser provada pelo sofrimento, pelo mal e por perguntas difíceis. O Catecismo apresenta Abraão e Maria como testemunhas que confiaram em Deus mesmo quando não viam claramente o caminho." },
    ],
    reflection: "Qual aspecto da fé ainda preciso compreender melhor para confiar mais plenamente em Deus?",
    question: {
      prompt: "O que caracteriza a obediência da fé?",
      options: ["Entregar-se livremente a Deus e acolher sua Revelação", "Apenas aceitar costumes sem compreender seu sentido", "Confiar somente nos próprios sentimentos"],
      correctIndex: 0,
      explanation: "A fé é uma resposta livre da pessoa a Deus, que se revela. Ela envolve a inteligência e a vontade e é vivida dentro da fé da Igreja.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s1c3_142-184_po.html",
  },
  {
    id: "scripture-tradition",
    title: "Escritura e Tradição",
    category: "Sagrada Escritura",
    duration: "9 min",
    reference: "Catecismo, 74–100",
    summary: "A Palavra de Deus foi confiada à Igreja e chega até nós pela Sagrada Escritura e pela Sagrada Tradição.",
    sections: [
      { heading: "Um único depósito da fé", body: "A Sagrada Escritura e a Sagrada Tradição estão intimamente ligadas e comunicam o mesmo mistério de Cristo. Não são duas fontes independentes ou concorrentes: ambas procedem da mesma fonte divina e tendem ao mesmo fim." },
      { heading: "O Magistério serve à Palavra", body: "A interpretação autêntica da Palavra de Deus, escrita ou transmitida, foi confiada ao Magistério vivo da Igreja. Esse serviço não está acima da Palavra: está a seu serviço, ensinando somente o que foi transmitido." },
      { heading: "Ler a Bíblia na Igreja", body: "A leitura católica da Sagrada Escritura considera a unidade de toda a Escritura, a Tradição viva da Igreja e a analogia da fé. O estudo bíblico é, portanto, unido à oração e à vida da Igreja." },
    ],
    reflection: "Como posso aproximar minha leitura da Bíblia da fé que a Igreja recebeu e transmite?",
    question: {
      prompt: "Como a Sagrada Escritura e a Sagrada Tradição se relacionam?",
      options: ["São caminhos concorrentes", "A Tradição torna a Escritura desnecessária", "Procedem da mesma fonte divina e comunicam o único depósito da Palavra de Deus"],
      correctIndex: 2,
      explanation: "Escritura e Tradição estão intimamente ligadas. O Magistério serve à Palavra de Deus e a interpreta autenticamente, sem estar acima dela.",
    },
    source: CATECHISM_HOME,
  },
  {
    id: "church",
    title: "O mistério da Igreja",
    category: "Doutrina católica",
    duration: "10 min",
    reference: "Catecismo, 748–810",
    summary: "A Igreja é, em Cristo, sinal e instrumento da união com Deus e da unidade de todo o gênero humano.",
    sections: [
      { heading: "A Igreja nasce do desígnio de Deus", body: "A Igreja está no desígnio do Pai, é preparada na Antiga Aliança, instituída por Cristo, manifestada pelo Espírito Santo e será consumada na glória. Sua origem e missão não se reduzem a uma organização humana." },
      { heading: "Corpo de Cristo", body: "Pela união com Cristo, os batizados formam um só corpo. Cristo é a Cabeça e os membros participam, cada um segundo sua vocação, da vida e da missão desse corpo." },
      { heading: "Povo de Deus e templo do Espírito", body: "A Igreja é Povo de Deus, Corpo de Cristo e templo do Espírito Santo. Essas imagens revelam dimensões complementares de seu mistério e de sua missão no mundo." },
    ],
    reflection: "O que significa, concretamente, pertencer à Igreja e participar de sua missão?",
    question: {
      prompt: "Quais imagens bíblicas expressam dimensões complementares do mistério da Igreja?",
      options: ["Povo de Deus, Corpo de Cristo e templo do Espírito Santo", "Somente uma organização social", "Apenas um edifício destinado ao culto"],
      correctIndex: 0,
      explanation: "O Catecismo apresenta a Igreja como Povo de Deus, Corpo de Cristo e templo do Espírito Santo. Nenhuma dessas imagens, isoladamente, esgota seu mistério.",
    },
    source: CATECHISM_HOME,
  },
  {
    id: "sacraments",
    title: "Os sacramentos da Igreja",
    category: "Liturgia e sacramentos",
    duration: "9 min",
    reference: "Catecismo, 1113–1131",
    summary: "Os sacramentos são sinais eficazes da graça, instituídos por Cristo e confiados à Igreja.",
    sections: [
      { heading: "A obra de Cristo na liturgia", body: "Na liturgia da Igreja, Cristo age e comunica sua graça. Os sacramentos são sinais sensíveis e eficazes da graça, pelos quais a vida divina nos é dispensada." },
      { heading: "Sete sacramentos", body: "A Igreja celebra sete sacramentos: Batismo, Confirmação, Eucaristia, Penitência e Reconciliação, Unção dos Enfermos, Ordem e Matrimônio. Eles acompanham as etapas e os momentos importantes da vida cristã." },
      { heading: "Celebrados na Igreja", body: "Os sacramentos pertencem à Igreja: são por ela e para ela, pois manifestam e comunicam o mistério da comunhão com Deus e com os irmãos." },
    ],
    reflection: "Qual sacramento desejo estudar com mais profundidade? Por quê?",
    question: {
      prompt: "Quantos sacramentos a Igreja Católica reconhece?",
      options: ["Cinco", "Sete", "Nove"],
      correctIndex: 1,
      explanation: "A Igreja celebra sete sacramentos: Batismo, Confirmação, Eucaristia, Penitência e Reconciliação, Unção dos Enfermos, Ordem e Matrimônio.",
    },
    source: CATECHISM_HOME,
  },
  {
    id: "prayer",
    title: "O que é a oração cristã?",
    category: "Vida espiritual",
    duration: "8 min",
    reference: "Catecismo, 2558–2565",
    summary: "A oração é uma relação viva e pessoal com Deus, que primeiro vem ao nosso encontro.",
    sections: [
      { heading: "A oração é dom e resposta", body: "A oração é a elevação da alma para Deus ou o pedido de bens convenientes. Ela nasce do encontro: Deus chama primeiro e o ser humano responde com humildade, confiança e amor." },
      { heading: "Relação com o Deus vivo", body: "A oração cristã é uma relação viva e pessoal dos filhos de Deus com o Pai, com Jesus Cristo e com o Espírito Santo. Não é apenas repetir palavras: é entrar em comunhão com Deus." },
      { heading: "A oração de Jesus", body: "Jesus ensina a rezar e convida os discípulos a dirigir-se a Deus como Pai. O Pai-Nosso, oração do Senhor, ocupa lugar central na vida da Igreja e reúne os pedidos fundamentais da oração cristã." },
    ],
    reflection: "Tenho reservado um momento de silêncio para estar diante de Deus, sem pressa?",
    question: {
      prompt: "Como o Catecismo descreve a oração cristã?",
      options: ["Uma técnica para controlar os acontecimentos", "Uma relação viva e pessoal dos filhos de Deus com o Pai, por Cristo, no Espírito Santo", "Somente a repetição de fórmulas"],
      correctIndex: 1,
      explanation: "A oração cristã é relação e comunhão com o Deus vivo. As fórmulas tradicionais ajudam a rezar, mas não substituem a entrega do coração.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p4-intr_2558-2565_po.html",
  },
  {
    id: "mary",
    title: "Maria na vida da Igreja",
    category: "Doutrina católica",
    duration: "8 min",
    reference: "Catecismo, 963–975",
    summary: "A missão de Maria está inseparavelmente unida à de seu Filho e à vida da Igreja.",
    sections: [
      { heading: "Mãe de Cristo e da Igreja", body: "Maria é Mãe de Jesus Cristo, verdadeiro Deus e verdadeiro homem. Por sua união com o Filho e por sua cooperação na obra do Salvador, ocupa um lugar singular no mistério de Cristo e da Igreja." },
      { heading: "A Assunção", body: "A Igreja professa que, ao terminar o curso de sua vida terrestre, Maria foi elevada em corpo e alma à glória celeste. Nela, a Igreja contempla antecipadamente o destino ao qual é chamada." },
      { heading: "Modelo de fé", body: "Maria é modelo de fé e caridade para a Igreja. A devoção mariana autêntica não diminui a adoração devida somente a Deus; conduz os fiéis a conhecer, amar e seguir mais plenamente Cristo." },
    ],
    reflection: "Como o exemplo de Maria pode ajudar-me a escutar e acolher a Palavra de Deus?",
    question: {
      prompt: "Para onde deve conduzir a devoção mariana autêntica?",
      options: ["À adoração de Maria como se fosse Deus", "A separar Maria da missão de Cristo", "A conhecer, amar e seguir mais plenamente Jesus Cristo"],
      correctIndex: 2,
      explanation: "A adoração é devida somente a Deus. A verdadeira devoção a Maria reconhece sua missão singular e conduz os fiéis ao Filho.",
    },
    source: CATECHISM_HOME,
  },

  {
    id: "trinity",
    title: "O mistério da Santíssima Trindade",
    category: "Doutrina católica",
    duration: "8 min",
    reference: "Catecismo, 232–267",
    summary: "Um só Deus em três Pessoas: Pai, Filho e Espírito Santo. O centro da fé e da vida cristã.",
    sections: [
      { heading: "Um só Deus, três Pessoas", body: "A fé cristã confessa um único Deus em três Pessoas realmente distintas: o Pai, o Filho e o Espírito Santo. Não são três deuses, nem três partes de Deus. Cada Pessoa é plenamente Deus, e a divindade é una." },
      { heading: "O mistério central da fé", body: "A Santíssima Trindade é o mistério central da fé e da vida cristã. Ela não é uma ideia abstrata: revela quem Deus é em sua vida íntima e ilumina todos os outros mistérios da fé." },
      { heading: "Chamados à comunhão", body: "Pelo Batismo, somos batizados em nome do Pai, do Filho e do Espírito Santo e chamados a participar da vida divina. A oração e a vida sacramental nos educam a viver essa relação com o Deus uno e trino." },
    ],
    reflection: "Quando faço o Sinal da Cruz, lembro que sou chamado a viver em comunhão com o Pai, o Filho e o Espírito Santo?",
    question: {
      prompt: "O que a Igreja confessa sobre a Santíssima Trindade?",
      options: ["Três deuses que trabalham juntos", "Um só Deus em três Pessoas distintas", "Um Deus que apenas muda de aparência"],
      correctIndex: 1,
      explanation: "A fé católica não divide a divindade nem confunde as Pessoas: o Pai, o Filho e o Espírito Santo são o único Deus.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2c1_198-421_po.html",
  },
  {
    id: "jesus-christ",
    title: "Jesus Cristo, verdadeiro Deus e verdadeiro homem",
    category: "Doutrina católica",
    duration: "9 min",
    reference: "Catecismo, 422–483",
    summary: "O Filho eterno do Pai assumiu a nossa humanidade para nos salvar e nos reconciliar com Deus.",
    sections: [
      { heading: "O nome de Jesus", body: "O nome Jesus significa que Deus salva. Cristo é o Ungido, o Messias esperado. A fé da Igreja confessa que Jesus não é apenas um mestre religioso: é o Filho eterno de Deus que veio ao encontro da humanidade." },
      { heading: "O mistério da Encarnação", body: "O Filho de Deus assumiu uma verdadeira natureza humana sem deixar de ser Deus. Jesus Cristo é verdadeiro Deus e verdadeiro homem: uma só Pessoa divina em duas naturezas, divina e humana, sem confusão nem separação." },
      { heading: "Para nossa salvação", body: "A Encarnação está ligada à missão salvadora de Cristo. Por sua vida, ensinamento, paixão, morte e ressurreição, Jesus realiza a obra da redenção e abre à humanidade o caminho da comunhão com o Pai." },
    ],
    reflection: "O que significa para minha vida saber que Deus assumiu verdadeiramente a nossa humanidade em Jesus?",
    question: {
      prompt: "Como a Igreja ensina que devemos confessar Jesus Cristo?",
      options: ["Como um homem que recebeu poderes divinos", "Como duas pessoas separadas, uma divina e outra humana", "Como uma só Pessoa divina, verdadeiro Deus e verdadeiro homem"],
      correctIndex: 2,
      explanation: "Jesus Cristo é uma só Pessoa, o Filho de Deus, que possui a natureza divina e a natureza humana. A humanidade de Cristo é real e completa.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap2_422-682_po.html",
  },
  {
    id: "holy-spirit",
    title: "O Espírito Santo e sua missão",
    category: "Doutrina católica",
    duration: "8 min",
    reference: "Catecismo, 683–747",
    summary: "O Espírito Santo é a terceira Pessoa da Trindade e conduz a Igreja à vida em Cristo.",
    sections: [
      { heading: "Não é uma força impessoal", body: "O Espírito Santo é uma Pessoa divina, e não uma energia ou força anônima. Com o Pai e o Filho, é adorado e glorificado. Sua missão torna presente na Igreja a obra de Cristo." },
      { heading: "O Espírito suscita a fé", body: "É pelo Espírito Santo que podemos confessar Jesus como Senhor. Ele precede e desperta a fé, conduz os fiéis à verdade e os une a Cristo. Na vida sacramental, comunica a graça de Deus." },
      { heading: "Dons para a vida cristã", body: "O Espírito Santo concede seus dons e produz frutos na vida dos fiéis. Ele fortalece a caridade, sustenta a missão da Igreja e ajuda cada batizado a crescer na santidade e no testemunho cristão." },
    ],
    reflection: "Em que aspecto da minha vida preciso pedir a luz e a força do Espírito Santo?",
    question: {
      prompt: "Qual é a missão do Espírito Santo na vida cristã?",
      options: ["Substituir Jesus Cristo", "Conduzir os fiéis a Cristo, suscitar a fé e comunicar a graça", "Atuar apenas no momento do Batismo"],
      correctIndex: 1,
      explanation: "O Espírito Santo age na Igreja e no coração dos fiéis, conduzindo-os a Cristo e tornando possível a vida nova recebida de Deus.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
  },
  {
    id: "baptism",
    title: "O Batismo: nascimento para a vida nova",
    category: "Liturgia e sacramentos",
    duration: "8 min",
    reference: "Catecismo, 1213–1284",
    summary: "Pelo Batismo, nascemos para a vida nova em Cristo e somos incorporados à Igreja.",
    sections: [
      { heading: "Porta da vida cristã", body: "O Batismo é o fundamento de toda a vida cristã, a porta que dá acesso aos outros sacramentos. Por ele somos libertados do pecado, regenerados como filhos de Deus e incorporados à Igreja, Corpo de Cristo." },
      { heading: "Água e Palavra", body: "O sinal essencial do Batismo é a lavagem com água, por imersão ou infusão, acompanhada da invocação do Pai, do Filho e do Espírito Santo. O sinal visível comunica a graça que significa: o novo nascimento em Cristo." },
      { heading: "Uma marca permanente", body: "O Batismo imprime na alma um caráter espiritual indelével; por isso, não pode ser repetido. A graça batismal chama o cristão a viver como filho de Deus, membro de Cristo e templo do Espírito Santo." },
    ],
    reflection: "Como posso viver hoje a dignidade e a responsabilidade que recebi no meu Batismo?",
    question: {
      prompt: "Qual é um dos efeitos fundamentais do Batismo?",
      options: ["A incorporação à Igreja e o nascimento para a vida nova em Cristo", "A garantia de que a pessoa nunca mais será tentada", "A substituição de todos os demais sacramentos"],
      correctIndex: 0,
      explanation: "O Batismo perdoa os pecados, dá nascimento à vida nova e incorpora o batizado à Igreja. A vida cristã continua a exigir conversão e crescimento na graça.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1210-1419_po.html",
  },
  {
    id: "eucharist",
    title: "A Eucaristia: fonte e ápice da vida cristã",
    category: "Liturgia e sacramentos",
    duration: "10 min",
    reference: "Catecismo, 1322–1419",
    summary: "Na Eucaristia, Cristo torna presente sacramentalmente seu sacrifício e se dá como alimento.",
    sections: [
      { heading: "Centro da vida da Igreja", body: "A Eucaristia completa a iniciação cristã e é fonte e ápice de toda a vida cristã. Nela está contido o próprio Cristo, nossa Páscoa. A Igreja celebra o memorial de sua morte e ressurreição, conforme o mandamento do Senhor." },
      { heading: "Sacrifício e memorial", body: "A Missa não é uma simples recordação simbólica da Última Ceia. É o memorial sacramental do único sacrifício de Cristo, tornado presente na liturgia da Igreja. A assembleia participa da ação de graças e da oferta de Cristo ao Pai." },
      { heading: "Presença real de Cristo", body: "Pela consagração, ocorre a transubstanciação: o pão e o vinho tornam-se o Corpo e o Sangue de Cristo, permanecendo as aparências do pão e do vinho. Cristo está presente de modo verdadeiro, real e substancial na Eucaristia." },
    ],
    reflection: "Como minha participação na Missa pode expressar mais profundamente fé, reverência e união com Cristo?",
    question: {
      prompt: "O que a Igreja ensina sobre a presença de Cristo na Eucaristia?",
      options: ["É apenas uma lembrança simbólica da Última Ceia", "Cristo está presente de modo verdadeiro, real e substancial", "A presença depende somente do sentimento de cada pessoa"],
      correctIndex: 1,
      explanation: "A doutrina da transubstanciação afirma que, pela consagração, o pão e o vinho se tornam o Corpo e o Sangue de Cristo. Essa presença é real e substancial.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1210-1419_po.html",
  },
  {
    id: "reconciliation",
    title: "A Reconciliação e o perdão dos pecados",
    category: "Liturgia e sacramentos",
    duration: "9 min",
    reference: "Catecismo, 1420–1498",
    summary: "Cristo confiou à Igreja o ministério da reconciliação para que os batizados possam retornar à comunhão com Deus.",
    sections: [
      { heading: "Cristo, médico das almas", body: "A vida nova recebida no Batismo pode ser enfraquecida e até perdida pelo pecado. Cristo, médico das almas e dos corpos, quis que a Igreja continuasse sua obra de cura e salvação por meio do sacramento da Penitência e da Reconciliação." },
      { heading: "Conversão e verdade", body: "O sacramento é chamado de conversão, penitência, confissão, perdão e reconciliação. O penitente é chamado ao arrependimento sincero, à confissão dos pecados e ao propósito de reparar o mal e mudar de vida, com a ajuda da graça." },
      { heading: "Perdão e comunhão", body: "Pela absolvição sacramental, Deus concede o perdão e a paz. A reconciliação com Deus está ligada à reconciliação com a Igreja, ferida pelo pecado. O sacramento não é apenas um desabafo: é uma ação de Cristo confiada ao ministério da Igreja." },
    ],
    reflection: "Há algo de que preciso me arrepender, reparar ou apresentar a Deus no sacramento da Reconciliação?",
    question: {
      prompt: "Quais são os atos fundamentais do penitente no sacramento da Reconciliação?",
      options: ["Arrependimento, confissão dos pecados e satisfação ou reparação", "Somente uma oração pessoal, sem confissão", "Apenas cumprir uma penitência, sem arrependimento"],
      correctIndex: 0,
      explanation: "O Catecismo apresenta os atos do penitente — contrição, confissão e satisfação — unidos à absolvição sacramental do sacerdote.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1420-1532_po.html",
  },
  {
    id: "beatitudes",
    title: "As Bem-aventuranças: o caminho da felicidade",
    category: "Vida em Cristo",
    duration: "8 min",
    reference: "Catecismo, 1716–1729",
    summary: "Jesus revela a verdadeira felicidade e apresenta o rosto de uma vida transformada pelo Reino de Deus.",
    sections: [
      { heading: "O coração da pregação de Jesus", body: "As Bem-aventuranças estão no coração da pregação de Jesus. Elas não são apenas conselhos para uma vida tranquila: anunciam a felicidade do Reino e revelam a vocação dos discípulos, chamados a participar da vida de Cristo." },
      { heading: "Uma lógica diferente", body: "Pobres em espírito, mansos, misericordiosos, puros de coração e construtores da paz: Jesus proclama felizes aqueles que acolhem a ação de Deus e ordenam a vida segundo o Reino. Essa promessa sustenta a esperança mesmo nas tribulações." },
      { heading: "A felicidade em Deus", body: "O desejo de felicidade foi colocado por Deus no coração humano. As Bem-aventuranças purificam esse desejo e mostram que a felicidade plena não se encontra no poder, na riqueza ou na glória humana, mas em Deus, nosso fim último." },
    ],
    reflection: "Qual Bem-aventurança mais desafia minhas escolhas concretas neste momento da vida?",
    question: {
      prompt: "O que as Bem-aventuranças revelam, segundo o Catecismo?",
      options: ["Uma promessa de ausência de sofrimento", "O rosto de Cristo e as atitudes características da vida cristã", "Uma lista de regras apenas para os primeiros discípulos"],
      correctIndex: 1,
      explanation: "As Bem-aventuranças retratam o rosto de Jesus, exprimem sua caridade e definem atitudes próprias da vida cristã, sustentando a esperança.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
  },
  {
    id: "conscience",
    title: "A consciência moral e sua formação",
    category: "Vida em Cristo",
    duration: "9 min",
    reference: "Catecismo, 1776–1802",
    summary: "A consciência é um juízo da razão que chama a pessoa a fazer o bem e evitar o mal; precisa ser formada continuamente.",
    sections: [
      { heading: "O juízo da consciência", body: "A consciência moral é um juízo da razão pelo qual a pessoa reconhece a qualidade moral de um ato concreto. Ela chama a fazer o bem e evitar o mal e permite assumir a responsabilidade pelas próprias escolhas." },
      { heading: "Não basta seguir qualquer opinião", body: "A dignidade humana exige uma consciência reta e verdadeira. A pessoa deve obedecer ao juízo certo de sua consciência, mas também tem o dever de procurar a verdade e corrigir os erros que podem nascer da ignorância, de influências negativas ou de uma formação insuficiente." },
      { heading: "Formar a consciência", body: "A formação da consciência é tarefa para toda a vida. A Palavra de Deus, a oração, o exame de consciência, os dons do Espírito Santo, os conselhos prudentes e o ensinamento da Igreja ajudam a discernir o bem e a decidir com responsabilidade." },
    ],
    reflection: "Que meios concretos posso cultivar para formar minha consciência à luz da Palavra de Deus e do ensinamento da Igreja?",
    question: {
      prompt: "O que é a consciência moral, segundo o Catecismo?",
      options: ["Um sentimento que sempre indica automaticamente o que é certo", "Um juízo da razão sobre a qualidade moral de um ato concreto", "Uma opinião pessoal que não precisa ser formada"],
      correctIndex: 1,
      explanation: "A consciência moral é um juízo da razão. Por isso, deve ser respeitada e também formada continuamente à luz da verdade e do bem.",
    },
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
  },
];

const PRAYERS: Prayer[] = [
  { id: "sign-of-cross", title: "Sinal da Cruz", category: "Orações essenciais", duration: "1 min", summary: "Começar e concluir a oração invocando a Santíssima Trindade.", text: ["Em nome do Pai, e do Filho, e do Espírito Santo. Amém."] },
  { id: "our-father", title: "Pai-Nosso", category: "Orações essenciais", duration: "1 min", summary: "A oração que Jesus ensinou aos seus discípulos.", text: ["Pai nosso, que estais nos céus, santificado seja o vosso nome; venha a nós o vosso Reino; seja feita a vossa vontade, assim na terra como no céu.", "O pão nosso de cada dia nos dai hoje; perdoai-nos as nossas ofensas, assim como nós perdoamos a quem nos tem ofendido; e não nos deixeis cair em tentação, mas livrai-nos do mal. Amém."] },
  { id: "hail-mary", title: "Ave-Maria", category: "Orações marianas", duration: "1 min", summary: "Oração que saúda a Virgem Maria e pede sua intercessão.", text: ["Ave Maria, cheia de graça, o Senhor é convosco; bendita sois vós entre as mulheres, e bendito é o fruto do vosso ventre, Jesus.", "Santa Maria, Mãe de Deus, rogai por nós, pecadores, agora e na hora de nossa morte. Amém."] },
  { id: "glory-be", title: "Glória ao Pai", category: "Orações essenciais", duration: "1 min", summary: "Doxologia de louvor à Santíssima Trindade.", text: ["Glória ao Pai, e ao Filho e ao Espírito Santo.", "Como era no princípio, agora e sempre. Amém."] },
  { id: "apostles-creed", title: "Símbolo dos Apóstolos", category: "Profissão de fé", duration: "2 min", summary: "A profissão de fé batismal usada tradicionalmente na oração da Igreja.", text: ["Creio em Deus Pai todo-poderoso, criador do céu e da terra; e em Jesus Cristo, seu único Filho, nosso Senhor; que foi concebido pelo poder do Espírito Santo; nasceu da Virgem Maria; padeceu sob Pôncio Pilatos, foi crucificado, morto e sepultado; desceu à mansão dos mortos; ressuscitou ao terceiro dia; subiu aos céus; está sentado à direita de Deus Pai todo-poderoso, donde há de vir a julgar os vivos e os mortos.", "Creio no Espírito Santo; na Santa Igreja Católica; na comunhão dos santos; na remissão dos pecados; na ressurreição da carne; na vida eterna. Amém."] },
  { id: "hail-holy-queen", title: "Salve-Rainha", category: "Orações marianas", duration: "2 min", summary: "Antífona mariana que pede a intercessão da Mãe de misericórdia.", text: ["Salve, Rainha, Mãe de misericórdia, vida, doçura e esperança nossa, salve!", "A vós bradamos, os degredados filhos de Eva. A vós suspiramos, gemendo e chorando neste vale de lágrimas.", "Eia, pois, advogada nossa, esses vossos olhos misericordiosos a nós volvei; e depois deste desterro mostrai-nos Jesus, bendito fruto do vosso ventre.", "Ó clemente, ó piedosa, ó doce sempre Virgem Maria.", "Rogai por nós, Santa Mãe de Deus, para que sejamos dignos das promessas de Cristo. Amém."] },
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
];

const AREAS: { id: Area; label: string; icon: typeof Home }[] = [
  { id: "today", label: "Hoje", icon: Home },
  { id: "study", label: "Estudar", icon: BookOpen },
  { id: "prayers", label: "Rezar", icon: MoonStar },
  { id: "journey", label: "Jornada", icon: BookMarked },
];

const CATEGORIES = ["Todas", ...Array.from(new Set(STUDIES.map((item) => item.category)))];
const PRAYER_CATEGORIES = ["Todas", ...Array.from(new Set(PRAYERS.map((item) => item.category)))];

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
  completed_studies: string[];
  completed_prayers: string[];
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
    completed_studies: progress.completedStudies,
    completed_prayers: progress.completedPrayers,
    favorites: progress.favorites,
  }, { onConflict: "user_id" });
  if (error) throw new Error(error.message);
}

function readProgress(userId: string): Progress {
  const empty: Progress = { completedStudies: [], completedPrayers: [], favorites: [] };
  try {
    const raw = window.localStorage.getItem("fides-et-oratio:progress:" + userId);
    if (!raw) return empty;
    const parsed = JSON.parse(raw) as Partial<Progress>;
    return {
      completedStudies: Array.isArray(parsed.completedStudies) ? parsed.completedStudies.filter((id): id is string => typeof id === "string") : [],
      completedPrayers: Array.isArray(parsed.completedPrayers) ? parsed.completedPrayers.filter((id): id is string => typeof id === "string") : [],
      favorites: Array.isArray(parsed.favorites) ? parsed.favorites.filter((id): id is string => typeof id === "string") : [],
    };
  } catch {
    return empty;
  }
}

function FidesMark({ size = 38 }: { size?: number }) {
  return (
    <svg width={size} height={size} viewBox="0 0 64 64" aria-hidden="true" focusable="false">
      <path d="M10 49.5 32 58l22-8.5V16L32 7 10 16v33.5Z" fill="#e9dfc9" stroke="#b89760" strokeWidth="1.5" />
      <path d="M32 7v51M10 16l22 9 22-9" fill="none" stroke="#b89760" strokeWidth="1.2" />
      <path d="M32 13v20M25 20h14" stroke="#365545" strokeWidth="3.4" strokeLinecap="round" />
      <path d="M16 39c6-3 11-3 16 1 5-4 10-4 16-1v9c-6-3-11-3-16 1-5-4-10-4-16-1v-9Z" fill="#fffaf0" stroke="#365545" strokeWidth="1.5" strokeLinejoin="round" />
    </svg>
  );
}

export function FidesEtOratioApp() {
  const [session, setSession] = useState<Session | null>(null);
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
  const [studyCategory, setStudyCategory] = useState("Todas");
  const [prayerCategory, setPrayerCategory] = useState("Todas");
  const [search, setSearch] = useState("");
  const [menuOpen, setMenuOpen] = useState(false);
  const [progress, setProgress] = useState<Progress>({ completedStudies: [], completedPrayers: [], favorites: [] });
  const [progressLoaded, setProgressLoaded] = useState(false);
  const [studyAnswers, setStudyAnswers] = useState<Record<string, number>>({});
  const dailyPrayer = useMemo(() => getPrayerOfTheDay(), []);


  useEffect(() => {
    let active = true;
    const localProgress = readProgress(userId);
    setProgress(localProgress);

    async function loadAccountProgress() {
      try {
        const { data, error } = await progressStore()
          .select("completed_studies,completed_prayers,favorites")
          .eq("user_id", userId)
          .maybeSingle();
        if (error) throw new Error(error.message);

        if (data) {
          if (active) {
            setProgress({
              completedStudies: Array.isArray(data.completed_studies) ? data.completed_studies : [],
              completedPrayers: Array.isArray(data.completed_prayers) ? data.completed_prayers : [],
              favorites: Array.isArray(data.favorites) ? data.favorites : [],
            });
          }
        } else if (
          localProgress.completedStudies.length ||
          localProgress.completedPrayers.length ||
          localProgress.favorites.length
        ) {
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
      item.title, item.category, item.duration, item.reference, item.summary, item.reflection,
      ...item.sections.flatMap((section) => [section.heading, section.body]),
      item.question?.prompt ?? "",
      ...(item.question?.options ?? []),
      item.question?.explanation ?? "",
    ].join(" "));
    return (studyCategory === "Todas" || item.category === studyCategory)
      && (!normalizedSearch || searchableText.includes(normalizedSearch));
  }), [studyCategory, normalizedSearch]);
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
  const completedCount = progress.completedStudies.length;
  const favoriteCount = progress.favorites.length;
  const displayName = typeof session.user.user_metadata?.full_name === "string" ? session.user.user_metadata.full_name.split(" ")[0] : "";
  const nextStudy = STUDIES.find((study) => !progress.completedStudies.includes(study.id)) ?? STUDIES[0];
  const quickStudies = STUDIES.filter((study) => study.id !== nextStudy.id).slice(0, 3);


  function toggleFavorite(id: string) {
    setProgress((current) => ({
      ...current,
      favorites: current.favorites.includes(id) ? current.favorites.filter((item) => item !== id) : [...current.favorites, id],
    }));
  }

  function toggleCompleted(kind: "study" | "prayer", id: string) {
    setProgress((current) => {
      if (kind === "study") {
        const completedStudies = current.completedStudies.includes(id)
          ? current.completedStudies.filter((item) => item !== id)
          : [...current.completedStudies, id];
        return { ...current, completedStudies };
      }
      const completedPrayers = current.completedPrayers.includes(id)
        ? current.completedPrayers.filter((item) => item !== id)
        : [...current.completedPrayers, id];
      return { ...current, completedPrayers };
    });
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

  const readingIsFavorite = reading ? progress.favorites.includes(reading.kind + ":" + reading.id) : false;
  const readingIsCompleted = reading ? (reading.kind === "study" ? progress.completedStudies : progress.completedPrayers).includes(reading.id) : false;

  return (
    <div className="fides-app">
      <aside className="fides-sidebar">
        <button className="fides-brand fides-sidebar-brand" onClick={() => navigate("today")} aria-label="Fides et Oratio — início"><FidesMark size={42} /><span>Fides <i>et</i> Oratio</span></button>
        <span className="fides-nav-caption">SEU CAMINHO</span>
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
          <div className="fides-topbar-context"><span>FORMAÇÃO E ORAÇÃO</span><span className="fides-topbar-divider">/</span><strong>{reading ? "Leitura" : AREAS.find((item) => item.id === area)?.label}</strong></div>
          <button className="fides-mobile-menu" aria-label="Abrir menu" onClick={() => setMenuOpen((value) => !value)}>{menuOpen ? <X size={21} /> : <Menu size={21} />}</button>
          <div className="fides-topbar-actions"><span className="fides-user-greeting">{displayName ? "Olá, " + displayName : session.user.email}</span><button className="fides-account-button" onClick={() => void supabase.auth.signOut().then(() => onSignOut())} title="Sair da conta" aria-label="Sair da conta"><LogOut size={17} /></button></div>
        </header>

        {menuOpen && <nav className="fides-mobile-menu-panel">{AREAS.map((item) => { const Icon = item.icon; return <button key={item.id} onClick={() => navigate(item.id)}><Icon size={18} />{item.label}</button>; })}<button onClick={() => void supabase.auth.signOut().then(() => onSignOut())}><LogOut size={18} />Sair da conta</button></nav>}

        <main className="fides-content">
          {reading && currentStudy && (
            <article className="fides-reader">
              <button className="fides-back-link" onClick={() => setReading(null)}><ArrowLeft size={16} /> Voltar aos estudos</button>
              <div className="fides-reader-header"><span className="fides-overline">{currentStudy.category}</span><div className="fides-reader-title-row"><h1>{currentStudy.title}</h1><button className={readingIsFavorite ? "fides-icon-button is-saved" : "fides-icon-button"} onClick={toggleReadingFavorite} aria-label={readingIsFavorite ? "Remover dos salvos" : "Salvar estudo"}>{readingIsFavorite ? <BookmarkCheck size={20} /> : <Bookmark size={20} />}</button></div><div className="fides-reader-meta"><span><BookOpen size={14} /> {currentStudy.reference}</span><span>{currentStudy.duration} de leitura</span></div><p className="fides-reader-summary">{currentStudy.summary}</p></div>
              <div className="fides-reader-body">{currentStudy.sections.map((section, index) => <section key={section.heading}><span className="fides-section-number">0{index + 1}</span><div><h2>{section.heading}</h2><p>{section.body}</p></div></section>)}
                <div className="fides-reflection"><span>PARA MEDITAR</span><p>{currentStudy.reflection}</p></div>
                <div className="fides-source"><span>PARA APROFUNDAR</span><p>Leia os parágrafos indicados diretamente no Catecismo da Igreja Católica.</p><a href={currentStudy.source} target="_blank" rel="noreferrer">Consultar fonte oficial da Santa Sé <ArrowUpRightIcon /></a></div>
              </div>
              {currentStudy.question && (
                <section className="fides-knowledge-check" aria-labelledby="fides-knowledge-check-title">
                  <div className="fides-knowledge-check-heading">
                    <span>REVISÃO DA LEITURA</span>
                    <h2 id="fides-knowledge-check-title">Confira o que você compreendeu.</h2>
                    <p>{currentStudy.question.prompt}</p>
                  </div>
                  <div className="fides-knowledge-options">
                    {currentStudy.question.options.map((option, index) => {
                      const selected = studyAnswers[currentStudy.id] === index;
                      const hasAnswered = studyAnswers[currentStudy.id] !== undefined;
                      const isCorrect = index === currentStudy.question?.correctIndex;
                      return (
                        <button
                          key={option}
                          type="button"
                          className={[
                            "fides-knowledge-option",
                            selected ? "is-selected" : "",
                            hasAnswered && selected && isCorrect ? "is-correct" : "",
                            hasAnswered && selected && !isCorrect ? "is-incorrect" : "",
                          ].filter(Boolean).join(" ")}
                          aria-pressed={selected}
                          onClick={() => setStudyAnswers((current) => ({ ...current, [currentStudy.id]: index }))}
                        >
                          <span className="fides-knowledge-option-letter">{String.fromCharCode(65 + index)}</span>
                          <span>{option}</span>
                        </button>
                      );
                    })}
                  </div>
                  {studyAnswers[currentStudy.id] !== undefined && (
                    <div
                      className={studyAnswers[currentStudy.id] === currentStudy.question.correctIndex ? "fides-knowledge-feedback is-correct" : "fides-knowledge-feedback is-review"}
                      role="status"
                      aria-live="polite"
                    >
                      <strong>{studyAnswers[currentStudy.id] === currentStudy.question.correctIndex ? "Resposta correta." : "Vamos rever esse ponto."}</strong>
                      <p>{currentStudy.question.explanation}</p>
                      {studyAnswers[currentStudy.id] !== currentStudy.question.correctIndex && (
                        <span>Resposta indicada: {currentStudy.question.options[currentStudy.question.correctIndex]}</span>
                      )}
                    </div>
                  )}
                </section>
              )}
              <div className="fides-reader-footer"><span>{readingIsCompleted ? "Estudo concluído" : "Você já terminou esta leitura?"}</span><button className={readingIsCompleted ? "fides-complete-button is-complete" : "fides-complete-button"} onClick={() => toggleCompleted("study", currentStudy.id)}>{readingIsCompleted ? <Check size={17} /> : <BookMarked size={17} />}{readingIsCompleted ? "Concluído" : "Marcar como estudado"}</button></div>
            </article>
          )}

          {reading && currentPrayer && (
            <article className="fides-reader fides-prayer-reader">
              <button className="fides-back-link" onClick={() => setReading(null)}><ArrowLeft size={16} /> Voltar às orações</button>
              <div className="fides-prayer-reader-head"><div className="fides-prayer-emblem"><MoonStar size={26} /></div><span className="fides-overline">{currentPrayer.category}</span><div className="fides-reader-title-row"><h1>{currentPrayer.title}</h1><button className={readingIsFavorite ? "fides-icon-button is-saved" : "fides-icon-button"} onClick={toggleReadingFavorite} aria-label={readingIsFavorite ? "Remover dos salvos" : "Salvar oração"}>{readingIsFavorite ? <BookmarkCheck size={20} /> : <Bookmark size={20} />}</button></div><p>{currentPrayer.summary}</p><span className="fides-reader-duration">{currentPrayer.duration}</span></div>
              <div className="fides-prayer-text">{currentPrayer.text.map((paragraph, index) => <p key={index}>{paragraph}</p>)}</div>
              {currentPrayer.note && <p className="fides-prayer-note">{currentPrayer.note}</p>}
              {currentPrayer.source && <a className="fides-prayer-source" href={currentPrayer.source} target="_blank" rel="noreferrer">Consultar fonte: {currentPrayer.sourceLabel ?? "texto de referência"} <ArrowUpRightIcon /></a>}
              <div className="fides-prayer-invitation"><Cross size={19} /><p>Reze com atenção, fé e recolhimento. Não tenha pressa: este é um momento de encontro com Deus.</p></div>
              <div className="fides-reader-footer"><span>{readingIsCompleted ? "Oração concluída" : "Terminou de rezar?"}</span><button className={readingIsCompleted ? "fides-complete-button is-complete" : "fides-complete-button"} onClick={() => toggleCompleted("prayer", currentPrayer.id)}>{readingIsCompleted ? <Check size={17} /> : <MoonStar size={17} />}{readingIsCompleted ? "Concluída" : "Marcar como rezada"}</button></div>
            </article>
          )}

          {!reading && area === "today" && (
            <section className="fides-today">
              <div className="fides-welcome">
                <div><span className="fides-overline">UM PASSO DE CADA VEZ</span><h1>Alimente a fé.<br /><em>Cuide da oração.</em></h1><p>Conheça melhor aquilo em que a Igreja crê e reserve um tempo para estar com Deus.</p><div className="fides-welcome-actions"><button className="fides-primary-button" onClick={() => setReading({ kind: "study", id: "revelation" })}>Começar a estudar <ArrowRight size={17} /></button><button className="fides-text-button" onClick={() => navigate("prayers")}>Ir para as orações</button></div></div>
                <div className="fides-welcome-art" aria-hidden="true"><div className="fides-art-halo" /><div className="fides-art-cross"><span /><i /></div><div className="fides-art-book"><span /><span /></div><small>FÉ · VERDADE · VIDA</small></div>
              </div>
              <div className="fides-today-grid">
                <div className="fides-feature-study"><div className="fides-card-topline"><span>{progress.completedStudies.length ? "PRÓXIMO ESTUDO" : "COMECE SUA FORMAÇÃO"}</span><span><GraduationCap size={15} /> {nextStudy.duration}</span></div><span className="fides-feature-kicker">{nextStudy.category.toLocaleUpperCase("pt-BR")}</span><h2>{nextStudy.title}</h2><p>{nextStudy.summary}</p><button onClick={() => setReading({ kind: "study", id: nextStudy.id })}>{progress.completedStudies.includes(nextStudy.id) ? "Revisitar estudo" : "Abrir próximo estudo"} <ChevronRight size={16} /></button><div className="fides-feature-index">{String(STUDIES.findIndex((study) => study.id === nextStudy.id) + 1).padStart(2, "0")}</div></div>
                <div className="fides-prayer-of-day"><div className="fides-card-topline"><span>ORAÇÃO DO DIA</span><MoonStar size={16} /></div><div className="fides-prayer-day-mark"><Cross size={20} /></div><h2>{dailyPrayer.title}</h2><p>{dailyPrayer.summary}</p><button onClick={() => setReading({ kind: "prayer", id: dailyPrayer.id })}>Rezar agora <ArrowRight size={16} /></button></div>
              </div>
              <div className="fides-section-heading"><div><span className="fides-overline">CONTINUE SUA FORMAÇÃO</span><h2>Outros caminhos de estudo</h2></div><button onClick={() => navigate("study")}>Ver todos <ArrowRight size={15} /></button></div>
              <div className="fides-quick-studies">{quickStudies.map((study, index) => <button className="fides-quick-study" key={study.id} onClick={() => setReading({ kind: "study", id: study.id })}><span className="fides-quick-index">{String(STUDIES.findIndex((item) => item.id === study.id) + 1).padStart(2, "0")}</span><span className="fides-quick-copy"><small>{study.category}</small><strong>{study.title}</strong><span>{study.reference}</span></span><ChevronRight size={18} /></button>)}</div>
            </section>
          )}

          {!reading && area === "study" && (
            <section className="fides-library">
              <div className="fides-page-intro"><span className="fides-overline">APRENDER PARA CRER MELHOR</span><h1>Estudar a fé.</h1><p>Conteúdos organizados a partir do Catecismo e das fontes oficiais da Igreja.</p></div>
              <div className="fides-library-tools"><FidesSearchField value={search} onChange={setSearch} placeholder="Buscar um tema ou assunto…" /><div className="fides-filter-row">{CATEGORIES.map((category) => <button key={category} className={studyCategory === category ? "is-selected" : ""} onClick={() => setStudyCategory(category)}>{category}</button>)}</div></div>
              <div className="fides-study-list">{visibleStudies.map((study, index) => <article className="fides-study-row" key={study.id}><span className="fides-study-row-index">{String(index + 1).padStart(2, "0")}</span><div className="fides-study-row-main"><span>{study.category}</span><h2>{study.title}</h2><p>{study.summary}</p><small>{study.reference} · {study.duration}</small></div><div className="fides-study-row-actions">{progress.completedStudies.includes(study.id) && <span className="fides-done-label"><Check size={13} /> Estudado</span>}<button onClick={() => setReading({ kind: "study", id: study.id })} aria-label={"Abrir " + study.title}><ArrowRight size={19} /></button></div></article>)}</div>
              {visibleStudies.length === 0 && <p className="fides-empty">Nenhum estudo encontrado com esses filtros.</p>}
            </section>
          )}

          {!reading && area === "prayers" && (
            <section className="fides-library">
              <div className="fides-page-intro fides-prayers-intro"><span className="fides-overline">UM TEMPO COM DEUS</span><h1>Aprender a rezar.</h1><p>Orações tradicionais da Igreja para acompanhar sua vida espiritual.</p></div>
              <div className="fides-library-tools"><FidesSearchField value={search} onChange={setSearch} placeholder="Buscar uma oração…" /><div className="fides-filter-row">{PRAYER_CATEGORIES.map((category) => <button key={category} className={prayerCategory === category ? "is-selected" : ""} onClick={() => setPrayerCategory(category)}>{category}</button>)}</div></div>
              <div className="fides-prayer-list">{visiblePrayers.map((prayer) => <button className="fides-prayer-row" key={prayer.id} onClick={() => setReading({ kind: "prayer", id: prayer.id })}><span className="fides-prayer-row-icon"><MoonStar size={19} /></span><span className="fides-prayer-row-main"><small>{prayer.category}</small><strong>{prayer.title}</strong><span>{prayer.summary}</span></span><span className="fides-prayer-row-end">{progress.completedPrayers.includes(prayer.id) && <Check size={16} />}<ChevronRight size={18} /></span></button>)}</div>
              {visiblePrayers.length === 0 && <p className="fides-empty">Nenhuma oração encontrada com esses filtros.</p>}
            </section>
          )}

          {!reading && area === "journey" && (
            <section className="fides-journey">
              <div className="fides-page-intro"><span className="fides-overline">SEU CAMINHO PESSOAL</span><h1>Minha jornada.</h1><p>Um registro simples do que você já estudou e das orações que concluiu.</p></div>
              <div className="fides-progress-summary"><div><span>ESTUDOS CONCLUÍDOS</span><strong>{completedCount}<small> / {STUDIES.length}</small></strong><div className="fides-progress-track"><i style={{ width: (completedCount / STUDIES.length * 100) + "%" }} /></div></div><div><span>ORAÇÕES REZADAS</span><strong>{progress.completedPrayers.length}<small> / {PRAYERS.length}</small></strong><div className="fides-progress-track"><i style={{ width: (progress.completedPrayers.length / PRAYERS.length * 100) + "%" }} /></div></div><div><span>ITENS SALVOS</span><strong>{favoriteCount}</strong><small>Para revisitar depois</small></div></div>
              <div className="fides-journey-columns"><section><div className="fides-section-heading"><div><span className="fides-overline">SEU HISTÓRICO</span><h2>Estudos</h2></div><span>{completedCount} concluídos</span></div>{STUDIES.map((study) => <button key={study.id} className="fides-journey-item" onClick={() => { setArea("study"); setReading({ kind: "study", id: study.id }); }}><span className={progress.completedStudies.includes(study.id) ? "fides-check-circle is-done" : "fides-check-circle"}>{progress.completedStudies.includes(study.id) ? <Check size={13} /> : null}</span><span><strong>{study.title}</strong><small>{study.reference}</small></span><ChevronRight size={16} /></button>)}</section><section><div className="fides-section-heading"><div><span className="fides-overline">PARA VOLTAR</span><h2>Salvos</h2></div><span>{favoriteCount} itens</span></div>{progress.favorites.length === 0 ? <div className="fides-journey-empty"><Bookmark size={20} /><p>Seus estudos e orações salvos aparecerão aqui.</p></div> : progress.favorites.map((id) => { const [kind, itemId] = id.split(":"); const study = kind === "study" ? STUDIES.find((item) => item.id === itemId) : null; const prayer = kind === "prayer" ? PRAYERS.find((item) => item.id === itemId) : null; const item = study ?? prayer; if (!item) return null; return <button key={id} className="fides-journey-item" onClick={() => { setArea(kind === "study" ? "study" : "prayers"); setReading({ kind: kind as "study" | "prayer", id: itemId }); }}><BookmarkCheck size={17} /><span><strong>{item.title}</strong><small>{study ? study.reference : prayer?.category}</small></span><ChevronRight size={16} /></button>; })}</section></div>
              <p className="fides-local-note"><ShieldCheck size={15} /> Seu progresso pertence a esta conta e é mantido localmente para continuar disponível neste dispositivo.</p>
            </section>
          )}
        </main>
        <footer className="fides-footer"><span>Fides et Oratio</span><span>Formação católica e oração</span><a href={CATECHISM_HOME} target="_blank" rel="noreferrer">Catecismo da Igreja Católica <ArrowUpRightIcon /></a></footer>
      </div>
      <nav className="fides-bottom-nav" aria-label="Navegação principal para celular">{AREAS.map((item) => { const Icon = item.icon; return <button key={item.id} className={area === item.id && !reading ? "is-active" : ""} onClick={() => navigate(item.id)}><Icon size={19} /><span>{item.label}</span></button>; })}</nav>
    </div>
  );
}

function ArrowUpRightIcon() {
  return <svg width="13" height="13" viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M7 17 17 7M8 7h9v9" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" /></svg>;
}
