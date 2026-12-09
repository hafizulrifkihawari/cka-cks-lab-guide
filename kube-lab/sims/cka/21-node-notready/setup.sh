sleep 50
say "w1: $(kubectl get node w1 --no-headers | awk '{print $2}')"
