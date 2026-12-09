kubectl -n shop create deployment storefront --image=nginx
kubectl -n shop expose deployment storefront --name=storefront-lb --port=80 --type=LoadBalancer
kubectl -n shop get svc storefront-lb -w          # wait for EXTERNAL-IP
kubectl -n shop get svc storefront-lb -o jsonpath='{.status.loadBalancer.ingress[0].ip}' > /tmp/cka-10-ip.txt
# on the Mac: curl http://$(multipass exec cp -- cat /tmp/cka-10-ip.txt)
