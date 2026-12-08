# GTA V Enhanced — Platinum Tracker (Flutter: Android + Windows)

Base única em Dart. Offline-first (shared_preferences), backup JSON, sync opcional via Supabase.

## Gerar os instaladores

### A) GitHub Actions (mais fácil, não exige instalar nada)
1. Crie um repositório e envie esta pasta (commit com lib/, pubspec.yaml, test/, installer/, .github/).
2. Aba **Actions → build → Run workflow**.
3. Baixe os artefatos: `apk` (app-release.apk) e `windows-installer` (GTA5E_Tracker_Setup.exe).

### B) Android local
Pré-requisitos: Flutter SDK, Android Studio/SDK, JDK 17.
```
flutter create --platforms=android --project-name gta5e_tracker .
rm test/widget_test.dart      # gerado pelo create; se lib/main.dart ou pubspec.yaml foram sobrescritos, restaure os do pacote
# adicione em android/app/src/main/AndroidManifest.xml, antes de <application>:
#   <uses-permission android:name="android.permission.INTERNET"/>
flutter pub get && flutter test
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```
(Para Play Store é preciso assinar com keystore própria; para uso pessoal o APK basta.)

### C) Windows local (precisa ser Windows 10/11)
Pré-requisitos: Flutter SDK, Visual Studio 2022 com "Desenvolvimento para desktop com C++", Inno Setup 6.
```
flutter create --platforms=windows --project-name gta5e_tracker .
flutter pub get
flutter build windows --release
"C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer\setup.iss   # gera dist\GTA5E_Tracker_Setup.exe
```
O executável solto fica em `build\windows\x64\runner\Release\gta5e_tracker.exe`.

## Sincronização (opcional)
1. Crie um projeto grátis em supabase.com. 2. No SQL Editor:
```sql
create table progress (code text primary key, data jsonb not null);
alter table progress enable row level security;
create policy "open" on progress for all using (true) with check (true);
```
3. No app: aba **Dados** → URL do projeto, chave `anon` e um código secreto igual nos dois aparelhos → **Sincronizar agora**.
Mescla por item; vence a alteração mais recente. A política acima é aberta: use um código longo e difícil de adivinhar.
"Apagar tudo" é revertido na próxima sincronização (os dados remotos voltam).

## Estado atual
Implementado: 77 conquistas (33/10/34, validadas em `test/data_test.dart`), 3 estados, busca, filtros, A–Z,
painel de progresso, checklist salva, exportar/importar/apagar com confirmação, sync, instalador, CI.
**Pendente de verificação** (não inventado): descrições oficiais, nomes em português, passo a passo, conquistas perdíveis,
guias, mapa interativo e coordenadas, página dedicada do Online (golpes, jogadores), números das tarefas.
