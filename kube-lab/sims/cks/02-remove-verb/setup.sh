fresh_ns prod-a
kubectl -n prod-a create role ops-role --verb=get,list,watch,create \
  --resource=pods,deployments >/dev/null
kubectl -n prod-a create rolebinding ops-rb --role=ops-role --group=ops >/dev/null
kubectl -n prod-a create serviceaccount ops-bot >/dev/null
kubectl -n prod-a create role ops-sa-role --verb=get,list,create --resource=pods >/dev/null
kubectl -n prod-a create rolebinding ops-sa-rb --role=ops-sa-role --serviceaccount=prod-a:ops-bot >/dev/null
say "roles ops-role and ops-sa-role exist in prod-a"
