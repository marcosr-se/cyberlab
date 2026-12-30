python3 - <<'P'
import importlib.machinery, importlib.util, sys
sys.dont_write_bytecode = True
l = importlib.machinery.SourceFileLoader("dcr", "/usr/local/lib/kql/dcr-try"); d = importlib.util.module_from_spec(importlib.util.spec_from_loader("dcr", l)); l.exec_module(d)
def no(w): print(w); sys.exit(1)
try: out = d.through(d.load("/home/student/windows-rule.json"))
except (d.Bad, d.kql.Oops) as e: no(f"The rule does not work: {e}")
except (KeyError, TypeError, AttributeError) as e: no(f"Something is missing in the rule, or it is not in its place: {e}")
got = [e["EventID"] for e in out["SecurityEvent"]]; want = {4624, 4625, 4688, 4697, 4720, 4732, 1102}
if want - set(got): no(f"This does not arrive any more, and Nina needs it: {min(want - set(got))}")
if set(got) - want: no(f"This still arrives, and nobody asked for it: {max(set(got) - want, key=got.count)}")
print("The seven that Nina needs arrive, and the noise stays at home.")
P
