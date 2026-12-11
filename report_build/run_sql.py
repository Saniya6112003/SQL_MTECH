"""Runs every query window in queries.txt on MySQL 8.4 (Docker container hr_mysql84)
and stores the statement text and the real server output in sql_results.json."""
import json, re, subprocess, pathlib

HERE = pathlib.Path(__file__).parent
CONTAINER = "hr_mysql84"


def parse_spec(path=HERE / "queries.txt"):
    """Returns a list of tutorials; each has sections; each section has query blocks."""
    tutorials, hidden_pre = [], []
    cur_t = cur_s = cur_q = None
    for raw in path.read_text(encoding="utf8").splitlines():
        if raw.startswith("#") and not raw.startswith("##"):
            continue
        if raw.startswith("## T"):
            cur_t = {"num": int(raw[4:]), "sections": []}
            tutorials.append(cur_t)
            cur_s = cur_q = None
            continue
        if raw.startswith("### "):
            cur_s = {"heading": raw[4:].strip(), "note": "", "blocks": []}
            cur_t["sections"].append(cur_s)
            cur_q = None
            continue
        if raw.startswith("> ") and cur_q is None:
            cur_s["note"] = raw[2:].strip()
            continue
        if raw.startswith("@ "):
            parts = [p.strip() for p in raw[2:].split("|")]
            opts = dict(p.split("=", 1) for p in parts[2:] if "=" in p)
            cur_q = {"width": parts[0], "caption": parts[1], "db": opts.get("db", "company_hr"), "sql": []}
            if cur_t is None:
                hidden_pre.append(cur_q)
            elif cur_s is None:  # hidden block before the first section of a tutorial
                cur_t.setdefault("pre", []).append(cur_q)
            else:
                cur_s["blocks"].append(cur_q)
            continue
        if cur_q is not None:
            cur_q["sql"].append(raw.rstrip())
    for q in all_blocks(tutorials, hidden_pre):
        while q["sql"] and not q["sql"][-1].strip():
            q["sql"].pop()
        q["statements"] = split_statements("\n".join(q["sql"]))
    return tutorials, hidden_pre


def all_blocks(tutorials, hidden_pre):
    yield from hidden_pre
    for t in tutorials:
        yield from t.get("pre", [])
        for s in t["sections"]:
            yield from s["blocks"]


def split_statements(text):
    stmts, buf = [], []
    for line in text.splitlines():
        buf.append(line)
        if line.rstrip().endswith(";"):
            stmts.append("\n".join(buf).strip())
            buf = []
    if "".join(buf).strip():
        stmts.append("\n".join(buf).strip())
    return stmts


def run_block(q):
    sql = "SET time_zone = '+05:30';\n" + "\n".join(q["statements"]) + "\n"
    args = ["docker", "exec", "-i", CONTAINER, "sh", "-c",
            "mysql -uroot -vvv -t -n --force " + ("" if q["db"] == "-" else q["db"]) + " 2>&1"]
    out = subprocess.run(args, input=sql.encode("utf8"), capture_output=True).stdout.decode("utf8")
    out = re.sub(r"\nBye\s*$", "\n", out)
    # chunks: ['', stmt1, output1, stmt2, output2, ...]
    chunks = re.split(r"^-{14}\n(.*?)\n-{14}\n", out, flags=re.S | re.M)
    pairs = [(chunks[i], chunks[i + 1]) for i in range(1, len(chunks) - 1, 2)]
    pairs = pairs[1:]  # drop the SET time_zone statement
    results, k = [], 0
    for stmt in q["statements"]:
        if re.match(r"USE\s+\w+;?$", stmt, re.I):
            results.append({"stmt": stmt, "out": "Database changed"})
            continue
        echoed, body = pairs[k]
        k += 1
        body = re.sub(r" at line \d+:", ":", body).strip("\n")
        results.append({"stmt": stmt, "out": body.rstrip()})
    return results


def main():
    tutorials, hidden_pre = parse_spec()
    n = 0
    for q in all_blocks(tutorials, hidden_pre):
        q["results"] = run_block(q)
        n += 1
        errs = [r for r in q["results"] if r["out"].startswith("ERROR")]
        if errs and "error expected" not in q["caption"]:
            print("UNEXPECTED ERROR in:", q["caption"], "->", errs[0]["out"])
    (HERE / "sql_results.json").write_text(json.dumps({"tutorials": tutorials}, indent=1), encoding="utf8")
    print("blocks run:", n)


if __name__ == "__main__":
    main()
