export type FidesTheme = {
  id: string;
  title: string;
  category: string;
  duration: string;
  reference: string;
  summary: string;
  sections: { heading: string; body: string }[];
  source: string;
  sourceLabel: string;
  keywords: string[];
  video?: { id: string; title: string; source: string; note: string };
};

const CATECHISM = "https://www.vatican.va/archive/cathechism_po/index_new/prima-pagina-cic_po.html";
const WAY_HISTORY = "https://neocatechumenaleiter.org/pt-pt/historia/os-primordios-do-caminho/";

export const FIDES_BIBLICAL_THEMES: FidesTheme[] = [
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
      { heading: "Antigo Testamento", body: "A esperança de Israel se exprime por imagens diversas: o rei descendente de Davi, o servo fiel, o profeta e o Filho do Homem. A promessa feita a Davi aponta para uma realeza que Deus sustentará (2Sm 7:8-16); os salmos celebram o ungido do Senhor (Sl 2:1-12), enquanto Isaías anuncia uma criança que recebe títulos de paz e justiça (Is 9:1-6). O cântico do Servo apresenta alguém que carrega sofrimentos e se entrega em favor de muitos (Is 52:13–53:12). Esses textos nasceram em contextos históricos próprios; a leitura cristã os contempla à luz da Páscoa de Jesus." },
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
    keywords: ["água", "águas", "agua", "batismo", "batizar", "batizado", "batizada", "batizados", "batizadas"],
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
  }
];

export const BIBLE_THEME_TERMS: { id: string; label: string; terms: string[] }[] =
  FIDES_BIBLICAL_THEMES.map(({ id, title, keywords }) => ({
    id, label: title, terms: keywords
  }));
