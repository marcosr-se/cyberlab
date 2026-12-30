IFS=';' read -r ns who old rest < /run/lab/case; export KUBECONFIG=/run/lab/admin.conf
can() { kubectl auth can-i "$@" 2>/dev/null | tail -1; }
kubectl get ns payments >/dev/null 2>&1 || { echo "I cannot find the namespace payments."; exit 1; }
[ "$(can '*' '*' --as=ada)" = yes ] || { echo "Ada cannot do her work any more. Her binding has to stay."; exit 1; }
[ "$(can '*' '*' --as="$old")" = no ] || { echo "$old can still do everything, in the whole cluster."; exit 1; }
for p in $rest; do [ "$(can list pods -n shop --as="$p")" = yes ] || { echo "$p could look at the pods, and now cannot. That was not the problem."; exit 1; }; done
for a in tools:backup tools:metrics shop:robot; do s=system:serviceaccount:$a
  [ "$(can list pods -n payments --as=$s)" = yes ] || { echo "The program $a cannot see the pods of payments any more, and it needs them."; exit 1; }
  for v in get list; do [ "$(can $v secrets -n payments --as=$s)" = no ] || { echo "The program $a can still read the secrets of payments ($v)."; exit 1; }; done
  for x in "list configmaps" "create pods" "delete pods" "create rolebindings"; do [ "$(can $x -n payments --as=$s)" = no ] || { echo "The program $a only needs to see the pods, and it can do this in payments: $x."; exit 1; }; done
  for n in shop tools; do [ "$(can list secrets -n $n --as=$s)" = no ] || { echo "Now the program $a can read the secrets of $n. Did you use a ClusterRoleBinding?"; exit 1; }; done
done
echo "One administrator, and three programs that see the pods and nothing else."
