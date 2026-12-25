cd /home/student/disk
python3 - <<'P'
s = open("timeline.py").read()
s = s.replace('when = r["Created0x10"]', 'when = r["Created0x30"] or r["Created0x10"]')
s = s.replace('"%d/%m/%Y %H:%M:%S")', '"%d/%m/%Y %H:%M:%S") - timedelta(hours=2)')
s = s.replace("for when, kind, what in events:", "events.sort()\nfor when, kind, what in events:")
open("timeline.py", "w").write(s)
P
