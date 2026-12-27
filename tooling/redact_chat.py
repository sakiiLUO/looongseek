"""Redact the chat export before anything from it can be committed.

Usage: python redact_chat.py <chatlab.jsonl> <out.txt> [--lines 160]

The raw export stays outside the repository. What lands in `persona/` is this
redacted sample: phone numbers, mailboxes, QQ numbers, bank/ID numbers and the
third-party names the conversation mentions are replaced with placeholders, so a
persona can be reviewed without exposing anyone.
"""

import json
import re
import sys
from pathlib import Path

PHONE = re.compile(r"(?<!\d)1[3-9]\d{9}(?!\d)")
EMAIL = re.compile(r"[\w.+-]+@[\w-]+\.[\w.]+")
QQ = re.compile(r"(?<!\d)\d{5,11}(?!\d)")
ID = re.compile(r"(?<!\d)\d{17}[\dXx](?!\d)")
CARD = re.compile(r"(?<!\d)\d{16,19}(?!\d)")

# People the export names besides the two speakers. Kept in this file only, never
# in the redacted output.
NAMES = {
    "陈梓琳": "某部长",
    "杨炎": "某老师",
    "hjx": "某同学",
}


def redact(text: str) -> str:
    for name, alias in NAMES.items():
        text = text.replace(name, alias)
    text = ID.sub("[证件号]", text)
    text = CARD.sub("[卡号]", text)
    text = EMAIL.sub("[邮箱]", text)
    text = PHONE.sub("[手机号]", text)
    text = QQ.sub("[数字]", text)
    return text


def main() -> int:
    src, out = Path(sys.argv[1]), Path(sys.argv[2])
    limit = 160
    if "--lines" in sys.argv:
        limit = int(sys.argv[sys.argv.index("--lines") + 1])

    names: dict[str, str] = {}
    rows = []
    for line in src.open(encoding="utf-8"):
        try:
            row = json.loads(line)
        except json.JSONDecodeError:
            continue
        if row.get("_type") == "member":
            names[row.get("platformId", "")] = row.get("accountName") or ""
        elif row.get("_type") == "message":
            content = row.get("content")
            if isinstance(content, list):
                body = " ".join(str(i.get("text", "")) if isinstance(i, dict) else str(i) for i in content)
            else:
                body = str(content or "")
            body = body.strip()
            if body:
                rows.append((names.get(row.get("sender") or "", "对方"), body))

    step = max(1, len(rows) // limit)
    sample = rows[::step][:limit]
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(f"{who}: {redact(body)}" for who, body in sample) + "\n", encoding="utf-8")

    remaining = sum(len(p.findall(out.read_text(encoding="utf-8"))) for p in (PHONE, EMAIL, CARD, ID))
    print(f"{out}: {len(sample)} lines, {remaining} raw identifiers left")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
