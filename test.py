"""python test.py : compiles every program with the MetaEditor on this computer and compares the folder with the table in the README.
Needs Windows with MetaTrader 5, no internet and no account. Set METAEDITOR to the path of metaeditor64.exe if it is not found."""
import glob, os, pathlib, re, shutil, subprocess, sys, tempfile

here = pathlib.Path(__file__).resolve().parent
files = sorted(here.glob("*/*.mq5"))
rows = [l for l in (here / "README.md").read_text(encoding="utf-8").splitlines() if l.startswith("| `")]
assert len(files) == len(rows) >= 4, "one row in the README for every program"
for f in files:
    row = next(r for r in rows if f"`{f.relative_to(here).as_posix()}`" in r)
    assert re.search(r"// Guide: (\S+)", f.read_text(encoding="utf-8"))[1] in row, f"{f.name}: the README names another guide"

editor = os.environ.get("METAEDITOR") or next(iter(glob.glob(r"C:\Program Files\*\metaeditor64.exe")), "")
data = next((d for d in glob.glob(os.path.expandvars(r"%APPDATA%\MetaQuotes\Terminal\*\MQL5")) if os.path.exists(d + r"\Include\Trade\Trade.mqh")), "")
if not editor or not data: sys.exit("MetaEditor or the MQL5 folder with the standard library was not found, so nothing was compiled.")
bad = 0
for f in files:
    with tempfile.TemporaryDirectory() as t:
        copy = shutil.copy(f, t); log = pathlib.Path(copy + ".log")
        subprocess.run(f'"{editor}" /compile:"{copy}" /inc:"{data}" /log:"{log}"', timeout=120)
        text = log.read_text(encoding="utf-16", errors="replace") if log.exists() else "no log"
        good = os.path.exists(copy[:-3] + "ex5") and re.search(r"\b0 errors, 0 warnings", text); bad += not good
        print("ok  " if good else "FAIL", f.name, "0 errors, 0 warnings" if good else text[-1500:])
sys.exit(f"{bad} of {len(files)} programs have a problem") if bad else print(f"all {len(files)} programs compiled with 0 errors and 0 warnings")
