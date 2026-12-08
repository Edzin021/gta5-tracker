#!/usr/bin/env python3
"""Rodar na raiz do projeto, DEPOIS de `flutter create --platforms=windows .`
Define o título da janela do Windows."""
import pathlib, re, sys
p = pathlib.Path('windows/runner/main.cpp')
t = p.read_text(encoding='utf-8')
# \x2014 = travessão (em dash); escape evita problemas de codificação no MSVC
new = 'L"GTA V Enhanced \\x2014 Platinum Tracker"'
t2, n = re.subn(r'L"gta5e_tracker"', lambda m: new, t)
if n == 0:
    sys.exit('ERRO: título L"gta5e_tracker" não encontrado em windows/runner/main.cpp')
p.write_text(t2, encoding='utf-8')
print(f'{p}: título da janela definido ({n} ocorrência)')
