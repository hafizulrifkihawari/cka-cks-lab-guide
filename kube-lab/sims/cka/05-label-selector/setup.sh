fresh_ns zoo
for i in 1 2 3 4 5 6; do
  if [ $((i % 2)) -eq 0 ]; then m=gopher; else m=penguin; fi
  kubectl -n zoo run "pet-$i" --image=busybox --labels="mascot=$m,batch=zoo" -- sleep 3600 >/dev/null
done
say "6 pods created in zoo"
