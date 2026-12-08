import 'package:flutter_test/flutter_test.dart';
import 'package:gta5e_tracker/data.dart';

void main() {
  test('77 conquistas únicas: 33 + 10 + 34', () {
    expect(achievements.length, 77);
    expect(achievements.where((a) => a.g == Group.story).length, 33);
    expect(achievements.where((a) => a.g == Group.director).length, 10);
    expect(achievements.where((a) => a.g == Group.online).length, 34);
    expect(achievements.map((a) => a.name).toSet().length, 77);
    expect(achievements.map((a) => a.id).toSet().length, 77);
  });
}
