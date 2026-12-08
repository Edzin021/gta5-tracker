enum Group { story, director, online }

const groupLabel = {
  Group.story: 'Modo História',
  Group.director: 'Modo Diretor',
  Group.online: 'GTA Online',
};

class Ach {
  final String id, name, sub;
  final Group g;
  const Ach(this.id, this.name, this.g, this.sub);
}

const _story = [
  "Welcome to Los Santos", "A Friendship Resurrected", "A Fair Day's Pay",
  "The Moment of Truth", "To Live or Die in Los Santos", "Diamond Hard",
  "Subversive", "Small Town, Big Job", "The Government Gimps", "The Big One!",
  "Solid Gold, Baby!", "Career Criminal", "All's Fare in Love and War",
  "TP Industries Arms Race", "Multi-Disciplined", "From Beyond the Stars",
  "A Mystery, Solved", "Waste Management", "Red Mist", "Show Off", "Kifflom!",
  "Three Man Army", "Out of Your Depth", "Altruist Acolyte", "A Lot of Cheddar",
  "Trading Pure Alpha", "Pimp My Sidearm", "Wanted: Alive or Alive",
  "Los Santos Customs", "Close Shave", "Blitzed", "San Andreas Sightseer",
  "A New Perspective",
];

const _director = [
  "Vinewood Visionary", "Majestic", "Humans of Los Santos", "First Time Director",
  "Animal Lover", "Ensemble Piece", "Cult Movie", "Location Scout",
  "Method Actor", "Cryptozoologist",
];

const _online = [
  ('Progressão e atividades', [
    "Off the Plane", "Three-Bit Gangster", "Making Moves", "Above the Law",
    "Numero Uno", "The Midnight Club", "Unnatural Selection", "Backseat Driver",
    "Run Like The Wind", "Clean Sweep", "Decorated", "Stick Up Kid",
    "Enjoy Your Stay", "Crew Cut", "Full Refund", "Dialling Digits",
    "American Dream",
  ]),
  ('Golpes clássicos', [
    "Be Prepared", "In the Name of Science", "Dead Presidents", "Parole Day",
    "Shot Caller", "Four Way", "Live a Little", "Can't Touch This", "Mastermind",
  ]),
  ('Golpe do Juízo Final', [
    "Getting Started", "The Data Breaches", "The Bogdan Problem",
    "The Doomsday Scenario", "A World Worth Saving", "Orbital Obliteration",
    "Elitist", "Masterminds",
  ]),
];

final List<Ach> achievements = [
  for (var i = 0; i < _story.length; i++)
    Ach('a:s$i', _story[i], Group.story, 'Modo História'),
  for (var i = 0; i < _director.length; i++)
    Ach('a:d$i', _director[i], Group.director, 'Modo Diretor'),
  for (var j = 0; j < _online.length; j++)
    for (var i = 0; i < _online[j].$2.length; i++)
      Ach('a:o${j}_$i', _online[j].$2[i], Group.online, _online[j].$1),
];

class Task {
  final String id, cat, label;
  const Task(this.id, this.cat, this.label);
}

// Tarefas retiradas literalmente do briefing do usuário.
// Números NÃO verificados nas fontes oficiais: conferir antes de confiar.
const tasks = [
  Task('c1', 'Colecionáveis', 'Encontrar 50 peças da nave espacial'),
  Task('c2', 'Colecionáveis', 'Encontrar 50 fragmentos de carta'),
  Task('c3', 'Colecionáveis', 'Encontrar 30 resíduos nucleares'),
  Task('d1', 'Desafios', 'Completar 50 saltos acrobáticos'),
  Task('d2', 'Desafios', 'Completar 50 voos sob pontes'),
  Task('d3', 'Desafios', 'Completar 15 voos de faca'),
  Task('d4', 'Desafios', 'Completar os cinco massacres do Trevor'),
  Task('m1', 'Modo Diretor', 'Desbloquear os personagens especiais'),
  Task('m2', 'Modo Diretor', 'Desbloquear os animais'),
  Task('m3', 'Modo Diretor', 'Desbloquear os personagens da história'),
  Task('m4', 'Modo Diretor', 'Visitar todas as localizações'),
  Task('o1', 'GTA Online', 'Alcançar nível 25'),
  Task('o2', 'GTA Online', 'Alcançar nível 50'),
  Task('o3', 'GTA Online', 'Alcançar nível 100'),
  Task('o4', 'GTA Online', 'Ganhar 30 prêmios de platina'),
  Task('o5', 'GTA Online', 'Assaltar as 20 lojas'),
];
