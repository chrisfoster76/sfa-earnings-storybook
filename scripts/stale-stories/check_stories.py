import json, os, re, sys, subprocess, glob

ROOT = sys.argv[1]
OUT = sys.argv[2]

ROUTES = [
    ("GET", "providers/{}/academicyears/{}/learners"),
    ("GET", "learners/providers/{}/academicyears/{}/learners"),
    ("GET", "providers/{}/apprenticeships/learners"),
    ("POST", "providers/{}/learners"),
    ("POST", "providers/{}/apprenticeships"),
    ("PUT", "providers/{}/learning/{}"),
    ("PUT", "providers/{}/apprenticeships/{}"),
    ("DELETE", "providers/{}/learning/{}"),
    ("DELETE", "providers/{}/apprenticeships/{}"),
    ("GET", "learners/providers/{}/collectionperiod/{}/{}/fm36data"),
    ("GET", "providers/{}/fm36data"),
    ("GET", "reference-data/providers/{}"),
    ("GET", "reference-data/providers"),
    ("POST", "providers/{}/shortcourses"),
    ("GET", "providers/{}/academicyears/{}/shortcourses"),
    ("GET", "providers/{}/shortcourses/learners"),
    ("GET", "providers/{}/collectionperiods/{}/{}/shortcourses"),
    ("GET", "providers/{}/shortcourses/earnings"),
    ("DELETE", "providers/{}/shortcourses/{}"),
    ("PUT", "providers/{}/shortcourses/{}"),
]

ACE = {"apprenticeshipid","standarduid","trainingcourseversion","trainingcourseoption","agreedon","createdon","uln","providerid","accountid","accountlegalentityid","accountlegalentitypublichashedid","legalentityname","startdate","enddate","priceepisodes","trainingtype","deliverymodel","trainingcode","transfersenderid","apprenticeshipemployertypeonapproval","continuationofid","dateofbirth","actualstartdate","firstname","lastname","apprenticeshiphashedid","learnerdataid","learningtype","isonflexipaymentpilot"}
PE = {"fromdate","todate","cost","trainingprice","endpointassessmentprice"}
LCE = {"learningkey","apprenticeshipid","changes","prices","reason"}
LCE_CHANGE = {"changetype","approvalstatus","data"}
LCE_DATA = {"old","new"}
LCE_PRICE = {"trainingprice","assessmentprice","effectivefrom"}
ENUMS = {"trainingtype": {"standard","framework"}, "deliverymodel": {"regular","portableflexijob","flexijobagency"},
         "apprenticeshipemployertypeonapproval": {"levy","nonlevy"}, "learningtype": {"apprenticeship","foundationapprenticeship","apprenticeshipunit"}}

def norm_route(r):
    r = r.split("?")[0].strip("/").lower()
    r = re.sub(r"\{[^}]+\}", "{}", r)
    return r

def route_ok(verb, route):
    parts = norm_route(route).split("/")
    for v, pat in ROUTES:
        if v != verb.upper():
            continue
        pp = pat.split("/")
        if len(pp) != len(parts):
            continue
        if all(a == "{}" or a == b or b == "{}" for a, b in zip(pp, parts)):
            return True
    return False

def keys_unknown(obj, allowed, prefix=""):
    bad = []
    if isinstance(obj, dict):
        for k in obj:
            if k.lower() not in allowed:
                bad.append(prefix + k)
    return bad

def load_json_lenient(path):
    txt = open(path, encoding="utf-8-sig").read()
    try:
        return json.loads(txt), None
    except Exception:
        # templated values like {x} unquoted
        t2 = re.sub(r"(?<![\"\w])\{(\w+)\}(?![\"\w])", r'"__\1__"', txt)
        try:
            return json.loads(t2), None
        except Exception as e:
            return None, str(e)

def check_event(etype, payload):
    issues = []
    short = etype.split(".")[-1]
    if short not in ("ApprenticeshipCreatedEvent", "LearningChangeApprovedEvent", "LearningChangeRejectedEvent"):
        return [f"event type {short} not publishable by Event Hub"]
    if not isinstance(payload, dict):
        return ["event payload not an object"]
    if short == "ApprenticeshipCreatedEvent":
        bad = keys_unknown(payload, ACE)
        for pe in payload.get("PriceEpisodes", payload.get("priceEpisodes", [])) or []:
            bad += keys_unknown(pe, PE, "PriceEpisodes.")
        for k, v in payload.items():
            if k.lower() in ENUMS and isinstance(v, str) and not v.startswith("__") and v.lower() not in ENUMS[k.lower()]:
                issues.append(f"bad enum {k}={v}")
    else:
        bad = keys_unknown(payload, LCE)
        for c in payload.get("Changes", payload.get("changes", [])) or []:
            bad += keys_unknown(c, LCE_CHANGE, "Changes.")
            d = c.get("Data", c.get("data"))
            if isinstance(d, dict):
                bad += keys_unknown(d, LCE_DATA, "Changes.Data.")
        for p in payload.get("Prices", payload.get("prices", [])) or []:
            bad += keys_unknown(p, LCE_PRICE, "Prices.")
    if bad:
        issues.append(f"{short}: properties Event Hub rejects: {', '.join(sorted(set(bad)))}")
    return issues

def gi(d, k):
    for kk, v in d.items():
        if kk.lower() == k.lower():
            return v
    return None

results = []
for sj in sorted(glob.glob(os.path.join(ROOT, "stories", "**", "story.json"), recursive=True)):
    folder = os.path.dirname(sj)
    rel = os.path.relpath(folder, os.path.join(ROOT, "stories")).replace("\\", "/")
    issues, notes, sqls = [], [], []
    try:
        raw = open(sj, "rb").read()
        try:
            story = json.loads(raw.decode("utf-8-sig"))
        except UnicodeDecodeError:
            story = json.loads(raw.decode("cp1252"))
            notes.append("story.json is cp1252, not UTF-8 (loads, but name shows a garbled dash)")
    except Exception as e:
        results.append({"story": rel, "issues": [f"story.json does not parse: {e}"], "notes": [], "sqls": []})
        continue
    steps = story.get("steps", [])
    seen_post = False
    seen_ace = False
    legacy_first = False
    starts = []
    for i, s in enumerate(steps, 1):
        if s.get("disabled"):
            continue
        typ = (s.get("type") or "Http").lower()
        pf = s.get("payloadFile")
        payload = None
        if pf:
            p = os.path.join(folder, "payloads", pf)
            if not os.path.exists(p):
                issues.append(f"step {i}: payload file missing: {pf}")
            else:
                payload, err = load_json_lenient(p)
                if err and typ != "sql":
                    issues.append(f"step {i}: payload {pf} not valid JSON ({err[:60]})")
        elif s.get("body") is not None:
            payload = s.get("body")
        qf = s.get("queryFile")
        if qf:
            p = os.path.join(folder, "payloads", qf)
            if not os.path.exists(p):
                issues.append(f"step {i}: query file missing: {qf}")
            else:
                sqls.append((f"step {i}", s.get("connectionName"), p, list((s.get("extract") or {}).values())))
        if typ == "http":
            verb, route = s.get("verb", ""), s.get("route", "")
            if not route.startswith("http") and not route_ok(verb, route):
                issues.append(f"step {i}: no outer API route for {verb} {route}")
            r = norm_route(route)
            if verb.upper() == "POST" and r.endswith("/shortcourses"):
                seen_post = True
            if verb.upper() == "POST" and r.endswith(("/learners", "/apprenticeships")):
                seen_post = True
                if isinstance(payload, dict):
                    for op in (gi(gi(payload, "delivery") or {}, "onProgramme") or []):
                        sd = gi(op, "startDate")
                        if sd: starts.append(str(sd)[:10])
            if verb.upper() == "PUT" and ("/learning/" in route or "/apprenticeships/" in route) and isinstance(payload, dict):
                ops = gi(gi(payload, "delivery") or {}, "onProgramme") or []
                if ops and not seen_ace and any(gi(op, "isFlexiJob") is None for op in ops):
                    issues.append(f"step {i}: apprenticeship PUT before any approval with onProgramme lacking isFlexiJob (500 in LearnerDataEventMapper)")
                if any(gi(op, "completionDate") and not gi(op, "achievementDate") for op in ops):
                    notes.append(f"step {i}: PUT has completionDate but no achievementDate")
        elif typ == "event":
            et = s.get("eventType") or ""
            if payload is not None:
                issues += [f"step {i}: {x}" for x in check_event(et, payload)]
            if et.endswith("ApprenticeshipCreatedEvent"):
                if not seen_post and not seen_ace:
                    legacy_first = True
                    if isinstance(payload, dict):
                        sd = gi(payload, "StartDate") or gi(payload, "ActualStartDate")
                        if sd: starts.append(str(sd)[:10])
                seen_ace = True
    for j, a in enumerate(story.get("assertions", []), 1):
        qf = a.get("queryFile")
        if qf:
            p = os.path.join(folder, "payloads", qf)
            if not os.path.exists(p):
                issues.append(f"assertion {j}: query file missing: {qf}")
            else:
                sqls.append((f"assertion {j}", a.get("connectionName"), p, ["Count"] if isinstance(a.get("expected"), str) else [e.get("field") for e in (a.get("expected") or [])]))
        exp = a.get("expected")

    earnings_asserts = sum(1 for a in story.get("assertions", []) if (a.get("connectionName") or "") == "Earnings")
    try:
        last = subprocess.run(["git", "log", "-1", "--format=%cs", "--", folder], cwd=ROOT, capture_output=True, text=True).stdout.strip()
    except Exception:
        last = ""
    results.append({"story": rel, "issues": issues, "notes": notes, "legacyFirst": legacy_first,
                    "earningsAsserts": earnings_asserts, "assertions": len(story.get("assertions", [])),
                    "starts": sorted(set(starts)), "lastCommit": last, "tags": story.get("tags", []),
                    "sqls": [(w, c, os.path.relpath(p, ROOT), f) for w, c, p, f in sqls]})

json.dump(results, open(OUT, "w"), indent=1)
print(len(results), "stories")
