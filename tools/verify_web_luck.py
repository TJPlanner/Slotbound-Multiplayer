"""Compare the browser Lua luck backend with the native C reference."""

import ctypes as C
import os
from pathlib import Path
import random
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
DOUBLE = C.c_double
INT = C.c_int
UINT = C.c_uint
ARRAY = C.POINTER(DOUBLE)


class Pity(C.Structure):
    _fields_ = [
        ("missedWaves", DOUBLE), ("currentWave", DOUBLE), ("currentWavePresent", INT),
        ("currentWaveHadSpin", INT), ("currentWaveWon", INT), ("guaranteePending", INT),
    ]


STATE = C.POINTER(Pity)
FUNCTIONS = {
    "SbLuckChance": (DOUBLE, (DOUBLE, DOUBLE, INT, DOUBLE, DOUBLE, ARRAY, UINT)),
    "SbLuckChoose": (UINT, (ARRAY, UINT, ARRAY, UINT, DOUBLE)),
    "SbPityReset": (None, (STATE,)),
    "SbPityImport": (INT, (STATE, DOUBLE, INT, DOUBLE, INT, INT, INT)),
    "SbPityNote": (INT, (STATE, DOUBLE, INT, INT)),
    "SbPityFinish": (INT, (STATE, DOUBLE)),
    "SbPityEligible": (INT, (STATE, DOUBLE, INT, INT)),
    "SbPityForce": (INT, (STATE, DOUBLE, DOUBLE)),
}


def lua(value):
    if isinstance(value, list):
        return "{[0]=" + ",".join(map(lua, value)) + "}"
    if isinstance(value, float) and not abs(value) < float("inf"):
        return "math.huge" if value > 0 else "-math.huge" if value < 0 else "(0/0)"
    return repr(value)


class Comparison:
    def __init__(self, native):
        self.native = native
        self.state = Pity()
        self.script = ["local port = dofile(arg[1])", "local state = {}"]
        self.count = 0
        for name, (result, args) in FUNCTIONS.items():
            function = getattr(native, name)
            function.restype, function.argtypes = result, args

    def compare(self, name, *values):
        is_pity = name.startswith("SbPity")
        native_values = [(DOUBLE * len(value))(*value) if isinstance(value, list) else value for value in values]
        args = [lua(value) for value in values]
        if is_pity:
            native_values.insert(0, C.byref(self.state))
            args.insert(0, "state")
        expected = getattr(self.native, name)(*native_values)
        call = f"port.{name}({','.join(args)})"
        self.count += 1
        label = f"{name} case {self.count}"
        self.script.append(call if expected is None else f'assert({call} == {lua(expected)}, "{label}")')
        if is_pity:
            fields = [f"state[0].{key} == {lua(getattr(self.state, key))}" for key, _ in Pity._fields_]
            self.script.append(f'assert({" and ".join(fields)}, "{label} state")')


def compare_luck(check, rng):
    for _ in range(1500):
        check.compare("SbLuckChance", rng.choice([2, 3, 4]), rng.choice([0, 1, 2.5, 3, 5, 6, 8]),
                      rng.choice([0, 0, 1]), rng.randrange(5), 3, [rng.random() for _ in range(6)], 6)
        weights = [rng.randrange(9) for _ in range(6)]
        candidates = [rng.choice(weights) for _ in range(rng.randrange(1, 15))]
        check.compare("SbLuckChoose", weights, 6, candidates, len(candidates), rng.choice([0, rng.random(), 1]))
    check.compare("SbLuckChance", 2, 5, 0, 0, 3, [0, 0, 0, 0, float("nan"), 0], 6)
    check.compare("SbLuckChoose", [0] * 6, 6, [0, 0], 2, 1)
    check.compare("SbLuckChoose", [1] * 6, 6, [1, -1], 2, 0.5)


def compare_pity(check, rng):
    check.compare("SbPityReset")
    for wave in (4, 5, 6):
        check.compare("SbPityNote", wave, 0, 0)
        check.compare("SbPityFinish", wave)
    check.compare("SbPityEligible", 7, 1, 0)
    check.compare("SbPityEligible", 7, 0, 0)
    check.compare("SbPityForce", 3, 0.25)
    check.compare("SbPityForce", 3, 0.249)
    for _ in range(750):
        check.compare("SbPityReset")
        wave = rng.choice([3.9, 4, 5, 6, 7])
        check.compare("SbPityImport", rng.uniform(-1, 5), rng.randrange(2), wave, 1, 1, rng.randrange(2))
        check.compare("SbPityNote", wave, rng.randrange(2), rng.randrange(2))
        check.compare("SbPityFinish", rng.choice([wave, wave + 1]))
        check.compare("SbPityEligible", wave, rng.randrange(2), rng.randrange(2))
        check.compare("SbPityForce", rng.randrange(-1, 6), rng.choice([0, 0.5, 1, 1.01]))


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(prefix="slotbound-web-luck-") as temp:
        lib = Path(temp) / "slotbound_luck.so"
        subprocess.run([os.environ.get("CC", "cc"), "-fPIC", "-shared",
                        str(ROOT / "native/slotbound_luck.c"), "-lm", "-o", str(lib)], check=True)
        comparison = Comparison(C.CDLL(str(lib)))
        rng = random.Random(2226700)
        compare_luck(comparison, rng)
        compare_pity(comparison, rng)
        subprocess.run([os.environ.get("LUA", "lua5.1"), "-", str(ROOT / "project/src/game/web_luck.lua")],
                       input="\n".join(comparison.script), text=True, check=True)
        print(f"PASS: {comparison.count:,} C/Lua calls, including pity state comparisons")
