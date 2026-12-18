"""Migrate a legacy-created story to draft POST -> approve.

Usage: python migrate_legacy_story.py <story folder> [--achievement]

- Renumbers NN- payload/query files up by one and updates story.json references.
- Writes 01-post-apprenticeship.json mirroring the approval event (dates, prices, ULN, DOB)
  and the first PUT item (aim ref, agreement id, care).
- Inserts the POST step and renames the event step.
- --achievement: sets achievementDate = completionDate on every PUT item that has a completionDate.
"""
import json, os, re, sys

folder = sys.argv[1]
add_achievement = "--achievement" in sys.argv
payloads = os.path.join(folder, "payloads")
story_path = os.path.join(folder, "story.json")


def load(p):
    with open(p, encoding="utf-8-sig") as f:
        return json.load(f)


def save(p, obj):
    with open(p, "w", encoding="utf-8", newline="\n") as f:
        json.dump(obj, f, indent=2, ensure_ascii=False)
        f.write("\n")


story = load(story_path)
steps = story["steps"]
if steps[0].get("type", "").lower() != "event":
    sys.exit(f"{folder}: first step is not an event; already migrated?")

# Renumber files, highest first so nothing is overwritten.
numbered = sorted((f for f in os.listdir(payloads) if re.match(r"^\d\d-", f)), reverse=True)
renames = {}
for f in numbered:
    new = f"{int(f[:2]) + 1:02d}{f[2:]}"
    os.rename(os.path.join(payloads, f), os.path.join(payloads, new))
    renames[f] = new

for item in steps + story.get("assertions", []):
    for key in ("payloadFile", "queryFile"):
        if item.get(key) in renames:
            item[key] = renames[item[key]]

event = load(os.path.join(payloads, steps[0]["payloadFile"]))
put_step = next(s for s in steps if s.get("verb", "").upper() == "PUT")
put_path = os.path.join(payloads, put_step["payloadFile"])
put = load(put_path)
first_op = put["delivery"]["onProgramme"][0]
price = event["PriceEpisodes"][0]
start = event["StartDate"][:10]

learner = dict(put["learner"])
learner_out = {}
for k, v in learner.items():
    learner_out[k] = v
    if k == "dob":
        learner_out["email"] = f"{learner['firstname'].lower()}.{learner['lastname'].lower()}@test.com"

post = {
    "consumerReference": put.get("consumerReference", "testing"),
    "learner": learner_out,
    "delivery": {
        "englishAndMaths": [],
        "onProgramme": [{
            "standardCode": int(event["TrainingCode"]),
            "learnAimRef": first_op.get("learnAimRef", "ZPROG001"),
            "agreementId": first_op.get("agreementId", "123"),
            "startDate": start,
            "expectedEndDate": event["EndDate"][:10],
            "completionDate": None,
            "withdrawalDate": None,
            "pauseDate": None,
            "learningSupport": [],
            "care": first_op.get("care", {"careleaver": False, "employerConsent": False}),
            "aimSequenceNumber": first_op.get("aimSequenceNumber", 1),
            "costs": [{
                "trainingPrice": int(price["TrainingPrice"]),
                "epaoPrice": int(price["EndPointAssessmentPrice"]),
                "fromDate": start,
            }],
            "percentageOfTrainingLeft": 100,
            "isFlexiJob": False,
        }],
    },
}
save(os.path.join(payloads, "01-post-apprenticeship.json"), post)

steps[0]["name"] = "Employer Approves the Draft Apprenticeship"
steps.insert(0, {
    "name": "SLD Creates a Draft Apprenticeship",
    "verb": "POST",
    "route": "/providers/10005077/learners",
    "payloadFile": "01-post-apprenticeship.json",
    "extract": {},
    "delayMs": 3000,
})

if add_achievement:
    changed = False
    for op in put["delivery"]["onProgramme"]:
        if op.get("completionDate") and not op.get("achievementDate"):
            rebuilt = {}
            for k, v in op.items():
                rebuilt[k] = v
                if k == "completionDate":
                    rebuilt["achievementDate"] = v
            op.clear()
            op.update(rebuilt)
            changed = True
    if changed:
        save(put_path, put)

save(story_path, story)
print(f"{folder}: migrated; renamed {len(renames)} files" + ("; achievementDate added" if add_achievement else ""))
