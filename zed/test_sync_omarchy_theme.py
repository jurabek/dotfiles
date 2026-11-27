import importlib.util
import sys
import tomllib
from pathlib import Path

script = Path(__file__).with_name("sync-omarchy-theme.py")
spec = importlib.util.spec_from_file_location("omarchy_zed", script)
module = importlib.util.module_from_spec(spec)
sys.dont_write_bytecode = True
spec.loader.exec_module(module)

colors = tomllib.loads(module.COLORS.read_text())
for mode in ("dark", "light"):
    theme = module.make_theme({**colors, "mode": mode})["themes"][0]
    assert theme["appearance"] == mode
    assert theme["style"]["editor.background"] == colors["background"]
    assert theme["style"]["players"][0]["selection"] == colors["selection"]

spare = {k: v for k, v in colors.items() if k != "orange"}
theme = module.make_theme(spare)["themes"][0]
assert theme["style"]["syntax"]["number"]["color"] == colors["yellow"]
