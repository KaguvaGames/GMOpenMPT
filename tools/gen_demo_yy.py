"""Writes the demo's .yy files and GMOpenMPT.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMOpenMPT_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_om_app')
write(os.path.join(d, 'obj_om_app.yy'), object_yy('obj_om_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_om_demo", "scr_om_pages", "scr_om_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_om_demo', 'rm_om_demo.yy'), room_yy('rm_om_demo', ['obj_om_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMOpenMPT", "extensions/GMOpenMPT/GMOpenMPT.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMOpenMPT_API", "GMOpenMPT_Tools"] + SCRIPTS]
res += [("obj_om_app", "objects/obj_om_app/obj_om_app.yy"), ("rm_om_demo", "rooms/rm_om_demo/rm_om_demo.yy")]
res += [(f, f"fonts/{f}/{f}.yy") for f in ["fnt_om", "fnt_om_mono"]]  # tools/make_fonts.py
files = [(f, n) for f in ["openmpt_demo", "openmpt_test"] for n in sorted(os.listdir(os.path.join(G, 'datafiles', f)))]
write(os.path.join(G, 'GMOpenMPT.yyp'), project_yy('GMOpenMPT', res, ['rm_om_demo'], files))
print('ok', len(res), 'resources')
