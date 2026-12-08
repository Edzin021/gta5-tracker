import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'data.dart';
import 'store.dart';
import 'theme.dart';

const stateLabels = ['Não iniciada', 'Em andamento', 'Concluída'];
const _titles = ['Painel', 'Conquistas', 'Checklist de Platina', 'Backup & Sincronização', 'Mais'];
const _subs = [
  'Visão geral da sua jornada até a platina',
  'Todas as 77 conquistas do GTA V Enhanced',
  'Tarefas menores para chegar aos 100%',
  'Exporte, restaure e sincronize seu progresso',
  'Recursos em preparação',
];
const _icons = [
  Icons.dashboard_rounded,
  Icons.emoji_events_rounded,
  Icons.checklist_rounded,
  Icons.cloud_sync_rounded,
  Icons.apps_rounded,
];
const _labels = ['Painel', 'Conquistas', 'Checklist', 'Dados', 'Mais'];

Widget _split(bool wide, List<Widget> kids, {double gap = 16}) {
  if (wide) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var k = 0; k < kids.length; k++) ...[
        if (k > 0) SizedBox(width: gap),
        Expanded(child: kids[k]),
      ],
    ]);
  }
  return Column(children: [
    for (var k = 0; k < kids.length; k++) ...[
      if (k > 0) SizedBox(height: gap),
      kids[k],
    ],
  ]);
}

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) => const Text.rich(
        TextSpan(children: [
          TextSpan(text: 'GTA V ', style: TextStyle(color: kGold)),
          TextSpan(text: 'ENHANCED'),
        ]),
        style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 18),
      );
}

class Shell extends StatefulWidget {
  final Store s;
  const Shell(this.s, {super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;

  Widget _page(int k) {
    final s = widget.s;
    switch (k) {
      case 0:
        return Dashboard(s);
      case 1:
        return AchievementsPage(s);
      case 2:
        return ChecklistPage(s);
      case 3:
        return DataPage(s);
      default:
        return const MorePage();
    }
  }

  @override
  Widget build(BuildContext c) {
    final s = widget.s;
    final wide = MediaQuery.sizeOf(c).width >= 900;
    // A página é recriada a cada mudança do Store para refletir o progresso.
    final body = ListenableBuilder(listenable: s, builder: (_, __) => _page(i));
    if (wide) {
      return Scaffold(
        body: Row(children: [
          ListenableBuilder(
            listenable: s,
            builder: (_, __) => Sidebar(s: s, index: i, onTap: (v) => setState(() => i = v)),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_titles[i], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                      Text(_subs[i], style: const TextStyle(color: kMuted)),
                    ]),
                  ),
                  Expanded(child: body),
                ]),
              ),
            ),
          ),
        ]),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const BrandTitle()),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => i = v),
        destinations: [
          for (var k = 0; k < 5; k++)
            NavigationDestination(icon: Icon(_icons[k]), label: _labels[k]),
        ],
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  final Store s;
  final int index;
  final ValueChanged<int> onTap;
  const Sidebar({super.key, required this.s, required this.index, required this.onTap});

  @override
  Widget build(BuildContext c) {
    final total = achievements.length, done = s.doneIn(achievements);
    final p = done / total;
    return Container(
      width: 264,
      decoration: const BoxDecoration(
        color: Color(0xFF11141A),
        border: Border(right: BorderSide(color: kBorder)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 28, 22, 4),
          child: BrandTitle(),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(22, 0, 22, 18),
          child: Text('PLATINUM TRACKER',
              style: TextStyle(color: kMuted, fontSize: 11, letterSpacing: 3)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: GCard(
            accent: kGold,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${(p * 100).round()}%',
                  style: const TextStyle(color: kGold, fontSize: 38, fontWeight: FontWeight.w900)),
              const Text('PLATINA',
                  style: TextStyle(color: kMuted, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              GBar(value: p, color: kGold, height: 10),
              const SizedBox(height: 8),
              Text('$done / $total conquistas', style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        for (var k = 0; k < 5; k++)
          _NavTile(icon: _icons[k], label: _labels[k], selected: index == k, onTap: () => onTap(k)),
        const Spacer(),
        const Padding(
          padding: EdgeInsets.all(22),
          child: Text('v1.0 • funciona offline', style: TextStyle(color: kMuted, fontSize: 11)),
        ),
      ]),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavTile({required this.icon, required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext c) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: selected ? kGold.withAlpha(30) : null,
                border: Border.all(color: selected ? kGold.withAlpha(100) : Colors.transparent),
              ),
              child: Row(children: [
                Icon(icon, size: 20, color: selected ? kGold : kMuted),
                const SizedBox(width: 12),
                Text(label,
                    style: TextStyle(
                        color: selected ? Colors.white : kMuted,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
              ]),
            ),
          ),
        ),
      );
}

// ───────────────────────── Painel ─────────────────────────

class Dashboard extends StatelessWidget {
  final Store s;
  const Dashboard(this.s, {super.key});

  @override
  Widget build(BuildContext c) => LayoutBuilder(builder: (c, cons) {
        final wide = cons.maxWidth >= 760;
        final total = achievements.length, done = s.doneIn(achievements);
        final p = done / total;
        final tDone = tasks.where((t) => s.get(t.id) == 2).length;
        final inProg = achievements.where((a) => s.get(a.id) == 1).length;
        final pend = tasks.where((t) => s.get(t.id) != 2).take(5).toList();

        final stats = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PLATINA GTA V ENHANCED',
              style: TextStyle(color: kGold, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 12)),
          const SizedBox(height: 6),
          Text('${total - done} conquistas restantes',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          GBar(value: p, color: kGold, height: 12),
          const SizedBox(height: 18),
          Wrap(spacing: 12, runSpacing: 12, children: [
            StatBox('Desbloqueadas', '$done', kGreen),
            StatBox('Restantes', '${total - done}', kGold),
            StatBox('Em andamento', '$inProg', kCyan),
            StatBox('Tarefas concluídas', '$tDone', kGreen),
            StatBox('Tarefas pendentes', '${tasks.length - tDone}', kOrange),
          ]),
        ]);

        final hero = GCard(
          accent: kGold,
          padding: const EdgeInsets.all(24),
          child: wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  PlatinumRing(done, total, size: 220),
                  const SizedBox(width: 32),
                  Expanded(child: stats),
                ])
              : Column(children: [
                  PlatinumRing(done, total, size: 200),
                  const SizedBox(height: 22),
                  stats,
                ]),
        );

        final cats = [
          for (final g in Group.values) _CatCard(s: s, g: g),
        ];

        final next = GCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle('Próximas tarefas recomendadas'),
            if (pend.isEmpty)
              const Text('Todas as tarefas da checklist foram concluídas!', style: TextStyle(color: kGreen)),
            for (final t in pend)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  const Icon(Icons.flag_rounded, size: 18, color: kCyan),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t.label)),
                  Pill(t.cat, catColor(t.cat)),
                  IconButton(
                    tooltip: 'Marcar como concluída',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.check_circle_outline_rounded, color: kGreen),
                    onPressed: () => s.set(t.id, 2),
                  ),
                ]),
              ),
          ]),
        );

        final syncOk = s.cfg('sync_code').isNotEmpty;
        final summary = GCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SectionTitle('Resumo & Avisos'),
            _Info(Icons.timelapse_rounded, kGold, '$inProg conquistas em andamento'),
            _Info(Icons.emoji_events_rounded, kGreen, '$done de $total conquistas concluídas'),
            const _Info(Icons.warning_amber_rounded, kOrange,
                'Conquistas perdíveis: pendente de verificação em fontes confiáveis. '
                'Faça saves manuais antes de decisões importantes da campanha.'),
            const _Info(Icons.save_alt_rounded, kCyan, 'Exporte um backup JSON com frequência (aba Dados).'),
            _Info(Icons.cloud_sync_rounded, syncOk ? kGreen : kMuted,
                syncOk ? 'Sincronização configurada' : 'Sincronização ainda não configurada'),
          ]),
        );

        return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
          hero,
          const SizedBox(height: 16),
          _split(wide, cats),
          const SizedBox(height: 16),
          _split(wide, [next, summary]),
        ]);
      });
}

Color catColor(String cat) {
  switch (cat) {
    case 'Desafios':
      return kOrange;
    case 'Modo Diretor':
      return kCyan;
    case 'GTA Online':
      return kGreen;
    default:
      return kGold;
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _Info(this.icon, this.color, this.text);
  @override
  Widget build(BuildContext c) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, height: 1.35))),
        ]),
      );
}

class _CatCard extends StatelessWidget {
  final Store s;
  final Group g;
  const _CatCard({required this.s, required this.g});
  @override
  Widget build(BuildContext c) {
    final l = achievements.where((a) => a.g == g).toList();
    final d = s.doneIn(l);
    final col = groupColor(g);
    final p = d / l.length;
    return GCard(
      accent: col,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
                color: col.withAlpha(35), borderRadius: BorderRadius.circular(12), border: Border.all(color: col.withAlpha(90))),
            child: Icon(groupIcon(g), color: col),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(groupLabel[g]!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              Text('$d de ${l.length} concluídas', style: const TextStyle(color: kMuted, fontSize: 12)),
            ]),
          ),
          Text('${(p * 100).round()}%', style: TextStyle(color: col, fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 16),
        GBar(value: p, color: col, height: 10),
      ]),
    );
  }
}

// ───────────────────────── Conquistas ─────────────────────────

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

  Widget _trophy(int v) {
    final col = v == 2 ? kGold : v == 1 ? kSilver : kMuted;
    return SizedBox(
      width: 50,
      height: 50,
      child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: col.withAlpha(v == 0 ? 20 : 40),
            border: Border.all(color: col.withAlpha(v == 0 ? 60 : 170), width: 1.5),
            boxShadow: v == 2 ? [BoxShadow(color: kGold.withAlpha(90), blurRadius: 14)] : null,
          ),
          child: Icon(v == 0 ? Icons.lock_outline_rounded : Icons.emoji_events_rounded, color: col, size: 24),
        ),
        if (v == 2)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(color: kGreen, shape: BoxShape.circle),
              padding: const EdgeInsets.all(2),
              child: const Icon(Icons.check_rounded, size: 12, color: Colors.black),
            ),
          ),
      ]),
    );
  }

  Widget _card(Ach a) {
    final s = widget.s;
    final v = s.get(a.id);
    final stCol = v == 2 ? kGreen : v == 1 ? kGold : kMuted;
    final stIcon = v == 2 ? Icons.check_circle_rounded : v == 1 ? Icons.timelapse_rounded : Icons.lock_outline_rounded;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GCard(
        accent: v == 2 ? kGreen : null,
        padding: EdgeInsets.zero,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              shape: const Border(),
              collapsedShape: const Border(),
              tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              leading: _trophy(v),
              title: Text(a.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Wrap(spacing: 6, runSpacing: 4, children: [
                  Pill(stateLabels[v], stCol, icon: stIcon),
                  Pill(a.sub, groupColor(a.g), icon: groupIcon(a.g)),
                ]),
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (var k = 0; k < 3; k++)
                        ButtonSegment<int>(value: k, label: Text(stateLabels[k], style: const TextStyle(fontSize: 11))),
                    ],
                    selected: {v},
                    onSelectionChanged: (x) => s.set(a.id, x.first),
                    style: SegmentedButton.styleFrom(
                      backgroundColor: kBg,
                      foregroundColor: kMuted,
                      selectedBackgroundColor: stCol.withAlpha(50),
                      selectedForegroundColor: stCol,
                      side: const BorderSide(color: kBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Descrição oficial, nome em português e passo a passo: PENDENTE DE VERIFICAÇÃO '
                  '(Steam / SteamDB / Exophase). Nenhum requisito foi inventado.',
                  style: TextStyle(color: kMuted, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            decoration: inputDeco('Pesquisar conquista', icon: Icons.search_rounded, hint: true),
            onChanged: (v) => setState(() => q = v),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final e in chips.entries)
              ChoiceChip(
                label: Text(e.value),
                selected: f == e.key,
                showCheckmark: false,
                selectedColor: kGold.withAlpha(45),
                backgroundColor: kCard,
                side: BorderSide(color: f == e.key ? kGold : kBorder),
                labelStyle: TextStyle(color: f == e.key ? kGold : kMuted, fontWeight: FontWeight.w600, fontSize: 12),
                onSelected: (_) => setState(() => f = e.key),
              ),
            DropdownButton<Group?>(
              value: g,
              underline: const SizedBox(),
              dropdownColor: kCard,
              hint: const Text('Categoria'),
              items: [
                const DropdownMenuItem<Group?>(value: null, child: Text('Todas categorias')),
                for (final x in Group.values) DropdownMenuItem<Group?>(value: x, child: Text(groupLabel[x]!)),
              ],
              onChanged: (v) => setState(() => g = v),
            ),
            FilterChip(
              label: const Text('A–Z'),
              selected: az,
              showCheckmark: false,
              selectedColor: kGold.withAlpha(45),
              backgroundColor: kCard,
              side: BorderSide(color: az ? kGold : kBorder),
              labelStyle: TextStyle(color: az ? kGold : kMuted, fontWeight: FontWeight.w600, fontSize: 12),
              onSelected: (v) => setState(() => az = v),
            ),
            Text('${l.length} de ${achievements.length}', style: const TextStyle(color: kMuted, fontSize: 12)),
          ]),
        ]),
      ),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          itemCount: l.length,
          itemBuilder: (_, i) => _card(l[i]),
        ),
      ),
    ]);
  }
}

// ───────────────────────── Checklist ─────────────────────────

class ChecklistPage extends StatelessWidget {
  final Store s;
  const ChecklistPage(this.s, {super.key});

  Widget _catCard(String cat) {
    final col = catColor(cat);
    final l = tasks.where((t) => t.cat == cat).toList();
    final d = l.where((t) => s.get(t.id) == 2).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GCard(
        accent: col,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(cat, style: TextStyle(color: col, fontWeight: FontWeight.w800, fontSize: 16))),
            Pill('$d / ${l.length}', col),
          ]),
          const SizedBox(height: 10),
          GBar(value: d / l.length, color: col, height: 10),
          const SizedBox(height: 6),
          Material(
            type: MaterialType.transparency,
            child: Column(children: [
              for (final t in l)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: col,
                  checkColor: Colors.black,
                  value: s.get(t.id) == 2,
                  title: Text(t.label),
                  onChanged: (v) => s.set(t.id, v == true ? 2 : 0),
                ),
            ]),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext c) => LayoutBuilder(builder: (c, cons) {
        final wide = cons.maxWidth >= 760;
        final cats = tasks.map((t) => t.cat).toSet().toList();
        final cards = [for (final k in cats) _catCard(k)];
        final note = const Padding(
          padding: EdgeInsets.all(4),
          child: Text('Quantidades vêm do briefing e precisam ser conferidas nas fontes. '
              'Lista a completar após verificação.',
              style: TextStyle(color: kMuted, fontSize: 12)),
        );
        return ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
          if (wide)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Column(children: [for (var k = 0; k < cards.length; k += 2) cards[k]])),
              const SizedBox(width: 16),
              Expanded(child: Column(children: [for (var k = 1; k < cards.length; k += 2) cards[k]])),
            ])
          else
            ...cards,
          note,
        ]);
      });
}

// ───────────────────────── Dados (backup + sync) ─────────────────────────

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
    final r = await FilePicker.platform
        .pickFiles(type: FileType.custom, allowedExtensions: ['json'], withData: true);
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
    final backup = GCard(
      accent: kGold,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle('Backup'),
        const Text('Exporte seu progresso em JSON ou restaure a partir de um backup.',
            style: TextStyle(color: kMuted, fontSize: 13)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(onPressed: export, icon: const Icon(Icons.upload_rounded), label: const Text('Exportar JSON')),
          OutlinedButton.icon(onPressed: import, icon: const Icon(Icons.download_rounded), label: const Text('Importar / restaurar')),
          OutlinedButton.icon(onPressed: clear, icon: const Icon(Icons.delete_forever_rounded), label: const Text('Apagar tudo')),
        ]),
      ]),
    );
    final sync = GCard(
      accent: kCyan,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const SectionTitle('Sincronização (Android ↔ Windows)'),
        TextField(
            controller: url,
            decoration: inputDeco('URL do Supabase (https://xxx.supabase.co)'),
            onChanged: (v) => s.setCfg('sync_url', v.trim())),
        const SizedBox(height: 12),
        TextField(
            controller: key,
            obscureText: true,
            decoration: inputDeco('Chave anon'),
            onChanged: (v) => s.setCfg('sync_key', v.trim())),
        const SizedBox(height: 12),
        TextField(
            controller: code,
            decoration: inputDeco('Código de sincronização (igual nos 2 dispositivos)'),
            onChanged: (v) => s.setCfg('sync_code', v.trim())),
        const SizedBox(height: 14),
        FilledButton.icon(
            onPressed: () async => msg(await s.sync()),
            icon: const Icon(Icons.sync_rounded),
            label: const Text('Sincronizar agora')),
      ]),
    );
    return LayoutBuilder(
      builder: (c, cons) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [_split(cons.maxWidth >= 760, [backup, sync])],
      ),
    );
  }
}

// ───────────────────────── Mais ─────────────────────────

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  void open(BuildContext c, String t, String b) => Navigator.push(
      c,
      MaterialPageRoute(
          builder: (_) => Scaffold(
              appBar: AppBar(title: Text(t)),
              body: Padding(padding: const EdgeInsets.all(20), child: Text(b, style: const TextStyle(height: 1.5))))));

  Widget _item(BuildContext c, IconData icon, Color col, String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => open(c, title, body),
          child: GCard(
            accent: col,
            child: Row(children: [
              Icon(icon, color: col),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
              const Icon(Icons.chevron_right_rounded, color: kMuted),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext c) => ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        _item(c, Icons.warning_amber_rounded, kOrange, 'Conquistas Perdíveis',
            'Nenhuma conquista foi classificada como perdível porque isso ainda não foi verificado em fontes confiáveis.\n\nRecomendação geral: faça saves manuais antes de decisões importantes da campanha.'),
        _item(c, Icons.map_rounded, kCyan, 'Mapa de Los Santos',
            'NÃO IMPLEMENTADO: não há coordenadas verificadas nem imagem de mapa licenciada neste pacote. Para não inventar dados, todas as localizações estão pendentes de verificação.'),
        _item(c, Icons.menu_book_rounded, kGold, 'Guias e Estratégias',
            'Guias pendentes de redação com fontes verificadas (SteamDB, Exophase, GTABase, Steam):\nSolid Gold, Baby! • Career Criminal • Kifflom! • Three Man Army • Altruist Acolyte • Wanted: Alive or Alive • Numero Uno • Decorated • Mastermind • Elitist • Masterminds • Cryptozoologist • Location Scout'),
      ]);
}
