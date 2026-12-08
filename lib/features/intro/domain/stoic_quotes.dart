import 'dart:math';

/// Uma frase de um pensador estoico, com a obra de onde vem.
class StoicQuote {
  const StoicQuote(this.text, this.author, [this.source = '']);

  final String text;
  final String author;

  /// Obra e trecho (ex.: "Meditações, 4.49"); vazio se não houver.
  final String source;
}

/// O banco de frases da abertura (tradução livre).
const stoicQuotes = <StoicQuote>[
  // Sêneca
  StoicQuote(
    'Nenhum vento é favorável para quem não sabe a que porto se dirige.',
    'Sêneca',
    'Cartas a Lucílio, 71',
  ),
  StoicQuote(
    'Não é que tenhamos pouco tempo; é que perdemos muito.',
    'Sêneca',
    'Sobre a brevidade da vida, 1',
  ),
  StoicQuote(
    'Enquanto adiamos, a vida passa.',
    'Sêneca',
    'Cartas a Lucílio, 1',
  ),
  StoicQuote(
    'Sofremos mais na imaginação do que na realidade.',
    'Sêneca',
    'Cartas a Lucílio, 13',
  ),
  StoicQuote(
    'Começa já a viver, e conta cada dia como uma vida à parte.',
    'Sêneca',
    'Cartas a Lucílio, 101',
  ),
  StoicQuote(
    'O fogo prova o ouro; a adversidade, os homens fortes.',
    'Sêneca',
    'Sobre a providência, 5',
  ),
  StoicQuote(
    'Enquanto vivermos entre os homens, cultivemos a humanidade.',
    'Sêneca',
    'Sobre a ira, III, 43',
  ),
  StoicQuote(
    'Ao fim de cada dia, pergunta a ti mesmo: que defeito curei hoje?',
    'Sêneca',
    'Sobre a ira, III, 36',
  ),
  StoicQuote(
    'Quem está em toda parte não está em lugar nenhum.',
    'Sêneca',
    'Cartas a Lucílio, 2',
  ),
  StoicQuote(
    'Não é pobre quem tem pouco, mas quem deseja mais.',
    'Sêneca',
    'Cartas a Lucílio, 2',
  ),
  StoicQuote(
    'A vida, se souberes usá-la, é longa.',
    'Sêneca',
    'Sobre a brevidade da vida, 2',
  ),
  StoicQuote(
    'O maior obstáculo para viver é a expectativa, que depende do amanhã '
        'e perde o hoje.',
    'Sêneca',
    'Sobre a brevidade da vida, 9',
  ),
  StoicQuote('Ensinando, aprendemos.', 'Sêneca', 'Cartas a Lucílio, 7'),
  StoicQuote(
    'Convive com aqueles que podem te tornar melhor.',
    'Sêneca',
    'Cartas a Lucílio, 7',
  ),
  StoicQuote(
    'Às vezes, até viver é um ato de coragem.',
    'Sêneca',
    'Cartas a Lucílio, 78',
  ),
  StoicQuote(
    'Devemos aprender para a vida, e não para a escola.',
    'Sêneca',
    'Cartas a Lucílio, 106',
  ),
  // Marco Aurélio
  StoicQuote(
    'O que impede a ação faz a ação avançar. O que está no caminho '
        'torna-se o caminho.',
    'Marco Aurélio',
    'Meditações, 5.20',
  ),
  StoicQuote(
    'Não percas mais tempo discutindo como deve ser um homem bom. Sê um.',
    'Marco Aurélio',
    'Meditações, 10.16',
  ),
  StoicQuote(
    'Faz cada ato da tua vida como se fosse o último.',
    'Marco Aurélio',
    'Meditações, 2.5',
  ),
  StoicQuote(
    'A melhor vingança é não ser como quem te fez o mal.',
    'Marco Aurélio',
    'Meditações, 6.6',
  ),
  StoicQuote(
    'Muito pouco é preciso para uma vida feliz.',
    'Marco Aurélio',
    'Meditações, 7.67',
  ),
  StoicQuote(
    'A tua alma toma a cor dos teus pensamentos.',
    'Marco Aurélio',
    'Meditações, 5.16',
  ),
  StoicQuote(
    'Sê como o promontório contra o qual as ondas se quebram: ele '
        'permanece firme, e a fúria das águas se acalma ao seu redor.',
    'Marco Aurélio',
    'Meditações, 4.49',
  ),
  StoicQuote(
    'Ama as pessoas com quem o destino te reúne, e ama-as de verdade.',
    'Marco Aurélio',
    'Meditações, 6.39',
  ),
  StoicQuote(
    'Não ajas como se fosses viver dez mil anos.',
    'Marco Aurélio',
    'Meditações, 4.17',
  ),
  StoicQuote(
    'O universo é mudança; a vida, opinião.',
    'Marco Aurélio',
    'Meditações, 4.3',
  ),
  StoicQuote(
    'Olha para dentro. Dentro está a fonte do bem, que sempre pode '
        'brotar, se sempre cavares.',
    'Marco Aurélio',
    'Meditações, 7.59',
  ),
  StoicQuote('Limita-te ao presente.', 'Marco Aurélio', 'Meditações, 7.29'),
  StoicQuote(
    'A arte de viver se parece mais com a luta do que com a dança.',
    'Marco Aurélio',
    'Meditações, 7.61',
  ),
  StoicQuote(
    'A perda nada mais é do que mudança.',
    'Marco Aurélio',
    'Meditações, 9.35',
  ),
  StoicQuote(
    'Quando alguém te ofender, pergunta-te logo: que erro parecido já '
        'cometi?',
    'Marco Aurélio',
    'Meditações, 10.30',
  ),
  StoicQuote(
    'Como é ridículo surpreender-se com qualquer coisa que aconteça '
        'na vida!',
    'Marco Aurélio',
    'Meditações, 12.13',
  ),
  StoicQuote(
    'Se não é certo, não o faças; se não é verdade, não o digas.',
    'Marco Aurélio',
    'Meditações, 12.17',
  ),
  // Epicteto
  StoicQuote(
    'Não são as coisas que nos perturbam, mas as opiniões que temos '
        'sobre elas.',
    'Epicteto',
    'Manual, 5',
  ),
  StoicQuote(
    'Algumas coisas dependem de nós, outras não. Cuida das que dependem.',
    'Epicteto',
    'Manual, 1',
  ),
  StoicQuote(
    'Primeiro diz a ti mesmo o que queres ser; depois faz o que for preciso.',
    'Epicteto',
    'Diatribes, III, 23',
  ),
  StoicQuote(
    'É impossível aprender aquilo que se pensa já saber.',
    'Epicteto',
    'Diatribes, II, 17',
  ),
  StoicQuote(
    'Nenhum homem é livre se não é senhor de si mesmo.',
    'Epicteto',
    'Fragmentos',
  ),
  StoicQuote(
    'A riqueza não está em ter muitos bens, mas em ter poucos desejos.',
    'Epicteto',
    'Fragmentos',
  ),
  StoicQuote(
    'Não queiras que as coisas aconteçam como desejas; deseja que '
        'aconteçam como acontecem, e viverás em paz.',
    'Epicteto',
    'Manual, 8',
  ),
  StoicQuote(
    'Lembra-te de que és ator numa peça; cabe a ti representar bem o '
        'papel que te foi dado.',
    'Epicteto',
    'Manual, 17',
  ),
  StoicQuote(
    'Nenhuma grande coisa nasce de repente, nem mesmo o cacho de uvas '
        'ou o figo.',
    'Epicteto',
    'Diatribes, I, 15',
  ),
  // Cleantes
  StoicQuote(
    'O destino conduz quem o aceita e arrasta quem o recusa.',
    'Cleantes',
    'segundo Sêneca, Cartas a Lucílio, 107',
  ),
  // Hecatão de Rodes
  StoicQuote(
    'Se queres ser amado, ama.',
    'Hecatão de Rodes',
    'segundo Sêneca, Cartas a Lucílio, 9',
  ),
  StoicQuote(
    'Deixarás de temer quando deixares de esperar.',
    'Hecatão de Rodes',
    'segundo Sêneca, Cartas a Lucílio, 5',
  ),
  StoicQuote(
    'Que progresso fiz? Comecei a ser amigo de mim mesmo.',
    'Hecatão de Rodes',
    'segundo Sêneca, Cartas a Lucílio, 6',
  ),
  // Zenão de Cítio
  StoicQuote(
    'A felicidade é o bom fluir da vida.',
    'Zenão de Cítio',
    'segundo Diógenes Laércio, VII',
  ),
  StoicQuote(
    'Temos dois ouvidos e uma boca para ouvir o dobro do que falamos.',
    'Zenão de Cítio',
    'segundo Diógenes Laércio, VII, 23',
  ),
  // Musônio Rufo
  StoicQuote(
    'Se fizeres algo bom com esforço, o esforço passa e o bem permanece.',
    'Musônio Rufo',
    'Fragmentos, 51',
  ),
  StoicQuote(
    'Se fizeres algo vergonhoso por prazer, o prazer passa e a vergonha '
        'permanece.',
    'Musônio Rufo',
    'Fragmentos, 51',
  ),
];

/// As frases do banco em ordem sorteada (sem repetir); [count] limita
/// quantas.
List<StoicQuote> pickQuotes([int? count, Random? random]) {
  final all = List.of(stoicQuotes)..shuffle(random);
  return count == null ? all : all.take(count).toList();
}
