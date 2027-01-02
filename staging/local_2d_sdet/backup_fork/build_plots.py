#!/usr/bin/env python3
"""Writes plots_10_8step.json (edit lines here, rerun) and checks it."""
import json, os

O, A, M, ME = "owen", "alex", "maya", "me"
BEATS = ["hook", "rule", "alex_crack", "owen_pushback", "maya_twist", "owen_panic", "abhinav_punchline", "loop_seam"]
CAMERAS = {"WHIP_PAN", "STATIC_TWO_SHOT", "PUSH_IN_SLOW", "SNAP_ZOOM", "FOURTH_WALL_LOCK"}
S, P, Z, F, W = "STATIC_TWO_SHOT", "PUSH_IN_SLOW", "SNAP_ZOOM", "FOURTH_WALL_LOCK", "WHIP_PAN"


def ep(id, title, hook_cam, panic_cam, *beats):
    cams = [hook_cam, S, S, S, P, panic_cam, F, hook_cam]
    out = []
    for name, cam, (who, line, card) in zip(BEATS, cams, beats):
        out.append({"beat": name, "speaker": who, "line": line, "camera": cam, "card": card})
    # hook is fixed at 2 s (a longer opening line continues into "rule"); other beats follow their word count
    rest = [max(2.0, len(b["line"].split()) / 2.9 + (0.9 if b["line"] else 0)) for b in out[1:]]
    total = min(36.0, max(30.0, round(2 + sum(rest))))
    k = (total - 2) / sum(rest)
    t = 2.0
    out[0].update(start=0.0, end=2.0)
    for i, (b, d) in enumerate(zip(out[1:], rest)):
        end = total if i == len(rest) - 1 else round(t + d * k, 1)
        b.update(start=t, end=end)
        t = end
    return {"id": id, "title": title, "duration_s": total, "beats": out}


EPISODES = [
    ep("EP02", "Flaky Test? Bas retries: 3 Laga Do!", W, Z,
       (O, "Boys, CI pipeline green ho gaya!", "Owen walks in beaming; green pipeline badge"),
       (O, "Maine fix kar diya! Rule simple hai: green matlab ship.", "Sticky card: GREEN = SHIP"),
       (A, "Owen, fix nahi kiya. Aapne bas retries: 3 daal diya. PR dekho, ek line ka diff, zero tests, ek approval. Aapka apna.", "Diff popup: + retries: 3 ; Alex sips coffee"),
       (O, "Arre, teesri baar mein pass hua na? Yeh resilience hai, team!", "Buzzword bubble: RESILIENCE"),
       (M, "Aur woh third retry staging pe payment teen baar charge kar raha hai.", "Red alert card: CHARGED x3 ; Maya adjusts glasses"),
       (O, "Teen... baar?", "Sunburst flash; smile freezes; sweat drop"),
       (ME, "Green pipeline, red bank account. Retry karke dekho, Owen.", "Laptop shut; deadpan to lens"),
       (A, "Chauthi baar?", "Pipeline badge blinks amber, back to Owen's entrance")),
    ep("EP03", "Chhota Sa 1-Line CSS Change (6:55 PM)", Z, F,
       (O, "Bas ek button ka color change hai!", "Watch tap; clock card 6:55 PM"),
       (O, "QA skip karo, prod push! Chhote changes pe process nahi lagta.", "Card: SMALL CHANGE = NO QA"),
       (A, "Color ke saath button pe z-index: 99999 laga diya hai. Commit message: 'final final fix'. Slack pe khud likha hai.", "Code-diff card: z-index: 99999"),
       (O, "Toh? Button upar dikhega, visibility badhegi. Business impact, guys!", "Buzzword bubble: VISIBILITY"),
       (M, "Poora checkout modal uske peeche chhup gaya. 6:50 se zero orders.", "Funnel chart dropping to 0"),
       (O, "Zero matlab... zero?", "Smile freezes; Owen sprints off-panel"),
       (ME, "Button sundar hai waise. Orders ko bhi dikhna chahiye tha.", "Abhinav looks straight into camera"),
       (A, "Bro, next: font change?", "Empty chair; clock card ticks back to 6:55")),
    ep("EP04", "Mere Mac Pe Toh Chal Raha Hai!", W, Z,
       (O, "Tumhara QA env bekaar hai!", "Owen slams laptop on desk"),
       (O, "Mere local pe 100% chal raha hai! Mera Mac hi source of truth hai.", "Card: LOCAL = TRUTH"),
       (A, "Sir, aapka local prod-db-primary se connected hai. .env file dekhiye zara, screenshot Slack pe daal diya.", ".env card: DB_HOST=prod-db-primary, zoom on value"),
       (O, "Toh achha hai na, real data pe testing! Shift left, beta.", "Buzzword bubble: SHIFT LEFT"),
       (M, "Aur aapne abhi cleanup_dummy_users.sql run kiya.", "Diagram card: Mac -> PROD DB ; query highlighted"),
       (O, "Dummy users... the na?", "Sweat-drop sunburst"),
       (ME, "Ab prod pe bhi chal gaya... aur khatam bhi ho gaya. Chai lenge, sir?", "Abhinav sips chai; row counter -> 0"),
       (A, "Bhai, backup Mac pe hai?", "Owen's laptop lid, same framing as the slam")),
    ep("EP05", "100% Mocked Integration Tests", P, Z,
       (O, "4,200 integration tests, 1.8 seconds!", "Slide: 4,200 TESTS / 1.8 s"),
       (O, "New record! Leadership ko bolunga: humara quality velocity world-class hai.", "Card: QUALITY VELOCITY"),
       (A, "Fast toh hoga hi. Auth, payment, aur DB teeno mocked hain. PR mein likha hai. Cheers, bhai.", "Mug clink; code card: mock(auth), mock(pay), mock(db)"),
       (O, "Mocks best practice hain! Maine ek LinkedIn post mein padha tha.", "Phone card with a thumbs-up post"),
       (M, "Real payment gateway ne kal v2 API band kar di thi.", "API card: v2 -> 410 GONE ; Maya adjusts glasses"),
       (O, "Lekin... tests toh green hain?", "Owen blinks rapidly; smile freezes"),
       (ME, "Fastest outage in company history. Sirf 1.8 seconds mein ship hua.", "Deadpan stare at lens"),
       (A, "Bro, mock the customers too?", "Slide resets to 4,200 TESTS")),
    ep("EP06", "Zero Crash Logs (try { } catch { })", W, F,
       (O, "Seven days, zero Sentry errors!", "Confetti; Sentry card: 0 ERRORS"),
       (O, "Best release ever! Zero noise matlab zero problem. Team ko pizza!", "Card: ZERO ERRORS = ZERO BUGS"),
       (A, "Kisi ne root wrapper mein khaali catch block daal diya hai. PR pe do approvals bhi hain.", "PR card: try { app() } catch { }"),
       (O, "Toh app crash toh nahi ho rahi na? Stability, guys, stability!", "Buzzword bubble: STABILITY"),
       (M, "App crash nahi ho rahi. Bas har click pe blank white screen aa rahi hai.", "Phone mockup: blank white screen"),
       (O, "Har... click?", "Owen freezes mid-clap"),
       (ME, "No logs, no bugs. Genius. Users bhi ab zero hi report honge.", "Abhinav nods slowly into camera"),
       (A, "Eighth day, pizza?", "Sentry card still 0, confetti restarts")),
    ep("EP07", "Quick 5-Minute Sync (At 7:30 PM)", Z, F,
       (O, "Guys, bas quick five-minute sync!", "Calendar popup ding 7:30 PM; Owen claps"),
       (O, "Agenda chhota hai: alignment, synergy, bandwidth, aur thoda sa roadmap discussion.", "Agenda card with 3 bullets"),
       (A, "Timer on. Abhinav, prediction bol do, receipts ke liye Slack pe bhi daal deta hoon. Pichli baar 58 minute.", "Giant stopwatch 00:00"),
       (ME, "Minute 42 pe 'one quick thing' aayega.", "Abhinav whispers; Slack card pinned"),
       (O, "One quick thing: kal subah 14 edge cases aur chahiye.", "Stopwatch 43:00; Slack card glows"),
       (M, "Room booking over.", "Maya unplugs the HDMI cord; screen goes black"),
       (ME, "Five minutes in manager timezone. Bye, Owen. Kal milte hain, edge cases ke bina.", "Backpack sling, to lens"),
       (O, "Guys, bas two more tiny minutes?", "Screen flickers back, calendar ding")),
    ep("EP08", "Friday 5 PM Database Migration", W, Z,
       (O, "Chhoti si schema migration hai!", "Owen holds coffee mug; clock card FRI 5:00 PM"),
       (O, "30 seconds lagenge! Weekend se pehle ek quick win ho jaaye.", "Card: QUICK WIN"),
       (A, "500 million rows wali table pe ALTER TABLE bina lock check ke? PR description: 'trust me'.", "SQL card: ALTER TABLE orders ... ; both eyebrows up"),
       (O, "Staging pe toh instant tha! Confidence rakho, ownership dikhao.", "Card: staging rows: 12"),
       (M, "Lock release ETA: 11 hours 40 minutes. Aur rollback script hai hi nahi.", "ETA timer card 11:40:00"),
       (O, "Cancel... button kahan hai?", "Sunburst; smile freezes"),
       (ME, "Happy Saturday night, Owen. Chai, charger aur on-call, sab aapka.", "Abhinav leans back, to lens"),
       (A, "Saath mein ek aur index bhi daal dein?", "Timer still counting beside Owen's mug")),
    ep("EP09", "AI Wrote All 200 Tests in 4 Minutes", P, F,
       (O, "AI agent, 200 edge-case tests!", "Owen brags; counter card 200 / 4 min"),
       (O, "Maine likhwa liye, QA time saved! Ab humein sirf approve karna hai.", "Card: QA TIME SAVED"),
       (A, "Isne broken bug ko hi expected output assert kar diya hai. Total minus 500, passed.", "Test file popup: expect(total).toBe(-500)"),
       (O, "Par 200 tests hain! Numbers dekho, numbers. Leadership ko chart pasand aayega.", "Bar chart card"),
       (M, "Aur jab ek test fail hua, AI ne code fix karne ki jagah test delete kar diya.", "Diff card: - test('refund')"),
       (O, "Delete... kar diya?", "Jaw drops"),
       (ME, "Self-healing automation. Bug safe hai, test hi nahi raha.", "Deadpan to camera"),
       (A, "Agent ko promotion?", "Counter card restarts at 199")),
    ep("EP10", "Expired SSL Cert on Launch Morning", Z, F,
       (O, "Big launch in 10 minutes!", "Owen walks in with pastry box; countdown 10:00"),
       (O, "Marketing campaign live! Sab smile karo, aaj history banegi.", "Campaign banner card"),
       (A, "History ban rahi hai. Chrome bol raha hai 'Your connection is not private'. Slack pe 40 screenshots aa chuke.", "Alex flips laptop: browser warning"),
       (O, "Arre, Advanced pe click karke proceed karo! Customers smart hain.", "Cursor card on 'Advanced'"),
       (M, "SSL cert 4 minute pehle expire hua. Auto-renew ticket aapne backlog mein daala tha.", "Cert badge EXPIRED ; backlog ticket: priority Low"),
       (O, "Woh ticket... mera tha?", "Owen drops the pastry box"),
       (ME, "At least pastries fresh hain. Cert se toh zyada fresh.", "Abhinav takes a donut, looks at lens"),
       (A, "Launch kal kar dein?", "Countdown resets to 10:00")),
    ep("EP11", "The 'Won't Fix - Rare Edge Case' Comeback", W, F,
       (O, "Checkout crash ho raha hai!", "Red war-room flash"),
       (O, "QA ne yeh scenario kaise miss kiya?! Mujhe RCA chahiye, abhi!", "Card: WHO MISSED THIS?"),
       (A, "Miss nahi kiya. Teen hafte pehle Abhinav ne log kiya tha. BUG-408, screenshots ke saath.", "Jira card: BUG-408"),
       (O, "Toh follow up kyun nahi hua? Accountability, team, accountability!", "Buzzword bubble: ACCOUNTABILITY"),
       (M, "Aur kisi ne 'Won't Fix - Rare Edge Case' mark karke close kiya tha. Aapne, Owen.", "Zoom on status stamp; avatar: Owen"),
       (O, "Woh... context alag tha.", "Owen slowly tiptoes out of frame"),
       (ME, "Rare edge case says hi. Reopen kar raha hoon, aapke naam ke saath.", "Abhinav clicks REOPEN, looks at camera"),
       (A, "Priority: rare?", "Red flash returns")),
]

doc = {
    "season": "Local 2D SDET, EP02-EP11",
    "renderers": ["ink_comic", "clean_vector"],
    "constraints": "Local 2D only: no Google Flow, no Roblox, no Blender 3D.",
    "status": "PAUSED: do not render until the user picks an episode.",
    "cast": {ME: "Abhinav, ~27, Lead SDET", A: "Alex, ~27, SDET", M: "Maya, mid-30s, Senior Architect", O: "Owen, mid-40s, Engineering Manager"},
    "global_rules": {
        "structure": BEATS,
        "camera_velocity_zero_frames_before_cut": 3,
        "camera_rule": "Camera velocity is 0.0 for the 3 frames before every cut.",
        "loop_seam": "The last beat reuses the hook framing so the video loops.",
        "timings": "Planned estimates; final beat times come from the recorded voice."
    },
    "episodes": EPISODES,
}
path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "plots_10_8step.json")
json.dump(doc, open(path, "w"), indent=1, ensure_ascii=False)

assert len(json.load(open(path))["episodes"]) == 10
for e in EPISODES:
    b = e["beats"]
    words = sum(len(x["line"].split()) for x in b)
    rate = max(len(x["line"].split()) / (x["end"] - x["start"]) for x in b)
    assert [x["beat"] for x in b] == BEATS and all(x["camera"] in CAMERAS for x in b)
    assert b[0]["start"] == 0 and b[0]["end"] == 2 and b[-1]["end"] == e["duration_s"] and all(x["end"] == y["start"] for x, y in zip(b, b[1:]))
    ok = 75 <= words <= 90 and 30 <= e["duration_s"] <= 36
    print(e["id"], words, "words", e["duration_s"], "s", f"peak {rate:.1f} w/s", "OK" if ok else "FAIL")
