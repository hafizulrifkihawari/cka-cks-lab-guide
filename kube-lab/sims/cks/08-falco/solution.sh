curl -fsSL https://falco.org/repo/falcosecurity-packages.asc | sudo gpg --dearmor -o /usr/share/keyrings/falco-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/falco-archive-keyring.gpg] https://download.falco.org/packages/deb stable main" \
  | sudo tee /etc/apt/sources.list.d/falcosecurity.list
sudo apt-get update
sudo FALCO_FRONTEND=noninteractive FALCO_DRIVER_CHOICE=modern_ebpf apt-get install -y falco
sudo systemctl enable --now falco-modern-bpf.service
kubectl -n dev-ns exec -it bait -- sh -c 'echo hi'
sudo journalctl -u falco-modern-bpf --since '5 min ago' | grep -i bait | tee /tmp/cks-08-falco.txt
