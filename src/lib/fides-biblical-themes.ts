import { FIDES_BIBLICAL_DEPTH_1 } from "./fides-biblical-depth-1";
import { FIDES_BIBLICAL_DEPTH_2 } from "./fides-biblical-depth-2";
import { FIDES_BIBLICAL_DEPTH_3 } from "./fides-biblical-depth-3";

export type FidesStudySource = {
  title?: string;
  author?: string;
  work?: string;
  reference: string;
  url: string;
  note: string;
  quotation?: string;
};

export type FidesTheme = {
  id: string;
  title: string;
  category: string;
  duration: string;
  reference: string;
  summary: string;
  sections: readonly {
    heading: string;
    body?: string;
    subsections?: readonly { heading: string; body: string }[];
  }[];
  source: string;
  sourceLabel: string;
  keywords: string[];
  magisterium?: readonly FidesStudySource[];
  tradition?: readonly FidesStudySource[];
  video?: { id: string; title: string; source: string; note: string };
};

const CATECHISM = "https://www.vatican.va/archive/cathechism_po/index_new/prima-pagina-cic_po.html";
const WAY_HISTORY = "https://neocatechumenaleiter.org/pt-br/historia/inicios-do-caminho/";

const FIDES_BIBLICAL_THEMES_BASE: FidesTheme[] = [
  {
    id: "alianca", title: "Aliança", category: "Tema bíblico", duration: "15–20 min",
    reference: "Gn 9:8-17 · Gn 15:1-21 · Ex 24:3-8 · Jr 31:31-34 · Hb 8:6-13",
    summary: "Deus toma a iniciativa, chama um povo, estabelece uma relação de fidelidade e conduz a história até a nova e eterna Aliança em Jesus Cristo.",
    keywords: ["aliança", "alianças", "pacto", "pactos"],
    sections: [
      { heading: "Antigo Testamento", body: "A Aliança não é apresentada como um contrato entre iguais. É Deus quem chama e promete, e a resposta humana nasce da confiança na sua Palavra. Depois do dilúvio, Deus estabelece com Noé uma aliança que abraça toda a criação (Gn 9:8-17). Com Abraão, a promessa toma a forma de uma história concreta: descendência, terra e bênção para todos os povos (Gn 12:1-3; Gn 15:1-21; Gn 17:1-8). No Sinai, Israel é convocado a viver como povo da Aliança, ouvindo a voz do Senhor e respondendo com a vida (Ex 19:3-8; Ex 24:3-8). A Lei não compra o amor de Deus; ela ensina o povo libertado a viver na relação recebida." },
      { heading: "Novo Testamento", body: "Os profetas anunciam que a infidelidade do povo não terá a última palavra: Deus promete escrever sua Lei no coração e perdoar os pecados (Jr 31:31-34; Ez 36:24-28). Na última Ceia, Jesus identifica o cálice com a nova Aliança em seu sangue, entregue por nós (Lc 22:19-20; 1Cor 11:23-26). A Carta aos Hebreus apresenta Cristo como mediador de uma Aliança superior, fundada em promessas melhores e em seu sacrifício único (Hb 8:6-13; Hb 9:11-15). A novidade não é um Deus diferente do Deus de Israel: é o cumprimento da fidelidade que atravessa toda a história da salvação." },
      { heading: "Unidade da história da salvação", body: "A Bíblia não conta duas histórias desconectadas. A promessa feita aos patriarcas, a libertação do Egito, a aliança do Sinai, a monarquia, o exílio e a esperança profética formam um caminho que encontra em Cristo seu centro. A Igreja lê o Antigo Testamento como Palavra verdadeira de Deus e reconhece no Novo a realização das promessas, sem apagar o contexto próprio de Israel. A linguagem da Aliança ajuda a compreender Batismo, Eucaristia, perdão e comunhão: Deus reúne um povo para viver de sua graça." },
      { heading: "Na vida da Igreja e da comunidade", body: "Pelo Batismo, somos incorporados a Cristo e ao seu povo; na Eucaristia, participamos do cálice da nova Aliança (1Cor 10:16-17). A vida comunitária não é um grupo de pessoas que se escolhem por afinidade, mas uma assembleia convocada pelo Senhor, reconciliada por sua misericórdia e chamada a testemunhar a fidelidade recebida. A Palavra proclamada, a liturgia e a comunhão fraterna educam a liberdade para uma resposta concreta, cotidiana e missionária." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 15:1-6 e depois Lc 22:14-20. Observe quem toma a iniciativa, o que é prometido e como a promessa chega à sua plenitude. Pergunte-se: em que situações tento conquistar por esforço aquilo que Deus oferece como dom? A Aliança recorda que a conversão começa ao escutar uma promessa e responder com confiança." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — Revelação, fé e sacramentos"
  },
  {
    id: "fe", title: "Fé", category: "Tema bíblico", duration: "15–20 min",
    reference: "Gn 12:1-9 · Gn 15:1-6 · Hab 2:1-4 · Rm 4:1-25 · Hb 11:1-40",
    summary: "A fé é resposta à iniciativa de Deus: confiar em sua Palavra, caminhar mesmo sem possuir todas as garantias e acolher a salvação como graça.",
    keywords: ["fé", "crer", "creio", "creu", "creem", "acredita", "acreditou", "fiel", "fidelidade"],
    sections: [
      { heading: "Antigo Testamento", body: "A fé aparece como confiança que põe a pessoa em caminho. Abraão escuta o chamado, deixa sua terra e parte apoiado na promessa (Gn 12:1-9). Quando a promessa parece impossível, ele crê no Senhor, e isso lhe é contado como justiça (Gn 15:1-6). Israel aprende a confiar durante o Êxodo, no deserto e nas crises da história; essa confiança não elimina a fragilidade do povo, mas o convida continuamente a voltar-se para Deus. Os profetas denunciam a falsa segurança fundada na força humana e anunciam que o justo viverá pela fidelidade (Hab 2:1-4). A fé bíblica envolve escuta, memória, obediência e esperança." },
      { heading: "Novo Testamento", body: "Jesus anuncia o Reino e chama à fé: acolher sua pessoa e sua Palavra é entrar numa relação nova com Deus (Mc 1:14-15; Jo 6:29). Nos Evangelhos, a fé se manifesta no pedido humilde de quem reconhece a própria necessidade e se entrega à misericórdia de Cristo (Mc 9:24; Mc 10:46-52). Paulo contempla Abraão como pai dos que creem: a justificação é dom, não conquista que permita vanglória (Rm 4:1-25; Ef 2:8-10). A Carta aos Hebreus descreve a fé como fundamento da esperança e reúne testemunhas que caminharam confiando na promessa (Hb 11:1-40)." },
      { heading: "Unidade da história da salvação", body: "A fé cristã não é otimismo nem aceitação cega de qualquer ideia. É adesão a Deus que se revelou na história e cuja fidelidade se manifesta plenamente em Jesus Cristo. A fé de Abraão não é substituída: é iluminada pelo cumprimento da promessa. A Igreja recebe essa fé dos Apóstolos, celebra-a e transmite-a. Por isso, a profissão pessoal — eu creio — acontece dentro da fé eclesial: cremos com a Igreja e somos sustentados pela comunidade quando atravessamos dúvidas, sofrimento ou provações." },
      { heading: "Na vida da Igreja e da comunidade", body: "O anúncio do querigma chama a pessoa a reconhecer que Cristo morreu e ressuscitou por nós, e que sua vitória pode alcançar a história concreta de cada um (1Cor 15:1-5). A fé cresce pela escuta da Palavra (Rm 10:17), pela oração, pelos sacramentos e pela caridade. Uma comunidade não é lugar de pessoas que já chegaram à perfeição, mas espaço onde a Palavra ilumina a vida e onde a misericórdia de Deus ajuda a dar passos reais de conversão." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 15:1-6, Rm 4:18-25 e Mc 9:14-29. A fé de Abraão e o pedido do pai do menino mostram que confiar não significa não ter perguntas. A oração 'Eu creio, ajuda a minha falta de fé' exprime a verdade do coração humano diante de Deus." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — a obediência da fé"
  },
  {
    id: "cristo", title: "Cristo", category: "Tema bíblico", duration: "18–22 min",
    reference: "2Sm 7:8-16 · Sl 2:1-12 · Is 9:1-6 · Is 53:1-12 · Mc 8:27-35 · Cl 1:15-20",
    summary: "Jesus é o Messias prometido, o Filho eterno que assumiu nossa humanidade e realizou a reconciliação por sua Páscoa.",
    keywords: ["cristo", "messias", "ungido", "jesus", "nazareno"],
    sections: [
      { heading: "Antigo Testamento", body: "A esperança de Israel se exprime por imagens diversas: o rei descendente de Davi, o servo fiel, o profeta e o Filho do Homem. A promessa feita a Davi aponta para uma realeza que Deus sustentará (2Sm 7:8-16); os salmos celebram o ungido do Senhor (Sl 2:1-12), enquanto Isaías anuncia uma criança que recebe títulos de paz e justiça (Is 9:1-6). O cântico do Servo apresenta alguém que carrega sofrimentos e se entrega em favor de muitos (Is 53:1-12). Esses textos nasceram em contextos históricos próprios; a leitura cristã os contempla à luz da Páscoa de Jesus." },
      { heading: "Novo Testamento", body: "Jesus pergunta aos discípulos quem dizem que Ele é, e Pedro o confessa como o Cristo; em seguida, Jesus revela que sua missão passa pela cruz e pela ressurreição (Mc 8:27-35). O título Messias não pode ser separado do modo como Jesus realiza a missão do Pai: não pela dominação, mas pela entrega. O prólogo de João proclama o Verbo eterno feito carne (Jo 1:1-18). Paulo confessa Cristo como imagem do Deus invisível e princípio da reconciliação de todas as coisas (Cl 1:15-20). A Igreja professa que Jesus é verdadeiro Deus e verdadeiro homem, uma só Pessoa divina em duas naturezas." },
      { heading: "Unidade da história da salvação", body: "A promessa e seu cumprimento devem ser lidos sem simplificações. Jesus nasce dentro do povo de Israel, recebe as Escrituras, anuncia o Reino e leva à plenitude a esperança messiânica. A cruz não é acidente que interrompe a missão: é a entrega livre do Filho por amor. A ressurreição confirma que o Crucificado vive e inaugura a nova criação. O título Cristo, portanto, não é sobrenome: significa o Ungido, aquele em quem Deus cumpre sua promessa de salvar." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade cristã nasce da confissão de que Jesus é o Senhor. O Batismo nos incorpora à sua morte e ressurreição; a Eucaristia nos une ao seu corpo entregue. O anúncio cristão não apresenta primeiro uma filosofia, mas uma Pessoa viva: Cristo que veio ao encontro dos pecadores e chama cada um à conversão. A Igreja anuncia esse mistério com fidelidade às Escrituras, à Tradição e ao Magistério, evitando reduzir Jesus a mero exemplo moral ou a uma ideia abstrata." },
      { heading: "Para meditar e proclamar", body: "Leia Mc 8:27-35 e Cl 1:15-20. O que muda quando Pedro reconhece Jesus como Cristo e precisa aprender que o Messias passa pela cruz? Contemple a relação entre a glória do Filho e sua entrega pelos homens." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — Jesus Cristo, Filho de Deus"
  },
  {
    id: "ressurreicao", title: "Ressurreição", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ez 37:1-14 · Dn 12:1-3 · Mc 16:1-8 · Lc 24:1-12 · 1Cor 15:1-58",
    summary: "A ressurreição de Jesus é o centro da fé cristã: Deus vence a morte e abre para a humanidade uma esperança que transforma o presente.",
    keywords: ["ressurreição", "ressurreicoes", "ressuscitou", "ressuscitar", "ressuscita", "ressuscitado", "ressuscitada", "ressuscitados", "ressuscitadas", "ressurgiu"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel aprende a esperar que o Deus da vida não abandona seu povo. A visão dos ossos secos em Ezequiel fala primeiro da restauração de Israel, exilado e aparentemente sem futuro: o Senhor pode soprar vida onde só se vê morte (Ez 37:1-14). Daniel anuncia que muitos dos que dormem no pó despertarão, uns para a vida e outros para a vergonha (Dn 12:1-3). Os salmos também exprimem confiança de que Deus não abandona seu fiel à corrupção (Sl 16:8-11). A esperança bíblica amadurece dentro de uma história marcada por sofrimento, injustiça e fidelidade divina." },
      { heading: "Novo Testamento", body: "Os Evangelhos anunciam que o Crucificado não permaneceu no sepulcro. As mulheres encontram o túmulo vazio e recebem a notícia de que Jesus ressuscitou (Mc 16:1-8; Lc 24:1-12). A ressurreição não é o retorno de Jesus à vida mortal de antes: é a entrada de sua humanidade na vida gloriosa de Deus. Paulo transmite o núcleo do anúncio recebido: Cristo morreu por nossos pecados, foi sepultado e ressuscitou ao terceiro dia, aparecendo às testemunhas (1Cor 15:1-8). Se Cristo não ressuscitou, a fé seria vazia; mas Ele ressuscitou, primícias dos que morreram (1Cor 15:12-28)." },
      { heading: "Unidade da história da salvação", body: "A esperança de Israel encontra em Jesus seu acontecimento decisivo. A ressurreição não apaga a cruz, mas revela que o amor de Deus é mais forte que o pecado e a morte. O corpo ressuscitado de Cristo é real, transformado e glorioso. A promessa da ressurreição dos mortos não significa que a pessoa desaparece numa energia impessoal: a fé cristã espera a comunhão plena com Deus e a transformação de toda a criação." },
      { heading: "Na vida da Igreja e da comunidade", body: "O Batismo participa sacramentalmente da morte e ressurreição de Cristo (Rm 6:3-11). A comunidade se reúne no primeiro dia da semana para celebrar a vitória do Senhor, escutar a Palavra e partir o pão. A esperança pascal não torna o cristão indiferente às lágrimas; dá coragem para atravessar o sofrimento, lutar pela vida e testemunhar que a morte não tem a última palavra. O anúncio da Ressurreição é o coração do querigma e chama a uma existência nova." },
      { heading: "Para meditar e proclamar", body: "Leia Ez 37:1-14 e depois 1Cor 15:12-28. Perceba como a imagem da restauração prepara a esperança, e como Paulo proclama o acontecimento decisivo em Cristo. Que realidade da sua vida precisa ouvir novamente: 'Eu abrirei os vossos túmulos'?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — a ressurreição de Cristo e a nossa"
  },
  {
    id: "pascoa", title: "Páscoa", category: "Tema bíblico", duration: "16–20 min",
    reference: "Ex 12:1-28 · Ex 14:10-31 · Is 53:1-12 · Jo 1:29-36 · Lc 22:14-20 · 1Cor 5:7-8",
    summary: "A passagem da escravidão à liberdade encontra sua plenitude na entrega e na ressurreição de Jesus, Cordeiro pascal.",
    keywords: ["páscoa", "pascoa", "pascal", "pascais", "cordeiro", "cordeiros"],
    sections: [
      { heading: "Antigo Testamento", body: "A Páscoa de Israel nasce da memória da libertação do Egito. O sangue do cordeiro, a refeição e a saída apressada marcam a noite em que o Senhor passa para libertar seu povo (Ex 12:1-28). Diante do mar, Israel descobre que a liberdade não é fruto de sua força: Deus abre um caminho onde parecia haver apenas morte (Ex 14:10-31). A celebração anual conserva essa memória e ensina cada geração a reconhecer a ação de Deus. Os profetas retomam a esperança de uma libertação renovada e apresentam a figura do servo que se entrega (Is 43:16-21; Is 53:1-12)." },
      { heading: "Novo Testamento", body: "João Batista aponta Jesus como o Cordeiro de Deus que tira o pecado do mundo (Jo 1:29-36). Na Ceia, Jesus interpreta sua entrega em relação ao cálice da nova Aliança (Lc 22:14-20). Sua morte acontece no horizonte da Páscoa judaica, e a ressurreição inaugura o novo êxodo, que liberta do pecado e da morte. Paulo afirma que Cristo, nossa Páscoa, foi imolado e chama a comunidade a viver como fermento novo (1Cor 5:7-8). A Páscoa cristã não despreza a Páscoa de Israel: reconhece nela uma memória fundadora que ganha plenitude em Cristo." },
      { heading: "Unidade da história da salvação", body: "A passagem pelo mar, a travessia do deserto, a promessa da terra e a esperança profética conduzem à Páscoa de Jesus. A cruz revela a profundidade de seu amor; a ressurreição inaugura a liberdade definitiva. O vocabulário pascal ilumina a vida cristã inteira: morrer para o pecado, deixar-se reconciliar e caminhar como povo libertado. A liturgia da Igreja atualiza sacramentalmente o mistério pascal, sem repetir o sacrifício único de Cristo." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Vigília Pascal é a mãe de todas as vigílias: nela a Igreja escuta a história da salvação, celebra a luz de Cristo e os sacramentos da iniciação cristã. Cada Eucaristia anuncia a morte do Senhor e proclama sua ressurreição até que Ele venha (1Cor 11:26). Uma comunidade pascal é chamada a viver como reconciliada, a não se fechar no medo e a levar a esperança a quem permanece preso à solidão, à violência ou ao desânimo." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 14:10-31, Jo 1:29-36 e 1Cor 5:7-8. Compare a passagem da escravidão à liberdade com a libertação do pecado realizada por Cristo. O que significa, em sua história concreta, caminhar como pessoa alcançada pela Páscoa?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — o mistério pascal"
  },
  {
    id: "libertacao", title: "Libertação", category: "Tema bíblico", duration: "15–18 min",
    reference: "Ex 3:1-15 · Ex 14:10-31 · Dt 5:6-15 · Is 61:1-3 · Lc 4:16-21 · Gl 5:1",
    summary: "O Senhor escuta o clamor dos oprimidos, intervém na história e chama o povo libertado a viver na liberdade dos filhos de Deus.",
    keywords: ["libertação", "libertar", "liberta", "libertou", "libertados", "liberdade", "livres", "cativeiro", "escravidão", "escravo", "escravos"],
    sections: [
      { heading: "Antigo Testamento", body: "O Êxodo é a grande memória de libertação de Israel. Deus vê a opressão, escuta o clamor, conhece o sofrimento e desce para libertar o povo (Ex 3:1-15). A saída do Egito não é apenas uma fuga: é o nascimento de um povo que aprende a servir ao Senhor e a viver segundo a Aliança. A Lei recorda que Israel foi escravo e, por isso, deve tratar com justiça o estrangeiro, o pobre e o vulnerável (Dt 5:6-15; Dt 24:17-22). Os profetas anunciam boa notícia aos pobres, liberdade aos cativos e consolo aos que choram (Is 61:1-3)." },
      { heading: "Novo Testamento", body: "Jesus inaugura sua missão lendo o profeta Isaías e declarando que a Escritura se cumpre nele (Lc 4:16-21). Sua libertação alcança a raiz do mal: o pecado, a mentira, o medo e a morte. Ele cura, perdoa, acolhe os excluídos e anuncia o Reino. Paulo recorda que Cristo nos libertou para a liberdade e adverte contra voltar à escravidão do pecado (Gl 5:1; Rm 6:15-23). A liberdade cristã não é fazer qualquer coisa, mas viver no Espírito e servir uns aos outros pela caridade (Gl 5:13)." },
      { heading: "Unidade da história da salvação", body: "A libertação do Êxodo é acontecimento histórico e também figura que ajuda a compreender a salvação em Cristo. Não se deve espiritualizar o sofrimento dos oprimidos nem reduzir a salvação a um projeto político. A Bíblia mantém juntas a ação concreta de Deus na história e a cura mais profunda da pessoa humana. A liberdade recebida conduz a uma responsabilidade: não reproduzir sobre os outros a escravidão da qual fomos libertados." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade cristã é chamada a ser sinal de reconciliação e fraternidade. A escuta da Palavra revela as formas de escravidão que permanecem escondidas: ressentimento, egoísmo, idolatria do dinheiro, violência e desprezo pelos pequenos. A liturgia proclama a libertação pascal e envia os fiéis para servir. A caridade concreta não substitui o anúncio de Cristo; torna visível a vida nova que nasce dele." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 3:7-10 e Lc 4:16-21. O que Deus vê, escuta e conhece? A libertação começa na iniciativa misericordiosa do Senhor e se torna caminho de conversão e serviço." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — pecado, redenção e liberdade"
  },
  {
    id: "conversao", title: "Conversão", category: "Tema bíblico", duration: "15–18 min",
    reference: "Sl 51:1-19 · Ez 18:21-32 · Mc 1:14-15 · Lc 15:11-32 · At 2:37-41",
    summary: "Converter-se é voltar-se para Deus, acolher sua misericórdia e permitir que o Evangelho transforme a vida concreta.",
    keywords: ["conversão", "converter", "converte", "converteu", "convertei", "convertido", "convertida", "arrependimento", "arrepender", "penitência", "penitente"],
    sections: [
      { heading: "Antigo Testamento", body: "Os profetas chamam Israel a voltar ao Senhor, não com gestos exteriores isolados, mas com um coração que abandona a injustiça e acolhe a vida. Ezequiel insiste na responsabilidade pessoal e na possibilidade de recomeçar: Deus não deseja a morte do pecador, mas que se converta e viva (Ez 18:21-32). O Salmo 51 dá palavras à pessoa que reconhece seu pecado e pede um coração puro. A conversão nasce da verdade diante de Deus e da confiança de que sua misericórdia pode recriar o interior." },
      { heading: "Novo Testamento", body: "Jesus inicia a proclamação com um chamado: o tempo se cumpriu, o Reino está próximo; convertei-vos e crede no Evangelho (Mc 1:14-15). A parábola do pai misericordioso mostra que o retorno do filho é precedido por uma acolhida que restaura a dignidade e a comunhão (Lc 15:11-32). Depois de Pentecostes, os ouvintes perguntam o que devem fazer; Pedro os chama à conversão e ao Batismo (At 2:37-41). A conversão cristã não é autossuperação, mas resposta à graça que nos precede." },
      { heading: "Unidade da história da salvação", body: "O chamado profético a voltar para Deus encontra em Jesus a presença misericordiosa do Pai. A conversão não é um episódio isolado nem uma emoção passageira: é um caminho que envolve inteligência, vontade, afetos, relações e decisões. A penitência cristã tem dimensão interior e sacramental; não se reduz a culpa estéril, pois conduz à reconciliação e à alegria de uma vida restaurada." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Palavra proclamada ilumina a história pessoal e convida a reconhecer tanto o pecado quanto a graça. A comunidade acompanha o caminho sem substituir a liberdade de cada pessoa e sem transformar a experiência de alguém em medida para os demais. O sacramento da Reconciliação oferece o perdão de Cristo por meio da Igreja. A conversão também se verifica nos frutos: perdão oferecido, justiça, sobriedade, serviço e perseverança." },
      { heading: "Para meditar e proclamar", body: "Leia Sl 51:1-19 e Lc 15:11-32. Observe o movimento de retorno, a confissão da verdade e a acolhida do pai. Que passo concreto de reconciliação o Evangelho coloca diante de você?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — conversão e penitência"
  },
  {
    id: "comunidade", title: "Comunidade", category: "Tema bíblico", duration: "14–18 min",
    reference: "Ex 19:3-8 · Dt 6:4-9 · At 2:42-47 · At 4:32-35 · 1Cor 12:12-27",
    summary: "Deus reúne um povo; em Cristo, pessoas diferentes são chamadas a formar um só corpo, perseverando na Palavra, na liturgia e na caridade.",
    keywords: ["comunidade", "comunidades", "comunhão", "assembleia", "assembleias", "irmãos", "fraternidade"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel não é apenas uma soma de indivíduos religiosos: é um povo convocado por Deus, libertado da escravidão e chamado a viver a Aliança (Ex 19:3-8). A profissão do Shemá deve ser guardada no coração, transmitida aos filhos e inscrita no cotidiano (Dt 6:4-9). A assembleia escuta a Lei, celebra a memória da libertação e aprende a cuidar dos pobres e estrangeiros. A identidade do povo nasce da iniciativa do Senhor e se mantém pela fidelidade à Palavra." },
      { heading: "Novo Testamento", body: "Depois de Pentecostes, os discípulos perseveram no ensinamento dos Apóstolos, na comunhão, na fração do pão e nas orações (At 2:42-47). A partilha dos bens expressa a novidade de uma vida reconciliada, sem apagar a diversidade de dons e serviços. Paulo compara a Igreja a um corpo: muitos membros, diferentes funções, uma única vida recebida de Cristo (1Cor 12:12-27). A unidade cristã não exige uniformidade; exige caridade e reconhecimento de que cada membro necessita dos outros." },
      { heading: "Unidade da história da salvação", body: "A convocação de Israel prepara a reunião de todos os povos em Cristo. A Igreja não é uma associação fundada apenas por afinidade, mas o povo que Deus reúne pela Palavra e pelos sacramentos. Sua unidade é dom do Espírito e tarefa diária. A comunhão não elimina conflitos; ela abre um caminho de escuta, perdão e correção fraterna, sempre submetido à verdade do Evangelho e à caridade." },
      { heading: "Na vida da Igreja e da comunidade", body: "A vida comunitária se alimenta da Palavra, da liturgia e da convivência fraterna. A celebração não é espetáculo nem atividade individual: é ação de Cristo e da Igreja. A comunidade é chamada a acolher os pequenos, sustentar os frágeis, discernir os dons e viver a missão. A comunhão deve aparecer em gestos concretos de serviço, atenção, reconciliação e testemunho, sem fechar-se em si mesma." },
      { heading: "Para meditar e proclamar", body: "Leia At 2:42-47 e 1Cor 12:12-27. Quais atitudes tornam visível que os cristãos são membros de um só corpo? Como a diferença entre os membros pode se tornar serviço em vez de competição?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — Igreja, povo de Deus e comunhão dos santos"
  },
  {
    id: "palavra", title: "Palavra", category: "Tema bíblico", duration: "14–18 min",
    reference: "Dt 6:4-9 · Sl 119:1-16 · Is 55:10-11 · Jo 1:1-18 · Rm 10:14-17",
    summary: "A Palavra de Deus cria, chama, corrige, consola e alcança sua plenitude no Verbo feito carne, Jesus Cristo.",
    keywords: ["palavra", "palavras", "escritura", "escrituras", "verbo", "evangelho", "proclamação", "proclamar"],
    sections: [
      { heading: "Antigo Testamento", body: "A Palavra está presente desde a criação: Deus fala e a realidade recebe existência (Gn 1:1-31). Israel é chamado a escutar: o Shemá coloca a escuta do Senhor no centro da vida e pede que sua Palavra seja transmitida às gerações (Dt 6:4-9). O Salmo 119 canta a alegria de caminhar segundo os mandamentos, e Isaías compara a Palavra à chuva que fecunda a terra e não volta sem cumprir sua missão (Is 55:10-11). A Palavra não é informação neutra: convoca, orienta e transforma." },
      { heading: "Novo Testamento", body: "João identifica Jesus com o Verbo eterno, que estava junto de Deus e era Deus, e que se fez carne para habitar entre nós (Jo 1:1-18). Jesus anuncia a Boa-Nova, interpreta as Escrituras e revela o Pai. A fé nasce da escuta da pregação (Rm 10:14-17), mas a Palavra acolhida deve tornar-se vida. Os discípulos são enviados a anunciar o que viram e ouviram, em comunhão com o testemunho apostólico." },
      { heading: "Unidade da história da salvação", body: "A Palavra criadora, a Lei, os profetas, os salmos e o Evangelho pertencem à mesma história. A Igreja recebe o Antigo e o Novo Testamento como Escritura inspirada. A leitura cristã respeita o sentido histórico dos textos e procura a unidade de toda a Escritura à luz de Cristo, da Tradição viva e da analogia da fé. A interpretação não pode ser reduzida à opinião individual nem separada da comunhão eclesial." },
      { heading: "Na vida da Igreja e da comunidade", body: "A liturgia da Palavra não é uma introdução dispensável à Eucaristia. Cristo está presente quando a Igreja proclama as Escrituras, e o povo responde com fé. A lectio, a escuta comunitária e o estudo devem conduzir à oração e à obediência concreta. A Palavra consola e também julga os nossos critérios, revela os ídolos e chama à conversão. O anúncio não é posse de quem fala: é serviço à Palavra recebida." },
      { heading: "Para meditar e proclamar", body: "Leia Is 55:10-11 e Jo 1:1-18. O que significa dizer que a Palavra não volta sem fruto e que o Verbo se fez carne? Reserve um tempo para escutar antes de responder, deixando que a Escritura ilumine a realidade." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — a Sagrada Escritura na vida da Igreja"
  },
  {
    id: "espirito", title: "Espírito", category: "Tema bíblico", duration: "15–18 min",
    reference: "Ez 36:24-28 · Jl 3:1-5 · Jo 14:15-27 · At 2:1-13 · Gl 5:16-25",
    summary: "O Espírito Santo é Senhor e dá a vida: renova o coração, torna presente a obra de Cristo e reúne a Igreja.",
    keywords: ["espírito", "espíritos", "espirito", "paráclito", "paraclito", "consolador"],
    sections: [
      { heading: "Antigo Testamento", body: "O Espírito de Deus aparece como sopro criador e força que sustenta a vida. Os profetas anunciam uma transformação interior: Deus promete purificar o povo, dar-lhe um coração novo e colocar nele seu Espírito para que caminhe segundo seus mandamentos (Ez 36:24-28). Joel anuncia que o Espírito será derramado sobre todos, sem restringir o dom a uma elite (Jl 3:1-5). Essas promessas revelam que a renovação desejada por Deus não será apenas exterior: alcançará o coração." },
      { heading: "Novo Testamento", body: "Jesus promete o Paráclito, que ensinará e recordará suas palavras aos discípulos (Jo 14:15-27). Em Pentecostes, o Espírito desce sobre a comunidade reunida e a capacita a anunciar as maravilhas de Deus a todos os povos (At 2:1-13). Paulo ensina que ninguém pode confessar Jesus como Senhor senão no Espírito, e descreve os frutos que manifestam sua ação: caridade, alegria, paz, paciência e domínio de si (1Cor 12:3; Gl 5:16-25)." },
      { heading: "Unidade da história da salvação", body: "O Espírito que paira sobre as águas na criação é o mesmo que conduz os profetas e torna fecunda a missão de Jesus e da Igreja. A fé cristã confessa o Espírito Santo como terceira Pessoa da Santíssima Trindade, não como energia impessoal. Sua missão é inseparável da missão do Filho: faz-nos participar da vida de Cristo e conduz a Igreja à verdade." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Igreja invoca o Espírito na proclamação da Palavra, na celebração dos sacramentos e no discernimento dos dons. Os carismas não existem para a exaltação de quem os recebe, mas para o bem comum (1Cor 12:4-11). O critério de discernimento é a comunhão e a caridade. Uma comunidade dócil ao Espírito não vive de agitação, mas deixa que a graça produza frutos de santidade, serviço e missão." },
      { heading: "Para meditar e proclamar", body: "Leia Ez 36:24-28, At 2:1-13 e Gl 5:16-25. Compare a promessa do coração novo com os frutos do Espírito. Que fruto precisa amadurecer mais concretamente na sua vida?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — o Espírito Santo"
  },
  {
    id: "eucaristia", title: "Eucaristia", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 16:1-18 · 1Rs 19:1-8 · Jo 6:22-59 · Lc 22:14-20 · 1Cor 10:16-17",
    summary: "A Eucaristia é fonte e ápice da vida cristã: Cristo entrega seu Corpo e Sangue e reúne a Igreja na nova Aliança.",
    keywords: ["eucaristia", "eucarístico", "eucarística", "eucarísticos", "eucarísticas", "comungar", "comunhão"],
    sections: [
      { heading: "Antigo Testamento", body: "No deserto, Deus alimenta Israel com o maná, ensinando o povo a receber cada dia o sustento que vem do Senhor (Ex 16:1-18). Elias, cansado e ameaçado, recebe pão e água para continuar o caminho até o monte de Deus (1Rs 19:1-8). A Páscoa e as refeições da Aliança também educam Israel a reconhecer que a vida é dom e que a comunhão com Deus envolve um povo. Esses sinais não são a Eucaristia, mas ajudam a compreender a pedagogia divina que prepara o dom de Cristo." },
      { heading: "Novo Testamento", body: "No discurso do pão da vida, Jesus afirma que é o pão vivo descido do céu e que dará sua carne pela vida do mundo (Jo 6:22-59). Na última Ceia, toma o pão e o cálice e os entrega aos discípulos como seu Corpo e Sangue da nova Aliança (Lc 22:14-20). Paulo transmite à comunidade aquilo que recebeu sobre a Ceia do Senhor e adverte sobre a necessidade de discernir o Corpo (1Cor 10:16-17; 1Cor 11:23-29). A Igreja confessa a presença verdadeira, real e substancial de Cristo sob as espécies do pão e do vinho." },
      { heading: "Unidade da história da salvação", body: "O maná, as refeições da Aliança e a Páscoa apontam para a plenitude do dom de Deus em Cristo. A Eucaristia não é mera recordação simbólica nem repetição do Calvário: é o memorial sacramental do único sacrifício de Cristo, tornado presente na liturgia. Nela, a Igreja recebe o próprio Senhor e é edificada como um só corpo. A ação de graças e a comunhão expressam a iniciativa de Deus que alimenta seu povo." },
      { heading: "Na vida da Igreja e da comunidade", body: "A participação eucarística exige unidade, preparação e vida reconciliada. A Missa é ação de Cristo e da Igreja, não um evento privado da assembleia. A fração do pão educa para partilhar a vida e cuidar dos necessitados; não se pode receber o Corpo do Senhor desprezando o irmão. A comunidade celebra para ser enviada, pois a comunhão sacramental deve produzir caridade concreta e testemunho." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 16:1-18 e Jo 6:48-58. Que diferença existe entre receber um alimento passageiro e acolher o pão que comunica a vida eterna? Leia também 1Cor 10:16-17 e contemple a relação entre Eucaristia e unidade." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — Eucaristia, fonte e ápice"
  },
  {
    id: "agua", title: "Água", category: "Tema bíblico", duration: "14–18 min",
    reference: "Gn 1:1-10 · Ex 17:1-7 · Ez 47:1-12 · Jo 4:5-26 · Jo 7:37-39 · Rm 6:3-11",
    summary: "A água é sinal de vida, purificação e passagem: da criação e do Êxodo ao Batismo que nos une à morte e ressurreição de Cristo.",
    keywords: ["água", "águas", "agua"],
    sections: [
      { heading: "Antigo Testamento", body: "A água aparece desde a criação, quando Deus separa as águas e prepara a terra para a vida (Gn 1:1-10). No deserto, o povo sedento recebe água da rocha, e o episódio revela tanto a necessidade humana quanto a paciência do Senhor (Ex 17:1-7). Ezequiel contempla um rio que sai do templo e leva vida por onde passa (Ez 47:1-12). A água pode ser força destruidora, mas também sinal de purificação, fertilidade e salvação. A Escritura prepara assim uma compreensão rica do sinal batismal." },
      { heading: "Novo Testamento", body: "Jesus oferece à samaritana uma água que se torna fonte interior para a vida eterna (Jo 4:5-26). Na festa, convida os sedentos a vir a Ele e beber, relacionando a água viva ao Espírito (Jo 7:37-39). Paulo ensina que, pelo Batismo, somos sepultados com Cristo para caminhar em vida nova (Rm 6:3-11). A água batismal, unida à Palavra e à invocação trinitária, não é apenas símbolo de uma decisão humana: é sinal sacramental eficaz da graça de Cristo." },
      { heading: "Unidade da história da salvação", body: "A criação, o Êxodo, os rios proféticos e o encontro de Jesus com os sedentos convergem para o dom da vida nova. O Batismo participa da Páscoa: morrer para o pecado e ressurgir com Cristo. A Igreja preserva a unidade entre o sinal visível da água, a Palavra e a ação do Espírito Santo. A água remete à iniciativa de Deus, que purifica e faz nascer de novo." },
      { heading: "Na vida da Igreja e da comunidade", body: "O Batismo é a porta da vida cristã e incorpora o fiel à Igreja. A memória do Batismo acompanha a oração, a liturgia e a caminhada de conversão. A comunidade não substitui o sacramento nem o transforma em rito social: acolhe os batizados e ajuda-os a viver a identidade de filhos de Deus, em comunhão com Cristo e com os irmãos." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 17:1-7, Jo 4:5-26 e Rm 6:3-11. A sede física torna-se imagem da sede mais profunda. Que fonte você procura para sustentar a vida? O que significa caminhar na novidade recebida no Batismo?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — Batismo e vida nova"
  },
  {
    id: "reino", title: "Reino", category: "Tema bíblico", duration: "15–18 min",
    reference: "2Sm 7:8-16 · Dn 7:13-14 · Is 52:7-10 · Mc 1:14-15 · Mt 13:1-52",
    summary: "O Reino é a soberania salvadora de Deus, anunciada pelos profetas e inaugurada por Jesus, que chama à conversão e à esperança.",
    keywords: ["reino", "reinos", "reinado", "reinar", "rei", "reis", "realeza"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel reconhece que o Senhor é o verdadeiro Rei. A promessa feita a Davi abre a expectativa de uma realeza sustentada por Deus (2Sm 7:8-16). Os profetas anunciam a boa notícia de que Deus reina e vem consolar seu povo (Is 52:7-10). Daniel contempla uma figura semelhante a um filho de homem que recebe domínio universal e eterno (Dn 7:13-14). A esperança do Reino não é apenas mudança de governo: é a expectativa de que Deus julgue com justiça, vença o mal e restaure a criação." },
      { heading: "Novo Testamento", body: "Jesus começa a missão anunciando que o Reino de Deus está próximo e chamando à conversão e à fé (Mc 1:14-15). As parábolas revelam uma presença que cresce discretamente, como semente e fermento, e exige acolhida (Mt 13:1-52). O Reino já está atuando na pessoa e nas obras de Jesus, mas sua consumação ainda é esperada. A oração cristã pede que venha o Reino e que a vontade do Pai seja feita." },
      { heading: "Unidade da história da salvação", body: "A esperança profética do reinado justo de Deus encontra em Cristo seu início decisivo. A Igreja não se identifica plenamente com o Reino, mas é seu sinal e instrumento enquanto anuncia o Evangelho, celebra os sacramentos e serve à justiça e à paz. A tensão entre o 'já' e o 'ainda não' impede tanto o triunfalismo quanto o desânimo: a vitória de Cristo é real, e a história continua aguardando sua plenitude." },
      { heading: "Na vida da Igreja e da comunidade", body: "Viver o Reino é deixar que Cristo transforme os critérios de poder, riqueza e prestígio. A comunidade torna-se sinal quando acolhe os pequenos, serve sem dominar e anuncia a misericórdia. A liturgia antecipa a alegria do banquete definitivo e envia os fiéis para testemunhar o Evangelho. O Reino não é construído por propaganda humana: é recebido, testemunhado e servido." },
      { heading: "Para meditar e proclamar", body: "Leia Mc 1:14-15 e Mt 13:31-33. Como o Reino pode estar presente de forma pequena e, ainda assim, transformar tudo? Que conversão concreta o anúncio de Jesus pede?" }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — o Reino de Deus"
  },
  {
    id: "esperanca", title: "Esperança", category: "Tema bíblico", duration: "14–18 min",
    reference: "Is 40:1-11 · Sl 130:1-8 · Lm 3:19-26 · Rm 5:1-5 · 1Pd 1:3-9",
    summary: "A esperança cristã não é ilusão: nasce da fidelidade de Deus, sustenta no sofrimento e se apoia na ressurreição de Jesus.",
    keywords: ["esperança", "esperanças", "esperar", "espera", "esperai", "aguardar", "aguarda", "aguardamos"],
    sections: [
      { heading: "Antigo Testamento", body: "A esperança de Israel amadurece em meio a derrotas, exílio e espera. Isaías anuncia consolo e proclama que o Senhor vem como pastor para reunir e cuidar do seu povo (Is 40:1-11). O Salmo 130 espera o Senhor mais do que a sentinela pela aurora. Lamentações reconhece a dor sem disfarçá-la e encontra fundamento para esperar na misericórdia que se renova (Lm 3:19-26). A esperança bíblica não nega o sofrimento; recorda que Deus permanece fiel e pode abrir um futuro." },
      { heading: "Novo Testamento", body: "Paulo ensina que a esperança nasce da reconciliação com Deus e não decepciona, porque o amor de Deus foi derramado em nossos corações pelo Espírito Santo (Rm 5:1-5). Pedro bendiz o Pai que nos regenerou para uma esperança viva pela ressurreição de Jesus Cristo (1Pd 1:3-9). A esperança cristã tem um fundamento histórico: Cristo morreu e ressuscitou. Por isso, não é fuga da realidade, mas força para atravessar provações com os olhos voltados para a promessa." },
      { heading: "Unidade da história da salvação", body: "A esperança prometida aos exilados e cantada nos salmos alcança sua plenitude na Páscoa. A ressurreição inaugura a nova criação, embora ainda aguardemos a redenção plena. A fé cristã espera a vida eterna e a ressurreição dos mortos, não uma existência sem corpo ou sem história. A esperança também purifica o desejo: orienta a pessoa para Deus e relativiza as falsas seguranças." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade cristã é chamada a sustentar quem sofre, visitar os enfermos, acolher os que perderam a coragem e proclamar a vitória de Cristo. A esperança não é uma frase para silenciar a dor de alguém. É a presença fiel de Deus que permite chorar e, ao mesmo tempo, não desesperar. A liturgia alimenta essa esperança ao anunciar a morte do Senhor e proclamar sua vinda." },
      { heading: "Para meditar e proclamar", body: "Leia Sl 130:1-8 e Rm 5:1-5. Como a esperança permanece quando os sentimentos parecem contradizê-la? Contemple a promessa de Deus sem transformar a fé em exigência de resultados imediatos." }
    ],
    source: CATECHISM, sourceLabel: "Catecismo da Igreja Católica — esperança cristã"
  },
  {
    id: "caminho", title: "Caminho", category: "Tema bíblico", duration: "14–18 min",
    reference: "Gn 12:1-9 · Ex 13:17-22 · Sl 119:105 · Is 40:3-5 · Jo 14:1-6 · Lc 24:13-35",
    summary: "Na Bíblia, o caminho é imagem de vocação, êxodo, seguimento e conversão: Deus chama e acompanha seu povo.",
    keywords: ["caminho", "caminhos", "via", "itinerário", "itinerarios"],
    sections: [
      { heading: "Antigo Testamento", body: "A história da salvação começa muitas vezes com um chamado para partir. Abraão deixa sua terra apoiado na promessa (Gn 12:1-9). No Êxodo, Deus não apenas tira Israel do Egito: acompanha o povo pelo caminho, com a nuvem e o fogo, e o educa no deserto (Ex 13:17-22; Dt 8:2). O salmista chama a Palavra de lâmpada para os passos, e Isaías anuncia uma estrada preparada para a vinda do Senhor (Sl 119:105; Is 40:3-5). O caminho bíblico é uma relação: caminhar com Deus, escutar sua voz e aprender a confiar." },
      { heading: "Novo Testamento", body: "Jesus chama discípulos para segui-lo e apresenta a si mesmo como o Caminho, a Verdade e a Vida (Jo 14:1-6). Os discípulos de Emaús percorrem uma estrada de tristeza e incompreensão; Cristo aproxima-se, interpreta as Escrituras e se dá a conhecer na fração do pão (Lc 24:13-35). Nos Atos dos Apóstolos, a expressão 'o Caminho' aparece associada aos discípulos de Jesus (At 9:1-2). Seguir Cristo não é aderir a uma teoria, mas entrar numa vida nova, acompanhada pela Palavra, pelos sacramentos e pela Igreja." },
      { heading: "Unidade da história da salvação", body: "A partida de Abraão, o êxodo de Israel, a estrada do deserto e o seguimento dos discípulos pertencem a um mesmo dinamismo: Deus chama, precede, corrige, sustenta e conduz à vida. O caminho não é uma conquista individual nem uma fuga do mundo. É resposta à iniciativa divina e amadurecimento na liberdade. A meta é a comunhão com o Pai, por Cristo, no Espírito." },
      { heading: "Na vida da Igreja e da comunidade", body: "A fé cristã é recebida e amadurece dentro da Igreja. A comunidade acompanha o caminho de iniciação e conversão, sem substituir a pessoa nem ocupar o lugar da graça. No Caminho Neocatecumenal, o itinerário é apresentado como formação católica pós-batismal e se desenvolve em comunidades, em comunhão com os pastores da Igreja. A Palavra, a liturgia e a vida fraterna são dimensões inseparáveis desse acompanhamento. Para conhecer a natureza e as normas do itinerário, consulte o Estatuto aprovado pela Santa Sé." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 12:1-9, Sl 119:105 e Lc 24:13-35. Em que momento os discípulos de Emaús reconhecem Jesus? Como a Palavra e a fração do pão iluminam o caminho? Pergunte-se qual passo de confiança o Senhor está pedindo hoje." }
    ],
    source: WAY_HISTORY, sourceLabel: "História e identidade do Caminho Neocatecumenal"
  },
  {
    id: "historia", title: "História", category: "Tema bíblico", duration: "12–16 min",
    reference: "At 2:42-47 · At 4:32-35 · Estatuto do Caminho Neocatecumenal",
    summary: "As origens e o desenvolvimento do Caminho Neocatecumenal, compreendidos como itinerário de formação católica pós-batismal a serviço da Igreja.",
    keywords: ["neocatecumenal", "iniciadores", "palomeras"],
    sections: [
      { heading: "Antigo Testamento", body: "Antes de falar de uma experiência eclesial contemporânea, é preciso recordar a pedagogia bíblica de Deus: Ele chama um povo, caminha com ele e o educa por meio da Palavra, da celebração e da vida fraterna. O Êxodo mostra o nascimento de Israel como povo libertado; o Sinai o reúne em torno da Aliança (Ex 19:3-8). Os profetas chamam continuamente à conversão e à fidelidade. Essa memória bíblica ajuda a compreender por que a iniciação cristã não é apenas transmissão de informações, mas um caminho de fé vivido na Igreja." },
      { heading: "Novo Testamento", body: "Atos dos Apóstolos descreve a primeira comunidade perseverando no ensinamento dos Apóstolos, na comunhão, na fração do pão e nas orações (At 2:42-47). A vida cristã aparece como um itinerário: o anúncio de Cristo suscita a fé, o Batismo incorpora à Igreja e a comunidade acompanha o amadurecimento. O Concílio Vaticano II renovou a atenção à iniciação cristã e ao catecumenato, oferecendo um contexto eclesial importante para novas formas de evangelização e formação de adultos." },
      { heading: "Origens e desenvolvimento", body: "Segundo a história publicada pelo próprio Caminho, a experiência começou em 1964 nas barracas de Palomeras Altas, em Madrid, entre pessoas pobres e marginalizadas, a partir do trabalho de Kiko Argüello e Carmen Hernández. Em 1968 nasceu a primeira comunidade neocatecumenal na paróquia dos Mártires Canadianos, em Roma. Em 1974, Paulo VI reconheceu a experiência como fruto do Concílio Vaticano II; em 1990, João Paulo II escreveu a carta Ogniqualvolta. O Estatuto foi aprovado definitivamente em 2008. Esta síntese editorial não substitui a documentação oficial nem os Diretórios catequéticos." },
      { heading: "Natureza e vida eclesial", body: "O Caminho se apresenta como itinerário de formação católica pós-batismal, realizado em pequenas comunidades e acompanhado pelos pastores da Igreja. Sua síntese se articula em Palavra de Deus, Liturgia e Comunidade. Não constitui uma Igreja paralela nem uma espiritualidade independente da paróquia: deve viver em comunhão com o bispo, os presbíteros e a Igreja local. Para conhecer sua identidade com precisão, é importante consultar o Estatuto aprovado e os documentos oficiais, distinguindo-os de resumos e interpretações particulares." },
      { heading: "Para aprofundar", body: "Leia At 2:42-47 e At 4:32-35, e consulte a história institucional publicada no portal oficial do Caminho. Observe como a Palavra, a fração do pão e a comunhão aparecem juntas no testemunho apostólico. A história de uma realidade eclesial deve ser estudada com fontes primárias, datas verificáveis e atenção ao contexto." }
    ],
    source: WAY_HISTORY, sourceLabel: "História oficial do Caminho Neocatecumenal"
  },
  {
    id: "pecado", title: "Pecado", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 3:1-19 · Sl 51:1-19 · Is 1:2-20 · Mc 2:1-12 · Rm 5:12-21 · 1Jo 1:5-10",
    summary: "O pecado rompe a comunhão com Deus, fere a pessoa e a fraternidade; sua verdade só pode ser compreendida diante da misericórdia e da vitória de Cristo.",
    keywords: ["pecado", "pecados", "pecador", "pecadores", "pecadora", "pecadoras", "pecaminoso", "pecaminosa", "pecaminosos", "pecaminosas", "pecar", "pecou", "pecaram"],
    sections: [
      { heading: "Antigo Testamento", body: "Gênesis apresenta o pecado como desconfiança diante da Palavra de Deus: a criatura tenta decidir por si mesma o que é bem e mal, rompendo a relação de confiança com o Criador (Gn 3:1-19). A ruptura atinge também as relações humanas: Adão acusa, Caim mata Abel e a violência se espalha (Gn 4:1-16; Gn 6:5-13). Na história de Israel, o pecado aparece como idolatria, injustiça e infidelidade à Aliança. Os profetas não denunciam apenas atos isolados: mostram como a injustiça cultual e social desfigura a vida do povo (Is 1:2-20; Am 5:21-24). O Salmo 51 dá voz ao pecador que reconhece sua culpa e pede um coração novo." },
      { heading: "Novo Testamento", body: "Jesus não trata o pecado como uma abstração: encontra pessoas concretas, perdoa, cura e chama à vida nova. Ao perdoar o paralítico, manifesta a autoridade do Filho do Homem para perdoar pecados (Mc 2:1-12). A parábola do pai misericordioso revela o coração de Deus que acolhe o filho que retorna (Lc 15:11-32). Paulo explica que o pecado entrou no mundo e atingiu a humanidade, mas a graça de Cristo é superabundante (Rm 5:12-21). João ensina que reconhecer o pecado e confessá-lo é caminhar na luz, confiando que Deus perdoa e purifica (1Jo 1:5-10)." },
      { heading: "Unidade da história da salvação", body: "A Escritura não apresenta o ser humano como simplesmente mau, nem afirma que a natureza humana esteja totalmente destruída. A criação permanece boa, mas foi ferida pelo pecado original e pelos pecados pessoais. O Catecismo ensina que o pecado é uma palavra, um ato ou um desejo contrários à Lei eterna, e distingue pecado mortal e venial segundo condições precisas; não cabe ao leitor julgar a consciência ou o destino eterno de outra pessoa. A queda só se compreende plenamente à luz de Cristo, o novo Adão, cuja obediência vence a desobediência e cuja graça abre o caminho da reconciliação." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Palavra revela o pecado para conduzir à conversão, não para produzir desespero ou humilhação. A comunidade cristã é chamada a viver na verdade, sem encobrir o mal e sem transformar a fragilidade de um irmão em objeto de exposição. O pecado pessoal também fere a comunhão e pode alimentar estruturas de injustiça; por isso, a conversão envolve relações, escolhas e reparação possível. O sacramento da Reconciliação oferece o perdão de Cristo àqueles que, depois do Batismo, precisam voltar à comunhão com Deus e com a Igreja." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 3:1-19, Sl 51:1-19 e Rm 5:12-21. Observe como a desconfiança gera afastamento e como a graça de Cristo abre uma realidade nova. O anúncio cristão não termina na denúncia do pecado: proclama que o Senhor vem procurar o perdido e oferece a possibilidade real de conversão." }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1846–1876 — O pecado"
  },
  {
    id: "graca", title: "Graça", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 34:5-9 · Sl 103:1-18 · Jo 1:14-17 · Rm 3:21-26 · Rm 5:1-21 · Ef 2:1-10",
    summary: "A graça é o dom gratuito pelo qual Deus nos chama à sua vida; precede, acompanha e torna possível a resposta humana de fé e caridade.",
    keywords: ["graça", "graca", "gracioso", "graciosa", "gratuito", "gratuita", "gratuitamente"],
    sections: [
      { heading: "Antigo Testamento", body: "O Antigo Testamento anuncia a bondade de Deus como fidelidade que não depende do mérito humano. Quando Moisés pede para conhecer o Senhor, Deus proclama sua compaixão, clemência e paciência, sem tratar o pecado como algo indiferente (Ex 34:5-9). O Salmo 103 canta a misericórdia daquele que conhece nossa fragilidade e não nos retribui segundo nossas faltas. A eleição de Israel, a libertação do Egito, a Aliança e o perdão dos profetas mostram que a história começa pela iniciativa de Deus. A resposta do povo é necessária, mas nasce de um dom que o precede." },
      { heading: "Novo Testamento", body: "Em Jesus Cristo, a graça e a verdade chegam à plenitude (Jo 1:14-17). Paulo afirma que a justificação é dom recebido pela fé, não motivo de vanglória humana (Rm 3:21-26; Ef 2:1-10). A graça não é apenas uma ajuda exterior para cumprir regras: é participação na vida de Deus, derramada no coração pelo Espírito Santo e capaz de gerar caridade (Rm 5:1-5). O dom não elimina a liberdade; torna possível uma resposta livre e transformada. Por isso, Paulo pode dizer que trabalha, mas reconhece que a graça de Deus age nele (1Cor 15:10)." },
      { heading: "Unidade da história da salvação", body: "A graça está presente desde a criação e acompanha toda a história da Aliança; não começa apenas no Novo Testamento. Em Cristo, porém, ela é oferecida de modo definitivo e sacramental. A doutrina católica mantém juntas duas verdades: ninguém pode merecer a graça inicial, que é dom gratuito, e a pessoa, movida por essa graça, pode cooperar livremente com Deus. As boas obras não compram a salvação; são fruto da vida recebida e resposta de amor." },
      { heading: "Na vida da Igreja e da comunidade", body: "A iniciação cristã comunica a graça de Cristo pelo Batismo, pela Confirmação e pela Eucaristia. A vida comunitária deve testemunhar que a conversão não é autossuficiência moral: é deixar-se alcançar por um amor que precede e acompanha. A graça não torna a pessoa passiva; desperta a liberdade para perdoar, servir, trabalhar pela justiça e perseverar. Quando alguém cai, a Igreja anuncia a possibilidade de recomeçar por meio da misericórdia e dos sacramentos." },
      { heading: "Para meditar e proclamar", body: "Leia Ef 2:1-10 e Rm 5:1-5. Identifique o que Deus realiza antes de qualquer mérito e qual resposta nasce desse dom. Pergunte-se se a vida cristã está sendo vivida como tentativa de merecer amor ou como gratidão que se torna caridade." }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap3_1949-2051_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1996–2005 — A graça"
  },
  {
    id: "salvacao", title: "Salvação", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 14:10-31 · Is 52:7-10 · Lc 19:1-10 · Jo 3:16-21 · At 4:8-12 · Ef 2:1-10",
    summary: "A salvação é a iniciativa de Deus que, em Jesus Cristo, liberta do pecado e da morte e chama à comunhão com Ele.",
    keywords: ["salvação", "salvacao", "salvar", "salva", "salvou", "salvos", "salvas", "salvador", "salvadora", "salvadores", "salvadoras", "salvífico", "salvifica", "salvífica"],
    sections: [
      { heading: "Antigo Testamento", body: "A palavra salvação ganha forma na história concreta de Israel. Deus escuta o clamor dos escravizados, chama Moisés e conduz o povo para fora do Egito (Ex 3:7-10). Diante do mar, Israel descobre que não pode abrir sozinho o caminho: o Senhor age e o povo atravessa para a liberdade (Ex 14:10-31). Os profetas anunciam que Deus consolará seu povo e fará ver sua salvação diante das nações (Is 52:7-10). A salvação inclui libertação, perdão, restauração da Aliança e esperança, sem se reduzir a prosperidade ou ausência de sofrimento." },
      { heading: "Novo Testamento", body: "Jesus anuncia que veio procurar e salvar o que estava perdido (Lc 19:1-10). O Evangelho de João proclama o amor do Pai que envia o Filho para que o mundo seja salvo por Ele (Jo 3:16-21). Os Apóstolos anunciam que não há outro nome pelo qual a humanidade receba a salvação senão Jesus Cristo (At 4:8-12). Paulo explica que somos salvos pela graça, mediante a fé, para uma vida de boas obras preparadas por Deus (Ef 2:1-10). A salvação é pascal: passa pela morte e ressurreição do Senhor." },
      { heading: "Unidade da história da salvação", body: "A libertação do Êxodo, as promessas proféticas e a esperança de Israel encontram em Cristo seu cumprimento. A salvação não é apenas uma ideia religiosa, nem a conquista de um estado emocional: é reconciliação com Deus, libertação do pecado, participação na vida divina e esperança da ressurreição. A Igreja confessa que a graça é necessária e que Deus oferece a salvação a todos, respeitando a liberdade humana. Não cabe ao cristão decretar quem está salvo ou condenado; cabe anunciar Cristo e confiar cada pessoa à justiça e misericórdia de Deus." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Igreja recebeu de Cristo a missão de anunciar o Evangelho e celebrar os sacramentos pelos quais a salvação nos alcança. O Batismo incorpora à morte e ressurreição de Jesus; a Eucaristia alimenta a vida nova; a Reconciliação restaura quem caiu. Uma comunidade evangelizadora não se fecha em si mesma: acompanha os que procuram Deus, testemunha a misericórdia e serve os pequenos. A salvação recebida torna-se missão e caridade." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 14:10-31, Lc 19:1-10 e Ef 2:1-10. Compare a travessia do mar com a passagem de Zaqueu para uma vida reconciliada. O que Deus realiza e que resposta concreta nasce da salvação recebida?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap2_422-682_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 599–618 — A redenção de Cristo"
  },
  {
    id: "misericordia", title: "Misericórdia", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 34:5-9 · Sl 103:1-18 · Os 11:1-9 · Lc 15:1-32 · Jo 8:1-11 · Ef 2:4-10",
    summary: "A misericórdia é o amor fiel de Deus que se inclina sobre a miséria humana, chama à conversão e restaura a comunhão.",
    keywords: ["misericórdia", "misericordia", "misericordioso", "misericordiosa", "misericordiosos", "misericordiosas", "compaixão", "compaixoes", "compassivo", "compassiva", "piedade"],
    sections: [
      { heading: "Antigo Testamento", body: "Quando Deus revela seu nome a Moisés, apresenta-se como compassivo e misericordioso, lento para a ira e rico em fidelidade (Ex 34:5-9). O Salmo 103 descreve um Pai que conhece a fragilidade de seus filhos e afasta deles suas transgressões. O profeta Oseias usa a imagem de um pai que ensina a andar e carrega seu filho, mesmo diante da infidelidade de Israel (Os 11:1-9). A misericórdia não significa que Deus aprove o mal: Ele chama o povo a abandonar a injustiça e voltar à Aliança. Sua fidelidade torna possível o recomeço." },
      { heading: "Novo Testamento", body: "Jesus revela a misericórdia do Pai ao acolher pecadores e comer com eles (Lc 15:1-32). Na parábola do filho que retorna, o pai não nega a gravidade da ruptura, mas corre ao encontro do filho e restaura sua dignidade. Diante da mulher acusada, Jesus não aprova o pecado, mas impede a condenação violenta e a chama a não pecar mais (Jo 8:1-11). Paulo proclama que Deus, rico em misericórdia, nos deu vida com Cristo quando ainda estávamos mortos pelo pecado (Ef 2:4-10)." },
      { heading: "Unidade da história da salvação", body: "A misericórdia anunciada na Lei, nos salmos e nos profetas aparece de modo definitivo na pessoa de Jesus. A cruz não é sinal de um Pai cruel, mas da entrega livre do Filho e do amor trinitário que vai ao encontro do pecador. A misericórdia também não anula a justiça nem banaliza o mal: ela oferece perdão, cura e uma possibilidade verdadeira de conversão. A Igreja recebe essa misericórdia e é chamada a torná-la visível." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade cristã é lugar de acolhida, verdade, correção fraterna e perdão. Ser misericordioso não significa encobrir abusos, dispensar a justiça ou abandonar quem sofre; significa agir com caridade e proteger a dignidade de todos. O sacramento da Reconciliação comunica sacramentalmente a misericórdia de Deus. As obras de misericórdia corporais e espirituais tornam concreto o amor recebido." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 34:5-9, Sl 103 e Lc 15:11-32. Observe como a misericórdia de Deus é paciente, mas também chama à mudança. Qual é a diferença entre acolher alguém e fingir que o mal não existe?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1846–1848 — Misericórdia e pecado"
  },
  {
    id: "perdao", title: "Perdão", category: "Tema bíblico", duration: "16–20 min",
    reference: "Gn 45:1-15 · Sl 32:1-11 · Mt 6:9-15 · Mt 18:21-35 · Jo 20:19-23 · 1Jo 1:8-9",
    summary: "O perdão nasce da misericórdia de Deus, é oferecido em Cristo e chama o discípulo a abandonar a vingança e reconstruir a comunhão.",
    keywords: ["perdão", "perdao", "perdoar", "perdoa", "perdoou", "perdoado", "perdoada", "perdoados", "perdoadas", "perdoai", "perdoe", "perdoem", "remissão", "remissao"],
    sections: [
      { heading: "Antigo Testamento", body: "A história de José mostra um perdão que não apaga o mal cometido pelos irmãos, mas permite que a história seja relida à luz da providência de Deus (Gn 45:1-15; Gn 50:15-21). Os salmos celebram a felicidade de quem recebe o perdão e deixa de esconder a própria culpa (Sl 32:1-11; Sl 51:1-19). A Lei também proíbe a vingança e manda amar o próximo (Lv 19:17-18). O perdão bíblico não é amnésia nem negação da verdade: é renunciar à vingança e confiar a justiça a Deus." },
      { heading: "Novo Testamento", body: "Jesus ensina a pedir o perdão do Pai e a perdoar aqueles que nos ofendem (Mt 6:9-15). A parábola do servo que recebeu uma dívida imensa e não quis perdoar uma dívida pequena revela a incoerência de quem acolhe misericórdia e se recusa a oferecê-la (Mt 18:21-35). Ressuscitado, Jesus confia aos Apóstolos o ministério de reconciliação e perdão dos pecados (Jo 20:19-23). João ensina que confessar os pecados é caminhar na verdade e receber a purificação de Deus (1Jo 1:8-9)." },
      { heading: "Unidade da história da salvação", body: "O perdão de Deus percorre toda a Bíblia e encontra em Cristo sua fonte definitiva. A Igreja distingue o perdão sacramental, concedido por Deus pela absolvição ministerial, do perdão interpessoal que o cristão é chamado a oferecer. Perdoar não obriga a retomar uma relação insegura, não elimina a necessidade de proteção das vítimas nem substitui a justiça civil. É possível renunciar ao ódio e buscar ajuda para reconstruir limites seguros." },
      { heading: "Na vida da Igreja e da comunidade", body: "O sacramento da Penitência reconcilia com Deus e com a Igreja; por isso possui dimensão pessoal e eclesial. Na convivência comunitária, o perdão exige verdade, arrependimento, reparação quando possível e prudência. Quem foi ferido não deve ser pressionado a declarar que tudo está resolvido. A comunidade é chamada a evitar tanto a vingança quanto a impunidade, vivendo a justiça à luz da caridade." },
      { heading: "Para meditar e proclamar", body: "Leia Mt 6:9-15 e Mt 18:21-35. Peça a graça de reconhecer primeiro o perdão recebido de Deus. Pense em um passo possível de reconciliação que não exponha ninguém a novo dano e respeite a verdade do que aconteceu." }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1420-1532_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1420–1498 — Penitência e Reconciliação"
  },
  {
    id: "reconciliacao", title: "Reconciliação", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 33:1-11 · Is 53:1-12 · Mt 5:21-26 · Lc 15:11-32 · 2Cor 5:14-21 · Cl 1:19-23",
    summary: "Em Cristo, Deus reconcilia consigo a humanidade e confia à Igreja um ministério que restaura a comunhão ferida pelo pecado.",
    keywords: ["reconciliação", "reconciliacao", "reconciliar", "reconciliou", "reconciliado", "reconciliada", "reconciliados", "reconciliadas", "reconciliador", "reconciliadora"],
    sections: [
      { heading: "Antigo Testamento", body: "A reconciliação aparece nas relações familiares e na restauração da Aliança. Jacó e Esaú, depois de anos de afastamento, encontram-se e se abraçam, embora a história anterior não seja apagada (Gn 33:1-11). Os profetas anunciam que Deus quer restaurar o povo e purificar sua infidelidade. O Servo sofredor carrega as faltas de muitos e abre a esperança de paz (Is 53:1-12). A reconciliação bíblica envolve reconhecer a ruptura, acolher a iniciativa de Deus e buscar a restauração da justiça e da fraternidade." },
      { heading: "Novo Testamento", body: "Jesus chama a buscar a reconciliação com o irmão antes de apresentar a oferta no altar (Mt 5:21-26). A parábola do pai e dos dois filhos revela que a comunhão pode ser restaurada pela misericórdia, mas também que o irmão mais velho precisa abandonar o ressentimento (Lc 15:11-32). Paulo proclama que Deus nos reconciliou consigo por Cristo e confiou aos Apóstolos o ministério da reconciliação (2Cor 5:14-21). O hino de Colossenses anuncia que Deus quis reconciliar todas as coisas pelo sangue da cruz (Cl 1:19-23)." },
      { heading: "Unidade da história da salvação", body: "A reconciliação com Deus e a reconciliação fraterna não são realidades concorrentes. A primeira é dom de Cristo; a segunda é fruto e exigência desse dom. O sacramento da Reconciliação não é apenas uma conversa terapêutica ou uma declaração de que a pessoa se sente melhor: é ação sacramental da Igreja, pela qual Deus concede o perdão dos pecados. Já a reconciliação social pode exigir tempo, reparação, verdade e medidas de segurança." },
      { heading: "Na vida da Igreja e da comunidade", body: "Uma comunidade cristã não pode construir sua unidade sobre silêncios forçados ou aparências. A comunhão exige escuta, responsabilidade, proteção dos vulneráveis, correção fraterna e disposição para reparar o mal. O sacramento da Reconciliação restaura a comunhão com Deus e com a Igreja; os frutos devem aparecer na vida concreta. A reconciliação é processo de graça, mas não deve ser usada para impedir que uma injustiça seja denunciada e tratada." },
      { heading: "Para meditar e proclamar", body: "Leia 2Cor 5:14-21 e Lc 15:11-32. Observe que a iniciativa da reconciliação vem de Deus e que o discípulo é chamado a tornar-se instrumento desse ministério. Pergunte-se que verdade, pedido de perdão ou reparação pode abrir um caminho de paz." }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1420-1532_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1422–1498 — O sacramento da Reconciliação"
  },
  {
    id: "criacao", title: "Criação", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 1:1-31 · Gn 2:4-25 · Sl 8:1-10 · Sl 104:1-35 · Jo 1:1-5 · Cl 1:15-20",
    summary: "O mundo é dom de Deus, criado por amor e sustentado pelo Verbo; a história da salvação começa na criação e caminha para a nova criação em Cristo.",
    keywords: ["criação", "criacao", "criar", "criou", "criador", "criadora", "criadores", "criatura", "criaturas", "criado", "criada", "criados", "criadas", "criação"],
    sections: [
      { heading: "Antigo Testamento", body: "A Bíblia começa confessando que Deus é o Criador do céu e da terra (Gn 1:1). O primeiro relato da criação afirma repetidamente que a obra de Deus é boa e apresenta o ser humano como imagem de Deus, chamado a cultivar e guardar a terra (Gn 1:26-31; Gn 2:15). O Salmo 8 contempla a dignidade humana dentro da criação, enquanto o Salmo 104 louva a sabedoria do Senhor presente em todas as criaturas. A criação não é divina nem fruto de uma luta entre deuses: é dom livre de um único Deus, que sustenta tudo o que existe." },
      { heading: "Novo Testamento", body: "O prólogo de João proclama que tudo foi feito por meio do Verbo e que a vida estava nele (Jo 1:1-5). Paulo confessa Cristo como imagem do Deus invisível e primogênito de toda a criação; tudo foi criado por Ele e para Ele (Cl 1:15-20). A encarnação confirma a bondade da realidade criada: o Filho assume a carne humana, entra na história e inaugura a reconciliação. A ressurreição não abandona o mundo material, mas anuncia sua transformação." },
      { heading: "Unidade da história da salvação", body: "A criação é o princípio da história da salvação, não um prólogo descartável. O pecado fere a harmonia, mas não torna a criação má. A promessa de redenção conduz à nova criação, cuja primícia é Cristo ressuscitado. A doutrina cristã distingue Criador e criatura e reconhece a autonomia legítima das realidades criadas, sem separá-las de sua dependência radical de Deus." },
      { heading: "Na vida da Igreja e da comunidade", body: "A fé na criação sustenta a gratidão, o respeito pela vida humana e o cuidado responsável com a casa comum. O domínio humano sobre a terra não é licença para exploração irresponsável; é missão de cultivar e guardar. A liturgia agradece os dons da criação e oferece a Deus o trabalho humano, enquanto a caridade protege os pobres que sofrem de modo desproporcional a degradação ambiental. A esperança da nova criação não autoriza desprezar o mundo presente." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 1:26-31, Sl 8 e Cl 1:15-20. Observe a dignidade do ser humano e a centralidade de Cristo em toda a criação. Que atitude de gratidão e cuidado pode nascer dessa fé?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2c1_198-421_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 279–301 — O Criador e a criação"
  },
  {
    id: "batismo", title: "Batismo", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 7:1-24 · Ex 14:10-31 · Ez 36:24-28 · Mt 3:13-17 · Jo 3:1-8 · Rm 6:1-11 · At 2:37-41",
    summary: "No Batismo, somos mergulhados sacramentalmente na morte e ressurreição de Cristo, renascemos da água e do Espírito e somos incorporados à Igreja.",
    keywords: ["batismo", "baptismo", "batizar", "baptizar", "batiza", "baptiza", "batizado", "baptizado", "batizada", "baptizada", "batizados", "baptizados", "batizadas", "baptizadas", "batismal", "baptismal", "batizando", "catecúmeno", "catecumeno", "catecúmenos", "catecumenos"],
    sections: [
      { heading: "Antigo Testamento", body: "A Igreja lê a água do dilúvio como figura de purificação e de um novo começo; a travessia do Mar Vermelho é memória de libertação e nascimento de Israel como povo (Gn 7:1-24; Ex 14:10-31). Os profetas prometem que Deus purificará seu povo, dará um coração novo e colocará nele seu Espírito (Ez 36:24-28). Na Vigília Pascal, essas passagens são proclamadas como sinais que prepararam o mistério batismal. Elas não são ainda o sacramento cristão, mas revelam a pedagogia de Deus que salva e faz nascer para uma vida nova." },
      { heading: "Novo Testamento", body: "Jesus entra nas águas do Jordão e manifesta sua solidariedade com os pecadores, enquanto o Pai o proclama Filho amado e o Espírito desce sobre Ele (Mt 3:13-17). A Nicodemos, Jesus anuncia o nascimento da água e do Espírito (Jo 3:1-8). Paulo ensina que, pelo Batismo, somos sepultados com Cristo para caminhar em vida nova (Rm 6:1-11). Em Pentecostes, Pedro chama os ouvintes à conversão e ao Batismo em nome de Jesus Cristo, com a promessa do dom do Espírito Santo (At 2:37-41)." },
      { heading: "Unidade da história da salvação", body: "O Batismo cumpre a pedagogia bíblica da água e da passagem. Não é apenas símbolo de uma decisão pessoal: é sacramento instituído por Cristo, pelo qual somos libertos do pecado, regenerados como filhos de Deus, incorporados a Cristo e à Igreja. A Igreja administra um único Batismo; seu caráter sacramental é indelével. A fé recebida no Batismo é chamada a crescer durante toda a vida, sustentada pela Palavra, pela Confirmação e pela Eucaristia." },
      { heading: "Na vida da Igreja e da comunidade", body: "O Batismo não é uma experiência privada. Incorpora o fiel ao povo de Deus e o torna participante da missão da Igreja. A comunidade tem responsabilidade em acompanhar a maturação da fé dos batizados, especialmente daqueles que receberam o sacramento ainda crianças. Um itinerário catecumenal pós-batismal pode ajudar a redescobrir a riqueza desse dom, mas não repete o Batismo nem substitui a iniciação sacramental já recebida." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 14:10-31, Ez 36:24-28 e Rm 6:1-11. Compare a passagem da escravidão à liberdade com o mergulho na morte e ressurreição de Cristo. O que significa viver hoje como alguém que recebeu uma vida nova?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p2s2cap1_1210-1419_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1213–1284 — O sacramento do Batismo"
  },
  {
    id: "igreja", title: "Igreja", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 19:3-8 · Mt 16:13-20 · At 2:42-47 · 1Cor 12:12-27 · Ef 2:19-22 · 1Pd 2:4-10",
    summary: "A Igreja é o povo que Deus reúne, Corpo de Cristo e templo do Espírito; nasce do mistério pascal e vive em comunhão apostólica.",
    keywords: ["igreja", "igrejas", "eclesial", "eclesiais", "eclesiástico", "eclesiástica", "eclesiásticos", "eclesiásticas", "católica", "catolico", "católicos", "catolicos"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel é convocado por Deus para ser seu povo e viver a Aliança (Ex 19:3-8). A assembleia se reúne para escutar a Lei, celebrar a memória da libertação e responder ao Senhor. Os profetas anunciam que Deus reunirá os dispersos e fará de seu povo uma luz para as nações. Essa convocação prepara a reunião universal que Cristo realizará, sem apagar a história e a identidade de Israel." },
      { heading: "Novo Testamento", body: "Jesus anuncia que edificará sua Igreja sobre a confissão apostólica de Pedro (Mt 16:13-20). Depois de Pentecostes, a comunidade persevera no ensinamento dos Apóstolos, na comunhão, na fração do pão e nas orações (At 2:42-47). Paulo apresenta a Igreja como Corpo de Cristo, no qual os membros são diferentes e dependem uns dos outros (1Cor 12:12-27). Pedro a descreve como povo adquirido por Deus para anunciar suas maravilhas (1Pd 2:4-10)." },
      { heading: "Unidade da história da salvação", body: "A Igreja está no desígnio eterno de Deus, preparada na história de Israel, fundada por Cristo e manifestada pelo Espírito Santo. Ela é simultaneamente povo de Deus, Corpo de Cristo e templo do Espírito. Sua missão é universal, mas sua unidade não elimina a diversidade legítima de povos, ritos, carismas e vocações. A Igreja é santa pelo dom de Deus e necessita continuamente de purificação em seus membros." },
      { heading: "Na vida da Igreja e da comunidade", body: "Nenhuma comunidade particular é a Igreja inteira, e nenhuma realidade eclesial pode colocar-se acima da comunhão com o bispo e o sucessor de Pedro. O Caminho Neocatecumenal se apresenta oficialmente como itinerário de formação católica pós-batismal a serviço dos bispos e dos párocos, vivido nas paróquias e em pequenas comunidades. A Palavra, a liturgia e a comunhão fraterna são dimensões inseparáveis. Toda comunidade deve produzir frutos de unidade, caridade, missão e obediência eclesial." },
      { heading: "Para meditar e proclamar", body: "Leia At 2:42-47, 1Cor 12:12-27 e 1Pd 2:4-10. Observe que a Igreja não nasce de afinidades humanas, mas da convocação de Deus e da Páscoa de Cristo. Como os dons pessoais podem servir à unidade e não à divisão?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 748–810 — O mistério da Igreja"
  },
  {
    id: "morte", title: "Morte", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 3:17-24 · Sb 1:13-15 · 2Mc 7:1-42 · Jo 11:17-44 · Rm 6:3-11 · 1Cor 15:20-28",
    summary: "A morte é inimiga e limite da condição humana, mas, pela Páscoa de Cristo, tornou-se passagem para a esperança da ressurreição.",
    keywords: ["morte", "mortes", "morrer", "morre", "morreu", "morreram", "morrido", "mortos", "morto", "morta", "mortas", "mortal", "mortais", "falecimento", "falecidos", "falecida", "falecido", "sepulcro", "sepultura", "sepultado", "sepultada"],
    sections: [
      { heading: "Antigo Testamento", body: "A morte aparece em Gênesis ligada à ruptura provocada pelo pecado, mas a Escritura não apresenta Deus como autor do mal: Ele criou tudo para a vida (Gn 3:17-24; Sb 1:13-15). Durante muito tempo, Israel expressa a esperança em imagens de memória, fidelidade e comunhão com Deus. A resistência dos mártires macabeus manifesta uma esperança mais explícita de que o Criador pode devolver a vida aos seus servos (2Mc 7:1-42). A fé de Israel vai amadurecendo até confessar que a morte não pode frustrar a fidelidade de Deus." },
      { heading: "Novo Testamento", body: "Diante do túmulo de Lázaro, Jesus chora e se apresenta como a ressurreição e a vida (Jo 11:17-44). Sua própria morte não é derrota sem sentido: é entrega livre por amor. Pelo Batismo, o cristão participa sacramentalmente de sua morte e ressurreição (Rm 6:3-11). Paulo anuncia que Cristo ressuscitou como primícias dos que morreram e que a morte será o último inimigo a ser vencido (1Cor 15:20-28)." },
      { heading: "Unidade da história da salvação", body: "A esperança cristã não nega a realidade da morte nem a dor da separação. A alma espiritual subsiste depois da morte, enquanto o corpo se desfaz; a fé espera, porém, a ressurreição da pessoa inteira. A morte foi transformada pela vitória pascal de Cristo, mas continua sendo um inimigo que será definitivamente vencido na consumação. A Igreja reza pelos defuntos e confia cada pessoa à misericórdia de Deus." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade acompanha os que choram, visita os enfermos e celebra as exéquias como profissão de esperança, sem minimizar a dor. A fé na vida eterna não autoriza frases fáceis nem julgamento sobre a salvação de alguém. O sofrimento dos enlutados pede presença, escuta, oração e ajuda concreta. A Eucaristia anuncia a morte do Senhor e proclama sua ressurreição, alimentando a esperança até que Ele venha." },
      { heading: "Para meditar e proclamar", body: "Leia Jo 11:17-44 e 1Cor 15:20-28. Jesus chora diante da morte e, ao mesmo tempo, chama à esperança. Como a promessa da ressurreição pode sustentar quem sofre sem desvalorizar suas lágrimas?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 988–1019 — A ressurreição dos mortos"
  },
  {
    id: "vida", title: "Vida", category: "Tema bíblico", duration: "16–20 min",
    reference: "Dt 30:15-20 · Sl 36:5-10 · Jo 10:7-18 · Jo 14:1-6 · Rm 8:1-17 · 1Jo 5:11-13",
    summary: "Deus é a fonte da vida; em Cristo, a vida humana recebe uma promessa que atravessa o pecado, o sofrimento e a morte.",
    keywords: ["vida", "vidas", "vivo", "viva", "vivos", "vivas", "viver", "vivem", "viveu", "vivendo", "viverei", "vivermos", "vivais", "vivam", "vivifica", "vivificar", "vivificado", "vivificada"],
    sections: [
      { heading: "Antigo Testamento", body: "A Bíblia apresenta Deus como fonte da vida e chama Israel a escolher a vida, amando o Senhor e guardando sua Palavra (Dt 30:15-20). O Salmo 36 canta que em Deus está a fonte da vida. A vida humana é dom, vocação e responsabilidade, não propriedade absoluta. A Lei protege a vida do inocente, o profeta denuncia a violência e os salmos pedem que Deus sustente os que nele confiam." },
      { heading: "Novo Testamento", body: "Jesus afirma que veio para que as ovelhas tenham vida em abundância e se apresenta como o bom Pastor que entrega a vida por elas (Jo 10:7-18). Ele é o Caminho, a Verdade e a Vida, e promete preparar lugar junto ao Pai (Jo 14:1-6). Paulo ensina que o Espírito dá vida e nos torna filhos adotivos, capazes de clamar Abbá (Rm 8:1-17). João testemunha que Deus nos deu a vida eterna e que essa vida está em seu Filho (1Jo 5:11-13)." },
      { heading: "Unidade da história da salvação", body: "A vida criada por Deus encontra sua plenitude na comunhão com Ele. A vida eterna não é apenas duração sem fim, mas participação na vida divina, iniciada já agora pela graça e consumada na visão de Deus. O cristianismo não despreza a vida corporal: espera a ressurreição da carne e reconhece a dignidade de cada pessoa desde o início até o fim de sua existência. Em Cristo, vida e morte são iluminadas pela Páscoa." },
      { heading: "Na vida da Igreja e da comunidade", body: "A Igreja proclama o Evangelho da vida e protege a dignidade humana, especialmente quando a vida é frágil, pobre, doente ou ameaçada. A comunidade testemunha a vida nova por meio da caridade, do cuidado mútuo e da defesa dos vulneráveis. A esperança cristã não se limita ao futuro: transforma o modo de viver hoje, fazendo o discípulo escolher a justiça, a paz e o serviço." },
      { heading: "Para meditar e proclamar", body: "Leia Dt 30:15-20, Jo 10:7-18 e Rm 8:1-17. Observe como a vida é dom, escolha e participação na relação com Deus. Que escolhas concretas favorecem a vida em sua família, comunidade e sociedade?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1020–1065 — A vida eterna"
  },
  {
    id: "promessa", title: "Promessa", category: "Tema bíblico", duration: "16–20 min",
    reference: "Gn 12:1-9 · Gn 15:1-6 · 2Sm 7:8-16 · Is 55:1-11 · Lc 1:26-38 · Gl 3:6-29",
    summary: "Deus faz promessas e permanece fiel; a esperança bíblica caminha da palavra dada aos patriarcas ao cumprimento em Cristo.",
    keywords: ["promessa", "promessas", "prometer", "promete", "prometeu", "prometido", "prometida", "prometidos", "prometidas", "prometendo"],
    sections: [
      { heading: "Antigo Testamento", body: "A promessa é uma forma decisiva da iniciativa de Deus. Abraão é chamado a partir, recebe a promessa de uma descendência e se torna bênção para todos os povos (Gn 12:1-9; Gn 15:1-6). A promessa feita a Davi abre a esperança de uma realeza sustentada pelo Senhor (2Sm 7:8-16). Os profetas anunciam que a Palavra de Deus não volta vazia e que o Senhor oferece uma Aliança eterna (Is 55:1-11). O povo aprende que a fidelidade divina permanece mesmo quando a resposta humana é frágil." },
      { heading: "Novo Testamento", body: "A anunciação a Maria apresenta o cumprimento da promessa: o Filho que nascerá será grande e seu Reino não terá fim (Lc 1:26-38). Paulo contempla as promessas feitas a Abraão e explica que encontram em Cristo sua realização, abrindo aos gentios a participação na bênção (Gl 3:6-29). Jesus é o sim definitivo de Deus às suas promessas (2Cor 1:18-22). A ressurreição confirma que a fidelidade de Deus é mais forte que a morte." },
      { heading: "Unidade da história da salvação", body: "A Bíblia não é uma coleção de promessas desconectadas, mas uma história na qual Deus conduz gradualmente seu povo. Algumas promessas têm cumprimento histórico próximo; outras alimentam uma esperança que atravessa gerações. A leitura cristã reconhece em Cristo o centro dessa história, sem apagar o sentido original das palavras dadas a Israel. A promessa chama à confiança e à paciência, não à exigência de que Deus satisfaça nossos planos particulares." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade vive da memória das promessas de Deus proclamadas na Escritura e celebradas nos sacramentos. O Batismo sela a pertença a Cristo, e a Eucaristia antecipa o banquete do Reino. A esperança não é uma garantia de sucesso material ou de ausência de sofrimento. Ela sustenta a fidelidade, o serviço e a perseverança, mesmo quando o cumprimento parece demorado." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 15:1-6, Is 55:1-11 e 2Cor 1:18-22. Observe a distância entre a promessa e seu cumprimento e a fidelidade de Deus que sustenta a espera. Que promessa bíblica ajuda a interpretar sua história com esperança?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s1c2_50-141_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 54–64 — A pedagogia da Revelação"
  },
  {
    id: "deserto", title: "Deserto", category: "Tema bíblico", duration: "16–20 min",
    reference: "Ex 16:1-18 · Ex 17:1-7 · Dt 8:1-10 · Os 2:16-25 · Mt 4:1-11 · 1Cor 10:1-13",
    summary: "O deserto é lugar de provação e purificação, mas também de encontro: Deus educa seu povo a confiar na Palavra e a receber o pão de cada dia.",
    keywords: ["deserto", "desertos", "desértico", "desertico", "desértica", "desertica", "maná", "mana", "peregrino", "peregrinos", "peregrinação", "peregrinacao"],
    sections: [
      { heading: "Antigo Testamento", body: "Depois da libertação do Egito, Israel atravessa o deserto e aprende que a liberdade exige confiança. O povo recebe o maná e descobre que o alimento de cada dia é dom, não posse acumulada (Ex 16:1-18). A sede em Meriba revela a fragilidade da fé, mas Deus faz brotar água da rocha (Ex 17:1-7). Deuteronômio interpreta o caminho como pedagogia: Deus educa o coração e ensina que o ser humano vive de tudo o que sai da boca do Senhor (Dt 8:1-10). Oseias também apresenta o deserto como lugar de renovação da Aliança (Os 2:16-25)." },
      { heading: "Novo Testamento", body: "Jesus é conduzido pelo Espírito ao deserto e vence as tentações permanecendo fiel à Palavra do Pai (Mt 4:1-11). Sua resposta recorda a experiência de Israel, mas manifesta a obediência perfeita do Filho. Paulo relê os acontecimentos do Êxodo como advertência e ensinamento para a comunidade cristã: os dons recebidos exigem perseverança e fidelidade (1Cor 10:1-13). O deserto deixa de ser apenas cenário geográfico e se torna imagem de um caminho de fé em que se aprende a depender de Deus." },
      { heading: "Unidade da história da salvação", body: "O deserto não é idealizado como sofrimento desejável. É lugar real de fome, sede, cansaço, conflito e tentação, onde Deus acompanha seu povo. A pedagogia divina não significa que toda dor seja enviada por Deus como castigo ou prova individual. A leitura cristã contempla o deserto à luz de Jesus, que assume a condição humana e vence a tentação pela confiança filial." },
      { heading: "Na vida da Igreja e da comunidade", body: "Os tempos de aridez espiritual podem tornar-se ocasião de escuta e amadurecimento, mas nunca devem ser usados para justificar abandono, abuso ou sofrimento evitável. A comunidade sustenta os irmãos com a Palavra, a oração, a Eucaristia e ajuda concreta. A experiência do deserto ensina a pedir o pão cotidiano e a não transformar a fé em controle sobre Deus. O caminho é percorrido em comunhão, não em isolamento." },
      { heading: "Para meditar e proclamar", body: "Leia Dt 8:1-10 e Mt 4:1-11. Compare as tentações de Israel com as respostas de Jesus. Em que situações a confiança em Deus precisa ser distinguida da tentativa de obrigá-lo a agir segundo nossos desejos?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2c1_198-421_po.html",
    sourceLabel: "Catecismo da Igreja Católica — A pedagogia de Deus na história da salvação"
  },
  {
    id: "cordeiro", title: "Cordeiro", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 12:1-28 · Is 53:1-12 · Jo 1:29-36 · Jo 19:28-37 · 1Cor 5:7-8 · Ap 5:6-14",
    summary: "A imagem do cordeiro reúne a Páscoa de Israel, o Servo que se entrega e a confissão de Jesus como Cordeiro de Deus que tira o pecado do mundo.",
    keywords: ["cordeiro", "cordeiros", "cordeirinho", "cordeirinhos", "pascal", "imolado", "imolada", "imolados", "imoladas"],
    sections: [
      { heading: "Antigo Testamento", body: "Na noite da libertação do Egito, o cordeiro pascal é sacrificado e sua refeição marca a passagem da escravidão à liberdade (Ex 12:1-28). A memória da Páscoa torna-se o centro da identidade de Israel: cada geração deve recordar que foi libertada pelo Senhor. Isaías apresenta o Servo do Senhor como aquele que, levado ao matadouro, não abre a boca e carrega as faltas de muitos (Is 53:1-12). O cordeiro, portanto, está ligado à libertação, à entrega e à esperança de reconciliação." },
      { heading: "Novo Testamento", body: "João Batista aponta Jesus e declara: Eis o Cordeiro de Deus que tira o pecado do mundo (Jo 1:29-36). A Paixão de Jesus é narrada no horizonte da Páscoa; João associa a morte de Cristo à figura do cordeiro cujos ossos não são quebrados (Jo 19:28-37). Paulo afirma que Cristo, nossa Páscoa, foi imolado e chama a comunidade a viver como fermento novo (1Cor 5:7-8). O Apocalipse contempla o Cordeiro imolado e glorioso, digno de receber louvor e adoração (Ap 5:6-14)." },
      { heading: "Unidade da história da salvação", body: "A Páscoa do Êxodo não é simplesmente substituída ou esquecida: torna-se chave para compreender a entrega de Jesus. O Cordeiro é ao mesmo tempo vítima entregue e Senhor vitorioso. A morte de Cristo é sacrifício único e definitivo, e sua ressurreição manifesta a vitória sobre o pecado e a morte. A Igreja contempla esse mistério na Escritura e o celebra sacramentalmente na Eucaristia." },
      { heading: "Na vida da Igreja e da comunidade", body: "Na liturgia, a Igreja aclama Cristo como Cordeiro de Deus e pede a paz. A imagem não autoriza passividade diante da violência: o Cordeiro revela o amor que se entrega sem reproduzir o mal. A comunidade é chamada a abandonar a lógica da vingança e a tornar-se sinal de reconciliação, sem deixar de defender quem está vulnerável. A fração do pão recorda que a comunhão com o Cordeiro deve formar um só corpo." },
      { heading: "Para meditar e proclamar", body: "Leia Ex 12:1-28 e Jo 1:29-36; depois contemple Ap 5:6-14. Como a libertação do Egito ilumina a entrega de Jesus? O que significa reconhecer como Senhor aquele que vence entregando a própria vida?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap2_422-682_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 595–618 — A morte redentora de Cristo"
  },
  {
    id: "sacrificio", title: "Sacrifício", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 22:1-19 · Lv 16:1-34 · Is 53:1-12 · Mc 10:45 · Hb 9:11-28 · Hb 10:1-18",
    summary: "Os sacrifícios de Israel educam o povo para a aliança, a expiação e a ação de graças; todos encontram sua plenitude na entrega única de Cristo.",
    keywords: ["sacrifício", "sacrificio", "sacrifícios", "sacrificios", "sacrificar", "sacrificou", "sacrificado", "sacrificada", "oferenda", "holocausto", "holocaustos"],
    sections: [
      { heading: "Antigo Testamento", body: "Os sacrifícios bíblicos possuem significados diversos: louvor, ação de graças, comunhão, expiação e consagração. A narrativa de Abraão e Isaac manifesta a confiança do patriarca e a providência de Deus, que não deseja o sacrifício humano (Gn 22:1-19). O Levítico organiza os ritos de Israel e o Dia da Expiação expressa a necessidade de purificação do povo (Lv 16:1-34). Os profetas, porém, denunciam o culto separado da justiça e da fidelidade (Is 1:10-17; Os 6:6). O sacrifício verdadeiro deve expressar uma vida voltada para Deus." },
      { heading: "Novo Testamento", body: "Jesus interpreta sua missão como serviço e entrega da vida em resgate por muitos (Mc 10:45). O Servo sofredor anuncia uma entrega em favor de outros (Is 53:1-12). A Carta aos Hebreus ensina que Cristo entrou uma vez por todas no santuário, oferecendo-se a si mesmo e realizando uma redenção definitiva (Hb 9:11-28; Hb 10:1-18). Seu sacrifício não é repetido: torna-se presente sacramentalmente na Eucaristia, memorial da Páscoa." },
      { heading: "Unidade da história da salvação", body: "A Bíblia não ensina que Deus tenha prazer na violência ou no sofrimento por si mesmos. O sacrifício de Cristo é sua entrega livre e amorosa, em obediência ao Pai e por nossa salvação. Os sacrifícios antigos prepararam a compreensão da oferta, mas não substituem o acontecimento pascal. A Igreja distingue a celebração sacramental do sacrifício único de Cristo de qualquer ideia de repetição física da cruz." },
      { heading: "Na vida da Igreja e da comunidade", body: "A participação na Eucaristia chama a oferecer a própria vida como sacrifício espiritual, isto é, como louvor, serviço, justiça e caridade (Rm 12:1). Não se deve chamar de sacrifício cristão a aceitação passiva de violência, abuso ou exploração. A entrega do discípulo é livre e ordenada ao amor; exige proteger a dignidade própria e alheia. A comunidade aprende de Cristo a servir, não a dominar." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 22:1-19, Mc 10:45 e Hb 10:1-18. Observe a diferença entre os sinais que preparavam a oferta e a entrega definitiva de Cristo. Que forma de serviço e ação de graças pode expressar a participação na Páscoa?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap2_422-682_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 606–618 — A oferta livre de Cristo"
  },
  {
    id: "justica", title: "Justiça", category: "Tema bíblico", duration: "18–22 min",
    reference: "Gn 18:16-33 · Dt 16:18-20 · Sl 72:1-19 · Is 1:16-20 · Mt 5:1-12 · Rm 3:21-26",
    summary: "A justiça bíblica é fidelidade à vontade de Deus e retidão nas relações; em Cristo, é dom da graça que produz frutos de caridade e defesa dos vulneráveis.",
    keywords: ["justiça", "justica", "justo", "justa", "justos", "justas", "injustiça", "injustica", "injusto", "injusta", "injustos", "injustas", "justificar", "justificação", "justificacao", "justificado", "justificada"],
    sections: [
      { heading: "Antigo Testamento", body: "A justiça é atributo de Deus e critério para a vida do povo. Abraão intercede por Sodoma e pergunta se o Juiz de toda a terra não fará justiça (Gn 18:16-33). A Lei exige julgamentos imparciais, sem favorecer ricos ou poderosos (Dt 16:18-20). Os salmos pedem ao rei que defenda os pobres e faça justiça aos oprimidos (Sl 72:1-19). Os profetas denunciam o culto que convive com a exploração e chamam a aprender a fazer o bem, procurar o direito e defender o órfão e a viúva (Is 1:16-20)." },
      { heading: "Novo Testamento", body: "Jesus proclama bem-aventurados os que têm fome e sede de justiça e os perseguidos por causa dela (Mt 5:1-12). Seu ministério revela a justiça de Deus como fidelidade salvadora que levanta os pequenos e chama todos à conversão. Paulo explica que a justiça de Deus se manifesta em Cristo e é acolhida pela fé, não comprada por mérito humano (Rm 3:21-26). A justificação transforma a pessoa e inaugura uma vida que deve produzir obras de caridade." },
      { heading: "Unidade da história da salvação", body: "A justiça bíblica não se reduz à punição nem se opõe à misericórdia. Deus é justo porque permanece fiel, condena o mal e restaura o que foi ferido. Em Cristo, o dom da justificação reconcilia o pecador e o torna capaz de viver na justiça. A fé cristã não separa a relação com Deus da responsabilidade pelas relações sociais: o amor ao próximo inclui verdade, equidade e defesa dos vulneráveis." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade cristã deve tratar os membros com dignidade, evitar favoritismo e criar condições de participação e proteção. A justiça exige reconhecer o dano, escutar quem sofreu, corrigir práticas e reparar o possível. A caridade não substitui a justiça, mas a ultrapassa e aperfeiçoa. O testemunho eclesial perde credibilidade quando anuncia a misericórdia e tolera a exploração ou a impunidade." },
      { heading: "Para meditar e proclamar", body: "Leia Sl 72:1-19, Is 1:16-20 e Mt 5:1-12. Observe como a justiça se mede também pelo modo como os pobres e frágeis são tratados. Que atitude concreta pode tornar mais justas as relações ao seu redor?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap3_1949-2051_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1807 e 1991–1995 — Justiça e justificação"
  },
  {
    id: "caridade", title: "Caridade", category: "Tema bíblico", duration: "16–20 min",
    reference: "Dt 6:4-9 · Lv 19:9-18 · Mt 22:34-40 · Jo 13:1-17 · 1Cor 13:1-13 · 1Jo 4:7-21",
    summary: "A caridade é o amor de Deus derramado pelo Espírito, que nos faz amar o Senhor e o próximo com o mesmo amor recebido de Cristo.",
    keywords: ["caridade", "caritativo", "caritativa", "caritativos", "caritativas", "amor", "amar", "amou", "amado", "amada", "amados", "amadas", "amemos", "amando", "amará", "amarei"],
    sections: [
      { heading: "Antigo Testamento", body: "O Shemá convoca Israel a amar o Senhor com todo o coração, alma e força e a transmitir essa Palavra às gerações (Dt 6:4-9). O Levítico une o amor ao próximo ao respeito pelo pobre, pelo trabalhador e pelo estrangeiro (Lv 19:9-18). O amor bíblico não é apenas sentimento: é fidelidade, justiça, cuidado e obediência. A Aliança educa o povo a responder ao amor de Deus e a tratar o outro como alguém que pertence à mesma história de graça." },
      { heading: "Novo Testamento", body: "Jesus reúne o amor a Deus e ao próximo como os dois mandamentos dos quais dependem a Lei e os Profetas (Mt 22:34-40). Na última Ceia, lava os pés dos discípulos e lhes dá o exemplo do serviço humilde (Jo 13:1-17). Paulo ensina que sem a caridade os dons e obras perdem seu sentido e descreve um amor paciente, que não procura o próprio interesse (1Cor 13:1-13). João afirma que Deus é amor e que quem não ama o irmão não pode dizer que ama a Deus (1Jo 4:7-21)." },
      { heading: "Unidade da história da salvação", body: "A caridade cristã não é simples filantropia nem sentimento espontâneo. É virtude teologal: participação no amor de Deus, derramado em nossos corações pelo Espírito. Cristo é a medida e a fonte desse amor, pois nos amou primeiro e entregou a vida por nós. A caridade não substitui a fé e a esperança; dá forma a todas as virtudes e permanece para sempre." },
      { heading: "Na vida da Igreja e da comunidade", body: "A comunidade é edificada pela caridade quando os dons são colocados a serviço de todos, especialmente dos mais frágeis. O amor cristão não é cumplicidade com o erro nem permissividade: procura o bem verdadeiro do outro, une verdade e misericórdia e respeita a dignidade. A liturgia forma a caridade e envia ao serviço; a Eucaristia exige reconhecer o Corpo de Cristo também no irmão necessitado. A missão nasce de uma comunidade que vive o amor recebido." },
      { heading: "Para meditar e proclamar", body: "Leia Jo 13:1-17, 1Cor 13:1-13 e 1Jo 4:7-21. Compare o amor de Cristo com nossas maneiras de buscar reconhecimento. Que serviço concreto pode expressar hoje a caridade sem esperar recompensa?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 1822–1829 — A caridade"
  },
  {
    id: "missao", title: "Missão", category: "Tema bíblico", duration: "16–20 min",
    reference: "Gn 12:1-3 · Is 49:1-6 · Mt 28:16-20 · Lc 24:44-49 · At 1:6-11 · Rm 10:8-17",
    summary: "A missão nasce do envio do Filho e do Espírito: a Igreja anuncia o Evangelho a todos os povos e testemunha a esperança com palavras e obras.",
    keywords: ["missão", "missao", "missões", "missoes", "missionário", "missionaria", "missionário", "missionários", "missionarios", "missionária", "missionárias", "enviado", "enviada", "enviados", "enviadas", "envio", "enviou"],
    sections: [
      { heading: "Antigo Testamento", body: "A vocação de Abraão contém uma abertura universal: nele serão benditas todas as famílias da terra (Gn 12:1-3). Israel é chamado a ser sinal da fidelidade de Deus e, nos cânticos do Servo, a luz das nações (Is 49:1-6). A missão não nasce de superioridade religiosa, mas da eleição gratuita que se torna serviço. O povo recebe a Palavra para testemunhar a santidade e a justiça do Senhor diante de todos." },
      { heading: "Novo Testamento", body: "Ressuscitado, Jesus envia os discípulos a fazer discípulos de todas as nações, batizando e ensinando a guardar seus mandamentos (Mt 28:16-20). Em Lucas, promete o Espírito e envia testemunhas do arrependimento e do perdão a todos os povos (Lc 24:44-49; At 1:6-11). Paulo recorda que a fé nasce da escuta do anúncio, e por isso é necessário que alguém seja enviado para pregar (Rm 10:8-17). A missão é participação na obra de Cristo, não projeto de autopromoção." },
      { heading: "Unidade da história da salvação", body: "A bênção prometida a Abraão chega a todos os povos por meio de Cristo. A Igreja é missionária por natureza porque nasce do envio do Filho e do Espírito. O anúncio deve respeitar a liberdade, a dignidade e a consciência das pessoas; não pode confundir evangelização com coerção, propaganda ou interesse político. A missão proclama a verdade de Cristo e serve a pessoa inteira, com caridade e respeito." },
      { heading: "Na vida da Igreja e da comunidade", body: "Uma comunidade missionária não é apenas aquela que organiza viagens: é a que vive de modo que o Evangelho possa ser reconhecido no perdão, na fraternidade, na liturgia e no cuidado dos pobres. O Caminho Neocatecumenal apresenta entre seus frutos famílias em missão e outras formas de evangelização, sempre a serviço dos pastores da Igreja. A missão exige comunhão e discernimento eclesial; não cria uma Igreja paralela nem dispensa a vida paroquial." },
      { heading: "Para meditar e proclamar", body: "Leia Gn 12:1-3 e Mt 28:16-20. Observe como a bênção recebida se torna envio. A quem o Senhor pode estar enviando você por meio de uma palavra, um serviço, uma reconciliação ou um testemunho concreto?" }
    ],
    source: "https://www.vatican.va/content/francesco/pt/apost_exhortations/documents/papa-francesco_esortazione-ap_20131124_evangelii-gaudium.html",
    sourceLabel: "Evangelii Gaudium — anúncio do Evangelho e missão"
  },
  {
    id: "querigma", title: "Querigma", category: "Tema bíblico", duration: "18–22 min",
    reference: "At 2:14-41 · At 3:11-26 · At 10:34-43 · 1Cor 15:1-11 · Rm 10:8-17",
    summary: "O querigma é o primeiro anúncio de Jesus Cristo morto e ressuscitado; não é uma etapa que se abandona, mas o centro que ilumina toda a catequese.",
    keywords: ["querigma", "kerigma", "querigmático", "querigmatico", "querigmática", "querigmatica", "anúncio", "anuncio", "anunciar", "anunciou", "anunciado", "anunciada", "proclamação", "proclamacao", "proclamar", "proclama", "proclamou"],
    sections: [
      { heading: "Antigo Testamento", body: "O querigma cristão nasce dentro da história de Israel. A Lei e os Profetas anunciam a fidelidade de Deus, a libertação, a promessa do Messias e a esperança de restauração. Os salmos recordam os feitos do Senhor para que cada geração possa proclamar suas maravilhas. A esperança de Israel prepara o anúncio apostólico de que Deus cumpriu suas promessas em Jesus, sem que a Igreja deixe de reconhecer a raiz judaica de sua fé." },
      { heading: "Novo Testamento", body: "Em Pentecostes, Pedro anuncia que Jesus, crucificado, foi ressuscitado por Deus e constituído Senhor e Cristo; os ouvintes são chamados à conversão e ao Batismo (At 2:14-41). Em Corinto, Paulo transmite o que recebeu: Cristo morreu por nossos pecados, foi sepultado, ressuscitou ao terceiro dia e apareceu às testemunhas (1Cor 15:1-11). O querigma é acontecimento, anúncio e convite: Deus agiu em Jesus e chama cada pessoa a responder com fé." },
      { heading: "Unidade da história da salvação", body: "O querigma não é uma mensagem simplificada que deve ser substituída por conteúdos supostamente mais avançados. Ele é o núcleo que ilumina a Escritura, a doutrina, a liturgia e a moral cristã. O anúncio é trinitário: o Pai envia o Filho, que morre e ressuscita, e o Espírito torna presente essa obra na Igreja. A catequese aprofunda continuamente o primeiro anúncio, ajudando a Palavra a alcançar a existência concreta." },
      { heading: "Na vida da Igreja e da comunidade", body: "O Caminho Neocatecumenal define sua experiência, no portal oficial, como uma síntese teológico-catequética e um processo de iniciação cristã inspirado no catecumenato da Igreja primitiva. O anúncio de Cristo morto e ressuscitado está em seu centro, articulado à Palavra, à liturgia e à comunidade. A catequese deve ser recebida em seu contexto eclesial e presencial conforme a orientação dos responsáveis; uma síntese de estudo como esta não substitui as catequeses próprias nem reproduz seus conteúdos reservados." },
      { heading: "Para meditar e proclamar", body: "Leia At 2:14-41 e 1Cor 15:1-11. Identifique os elementos do anúncio apostólico: a ação de Deus, a morte e ressurreição de Jesus, o testemunho das Escrituras e o chamado à conversão. Como esse anúncio ilumina uma situação real de sua vida?" }
    ],
    source: "https://www.vatican.va/content/francesco/pt/apost_exhortations/documents/papa-francesco_esortazione-ap_20131124_evangelii-gaudium.html",
    sourceLabel: "Evangelii Gaudium, §§ 164–165 — O querigma no centro da catequese"
  },
  {
    id: "eleicao", title: "Eleição", category: "Tema bíblico", duration: "16–20 min",
    reference: "Dt 7:6-11 · 1Sm 16:1-13 · Is 42:1-9 · Mc 3:13-19 · Jo 15:12-17 · Ef 1:3-14",
    summary: "A eleição bíblica é iniciativa gratuita de Deus: chama pessoas e um povo para a aliança e para uma missão, não para a vaidade ou o privilégio.",
    keywords: ["eleição", "eleicao", "eleito", "eleita", "eleitos", "eleitas", "escolhido", "escolhida", "escolhidos", "escolhidas", "escolha", "escolhas", "escolher", "escolheu", "escolhemos", "chamado", "chamada", "chamados", "chamadas"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel é escolhido não por ser maior ou mais poderoso, mas porque o Senhor o ama e permanece fiel à promessa feita aos pais (Dt 7:6-11). A eleição de Davi mostra que Deus não olha apenas a aparência: escolhe o menor e o unge para servir ao povo (1Sm 16:1-13). O Servo eleito é chamado a estabelecer o direito e ser luz para as nações (Is 42:1-9). A eleição bíblica é sempre graça e vocação; não autoriza desprezo por outros povos." },
      { heading: "Novo Testamento", body: "Jesus chama os Doze para estarem com Ele e para serem enviados a anunciar o Reino (Mc 3:13-19). Aos discípulos, diz que não foram eles que o escolheram, mas Ele que os escolheu para dar fruto duradouro (Jo 15:12-17). Paulo contempla a eleição em Cristo como bênção que conduz à santidade e à adoção filial, segundo o desígnio do Pai (Ef 1:3-14). O chamado sempre conduz à comunhão e à missão." },
      { heading: "Unidade da história da salvação", body: "A eleição de Israel e o chamado dos discípulos não são prêmios por superioridade moral. São dons gratuitos que envolvem responsabilidade. Deus chama para que a bênção alcance outros; o eleito é servidor do desígnio divino. A doutrina cristã sobre a eleição deve ser lida junto com a vontade salvífica universal de Deus e com a liberdade humana, sem pretender conhecer o destino eterno de cada pessoa." },
      { heading: "Na vida da Igreja e da comunidade", body: "Toda vocação na Igreja existe para a edificação do Corpo de Cristo. Ministérios, carismas e serviços não tornam alguém superior; pedem humildade, formação e comunhão com os pastores. No itinerário do Caminho Neocatecumenal, a palavra Eleição também nomeia uma etapa específica, mas esse uso próprio não esgota o tema bíblico da escolha de Deus. É importante não confundir a etapa do itinerário com uma declaração de que algumas pessoas seriam mais amadas ou salvas que outras." },
      { heading: "Para meditar e proclamar", body: "Leia Dt 7:6-11, 1Sm 16:1-13 e Jo 15:12-17. Observe que Deus escolhe por amor e envia para dar fruto. Que responsabilidade nasce do dom recebido?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap3_683-1065_po.html",
    sourceLabel: "Catecismo da Igreja Católica — a eleição e o desígnio de Deus em Cristo"
  },
  {
    id: "servico", title: "Serviço", category: "Tema bíblico", duration: "16–20 min",
    reference: "Js 24:14-24 · 1Rs 12:1-15 · Mc 10:35-45 · Jo 13:1-17 · At 6:1-7 · Gl 5:13-14",
    summary: "Na Escritura, servir é pertencer a Deus e colocar a própria liberdade a favor do próximo; Jesus revela a autoridade como entrega e cuidado.",
    keywords: ["serviço", "servico", "servir", "serve", "serviu", "servimos", "servem", "servindo", "servidor", "servidora", "servidores", "servidoras", "diaconia"],
    sections: [
      { heading: "Antigo Testamento", body: "Israel é chamado a servir ao Senhor com fidelidade, abandonando os ídolos e escolhendo a Aliança (Js 24:14-24). A história dos reis mostra que o poder pode tornar-se opressão quando deixa de servir ao povo: a resposta dura de Roboão provoca divisão (1Rs 12:1-15). Os profetas denunciam governantes que exploram e recordam que a autoridade deve proteger os pequenos. Servir a Deus não é apenas executar ritos; é viver segundo sua justiça." },
      { heading: "Novo Testamento", body: "Quando os discípulos disputam os primeiros lugares, Jesus ensina que o Filho do Homem não veio para ser servido, mas para servir e dar a vida em resgate por muitos (Mc 10:35-45). Na última Ceia, lava os pés e deixa um exemplo concreto de serviço humilde (Jo 13:1-17). A Igreja primitiva organiza ministérios para que a assistência às viúvas não seja esquecida e a Palavra continue sendo anunciada (At 6:1-7). Paulo resume a liberdade cristã como serviço mútuo pela caridade (Gl 5:13-14)." },
      { heading: "Unidade da história da salvação", body: "O serviço bíblico não é servilismo nem aceitação de abuso. É liberdade orientada ao bem, à semelhança de Cristo, que entrega a vida sem dominar. A autoridade cristã tem forma pastoral: protege, ensina, acompanha e serve a comunhão. O serviço é fruto do amor e deve respeitar a dignidade de quem serve e de quem é servido." },
      { heading: "Na vida da Igreja e da comunidade", body: "Os carismas e ministérios existem para o bem comum, não para construir prestígio. Uma comunidade deve reconhecer os dons, distribuir responsabilidades com justiça e evitar que poucas pessoas concentrem todo o trabalho ou poder. O serviço inclui tarefas visíveis e ocultas, cuidado dos enfermos, acolhida, catequese, música, organização e atenção aos pobres. A medida do serviço é a caridade, não o reconhecimento recebido." },
      { heading: "Para meditar e proclamar", body: "Leia Mc 10:35-45 e Jo 13:1-17. Observe como Jesus redefine grandeza e autoridade. Qual serviço concreto pode ser realizado com liberdade, humildade e respeito?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p3s1cap1_1699-1876_po.html",
    sourceLabel: "Catecismo da Igreja Católica — caridade, virtudes e vida em Cristo"
  },
  {
    id: "servo", title: "Servo", category: "Tema bíblico", duration: "18–22 min",
    reference: "Ex 3:1-12 · Is 42:1-9 · Is 49:1-7 · Is 52:13–53:12 · Mc 10:42-45 · Fl 2:5-11",
    summary: "A figura do servo atravessa a história bíblica e encontra em Jesus Cristo sua plenitude: o Filho assume a condição de servo e entrega a vida por amor.",
    keywords: ["servo", "serva", "servos", "servas"],
    sections: [
      { heading: "Antigo Testamento", body: "Moisés é chamado servo do Senhor e enviado para libertar o povo da escravidão (Ex 3:1-12). Nos cânticos de Isaías, o Servo é escolhido, recebe o Espírito, estabelece o direito e torna-se luz para as nações (Is 42:1-9; Is 49:1-7). O quarto cântico apresenta o Servo que sofre injustamente e carrega as faltas de muitos (Is 52:13–53:12). A identidade do servo é marcada por missão, obediência e entrega, não por busca de prestígio." },
      { heading: "Novo Testamento", body: "Jesus interpreta sua missão como serviço e entrega da vida (Mc 10:42-45). Paulo apresenta o hino da kenosis: Cristo, sendo de condição divina, humilha-se, assume a condição de servo e obedece até a morte de cruz; por isso Deus o exalta (Fl 2:5-11). A Igreja primitiva reconhece na Paixão de Jesus o cumprimento do cântico do Servo. O Ressuscitado é o Senhor que venceu precisamente pelo amor que se entrega." },
      { heading: "Unidade da história da salvação", body: "A palavra servo pode designar uma missão recebida, a pertença a Deus ou a condição social de escravidão; esses sentidos não devem ser confundidos. O Servo de Isaías foi interpretado de modos diferentes dentro do próprio Antigo Testamento, mas a leitura cristã vê em Jesus o cumprimento pleno do serviço redentor. A entrega de Cristo não legitima a violência humana contra os frágeis nem exige que vítimas permaneçam em situações de abuso." },
      { heading: "Na vida da Igreja e da comunidade", body: "Todo ministério cristão deve assumir a forma do serviço de Cristo. Catequistas, presbíteros, salmistas e responsáveis não são donos da comunidade, mas servidores da Palavra e da comunhão. A obediência eclesial é ordenada à verdade, à caridade e à dignidade das pessoas. O discípulo serve sem buscar dominar, mas também reconhece limites e protege os vulneráveis." },
      { heading: "Para meditar e proclamar", body: "Leia Is 52:13–53:12 e Fl 2:5-11. Observe o paradoxo da glória que passa pela entrega. Como distinguir o serviço livre e evangélico da submissão imposta pela injustiça?" }
    ],
    source: "https://www.vatican.va/archive/cathechism_po/index_new/p1s2cap2_422-682_po.html",
    sourceLabel: "Catecismo da Igreja Católica, §§ 601–618 — Cristo, Servo que se entrega"
  }

];


const FIDES_BIBLICAL_DEPTHS: Record<string, Partial<Pick<FidesTheme, "sections" | "magisterium" | "tradition">>> = {
  ...FIDES_BIBLICAL_DEPTH_1,
  ...FIDES_BIBLICAL_DEPTH_2,
  ...FIDES_BIBLICAL_DEPTH_3,
};

export const FIDES_BIBLICAL_THEMES: FidesTheme[] = FIDES_BIBLICAL_THEMES_BASE.map((theme) => ({
  ...theme,
  ...(FIDES_BIBLICAL_DEPTHS[theme.id] ?? {}),
}));

export const BIBLE_THEME_TERMS: { id: string; label: string; terms: string[] }[] =
  FIDES_BIBLICAL_THEMES.map(({ id, title, keywords }) => ({
    id, label: title, terms: keywords
  }));
