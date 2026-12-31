"""How a solution in each language is built and run."""
import ctypes
import os
import shutil
import subprocess
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
OUT = os.environ.get("BUILD_HOME") or os.path.join(ROOT, "build", "codeforces")
SHARED = os.path.join(HERE, "shared")
END = ".exe" if os.name == "nt" else ""
FILES = {"tz": "main.tz", "rust": "main.rs", "go": "main.go", "node": "main.js", "cpp": "main.cpp",
         "blood": "main.blood", "rattle": "main.rt"}
RATTLE_HOME = os.environ.get("RATTLE_HOME", "")
# Every library of Rattle with those it stands on.
RATTLE_CRATES = {"core": "", "os": "core", "access": "core,os", "heap": "core,access,os", "global": "core",
                 "alloc": "core,global", "std": "core,access,alloc,global,heap,os"}


def call(words, folder=None):
    done = subprocess.run(words, cwd=folder, stdin=subprocess.DEVNULL, capture_output=True, text=True,
                          encoding="utf8", errors="replace")
    return done.returncode == 0, done.stdout + done.stderr


def folder_of(language):
    return os.path.join(OUT, language)


def prepare(language):
    """What is built once for all the solutions of a language."""
    os.makedirs(folder_of(language), exist_ok=True)
    if language == "rust":
        good, text = call(["rustc", "--edition", "2021", "-C", "opt-level=3", "--crate-type", "rlib", "--crate-name",
                           "shared", "--out-dir", folder_of(language), os.path.join(SHARED, "lib.rs")])
        if not good:
            raise SystemExit(text)
    if language == "cpp":
        good, text = call([os.environ.get("CXX", "clang++"), "-std=c++23", "-O2", "-x", "c++-header", "-o",
                           os.path.join(folder_of(language), "shared.hpp.pch"), os.path.join(SHARED, "shared.hpp")])
        if not good:
            raise SystemExit(text)


def build(language, name, source, is_debug=False):
    """The command that runs the built solution, or none and the message of the compiler."""
    folder = folder_of(language)
    exe = os.path.join(folder, name + END)
    if language == "node":
        return ["node", source], ""
    if os.path.exists(exe):
        os.remove(exe)
    if language == "tz":
        tz = os.environ.get("TZ_EXE") or os.path.join(ROOT, "build", "bin", "tz" + END)
        _, text = call([tz, "build", "--check-counts" if is_debug else "-O", "-o", exe, source])
    elif language == "rust":
        _, text = call(["rustc", "--edition", "2021", "-C", "opt-level=3", "--crate-name", "main", "--extern",
                        "shared=" + os.path.join(folder, "libshared.rlib"), "-o", exe, source])
    elif language == "go":
        _, text = call(["go", "build", "-o", exe, "."], os.path.dirname(source))
    elif language == "cpp":
        _, text = call([os.environ.get("CXX", "clang++"), "-std=c++23", "-O2", "-include-pch",
                        os.path.join(folder, "shared.hpp.pch"), "-o", exe, source])
    elif language == "blood":
        text = build_blood(folder, name, source, exe)
    else:
        crates = [f"{crate}=library/{crate}/src/lib.rt" + ("," + below if below else "")
                  for crate, below in RATTLE_CRATES.items()]
        _, text = call(["build/rattle", "build", "--unproved", "-O3", "--crate-name", "main", "--output", exe,
                        "--library-crates", ",".join(RATTLE_CRATES), *crates,
                        "shared=" + os.path.join(SHARED, "lib.rs") + ",core,std", "main=" + source + ",core,std,shared"],
                       RATTLE_HOME)
    return ([exe], text) if os.path.exists(exe) else (None, text)


def build_blood(folder, name, source, exe):
    """Each solution becomes a package of its own with a copy of the shared file."""
    package = os.path.join(folder, name)
    os.makedirs(package, exist_ok=True)
    with open(os.path.join(package, "package.blood"), "w", encoding="utf8") as file:
        file.write('Package {\n    name: "algorithms"\n}\n')
    for file in ("shared.blood", "series.blood"):
        shutil.copy(os.path.join(SHARED, file), package)
    shutil.copy(source, package)
    entry = ("problem_" if name[0].isdigit() else "") + name.replace("-", "_")
    _, text = call([os.environ.get("BLOOD_EXE", "blood"), "build", entry + ".main", "-o", exe], package)
    shutil.rmtree(package, ignore_errors=True)
    return text


def run(command, given, seconds):
    try:
        done = subprocess.run(command, input=given.encode(), capture_output=True, timeout=seconds)
    except subprocess.TimeoutExpired:
        return None
    return done.returncode, done.stdout.decode("utf8", "replace"), done.stderr.decode("utf8", "replace")


def run_measured(command, given, seconds):
    """As run, and then the time in milliseconds and the most memory the program held at once in megabytes."""
    note = None
    if os.name != "nt":
        # The peak that Linux gives to Python itself also counts the memory of Python, so a small program asks for it.
        number, note = tempfile.mkstemp()
        os.close(number)
        command = ["/usr/bin/time", "-q", "-f", "%M", "-o", note, *command]
    start = time.perf_counter()
    program = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        said, wrong = program.communicate(given.encode(), seconds)
    except subprocess.TimeoutExpired:
        program.kill()
        program.communicate()
        return None
    finally:
        spent = (time.perf_counter() - start) * 1000
        peak = peak_of(program, note)
    return program.returncode, said.decode("utf8", "replace"), wrong.decode("utf8", "replace"), spent, peak


class MemoryCounters(ctypes.Structure):
    _fields_ = [("cb", ctypes.c_uint32), ("PageFaultCount", ctypes.c_uint32), ("PeakWorkingSetSize", ctypes.c_size_t),
                ("WorkingSetSize", ctypes.c_size_t), ("QuotaPeakPagedPoolUsage", ctypes.c_size_t),
                ("QuotaPagedPoolUsage", ctypes.c_size_t), ("QuotaPeakNonPagedPoolUsage", ctypes.c_size_t),
                ("QuotaNonPagedPoolUsage", ctypes.c_size_t), ("PagefileUsage", ctypes.c_size_t),
                ("PeakPagefileUsage", ctypes.c_size_t)]


def peak_of(program, note):
    """The most memory of a program that has ended, in megabytes."""
    if note:
        with open(note, encoding="utf8") as file:
            words = file.read().split()
        os.remove(note)
        return int(words[-1]) / 1024 if words else 0
    counters = MemoryCounters()
    counters.cb = ctypes.sizeof(counters)
    good = ctypes.windll.kernel32.K32GetProcessMemoryInfo(ctypes.c_void_p(int(program._handle)),
                                                          ctypes.byref(counters), counters.cb)
    if not good:
        raise OSError("the memory of the program is not known")
    return counters.PeakWorkingSetSize / 1024 / 1024


def remove(command):
    if command[0] == "node":
        return
    os.remove(command[0])
    # On Windows rustc leaves the debug information beside the program.
    notes = os.path.splitext(command[0])[0] + ".pdb"
    if os.path.exists(notes):
        os.remove(notes)
