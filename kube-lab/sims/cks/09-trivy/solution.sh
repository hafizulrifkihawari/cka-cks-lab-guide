kubectl -n scan get deploy -o custom-columns='NAME:.metadata.name,IMAGE:.spec.template.spec.containers[0].image'
for img in nginx:1.19 nginx:1.27-alpine busybox:1.37; do
  printf '%s ' "$img"; trivy image --quiet --severity CRITICAL --format json "$img" \
    | jq '[.Results[]?.Vulnerabilities[]?] | length'
done
kubectl -n scan delete deploy legacy          # and edge, if it showed criticals
echo nginx:1.19 > /tmp/cks-09-critical.txt
