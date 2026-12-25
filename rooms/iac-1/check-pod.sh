python3 - <<'P'
import sys, yaml
def no(m): print(m); sys.exit(1)
try: docs = [d for d in yaml.safe_load_all(open("/home/student/building/shop.yaml")) if d]
except (OSError, yaml.YAMLError) as e: no("Kubernetes cannot read shop.yaml. Try it with: yaml-check shop.yaml")
d = next((x for x in docs if x.get("kind") == "Deployment" and x.get("metadata", {}).get("name") == "shop"), None)
if not d: no("In shop.yaml there is no Deployment called shop any more.")
try: pod = d["spec"]["template"]["spec"]; c = pod["containers"][0]; image = c["image"]
except (KeyError, IndexError, TypeError): no("The Deployment has lost its container. Look at the spaces at the beginning of each line.")
if any("hostPath" in v for v in pod.get("volumes") or []): no("The shop still has the whole disk of the machine inside: hostPath.")
names = {v["name"] for v in pod.get("volumes") or []}
if any(m.get("name") not in names for m in c.get("volumeMounts") or []): no("You have taken the volume away, and volumeMounts still asks for it. Kubernetes would say no.")
s = c.get("securityContext") or {}; p = pod.get("securityContext") or {}
if s.get("privileged"): no("privileged: true is still there, and with it the walls are made of paper.")
if s.get("runAsNonRoot", p.get("runAsNonRoot")) is not True: no("It can still run as root. Write runAsNonRoot: true.")
if s.get("allowPrivilegeEscalation") is not False: no("A program inside can still become more than it was: allowPrivilegeEscalation: false.")
if "ALL" not in ((s.get("capabilities") or {}).get("drop") or []): no('It still has pieces of root. Under capabilities, drop: ["ALL"].')
last = image.split("/")[-1]
if "@sha256:" not in image and (":" not in last or last.endswith(":latest")): no("The image is still *the last one*, and nobody knows which one that is. Write a version, such as shop:2.4.1.")
if not image.startswith("registry.lantern.example/shop"): no("The image is not the one of our shop any more.")
print("The shop runs without root, without the machine, and always with the same version.")
P
