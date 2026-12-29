"""Report caption events that overlap in time (a stacked/duplicated caption on screen). usage: check_caption_overlap.py <ass>"""
import re, sys
def t(s):
    h, m, sec = s.split(":"); return int(h) * 3600 + int(m) * 60 + float(sec)
ev = []
for line in open(sys.argv[1], encoding="utf-8"):
    m = re.match(r"Dialogue: \d+,([^,]+),([^,]+),", line)
    if m: ev.append((t(m.group(1)), t(m.group(2))))
bad = [(a, b) for (a, b), (c, d) in zip(ev, ev[1:]) if c < b - 1e-6]
print(f"{sys.argv[1]}: events={len(ev)} overlaps={len(bad)}")
