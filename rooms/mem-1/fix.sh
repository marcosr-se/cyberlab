cd /home/student/memory
python3 - <<'P'
import re
texts = lambda f: {x.decode() for x in re.findall(rb"[\x20-\x7e]{12,}", open(f, "rb").read())}
a, b = texts("files/one.bin"), texts("files/two.bin")
marks = sorted((a & b) - set.intersection(*(texts(f"clean/{n}.exe") for n in ("labelprint", "updater", "clocktray"))))
open("case.yar", "w").write("rule CaseTray\n{\n    strings:\n" + "".join(f'        ${n} = "{m}"\n' for n, m in zip("abc", marks)) + "    condition:\n        2 of them\n}\n")
P
