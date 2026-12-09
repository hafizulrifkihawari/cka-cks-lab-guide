# kube-lab — kubeadm clusters on multipass

Real clusters built with `kubeadm` inside multipass VMs. You touch the node OS,
so etcd, upgrades, kubelet and static pods behave like the real exam.

| Profile | VMs | Kubernetes | Use |
|---|---|---|---|
| `cka` | `cp` (4 GB) + `w1` (2 GB) | 1.34.2 (Lab H upgrades to 1.35) | CKA labs |
| `cks` | `cks-cp` (4 GB) + `cks-w1` (2 GB) | 1.35.2 | CKS labs |
| `single` | `single` (4 GB), untainted | 1.35.2 | CKS tool labs (Trivy, gVisor) |

All profiles use Ubuntu 24.04, containerd, Calico v3.33.1, metrics-server
v0.9.1, and local-path as the default StorageClass. Each VM has 2 vCPU and a
20 GB disk. Run one profile at a time: `cka` needs about 6 GB of free RAM.

## Before you start

Start the multipass daemon, then confirm it answers:

```bash
sudo launchctl kickstart -k system/com.canonical.multipassd
multipass list      # prints a header, no socket error
```

For the in-page terminal, install ttyd once:

```bash
brew install ttyd
```

## Build the cluster

```bash
bash kube-lab/lab.sh up cka
```

This one command launches the VMs, prepares every node, runs `kubeadm init`,
installs the add-ons, joins the worker, and takes a snapshot named `clean`.
Run it again at any time. It skips the steps that are already done.

## Daily use

```bash
bash kube-lab/lab.sh status          # VMs and nodes
bash kube-lab/lab.sh shell           # shell on the control plane (shell w1 for the worker)
bash kube-lab/lab.sh check cluster   # PASS/FAIL checks for a lab (A5, D4, H, J1 ...)
bash kube-lab/lab.sh check A5 --local  # the same check against KinD, with your own kubectl
bash kube-lab/lab.sh check mock      # every Lab M task, then one score
bash kube-lab/lab.sh check S7 cks    # a CKS lab check (S4, S6, S7, S8) on the cks cluster
bash kube-lab/lab.sh restore         # go back to the 'clean' snapshot (about a minute)
bash kube-lab/lab.sh snapshot before-h   # save your own point
bash kube-lab/lab.sh restore before-h
bash kube-lab/lab.sh down            # delete the VMs (asks first)
```

A snapshot stops the VMs for a short time, because multipass needs stopped VMs.

## Exam simulator

One scenario per exam review question: 23 for CKA (LFS258 appendix A.3 and
A.2) and 14 for CKS (LFS260 exercise 9.2). Each question sets up its own
broken or empty state, checks your answer, and has a reference solution.

```bash
bash kube-lab/lab.sh sim list              # every question, with domain and time
bash kube-lab/lab.sh sim start cka-07      # set up the question and print the task
bash kube-lab/lab.sh sim start cka-22 --fresh   # restore 'clean' first, then set up
bash kube-lab/lab.sh sim check             # check the question you started last
bash kube-lab/lab.sh sim solution          # print the reference solution
```

CKA questions run on the `cka` profile and CKS questions on the `cks` profile.
Open `exam-sim.html` (or `./start.sh exam-sim.html`) for the same questions in
the browser, with a random exam set and a 2-hour clock.

Each question is a folder in `sims/<set>/<NN>-<slug>/`: `task.txt`,
`setup.sh`, `setup-workers.sh` (optional), `check.sh` and `solution.sh`.
After you change a question, rebuild the page data:

```bash
python3 kube-lab/sims/gen-data.py
```

## Use the terminal in the browser

```bash
./start.sh
```

This serves the guides on `http://127.0.0.1:8000` and the terminal on
`http://127.0.0.1:7681`. Both listen on localhost only. In a lab page, click
**⌨ Terminal** or press `Ctrl+``. The tabs open a shell on each VM. The `host`
tab accepts `lab.sh` commands only (`up`, `status`, `restore`, `check` ...).

A full VM cannot run inside the browser: browser emulators have no 64-bit
kernel with cgroups, so containerd and kubelet cannot start. The VMs stay on
the Mac, and the browser shows their terminal.

## Files

| File | Runs on | Job |
|---|---|---|
| `lab.sh` | Mac | the commands above |
| `prep-node.sh` | each VM | swap off, kernel modules, sysctl, containerd, kubeadm |
| `init-cp.sh` | control plane | `kubeadm init`, kubeconfig, Calico, metrics-server, local-path |
| `term.sh` | Mac (ttyd) | checks the tab target, opens the shell |
| `checks/*.sh` | control plane | lab checks; `checks/lib.sh` has the helpers |
| `assets/` | copied to `~/lab` on the control plane | lab manifests |
| `kind-config.yaml` | Mac | the KinD cluster for Labs A–F |

## Exam practice: build it by hand

`lab.sh up` hides the kubeadm steps. To practise them, launch empty VMs and
follow tutorial steps V1–V4 instead:

```bash
multipass launch --name cp --cpus 2 --memory 4G --disk 20G 24.04
multipass launch --name w1 --cpus 2 --memory 2G --disk 20G 24.04
```
