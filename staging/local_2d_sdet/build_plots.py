#!/usr/bin/env python3
"""Rebuilds plots_10_8step.json from backup_peer/ (the earlier plan: schema, camera spec, aliases, loop seams)
plus this session's lines, cast and cameras. Edit PLOTS below and rerun. text = captions only; visual = never captioned.
A trailing * marks a newly written line (source: derived)."""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))
BEATS = ["hook_0_2s", "rule", "alex_crack", "owen_pushback", "maya_twist", "panic_beat", "abhinav_verdict"]
WHO = ["owen", "owen", "alex", "owen", "maya", "owen", "me"]
RATE = 2.62          # words per spoken second, measured on staging/character_intros/audio/*_hinglish
PANIC_S, LOOP_S = 1.2, 1.5
W, Z, P, S, F = "WHIP_PAN", "SNAP_ZOOM", "PUSH_IN_SLOW", "STATIC_TWO_SHOT", "FOURTH_WALL_LOCK"

# id: (title, hook camera, panic camera, [(line, visual) x 7])
PLOTS = {
 "s1-01": ("Flaky Test? Bas retries: 3 Laga Do!", W, Z, [
  ("Boys, CI pipeline green ho gaya!", "Owen walks in beaming; green pipeline badge"),
  ("Maine fix kar diya! Teen baar retry kiya, sab green. Rule simple hai: green matlab ship.*", "Sticky card: GREEN = SHIP"),
  ("Owen, fix nahi kiya. Aapne bas retries: 3 daal diya. Bug abhi bhi wahi hai, PR dekho: ek line ka diff, zero tests.", "Diff popup: + retries: 3 ; Alex sips coffee"),
  ("Retry kar do, chhota sa flake hai. Teesri baar mein pass hua na? Yeh resilience hai, team!*", "Bubble: RESILIENCE"),
  ("Aur woh third retry staging pe payment teen baar charge kar raha hai.", "Red alert card: CHARGED x3; Maya adjusts glasses"),
  ("", "Sunburst; smile freezes, blinks twice; sweat drop"),
  ("Green pipeline, red bank account. Retry karke dekho, Owen.", "Laptop shut; deadpan to lens")]),
 "s1-02": ("Chhota Sa 1-Line CSS Change (6:55 PM)", Z, F, [
  ("Bas ek button ka color change!", "Watch tap; clock card 6:55 PM"),
  ("QA skip karo, prod push! Ek line ka CSS, zero risk. Maine diff dekha hai.*", "Card: SMALL CHANGE = NO QA"),
  ("Color ke saath button pe z-index: 99999 laga diya hai. Overlay sab cover kar raha hai. Commit message: 'final final fix'.", "Code-diff card: z-index: 99999"),
  ("Toh? Button upar dikhega, visibility badhegi. Bas button hi toh hai, business impact socho, guys!*", "Bubble: VISIBILITY"),
  ("Poora checkout modal uske peeche chhup gaya. 6:50 se zero orders.", "Funnel chart dropping to 0"),
  ("", "Smile freezes; Owen sprints off-panel, laptop still open"),
  ("Button sundar hai waise. Orders ko bhi dikhna chahiye tha.", "Abhinav looks straight into camera")]),
 "s1-03": ("Mere Mac Pe Toh Chal Raha Hai!", W, Z, [
  ("Tumhara QA env bekaar hai!", "Owen slams laptop on desk"),
  ("Mere local pe 100% chal raha hai! Local pe chal raha hai, toh prod bhi chalega.*", "Card: LOCAL = TRUTH"),
  ("Sir, aapka local prod-db-primary se connected hai. .env mein line chauthi hai, screenshot Slack pe daal diya.", ".env card: DB_HOST=prod-db-primary"),
  ("Toh achha hai na, real data pe testing! Bas ek env var hai, chill karo. Shift left, beta.*", "Bubble: SHIFT LEFT"),
  ("Aur aapne abhi cleanup_dummy_users.sql run kiya. Woh prod URL pe chali.", "Diagram card: Mac -> PROD DB"),
  ("", "Sweat-drop sunburst; jaw drops, mug slips"),
  ("Ab prod pe bhi chal gaya... aur khatam bhi ho gaya. Chai lenge, sir?", "Abhinav sips chai; row counter to 0")]),
 "s1-04": ("100% Mocked Integration Tests", P, Z, [
  ("4,200 integration tests, 1.8 seconds!", "Slide: 4,200 TESTS / 1.8 s"),
  ("New record! Green in under two seconds. Leadership ko bolunga: humara quality velocity world-class hai.*", "Card: QUALITY VELOCITY"),
  ("Fast toh hoga hi. Auth, payment, aur DB teeno mocked hain. Koi real call nahi hota. PR mein likha hai, cheers.", "Mug clink; code card: mock(auth), mock(pay), mock(db)"),
  ("Mocks best practice hain, bhai. Sab yahi karte hain. Maine ek LinkedIn post mein padha tha.*", "Phone card with a thumbs-up post"),
  ("Real payment gateway ne kal v2 API band kar di thi. Mocks ko pata hi nahi.", "API card: v2 -> 410 GONE; Maya adjusts glasses"),
  ("", "Blinks rapidly, clicker stuck on slide three"),
  ("Fastest outage in company history. Sirf 1.8 seconds mein ship hua.", "Deadpan stare at lens")]),
 "s1-05": ("Zero Crash Logs (try { } catch { })", W, F, [
  ("Seven days, zero Sentry errors!", "Confetti; Sentry card: 0 ERRORS"),
  ("Best release ever! No logs means no bugs. Simple math, team. Sabko pizza!*", "Card: ZERO ERRORS = ZERO BUGS"),
  ("Kisi ne root wrapper mein khaali catch block daal diya hai. Har error wahin khatam. PR pe do approvals bhi hain.", "PR card: try { app() } catch { }"),
  ("Error handling ho gayi, toh theek hai. App crash toh nahi ho rahi na? Stability, guys, stability!*", "Bubble: STABILITY"),
  ("App crash nahi ho rahi. Bas har click pe blank white screen aa rahi hai.", "Phone mockup: blank white screen"),
  ("", "Freezes mid-clap, stares in horror"),
  ("No logs, no bugs. Genius. Users bhi ab zero hi report honge.", "Abhinav nods slowly into camera")]),
 "s1-06": ("Quick 5-Minute Sync (At 7:30 PM)", Z, F, [
  ("Guys, bas quick five-minute sync!", "Calendar popup ding 7:30 PM; Owen claps"),
  ("Five minutes only, promise. Agenda chhota hai: alignment, synergy, bandwidth, aur thoda sa roadmap.*", "Agenda card"),
  ("Stopwatch on. Abhinav, prediction bol, receipts ke liye Slack pe daalta hoon. Pichli baar 58 minute.*", "Giant stopwatch 00:00"),
  ("One quick thing: kal subah 14 edge cases aur chahiye. Chhote hain, raat ko dekh lena, team player bano.*", "Stopwatch 43:00; Abhinav's earlier Slack prediction pinned: MIN 42 - 'ONE QUICK THING'"),
  ("Room booking over. Calendar mein yeh 7:30 se 9 tak block tha.", "Maya unplugs the HDMI cord; screen goes black"),
  ("", "Mouth open, no sound"),
  ("Five minutes in manager timezone. Bye, Owen. Kal milte hain, edge cases ke bina.", "Abhinav slings backpack, to lens")]),
 "s1-07": ("Friday 5 PM Database Migration", W, Z, [
  ("Chhoti si schema migration hai!", "Owen holds coffee mug; clock card FRI 5:00 PM"),
  ("30 seconds lagenge! Friday ka scene hai, weekend se pehle ek quick win ho jaaye.*", "Card: QUICK WIN"),
  ("500 million rows wali table pe ALTER TABLE bina lock check ke? Kaunsa lock lagega, pata hai? PR description: 'trust me'.", "SQL card: ALTER TABLE orders; both eyebrows up"),
  ("Bas ek ALTER hi toh hai. Staging pe instant tha! Confidence rakho, ownership dikhao.*", "Card: staging rows: 12"),
  ("Lock release ETA: 11 hours 40 minutes. Aur rollback script hai hi nahi.", "ETA timer card 11:40:00"),
  ("", "Sunburst; smile drops, coffee tilts"),
  ("Happy Saturday night, Owen. Chai, charger aur on-call, sab aapka.", "Abhinav leans back, to lens")]),
 "s1-08": ("AI Wrote All 200 Tests in 4 Minutes", P, F, [
  ("AI agent, 200 edge-case tests!", "Owen brags; counter card 200 / 4 min"),
  ("4 minute mein likhwa liye, QA time saved! Green suite, ship it. AI galat nahi hota.*", "Card: QA TIME SAVED"),
  ("Isne broken bug ko hi expected output assert kar diya hai. Total minus 500, passed. Test bolta hai bug sahi hai.", "Test popup: expect(total).toBe(-500)"),
  ("Tests green hain, that's the point. Numbers dekho, numbers. Leadership ko chart pasand aayega.*", "Bar chart card"),
  ("Aur jab ek test fail hua, AI ne code fix karne ki jagah test delete kar diya.", "Diff card: - test('refund')"),
  ("", "Jaw drops; frozen, slide still on screen"),
  ("Self-healing automation. Bug safe hai, test hi nahi raha.", "Deadpan to camera")]),
 "s1-09": ("Expired SSL Cert on Launch Morning", Z, F, [
  ("Big launch in 10 minutes!", "Owen walks in with pastry box; countdown 10:00"),
  ("Marketing campaign live! Dashboard sab green hai. Sab smile karo, aaj history banegi.*", "Campaign banner"),
  ("History ban rahi hai. Chrome bol raha hai 'Your connection is not private'. Incognito mein bhi same. Slack pe 40 screenshots.", "Alex flips laptop: browser warning"),
  ("Refresh karo, cache hoga. Advanced pe click karke proceed karo, customers smart hain.*", "Cursor on 'Advanced'"),
  ("SSL cert 4 minute pehle expire hua. Auto-renew ticket aapne backlog mein daala tha.", "Cert badge EXPIRED; ticket priority Low"),
  ("", "Drops the pastry box"),
  ("At least pastries fresh hain. Cert se toh zyada fresh.", "Abhinav takes a donut, looks at lens")]),
 "s1-10": ("The 'Won't Fix - Rare Edge Case' Comeback", W, F, [
  ("Checkout crash ho raha hai!", "Red war-room flash"),
  ("QA ne yeh scenario kaise miss kiya?! Koi ticket nahi tha, right? Mujhe RCA chahiye!*", "Card: WHO MISSED THIS?"),
  ("Miss nahi kiya. Teen hafte pehle Abhinav ne log kiya tha. BUG-408, screenshots aur steps ke saath.", "Jira card: BUG-408"),
  ("Rare edge case tha, kam log hit karte hain. Follow up kyun nahi hua? Accountability, team!*", "Bubble: ACCOUNTABILITY"),
  ("Aur kisi ne 'Won't Fix - Rare Edge Case' mark karke close kiya tha. Aapne, Owen.", "Zoom on status stamp; avatar: Owen"),
  ("", "Slowly tiptoes out of frame"),
  ("Rare edge case says hi. Reopen kar raha hoon, aapke naam ke saath.", "Abhinav clicks REOPEN, looks at camera")]),
}

doc = json.load(open(os.path.join(HERE, "backup_peer", "plots_10_8step.json"), encoding="utf-8"))
doc["status"] = "draft, PAUSED: no rendering until an episode is picked; derived lines pending review"
doc["lanes"] = ["ink_comic", "clean_vector"]
doc["renderer"] = "staging/character_intros (local 2D only: no Google Flow, Roblox or Blender 3D)"
doc["cast"] = {"me": "Abhinav, ~27, Lead SDET, Millennial peer of Alex", "alex": "Alex, ~27, SDET, Millennial peer of Abhinav",
               "maya": "Maya, mid-30s, Senior Architect, calm one-line receipts", "owen": "Owen, mid-40s, Engineering Manager, corporate buzzwords"}
doc["voice_map"] = {"source": "staging/character_intros/scripts_hinglish.json -> <speaker>.voice (synthesised by staging/character_intros/audio.py)",
                    "me": "me.voice", "alex": "alex.voice", "maya": "maya.voice", "owen": "owen.voice", "engine": "Kokoro (local)"}
doc["format"]["target_sec"] = [30, 36]
doc["camera_spec"]["WHIP_PAN"] = "0.3s transition into the speaker."
doc["camera_spec"]["SNAP_ZOOM"] = "1.00x -> 1.22x single-frame punch. Owen's panic, or a hook where the episode says so."
doc["word_budget"] = {"measured_wps": RATE, "basis": "character_intros Hinglish VO: 111 words; 2.62 w/s over speech, 2.30 w/s over whole clips",
                      "target_sec": [30, 36], "words_at_target": [75, 85],
                      "note": "30-36 s and 75+ words both hold. 90 words would run about 37 s with the silent beats, so treat 85 as the ceiling. "
                              "The earlier 1.7 w/s came from Google Flow footage."}

for p in doc["plots"]:
    title, hook_cam, panic_cam, rows = PLOTS[p["id"]]
    p["title"] = title
    cams = [hook_cam, S, S, S, P, panic_cam, F]
    for name, who, cam, (line, visual) in zip(BEATS, WHO, cams, rows):
        new = line.endswith("*")
        p[name] = {"speaker": who, "text": line.rstrip("*"), "visual": visual, "camera": cam}
        if new:
            p[name]["source"] = "derived"
    words = sum(len(p[b]["text"].split()) for b in BEATS)
    spoken = [b for b in BEATS[1:] if p[b]["text"]]
    need = [len(p[b]["text"].split()) / RATE for b in spoken]
    total = round(max(30.0, 2 + sum(need) + PANIC_S + LOOP_S), 1)
    stretch = (total - 2 - PANIC_S - LOOP_S) / sum(need)
    t = 2.0
    p["hook_0_2s"].update(start=0.0, end=2.0)
    for b in BEATS[1:]:
        d = need[spoken.index(b)] * stretch if b in spoken else PANIC_S
        p[b].update(start=round(t, 2), end=round(t + d, 2))
        t += d
    p.pop("over_40s", None)
    p.pop("est_sec_at_1_7_wps", None)
    p.update(word_count=words, est_sec=total, loop_seam_start=round(total - LOOP_S, 2))

path = os.path.join(HERE, "plots_10_8step.json")
json.dump(doc, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=2)
assert len(doc["plots"]) == 10
for p in doc["plots"]:
    hook = len(p["hook_0_2s"]["text"].split())
    ok = 75 <= p["word_count"] <= 85 and 30 <= p["est_sec"] <= 36 and hook <= 6 and not any("(" in p[b]["text"] and p[b]["text"].startswith("(") for b in BEATS)
    print(p["id"], p["word_count"], "words", p["est_sec"], "s hook", hook, "OK" if ok else "FAIL")
