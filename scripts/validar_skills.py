#!/usr/bin/env python3
"""Valida las skills: frontmatter, name igual a la carpeta, description y enlaces relativos."""
import pathlib
import re
import sys

raiz = pathlib.Path(__file__).resolve().parent.parent
errores = []

for skill in sorted(p for p in raiz.iterdir() if (p / "SKILL.md").is_file()):
    md = skill / "SKILL.md"
    texto = md.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", texto, re.S)
    if not m:
        errores.append(f"{md}: falta frontmatter")
        continue
    campos = dict(re.findall(r"^(\w+):\s*(.*)$", m.group(1), re.M))
    nombre = campos.get("name", "").strip().strip('"')
    desc = campos.get("description", "").strip().strip('"')
    if nombre != skill.name:
        errores.append(f"{md}: name '{nombre}' no es igual a la carpeta '{skill.name}'")
    if not desc:
        errores.append(f"{md}: falta description")
    elif len(desc) > 1024:
        errores.append(f"{md}: description supera 1024 caracteres")
    for enlace in re.findall(r"\]\((?!https?:|#)([^)#\s]+)", texto):
        if not (skill / enlace).exists():
            errores.append(f"{md}: enlace roto '{enlace}'")

for e in errores:
    print(e)
sys.exit(1 if errores else 0)
