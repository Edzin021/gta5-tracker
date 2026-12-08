#!/usr/bin/env python3
"""Rodar na raiz do projeto, DEPOIS de `flutter create --platforms=android .`
Força compileSdk 36 e garante AGP >= 8.9.1 e Gradle >= 8.11.1."""
import pathlib, re, sys

A = pathlib.Path('android')
MIN_AGP, MIN_GRADLE = (8, 9, 1), (8, 11, 1)
NEW_AGP, NEW_GRADLE = '8.9.1', '8.12'

def ver(s):
    return tuple(int(x) for x in re.findall(r'\d+', s)[:3])

def read(p): return p.read_text(encoding='utf-8')

# 1) compileSdk = 36
done = False
for name in ('app/build.gradle.kts', 'app/build.gradle'):
    p = A / name
    if not p.exists():
        continue
    t = read(p)
    t2, n = re.subn(r'^(\s*)compileSdk(?:Version)?\b\s*=?\s*[^\n]+$',
                    r'\1compileSdk = 36', t, flags=re.M)
    if n:
        p.write_text(t2, encoding='utf-8')
        print(f'{p}: compileSdk -> 36'); done = True
if not done:
    sys.exit('ERRO: linha compileSdk não encontrada em android/app/build.gradle(.kts)')

# 2) Android Gradle Plugin
for name in ('settings.gradle.kts', 'settings.gradle', 'build.gradle.kts', 'build.gradle'):
    p = A / name
    if not p.exists():
        continue
    t = read(p)
    pats = [r'(com\.android\.application["\']\)?\s*version\s*["\'])(\d+\.\d+\.\d+)(["\'])',
            r'(com\.android\.tools\.build:gradle:)(\d+\.\d+\.\d+)()']
    for pat in pats:
        m = re.search(pat, t)
        if m and ver(m.group(2)) < MIN_AGP:
            t = re.sub(pat, lambda m: m.group(1) + NEW_AGP + m.group(3), t)
            p.write_text(t, encoding='utf-8')
            print(f'{p}: AGP {m.group(2)} -> {NEW_AGP}')
        elif m:
            print(f'{p}: AGP {m.group(2)} ok')

# 3) Gradle wrapper
p = A / 'gradle/wrapper/gradle-wrapper.properties'
t = read(p)
m = re.search(r'gradle-(\d+\.\d+(?:\.\d+)?)-(all|bin)\.zip', t)
if m and ver(m.group(1)) < MIN_GRADLE:
    t = t.replace(m.group(0), f'gradle-{NEW_GRADLE}-{m.group(2)}.zip')
    p.write_text(t, encoding='utf-8')
    print(f'{p}: Gradle {m.group(1)} -> {NEW_GRADLE}')
elif m:
    print(f'{p}: Gradle {m.group(1)} ok')
