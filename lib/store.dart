import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';

class Entry {
  int v; // 0 não iniciada, 1 em andamento, 2 concluída
  int t; // timestamp ms da última alteração
  Entry(this.v, this.t);
  Map<String, dynamic> toJson() => {'v': v, 't': t};
}

class Store extends ChangeNotifier {
  final SharedPreferences _p;
  Map<String, Entry> items = {};
  Store(this._p);

  static Future<Store> load() async {
    final s = Store(await SharedPreferences.getInstance());
    final raw = s._p.getString('progress');
    if (raw != null) s.items = _decode(jsonDecode(raw) as Map);
    return s;
  }

  static Map<String, Entry> _decode(Map m) => m.map((k, e) =>
      MapEntry(k as String, Entry(e['v'] as int, e['t'] as int)));

  int get(String k) => items[k]?.v ?? 0;
  void set(String k, int v) {
    items[k] = Entry(v, DateTime.now().millisecondsSinceEpoch);
    _save();
  }

  void _save() {
    _p.setString('progress', jsonEncode(items));
    notifyListeners();
  }

  int doneIn(Iterable<Ach> l) => l.where((a) => get(a.id) == 2).length;

  String export() =>
      jsonEncode({'app': 'gta5e-tracker', 'version': 1, 'items': items});

  void importJson(String s) {
    final m = jsonDecode(s) as Map;
    if (m['app'] != 'gta5e-tracker') throw const FormatException('Backup inválido');
    items = _decode(m['items'] as Map);
    _save();
  }

  void clear() {
    items = {};
    _save();
  }

  String cfg(String k) => _p.getString(k) ?? '';
  void setCfg(String k, String v) => _p.setString(k, v);

  /// Sincronização via Supabase REST (tabela `progress`, ver README).
  /// Mescla por item: vence o timestamp mais recente.
  Future<String> sync() async {
    final url = cfg('sync_url'), key = cfg('sync_key'), code = cfg('sync_code');
    if (url.isEmpty || key.isEmpty || code.isEmpty) {
      return 'Configure URL, chave e código de sincronização.';
    }
    final h = {
      'apikey': key,
      'Authorization': 'Bearer $key',
      'Content-Type': 'application/json',
    };
    try {
      final r = await http.get(
          Uri.parse('$url/rest/v1/progress?code=eq.$code&select=data'),
          headers: h);
      if (r.statusCode != 200) return 'Erro ao baixar (${r.statusCode}).';
      final rows = jsonDecode(r.body) as List;
      if (rows.isNotEmpty) {
        _decode(rows[0]['data'] as Map).forEach((k, e) {
          final l = items[k];
          if (l == null || e.t > l.t) items[k] = e;
        });
      }
      final w = await http.post(Uri.parse('$url/rest/v1/progress'),
          headers: {...h, 'Prefer': 'resolution=merge-duplicates'},
          body: jsonEncode({'code': code, 'data': items}));
      if (w.statusCode >= 300) return 'Erro ao enviar (${w.statusCode}).';
      _save();
      return 'Sincronizado com sucesso.';
    } catch (_) {
      return 'Sem conexão. O app continua funcionando offline.';
    }
  }
}
