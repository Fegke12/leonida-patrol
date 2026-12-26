"""Bundle original alpha modules into one require. Emit insertion offsets privately."""
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]


def bundle():
    chunks = ["local modules = {}"]
    for path in sorted((ROOT / "alpha").glob("*.luau")):
        chunks.extend([f"modules.{path.stem} = (function()", path.read_text("utf8"), "end)()"])
    chunks.append("return function(ctx) return modules.adapter(ctx, modules) end")
    return ("\n".join(chunks) + "\n").encode()


BOOT = """
do
    local ok, session = pcall(function()
        return require("vcpdfr_alpha")({
            C=C, V=V, ui=GameUI, vise=vise, log=log, hint=hint, cite=finish_with_citation,
            duty=function() return on_duty end,
            stop=function() return stop end,
            offered=function() return offer ~= nil end,
            travel=function() return V.respond ~= nil or search ~= nil or V.sp ~= nil end,
            stats=function()
                local rank, threshold = rank_of(xp)
                return {rank=rank, nextXP=threshold, xp=xp, balance=V.pay, rep=V.rep,
                    arrests=arrests, tickets=citations}
            end,
        })
    end)
    if ok then V.alpha=session else log("VCPDFR unavailable: "..tostring(session)) end
end
"""

MENU = """
        if V.alpha then
            duty:add_action("vcpdfr_terminal", "VCPDFR  /  MDT",
                if V.i18n then "Откройте терминал и закройте F4." else "Open terminal, then close F4.",
                function() V.alpha:guard("open") end)
        end
"""

# Only anchors and new code. No complete source files in the distribution.
HOOKS = {
    "scripts/leonida_patrol.luau": [
        ("local function update_hud(me:", BOOT),
        ("    V.update_teleport(me, step)", '    if V.alpha then V.alpha:guard("tick",step) end\n'),
        ("    s.ticketed = true\n    if o.applies", '    if V.alpha then V.alpha:guard("ticket",s,o) end\n'),
        ('    V.note("duty", on)', '    if V.alpha and not on then V.alpha:guard("endShift") end\n'),
        ("        offer_timer = C.CALLOUT_ACCEPT_S", '        if V.alpha then V.alpha:guard("offer",offer) end\n'),
        ("    offer = nil\n    local place = V.offer_place", '    if V.alpha then V.alpha:guard("accept",kind) end\n'),
        ("    if reason == \"shutdown\" then", '    if V.alpha then V.alpha:guard("flush",0,true) end\n'),
    ],
    "scripts/lib/leonida_patrol_hud.luau": [
        ('            part("markers",', '            if V.alpha and V.alpha:panel(Draw) then return end\n')
    ],
    "scripts/lib/leonida_patrol_menu.luau": [
        ('        duty:add_action("duty",', MENU)
    ],
}


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def build(snapshot, data):
    changes = json.loads((data / "changes.json").read_text("utf8"))
    features = {}
    for rel, anchors in HOOKS.items():
        path = snapshot / rel
        if rel.endswith("_hud.luau"):
            path = Path(str(path) + ".ru-preview.bak")
        raw = path.read_bytes()
        original, translated, edits = changes[rel]
        if digest(raw) != original:
            raise ValueError(f"Wrong snapshot for {rel}")
        insert = []
        for marker, code in anchors:
            needle = marker.encode()
            if raw.count(needle) != 1:
                raise ValueError(f"{rel}: ambiguous anchor {marker!r}")
            insert.append([raw.index(needle), 0, code])
        item = {"edits": insert}
        for mode, patch in (("ru", edits), ("en", [])):
            out = raw
            for i, size, text in sorted(insert + patch, reverse=True):
                out = out[:i] + text.encode() + out[i+size:]
            if len(out) > 262144:
                raise ValueError("VISE source limit")
            item[mode] = digest(out)
        features[rel] = item
    (data / "alpha.json").write_text(json.dumps(features, ensure_ascii=False), "utf8")
    (data / "vcpdfr_alpha.luau").write_bytes(bundle())
    manifest = {p.name: digest(p.read_bytes()) for p in data.iterdir() if p.name != "manifest.json"}
    (data / "manifest.json").write_text(json.dumps(manifest), "utf8")


if __name__ == "__main__":
    build(Path(sys.argv[1]), Path(sys.argv[2]))
