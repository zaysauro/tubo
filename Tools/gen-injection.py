#!/usr/bin/env python3
"""Gera Sources/Tubo/InjectionAssets.swift a partir de shared/tubo.css e shared/tubo.js."""
import pathlib

root = pathlib.Path(__file__).resolve().parent.parent
css = (root / "shared" / "tubo.css").read_text(encoding="utf-8")
js = (root / "shared" / "tubo.js").read_text(encoding="utf-8")
for name, text in (("tubo.css", css), ("tubo.js", js)):
    assert '"""##' not in text, f"{name} contém o delimitador do literal Swift"

out = f'''// GERADO por Tools/gen-injection.py a partir de shared/tubo.css e shared/tubo.js.
// Não edite à mão: edite os arquivos em shared/ e rode ./build.sh.
import Foundation

extension Injection {{
    static let css = ##"""
{css}
"""##

    static let scriptTemplate = ##"""
{js}
"""##
}}
'''
target = root / "Sources" / "Tubo" / "InjectionAssets.swift"
target.write_text(out, encoding="utf-8")
print(f"gerado {target.relative_to(root)}")
