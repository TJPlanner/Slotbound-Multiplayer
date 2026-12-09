"""全面校验重构后原生高级 Lua 源码工程的编译正确性、边界语义与原始字节码递归表等价性。"""
from __future__ import annotations

import argparse
import ctypes
import json
import pathlib
import re
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]


def load_lua_dll(dll_path: pathlib.Path):
    dll = ctypes.CDLL(str(dll_path))
    dll.luaL_newstate.restype = ctypes.c_void_p
    dll.luaL_openlibs.argtypes = [ctypes.c_void_p]
    dll.luaL_loadfile.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    dll.luaL_loadfile.restype = ctypes.c_int
    dll.luaL_loadbuffer.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t, ctypes.c_char_p]
    dll.luaL_loadbuffer.restype = ctypes.c_int
    dll.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    dll.luaL_loadstring.restype = ctypes.c_int
    dll.lua_pcall.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int]
    dll.lua_pcall.restype = ctypes.c_int
    dll.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p]
    dll.lua_tolstring.restype = ctypes.c_char_p
    dll.lua_settop.argtypes = [ctypes.c_void_p, ctypes.c_int]
    dll.lua_close.argtypes = [ctypes.c_void_p]
    return dll


def run_lua(dll, code: str) -> str:
    L = dll.luaL_newstate()
    dll.luaL_openlibs(L)
    if dll.luaL_loadstring(L, code.encode("utf-8")) != 0:
        err = dll.lua_tolstring(L, -1, None).decode("utf-8", errors="replace")
        dll.lua_close(L)
        raise RuntimeError(f"Lua compile error: {err}")
    if dll.lua_pcall(L, 0, 1, 0) != 0:
        err = dll.lua_tolstring(L, -1, None).decode("utf-8", errors="replace")
        dll.lua_close(L)
        raise RuntimeError(f"Lua runtime error: {err}")
    res = dll.lua_tolstring(L, -1, None)
    out = res.decode("utf-8", errors="replace") if res else ""
    dll.lua_close(L)
    return out


def check_compile(dll, project_dir: pathlib.Path) -> dict:
    lua_files = sorted(project_dir.rglob("*.lua"))
    L = dll.luaL_newstate()
    passed, failed = 0, []
    total_bytes, total_lines, total_gotos, reg_vm_refs, box_refs = 0, 0, 0, 0, 0
    opaque_pat = re.compile(r"\b(?:var|arg|iter)_\d+_\d+\b")
    opaque_hits = []
    for f in lua_files:
        raw = f.read_bytes()
        txt = raw.decode("utf-8")
        total_bytes += len(raw)
        total_lines += raw.count(b"\n") + 1
        total_gotos += len(re.findall(r"\bgoto\s+", txt))
        if "register_runtime" in txt:
            reg_vm_refs += 1
        box_refs += len(re.findall(r"\b_L_\d+\b", txt))
        om = opaque_pat.findall(txt)
        if om:
            opaque_hits.append((str(f.relative_to(project_dir)).replace("\\", "/"), len(om)))
        chunk_name = ("@" + str(f.relative_to(project_dir)).replace("\\", "/")).encode("utf-8")
        rc = dll.luaL_loadbuffer(L, raw, len(raw), chunk_name)
        if rc == 0:
            passed += 1
        else:
            err = dll.lua_tolstring(L, -1, None).decode("utf-8", errors="replace")
            failed.append({"file": str(f.relative_to(project_dir)), "error": err})
        dll.lua_settop(L, 0)
    dll.lua_close(L)
    if failed:
        raise RuntimeError(f"Compile failed for {len(failed)} files: {failed[:5]}")
    if reg_vm_refs > 0:
        raise RuntimeError(f"Unexpected register_runtime references found in {reg_vm_refs} files")
    if box_refs > 0:
        raise RuntimeError(f"Unexpected _L_* box table references found: {box_refs}")
    if opaque_hits:
        raise RuntimeError(f"Residual opaque machine variables found in {len(opaque_hits)} files: {opaque_hits[:8]}")
    print(f"[PASS] LuaJIT 2.1 compile check: {passed}/{len(lua_files)} files, "
          f"{total_bytes/1024/1024:.2f} MB, {total_lines:,} lines, gotos={total_gotos}, "
          f"register_vm=0, _L_box=0, opaque_vars=0")
    return {
        "files": len(lua_files),
        "passed": passed,
        "failed": 0,
        "total_bytes": total_bytes,
        "total_lines": total_lines,
        "total_gotos": total_gotos,
        "register_vm_refs": reg_vm_refs,
        "box_refs": box_refs,
        "opaque_vars": 0,
    }


def check_edge_and_fixture(dll, dec_exe: pathlib.Path, fixture_luac: pathlib.Path) -> dict:
    edge_src = r"""
local nan = 0/0
local function t_lt(a, b) if a < b then return "T" else return "F" end end
local function t_le(a, b) if a <= b then return "T" else return "F" end end
local function t_gt(a, b) if a > b then return "T" else return "F" end end
local function t_ge(a, b) if a >= b then return "T" else return "F" end end
local function t_nlt(a, b) if not (a < b) then return "T" else return "F" end end
local function t_nle(a, b) if not (a <= b) then return "T" else return "F" end end
local function tailrec(n) if n <= 0 then return 42 end return tailrec(n - 1) end
local function multi() return 10, nil, 30 end
local t1 = { multi() }
local t2 = { (multi()) }
return table.concat({
  "lt="..t_lt(nan, 1), "le="..t_le(nan, 1), "gt="..t_gt(nan, 1), "ge="..t_ge(nan, 1),
  "nlt="..t_nlt(nan, 1), "nle="..t_nle(nan, 1),
  "tail="..tostring(tailrec(5000)),
  "t1="..tostring(t1[1])..","..tostring(t1[2])..","..tostring(t1[3]),
  "t2="..tostring(t2[1])..","..tostring(t2[2])..","..tostring(t2[3]),
}, "|")
"""
    with tempfile.TemporaryDirectory() as td:
        tdp = pathlib.Path(td)
        bc = tdp / "edge.lua"
        outd = tdp / "out"
        outd.mkdir()
        orig_out = run_lua(dll, f"local fn=assert(loadstring({edge_src!r})); local f=assert(io.open({str(bc)!r},'wb')); f:write(string.dump(fn,true)); f:close(); return fn()")
        subprocess.run([str(dec_exe), str(bc), "-o", str(outd), "-s", "-f", "-i"], check=True, stdout=subprocess.DEVNULL)
        dec_out = run_lua(dll, f"return assert(loadfile({str(outd / 'edge.lua')!r}))()")
        assert orig_out == dec_out, f"Edge mismatch: orig={orig_out} vs dec={dec_out}"

        fix_dir = tdp / "fix"
        fix_dir.mkdir()
        subprocess.run([str(dec_exe), str(fixture_luac), "-o", str(fix_dir), "-s", "-f", "-i"], check=True, stdout=subprocess.DEVNULL)
        fix_lua = fix_dir / "fixture.lua"
        fix_res = run_lua(dll, f"""
        local a = assert(loadfile({str(fixture_luac)!r}))()
        local b = assert(loadfile({str(fix_lua)!r}))()
        local function eq(x, y, p, seen)
            if type(x) ~= type(y) then error(p..": type "..type(x).."/"..type(y)) end
            if type(x) == "function" then return end
            if type(x) ~= "table" then assert(x == y or (x ~= x and y ~= y), p); return end
            seen = seen or {{}}; if seen[x] then return end; seen[x] = true
            for k, v in pairs(x) do eq(v, y[k], p.."."..tostring(k), seen) end
            for k in pairs(y) do assert(x[k] ~= nil, p..": extra "..tostring(k)) end
        end
        for i = 1, 500 do eq(a.run(i), b.run(i), "seed "..i) end
        return "500"
        """)
        assert fix_res == "500"
    print("[PASS] Edge cases (NaN 6-way cmp, 5000-depth tailrec, multres) + 500 fixture seeds: 100% matched")
    return {"edge_cases_passed": True, "fixture_seeds_passed": 500}


def check_module_tables(dll, orig_dir: pathlib.Path, project_dir: pathlib.Path) -> dict:
    lua_code = f"""
local orig_root = {str(orig_dir) + chr(92)!r}
local dec_root  = {str(project_dir) + chr(92)!r}
local function deep_eq(a, b, path, seen)
    if type(a) ~= type(b) then return false, path .. ": type " .. type(a) .. " vs " .. type(b) end
    if type(a) == "function" or type(a) == "userdata" or type(a) == "thread" then return true end
    if type(a) ~= "table" then
        if a ~= b and not (a ~= a and b ~= b) then
            return false, path .. ": val " .. tostring(a) .. " vs " .. tostring(b)
        end
        return true
    end
    seen = seen or {{}}; if seen[a] then return true end; seen[a] = true
    for k, v in pairs(a) do
        local ok, err = deep_eq(v, b[k], path .. "." .. tostring(k), seen)
        if not ok then return false, err end
    end
    for k in pairs(b) do
        if a[k] == nil then return false, path .. ": extra key " .. tostring(k) end
    end
    return true
end
local function load_iso(base, mod)
    local saved = {{}}; for k, v in pairs(package.loaded) do saved[k] = v end
    local old = package.path
    package.path = base .. "?.lua;" .. base .. "?\\\\init.lua;" .. old
    for k in pairs(package.loaded) do if k:match("^src%.") then package.loaded[k] = nil end end
    local ok, res = pcall(require, mod)
    package.path = old
    for k in pairs(package.loaded) do if k:match("^src%.") then package.loaded[k] = nil end end
    for k, v in pairs(saved) do package.loaded[k] = v end
    return ok, res
end
local mods = {{
    "src.data.constants", "src.data.awakening", "src.data.asset2", "src.data.skill",
    "src.data.faction", "src.data.randomoption", "src.data.safe_lua_table", "src.data.font_resolver",
    "src.game.promotion_stats", "src.game.machines", "src.game.alpha_ray_glow", "src.game.postprocess",
    "src.game.power", "src.game.sim", "src.game.run_save", "src.game.discovery",
    "src.game.bossSkill", "src.game.enemy_skills", "src.game.projectiles", "src.game.unit_abilities",
    "src.game.combat", "src.ui.effects", "src.ui.flow", "src.ui.imprint",
    "src.ui.widgets", "src.ui.controller", "src.ui.screen", "src.ui.endless_look",
    "src.ui.ranking", "src.ui.achievements", "src.ui.tooltip", "src.ui.tutorial", "src.ui.render2"
}}
local matched = 0
for _, m in ipairs(mods) do
    local oka, ra = load_iso(orig_root, m)
    local okb, rb = load_iso(dec_root, m)
    assert(oka and okb, m .. " load failed: orig=" .. tostring(ra) .. " dec=" .. tostring(rb))
    local eq, err = deep_eq(ra, rb, m)
    assert(eq, m .. " diff: " .. tostring(err))
    matched = matched + 1
end
return tostring(matched)
"""
    matched = int(run_lua(dll, lua_code))
    print(f"[PASS] Recursive table & export comparison vs original bytecode: {matched}/33 modules 100% matched")
    return {"modules_deep_matched": matched}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project", type=pathlib.Path, default=ROOT / "project")
    parser.add_argument("--runtime", type=pathlib.Path, default=ROOT / "runtime/love-11.5-win64")
    parser.add_argument("--skip-bytecode-diff", action="store_true")
    parser.add_argument("--report", type=pathlib.Path, default=None)
    args = parser.parse_args()

    dll = load_lua_dll(args.runtime / "lua51.dll")
    summary = {"compile": check_compile(dll, args.project)}
    if not args.skip_bytecode_diff:
        dec_exe = ROOT / "tools/vendor/luajit-decompiler-v2/luajit-decompiler-v2.exe"
        fixture = ROOT / "analysis/fixture.luac"
        if dec_exe.exists() and fixture.exists():
            summary["decompiler"] = check_edge_and_fixture(dll, dec_exe, fixture)
        orig_dir = ROOT / "recovered_original"
        if orig_dir.exists():
            summary["table_diff"] = check_module_tables(dll, orig_dir, args.project)
    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(json.dumps(summary, ensure_ascii=False, indent=2), encoding="utf-8")
