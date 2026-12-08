import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'data.dart';
import 'store.dart';

const kGold = Color(0xFFF2B705), kGreen = Color(0xFF3DDC84);
const stateLabels = ['Não iniciada', 'Em andamento', 'Concluída'];

class Shell extends StatefulWidget {
  final Store s;
  const Shell(this.s, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  @override
  Widget build(BuildContext c) {
    final s = widget.s;
    final pages = [Dashboard(s), AchievementsPage(s), ChecklistPage(s), DataPage(s), const MorePage()];
    return Scaffold(
      appBar: AppBar(title: const Text('GTA V Enhanced — Platinum Tracker')),
      body: ListenableBuilder(listenable: s, builder: (_, __) => pages[i]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Painel'),
          NavigationDestination(icon: Icon(Icons.emoji_events), label: 'Conquistas'),
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Checklist'),
          NavigationDestination(icon: Icon(Icons.sync), label: 'Dados'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'Mais'),
        ],
      ),
    );
  }
}

class Dashboard extends StatelessWidget {
  final Store s;
  const Dashboard(this.s, {super.key});
  @override
  Widget build(BuildContext c) {
    final total = achievements.length, done = s.doneIn(achievements);
    final doneTasks = tasks.where((t) => s.get(t.id) == 2).length;
    final pend = tasks.where((t) => s.get(t.id) != 2).take(5).toList();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('PLATINA GTA V ENHANCED',
                style: TextStyle(color: kGold, fontWeight: FontWeight.bold)),
            Text('$done / $total conquistas', style: Theme.of(c).textTheme.headlineMedium),
            Text('${(done * 100 / total).round()}% concluído • restantes: ${total - done}'),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(end: done / total),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, __) => LinearProgressIndicator(
                  value: v, minHeight: 12, color: kGold,
                  borderRadius: BorderRadius.circular(8)),
            ),
          ]),
        ),
      ),
      for (final g in Group.values)
        Builder(builder: (_) {
          final l = achievements.where((a) => a.g == g).toList();
          final d = s.doneIn(l);
          return Card(
            child: ListTile(
              title: Text('${groupLabel[g]}: $d/${l.length}'),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(value: d / l.length, color: kGreen),
              ),
            ),
          );
        }),
      Card(
        child: ListTile(
          title: Text('Tarefas: $doneTasks concluídas • ${tasks.length - doneTasks} pendentes'),
        ),
      ),
      const Padding(
          padding: EdgeInsets.only(top: 12, bottom: 4),
          child: Text('Próximas tarefas', style: TextStyle(color: kGold))),
      for (final t in pend) Card(child: ListTile(title: Text(t.label), subtitle: Text(t.cat))),
      const Card(
        child: ListTile(
          leading: Icon(Icons.warning_amber, color: kGold),
          title: Text('Conquistas perdíveis'),
          subtitle: Text('Pendente de verificação em fontes confiáveis. Faça saves manuais antes de decisões importantes.'),
        ),
      ),
    ]);
  }
}

class AchievementsPage extends StatefulWidget {
  final Store s;
  const AchievementsPage(this.s, {super.key});
  @override
  State<AchievementsPage> createState() => _AchState();
}

class _AchState extends State<AchievementsPage> {
  String q = '';
  int f = -1; // -1 todas, 0/1/2 estado, 3 = falta fazer
  Group? g;
  bool az = false;

  @override
  Widget build(BuildContext c) {
    final s = widget.s;
    bool ok(Ach a) {
      final v = s.get(a.id);
      final fv = f == -1 || (f == 3 ? v != 2 : v == f);
      return fv && (g == null || a.g == g) && a.name.toLowerCase().contains(q.toLowerCase());
    }
    final l = achievements.where(ok).toList();
    if (az) l.sort((a, b) => a.name.compareTo(b.name));
    const chips = {-1: 'Todas', 3: 'Falta fazer', 0: 'Não iniciadas', 1: 'Em andamento', 2: 'Concluídas'};
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Pesquisar conquista', border: OutlineInputBorder()),
          onChanged: (v) => setState(() => q = v),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(children: [
          for (final e in chips.entries)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(label: Text(e.value), selected: f == e.key, onSelected: (_) => setState(() => f = e.key)),
            ),
          DropdownButton<Group?>(
            value: g,
            hint: const Text('Categoria'),
            items: [
              const DropdownMenuItem<Group?>(value: null, child: Text('Todas categorias')),
              for (final x in Group.values) DropdownMenuItem<Group?>(value: x, child: Text(groupLabel[x]!)),
            ],
            onChanged: (v) => setState(() => g = v),
          ),
          const SizedBox(width: 6),
          FilterChip(label: const Text('A–Z'), selected: az, onSelected: (v) => setState(() => az = v)),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: l.length,
          itemBuilder: (_, i) {
            final a = l[i];
            final v = s.get(a.id);
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ExpansionTile(
                leading: Icon(
                    v == 2 ? Icons.check_circle : v == 1 ? Icons.timelapse : Icons.radio_button_unchecked,
                    color: v == 2 ? kGreen : v == 1 ? kGold : null),
                title: Text(a.name),
                subtitle: Text(a.sub),
                childrenPadding: const EdgeInsets.all(12),
                children: [
                  SegmentedButton<int>(
                    segments: [for (var k = 0; k < 3; k++) ButtonSegment(value: k, label: Text(stateLabels[k], style: const TextStyle(fontSize: 11)))],
                    selected: {v},
                    onSelectionChanged: (x) => s.set(a.id, x.first),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Descrição oficial, nome em português e passo a passo: PENDENTE DE VERIFICAÇÃO '
                    '(Steam / SteamDB / Exophase). Nenhum requisito foi inventado.',
                    style: TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ]);
  }
}

class ChecklistPage extends StatelessWidget {
  final Store s;
  const ChecklistPage(this.s, {super.key});
  @override
  Widget build(BuildContext c) {
    final cats = tasks.map((t) => t.cat).toSet();
    return ListView(padding: const EdgeInsets.all(12), children: [
      for (final cat in cats) ...[
        Padding(padding: const EdgeInsets.fromLTRB(8, 12, 8, 4), child: Text(cat, style: const TextStyle(color: kGold, fontWeight: FontWeight.bold))),
        for (final t in tasks.where((t) => t.cat == cat))
          Card(
            child: CheckboxListTile(
              value: s.get(t.id) == 2,
              title: Text(t.label),
              onChanged: (v) => s.set(t.id, v == true ? 2 : 0),
            ),
          ),
      ],
      const Padding(
        padding: EdgeInsets.all(8),
        child: Text('Quantidades vêm do briefing e precisam ser conferidas nas fontes. Lista a completar após verificação.', style: TextStyle(color: Colors.white54)),
      ),
    ]);
  }
}

class DataPage extends StatefulWidget {
  final Store s;
  const DataPage(this.s, {super.key});
  @override
  State<DataPage> createState() => _DataState();
}

class _DataState extends State<DataPage> {
  late final url = TextEditingController(text: widget.s.cfg('sync_url'));
  late final key = TextEditingController(text: widget.s.cfg('sync_key'));
  late final code = TextEditingController(text: widget.s.cfg('sync_code'));

  void msg(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> export() async {
    final bytes = Uint8List.fromList(utf8.encode(widget.s.export()));
    final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Salvar backup', fileName: 'gta5e_progress.json', bytes: bytes);
    if (path != null && !Platform.isAndroid) await File(path).writeAsBytes(bytes);
    if (path != null) msg('Backup exportado.');
  }

  Future<void> import() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
    if (r == null || r.files.single.bytes == null) return;
    try {
      widget.s.importJson(utf8.decode(r.files.single.bytes!));
      msg('Backup restaurado.');
    } catch (_) {
      msg('Arquivo inválido.');
    }
  }

  Future<void> clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Apagar todo o progresso?'),
        content: const Text('Esta ação não pode ser desfeita. Exporte um backup antes.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Apagar')),
        ],
      ),
    );
    if (ok == true) widget.s.clear();
  }

  @override
  Widget build(BuildContext c) {
    final s = widget.s;
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Backup', style: TextStyle(color: kGold, fontSize: 18)),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        FilledButton.icon(onPressed: export, icon: const Icon(Icons.upload), label: const Text('Exportar JSON')),
        OutlinedButton.icon(onPressed: import, icon: const Icon(Icons.download), label: const Text('Importar / restaurar')),
        OutlinedButton.icon(onPressed: clear, icon: const Icon(Icons.delete_forever), label: const Text('Apagar tudo')),
      ]),
      const Divider(height: 40),
      const Text('Sincronização (Android ↔ Windows)', style: TextStyle(color: kGold, fontSize: 18)),
      const SizedBox(height: 8),
      TextField(controller: url, decoration: const InputDecoration(labelText: 'URL do Supabase (https://xxx.supabase.co)'), onChanged: (v) => s.setCfg('sync_url', v.trim())),
      TextField(controller: key, obscureText: true, decoration: const InputDecoration(labelText: 'Chave anon'), onChanged: (v) => s.setCfg('sync_key', v.trim())),
      TextField(controller: code, decoration: const InputDecoration(labelText: 'Código de sincronização (igual nos 2 dispositivos)'), onChanged: (v) => s.setCfg('sync_code', v.trim())),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () async => msg(await s.sync()), icon: const Icon(Icons.sync), label: const Text('Sincronizar agora')),
    ]);
  }
}

class MorePage extends StatelessWidget {
  const MorePage({super.key});
  void open(BuildContext c, String t, String b) => Navigator.push(
      c,
      MaterialPageRoute(
          builder: (_) => Scaffold(appBar: AppBar(title: Text(t)), body: Padding(padding: const EdgeInsets.all(16), child: Text(b)))));
  @override
  Widget build(BuildContext c) => ListView(children: [
        ListTile(leading: const Icon(Icons.warning_amber), title: const Text('Conquistas Perdíveis'), onTap: () => open(c, 'Conquistas Perdíveis',
            'Nenhuma conquista foi classificada como perdível porque isso ainda não foi verificado em fontes confiáveis.\n\nRecomendação geral: faça saves manuais antes de decisões importantes da campanha.')),
        ListTile(leading: const Icon(Icons.map), title: const Text('Mapa de Los Santos'), onTap: () => open(c, 'Mapa de Los Santos',
            'NÃO IMPLEMENTADO: não há coordenadas verificadas nem imagem de mapa licenciada neste pacote. Para não inventar dados, todas as localizações estão pendentes de verificação.')),
        ListTile(leading: const Icon(Icons.menu_book), title: const Text('Guias e Estratégias'), onTap: () => open(c, 'Guias e Estratégias',
            'Guias pendentes de redação com fontes verificadas (SteamDB, Exophase, GTABase, Steam):\nSolid Gold, Baby! • Career Criminal • Kifflom! • Three Man Army • Altruist Acolyte • Wanted: Alive or Alive • Numero Uno • Decorated • Mastermind • Elitist • Masterminds • Cryptozoologist • Location Scout')),
      ]);
}
