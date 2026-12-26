"""Read-only local audit. Output contains original text. Do not commit the report."""
import argparse
import csv
import json
import re
import sys
from pathlib import Path

import tree_sitter as ts
import tree_sitter_luau

parser = ts.Parser(ts.Language(tree_sitter_luau.language()))
DISPLAY = re.compile(r'(?:hint|banner|\.put|\.text|\.draw_text|\.menu|:add_action|:set_label|:add_menu|:add_toggle|\.action|\.result)$')


def walk(node):
    if node.type == "string":
        yield node
    else:
        for child in node.named_children:
            yield from walk(child)


def audit(raw, catalog):
    tree = parser.parse(raw)
    for node in walk(tree.root_node):
        token = node.text.decode("utf8")[1:-1].strip()
        if node.text.startswith(b'"'):
            try:
                token = json.loads(node.text.decode()).strip()
            except ValueError:
                pass
        if not re.search("[A-Za-z]{2}", token) or token in catalog:
            continue
        parent = node.parent
        label = "candidate"
        while parent:
            if parent.type == "function_definition":
                break
            if parent.type == "function_call":
                name = parent.child_by_field_name("name").text.decode()
                if DISPLAY.search(name):
                    label = "display"
                    break
            parent = parent.parent
        if not re.search(r'[a-zA-Z]{2,}[ !?.:,]| [a-zA-Z]{2,}', token) and label != "display":
            continue
        if "%" in token or node.text.startswith(b"`"):
            label = "dynamic"
        yield node.start_point.row + 1, label, token


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("scripts", type=Path)
    cli.add_argument("dictionary", type=Path)
    args = cli.parse_args()
    pattern = r'^\[("(?:[^"\\]|\\.)*")\]='
    catalog = {json.loads(k) for k in re.findall(pattern, args.dictionary.read_text("utf8"), re.M)}
    if not catalog:
        cli.error("empty dictionary")
    out = csv.writer(sys.stdout)
    out.writerow(["module", "line", "review", "literal"])
    for p in sorted(args.scripts.rglob("*.luau")):
        if p.name.startswith("vcpdfr_"):
            continue
        for row in audit(p.read_bytes(), catalog):
            out.writerow([str(p.relative_to(args.scripts)), *row])


if __name__ == "__main__":
    main()
