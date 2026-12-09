V=$(kubectl get node cp -o jsonpath='{.status.nodeInfo.kubeletVersion}')
if [ "$V" != v1.34.2 ]; then
  echo "  ! cp runs $V, not v1.34.2. Run: lab.sh sim start cka-19 --fresh" >&2
fi
say "cluster version: $V"
