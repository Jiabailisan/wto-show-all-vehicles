"""Compile the final modded archive with WT-Offline bindings, without running game code."""
import json
import os
from pathlib import Path
import subprocess
import sys

sys.path.insert(0, str(Path(os.environ["WTO_SOURCE"]) / "tools/src"))
from wtotools import gui_check as gui

directory = Path(sys.argv[1])
archive = gui.read_archive(sys.stdin.buffer.read())
native = gui._collect_all_named_imports(archive)
cache = {}
# ReactiveGUI merges these exports through ui_library -> darg_library.
ui = "%rGui/globals/ui_library.nut"
ui_exports = gui._exports_of_module(ui, archive, cache, native)
for spec in ("daRg", "frp", "%globalScripts/sharedEnums.nut", "%sqstd/functools.nut", "%darg/darg_library.nut"):
    ui_exports.update(gui._exports_of_module(spec, archive, cache, native))
ui_exports.update(("min max clamp loc XmbNode XmbContainer hdpx S_HOVER ALIGN_RIGHT ALIGN_BOTTOM "
                   "ROBJ_IMAGE ALIGN_CENTER ROBJ_SOLID FLEX_H FLOW_HORIZONTAL FLOW_VERTICAL "
                   "FLEX_V ROBJ_TEXTAREA SIZE_TO_CONTENT FLEX ROBJ_BOX S_ACTIVE ROBJ_9RECT "
                   "TOVERFLOW_ELLIPSIS KEEP_ASPECT_FIT Behaviors sw Watched Computed flex Picture calc_str_box").split())
gui._exports_of_module("%scripts/dagui_library.nut", archive, cache, native).add("get_dagui_mouse_cursor_pos")
rows = []
for index, name in enumerate(sys.argv[2:]):
    source = archive.files[name].decode("utf-8")
    names, classes = gui._resolve_file_bindings(source, archive, cache, native)
    rows.append("\t".join([str(directory / f"{index}.nut"), name, ",".join(sorted(names)), ",".join(sorted(classes))]))

manifest = directory / "manifest.tsv"
manifest.write_text("\n".join(rows), encoding="utf-8")
harness = gui.HARNESS_SOURCE.replace("__MANIFEST_PATH__", json.dumps(manifest.as_posix()))
for key, path, pattern in [
    ("__CONTROL_MASKS__", "globalscripts/sharedenums.nut", r"\benum\s+CtrlsInGui"),
    ("__LOGIN_MASKS__", "globals/login/loginconsts.nut", r"\benum\s+LOGIN_STATE"),
    ("__QUEUE_MASKS__", "scripts/queue/queuetypebit.nut", r"\breturn\s+freeze\("),
]:
    harness = harness.replace(key, gui._integer_table_literal(archive, path, pattern))
preview = gui._integer_table_literal(archive, "scripts/customization/customizationconsts.nut", r"enum\s+PREVIEW_MODE")
harness = harness.replace("let typeMap = {", "let typeMap = { PREVIEW_MODE = " + preview + ",")
script = directory / "compile.nut"
script.write_text(harness, encoding="utf-8")
proc = subprocess.run([os.environ["WTO_SQ"], str(script)], capture_output=True, text=True)
if (proc.returncode or "COMPILATION_COMPLETE" not in proc.stdout or
        proc.stdout.count("COMPILED ") != len(rows) or "COMPILE_ERROR" in proc.stdout):
    sys.exit(proc.stdout + proc.stderr)
