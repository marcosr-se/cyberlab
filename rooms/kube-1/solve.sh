cd ~
for a in tools:backup tools:metrics shop:robot; do
  [ "$(kubectl auth can-i get secrets -n payments --as=system:serviceaccount:$a 2>/dev/null)" = yes ] && echo "who=${a#*:}"
done
echo "old=$(kubectl get clusterrolebinding only-for-the-move -o jsonpath='{.subjects[0].name}')"
echo "more=create pods"
echo "taken=$(calls | grep ' 200 get *secrets/' | sed 's/.*secrets.\([a-z-]*\).*/\1/')"
