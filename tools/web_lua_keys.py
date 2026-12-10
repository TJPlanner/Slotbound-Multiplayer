"""Normalize LuaJIT's UTF-8 table keys for the web runtime's Lua lexer."""

import json
import re


TOKEN = re.compile(
    r"(?P<long>(?:--)?\[(?P<level>=*)\[.*?\](?P=level)\])"
    r"|(?P<comment>--[^\n]*)"
    r"""|(?P<string>"(?:\\[\s\S]|[^"\\])*"|'(?:\\[\s\S]|[^'\\])*')"""
    r"|(?P<name>[A-Za-z_\u0080-\U0010ffff][A-Za-z0-9_\u0080-\U0010ffff]*)"
    r"|\.{2,3}|\S",
    re.DOTALL,
)
ASSIGN = re.compile(r"\s*=(?!=)")


def normalize_table_keys(source, name):
    edits = []
    groups = []
    previous = None
    for token in TOKEN.finditer(source):
        if token.lastgroup == "comment" or token.group("long") and token[0].startswith("--"):
            continue
        if token[0] in ("{", "[", "("):
            groups.append(token[0])
        elif token[0] in ("}", "]", ")") and groups:
            groups.pop()
        if token.lastgroup == "name" and not token[0].isascii():
            key = "[" + json.dumps(token[0], ensure_ascii=False) + "]"
            if previous and previous[0] == ".":
                edits.append((previous.start(), token.end(), source[previous.end():token.start()] + key))
            elif groups and groups[-1] == "{" and previous[0] in ("{", ",", ";") and ASSIGN.match(source, token.end()):
                edits.append((token.start(), token.end(), key))
            else:
                raise ValueError(f"{name}: unsupported non-ASCII Lua identifier {token[0]!r}")
        previous = token
    fragments = []
    end = 0
    for start, stop, replacement in edits:
        fragments.extend((source[end:start], replacement))
        end = stop
    fragments.append(source[end:])
    return "".join(fragments)
