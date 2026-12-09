fresh_ns prod-a prod-b dev-ns
for ns in prod-a prod-b dev-ns; do
  kubectl -n "$ns" run web --image=nginx --labels=workgroup=dev,app=web >/dev/null
done
kubectl -n prod-a run ops --image=nginx --labels=workgroup=ops,app=ops >/dev/null
D=$(sim_files cks-05)
getent ahostsv4 example.com | awk '{print $1}' | sort -u >"$D/example-ips.txt"
kubectl -n dev-ns wait --for=condition=Ready pod/web --timeout=120s >/dev/null
say "pods are ready; example.com is $(tr '\n' ' ' <"$D/example-ips.txt")"
