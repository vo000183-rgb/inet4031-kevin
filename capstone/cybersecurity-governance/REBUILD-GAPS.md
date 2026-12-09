# Rebuild Gap Log

## Rebuild Environment

- Date: December 8, 2026 (CST)
- Environment: Local Ubuntu Server VM
- Hostname: ubuntu-server-rebuild
- Track: Cybersecurity and Governance
- Tester: Kevin Vo

I created a separate Ubuntu Server VM in VirtualBox to test whether my application, infrastructure, and security controls could be rebuilt using my existing documentation and scripts. I kept my original VM unchanged.

## Gap 1: Available Disk Space

My new VM had a 40 GB virtual disk, but the Ubuntu installation only allocated about 19 GB to the root filesystem.

I extended the existing logical volume and filesystem to use the remaining available space. This increased my root filesystem to approximately 37 GB.

## Gap 2: Tool Version Differences

Some of the tools installed on my new VM were newer than the versions installed on my original VM.

I installed the required tools and verified that they worked with my existing scripts. I also returned to k3s v1.36.5+k3s1 to match my original environment while troubleshooting my database deployment.

## Gap 3: kube-score Checksum Filename

The checksum filename I initially used for kube-score returned a 404 error.

I checked the official release assets and found that the correct filename was checksums.txt. I downloaded the correct file and verified the checksum before installing kube-score.

## Gap 4: PostgreSQL Deployment

My PostgreSQL pod was running but was not becoming ready. The database initialization process was unable to finish, which caused my OpenTofu deployment to time out.

After troubleshooting, I found that the container runtime's AppArmor profile was blocking signals between processes using stacked AppArmor profiles.

I reviewed an official containerd fix for this issue:

https://github.com/containerd/containerd/commit/f4cc0fbaf6273dbf4f2bb994bfaa4faabc5351f0

### Recovery Instructions

I saved my corrected AppArmor profile and k3s startup configuration in the rebuild directory.

These instructions should only be used if the same AppArmor issue occurs. I first check the kernel restriction and review the AppArmor denial messages.

```bash
sysctl kernel.apparmor_restrict_unprivileged_unconfined
sudo journalctl -k -b --no-pager | grep 'apparmor="DENIED"' | tail -15
```

I confirm that the affected profile, runtime, and denied signal operations match the issue I encountered before applying the correction.

From the repository root, I run:

```bash
cd ~/inet4031-kevin/capstone/cybersecurity-governance

sudo apparmor_parser -Q -K rebuild/cri-containerd.apparmor.d
```

After confirming that the profile validation passes, I install and load the corrected profile.

```bash
sudo install -o root -g root -m 644 rebuild/cri-containerd.apparmor.d /etc/apparmor.d/cri-containerd.apparmor.d

sudo apparmor_parser -r -K /etc/apparmor.d/cri-containerd.apparmor.d
```

I configure k3s to start after AppArmor.

```bash
sudo mkdir -p /etc/systemd/system/k3s.service.d

sudo install -o root -g root -m 644 rebuild/apparmor.conf /etc/systemd/system/k3s.service.d/apparmor.conf

sudo systemctl daemon-reload
```

I verify that AppArmor is enabled and that the corrected profile is loaded.

```bash
sudo systemctl is-enabled apparmor

sudo grep '^cri-containerd.apparmor.d ' /sys/kernel/security/apparmor/profiles

systemctl show k3s -p After -p Wants
```

During my rebuild, I recreated the affected database pod after correcting the profile.

```bash
kubectl delete pod -l app=db

kubectl rollout status deployment/db --timeout=120s
```

My database became ready after applying the correction. Since my previous failed deployment left the database resource marked as tainted, I removed the tainted state marker after confirming that the database was healthy.

```bash
cd ~/inet4031-kevin/week-5

tofu untaint kubernetes_deployment_v1.db

cd ..

./week-7/deploy.sh
```

The untaint command was only necessary because my earlier deployment failed. It is not a required step for a successful deployment.

I verified that my application and monitoring pods were running after completing the deployment.

### Reboot Verification

I restarted my rebuilt VM and verified that the corrected AppArmor profile remained in enforce mode, the kernel security restriction remained set to 1, and all application and monitoring pods returned to a ready state.

I also confirmed that my database still contained all 3 tickets.

I did not disable AppArmor or its kernel security restriction to resolve this issue. This workaround is specific to the runtime issue I encountered and should be reviewed before applying it to newer versions of k3s or containerd.

## Gap 5: Local Configuration and Database Restoration

My sensitive configuration files and database backups were not included in my Git repository.

Before starting the rebuild, I saved private copies of my configuration files and database backup on my Mac. I transferred them to my new VM and restored the database using my Week 9 restore script.

I verified the backup checksum, file permissions, and database ticket count.

## Rebuild Verification

After completing the rebuild, I verified the following:

- My Kubernetes node was ready.
- My application, database, and monitoring pods were running.
- My application health endpoint returned the expected result.
- My database contained all 3 original tickets.
- My deployment cron job ran every two minutes.
- My backup cron job ran every five minutes.
- My sensitive configuration and state files had restricted permissions.
- My branch protection ruleset remained active.
- All 8 RBAC checks matched my expected results.
- Both unauthorized database connections were blocked.

I also restarted my rebuilt VM to verify that my AppArmor correction persisted. After restarting, my application and monitoring pods returned to a ready state, AppArmor remained in enforce mode, and my database still contained all 3 tickets.

## Evidence Comparison

My evidence collection script completed in 1 minute and 30.105 seconds, which met the five-minute requirement.

My rebuilt evidence showed:

- 54 HIGH vulnerabilities
- 0 CRITICAL vulnerabilities
- 7 HIGH vulnerabilities with available fixes
- 12 Gitleaks findings matching previously documented false-positive locations
- 14 passing security controls
- 1 failing security control

My rebuilt evidence is saved in evidence/2026-12-09-025037/.

## Final Result

I successfully rebuilt my environment on a separate Ubuntu VM and verified that my application, database, automated jobs, and security controls were working.

My control results matched those from my original VM. C03 remains failed because seven HIGH vulnerabilities still have available fixes.

The local AppArmor correction is a workaround that needs to be reviewed when updating k3s or its container runtime. I did not disable the existing security restriction to resolve the deployment issue.


## Week 14 Clean Clone Rehearsal

I cloned my repository into a separate directory called `inet4031-rehearsal` on my rebuilt Ubuntu VM. While reviewing my README, RUNBOOK, and evidence collection script, I noticed that my script used a hardcoded path to my main repository.

I updated my script so it automatically finds the repository it is running from. I submitted this change through PR #36, and all three required GitHub checks passed before I merged it into master.

After updating my rehearsal repository, I ran my evidence collection script again.

### Rehearsal Results

- Evidence collection time: 1 minute and 15.307 seconds
- Evidence files generated: 13
- HIGH vulnerabilities: 54
- CRITICAL vulnerabilities: 0
- Fixable HIGH vulnerabilities: 7
- Gitleaks: 14 verified false positives and 0 unresolved findings
- RBAC tests: All 8 matched my expected results
- NetworkPolicy tests: Both unauthorized database connections were blocked
- Branch protection: Active
- Deployment gate checks: Passed
- Control matrix: 14 Pass and 1 Fail

My rehearsal evidence was saved in `~/inet4031-rehearsal/capstone/cybersecurity-governance/evidence/2026-12-09-042854/`.

I was able to collect evidence from a clean clone in under five minutes. I used my existing rebuilt VM for this rehearsal without reinstalling my tools or redeploying my application. This confirmed that my evidence collection script works from a separate clone of my repository.
