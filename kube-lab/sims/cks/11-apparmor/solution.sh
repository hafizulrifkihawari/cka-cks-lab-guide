cat <<'EOF' | sudo tee /etc/apparmor.d/cks-11-guard
#include <tunables/global>
profile cks-11-guard flags=(attach_disconnected,mediate_deleted) {
  #include <abstractions/base>
  /** r,                 # read any file
  /bin/* ix,            # run the busybox tools
  /usr/bin/* ix,
  /tmp/** rw,           # write only under /tmp
  signal (receive),     # let the runtime stop the container
}
EOF
# no rule grants write anywhere else, so AppArmor denies it
sudo apparmor_parser -r /etc/apparmor.d/cks-11-guard     # load now; files in apparmor.d load at boot
sudo aa-status | grep cks-11
# add to writer.yaml under the container:
#   securityContext: { appArmorProfile: { type: Localhost, localhostProfile: cks-11-guard } }
kubectl apply -f ~/sim/cks-11/writer.yaml
