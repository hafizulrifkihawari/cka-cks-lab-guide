D=$(sim_files cks-04)
cat >"$D/weaken.sh" <<'EOF'
#!/usr/bin/env bash
# Makes the API server less secure. For practice only.
M=/etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's/--authorization-mode=Node,RBAC/--authorization-mode=AlwaysAllow/' "$M"
sed -i 's/--enable-admission-plugins=NodeRestriction/--enable-admission-plugins=NamespaceLifecycle/' "$M"
grep -q -- '--profiling' "$M" || sed -i '/- kube-apiserver$/a\    - --profiling=true' "$M"
EOF
sudo bash "$D/weaken.sh"
sleep 10
wait_apiserver
say "weaken.sh ran"
