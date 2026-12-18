import json, os, subprocess, sys, tempfile

ROOT = sys.argv[1]
RES = sys.argv[2]
DBS = {"Learning": "SFA.DAS.Learning.Database", "Earnings": "SFA.DAS.Funding.ApprenticeshipEarnings.Database", "EventHub": "SfaEventHub"}

results = json.load(open(RES))
cache = {}

def describe(conn, path):
    key = (conn, path)
    if key in cache:
        return cache[key]
    db = DBS.get(conn or "")
    if not db:
        cache[key] = (None, f"unknown connection {conn}")
        return cache[key]
    raw = open(os.path.join(ROOT, path), "rb").read()
    try:
        sql = raw.decode("utf-8-sig")
    except UnicodeDecodeError:
        sql = raw.decode("cp1252")
    q = sql.replace("'", "''")
    wrapper = ("SET NOCOUNT ON; SELECT ISNULL([name],'') + '|' + ISNULL(CAST([error_number] AS varchar(10)),'') + '|' + ISNULL([error_message],'') "
               f"FROM sys.dm_exec_describe_first_result_set(N'{q}', NULL, 0);")
    with tempfile.NamedTemporaryFile("w", suffix=".sql", delete=False, encoding="utf-8") as f:
        f.write(wrapper)
        tmp = f.name
    out = subprocess.run(["sqlcmd", "-S", ".", "-E", "-C", "-d", db, "-y", "0", "-f", "65001", "-i", tmp],
                         capture_output=True, text=True, encoding="utf-8", errors="replace")
    os.unlink(tmp)
    cols, err = [], None
    for line in out.stdout.splitlines():
        line = line.strip()
        if not line or "|" not in line:
            if line.startswith("Msg"):
                err = line
            continue
        name, num, msg = line.split("|", 2)
        if num:
            err = msg
        elif name:
            cols.append(name)
    if out.stderr.strip() and not err:
        err = out.stderr.strip()[:200]
    cache[key] = (cols, err)
    return cache[key]

for r in results:
    r["sqlIssues"] = []
    for where, conn, path, fields in r["sqls"]:
        cols, err = describe(conn, path)
        fname = os.path.basename(path)
        if err:
            r["sqlIssues"].append(f"{where}: {fname} ({conn}): {err}")
            continue
        low = {c.lower() for c in cols}
        missing = [f for f in fields if f and f.lower() not in low]
        if missing:
            r["sqlIssues"].append(f"{where}: {fname} ({conn}) returns no column {missing} (has {cols})")

json.dump(results, open(RES, "w"), indent=1)
for r in results:
    if r["sqlIssues"]:
        print(r["story"])
        for i in r["sqlIssues"]:
            print("   ", i)
