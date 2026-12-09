# INET 4031 - Cybersecurity and Governance Capstone

## What this does

- Runs my Flask application and PostgreSQL database on k3s inside an Ubuntu VM.
- Uses OpenTofu to manage my Kubernetes infrastructure.
- Uses Prometheus to monitor my application and database.
- Automatically deploys changes after the GitHub checks pass.
- Creates database backups every five minutes and keeps the newest 12 backups.
- Runs security scans and collects evidence to verify my security controls.

## Requirements

- VirtualBox with Ubuntu Server
- Git and GitHub CLI
- Docker and Docker Compose
- k3s and kubectl
- OpenTofu
- Helm
- Cron
- k6
- Trivy
- Gitleaks
- Checkov
- kube-score
- jq
- Python virtual environment

The security tool versions I used are documented in `capstone/cybersecurity-governance/TOOL-VERSIONS.txt`. My Python package requirements are in `capstone/cybersecurity-governance/requirements.txt`.

## How to run this

### 1. Set up the VM

I create a new Ubuntu Server VM in VirtualBox using the same setup as my original VM.

I use 2 CPUs, 4 GB of RAM, and a 40 GB virtual disk.

I check the available disk space before installing my tools.

```bash
df -h /
sudo vgs
sudo lvs
```

If Ubuntu has not allocated all of the available space to my root logical volume, I extend it after confirming that the volume group has free space and that the logical volume path matches my setup.

```bash
sudo lvextend -l +100%FREE -r /dev/mapper/ubuntu--vg-ubuntu--lv
```

I configure NAT port forwarding for SSH and my application. I use port 2222 for SSH and port 8080 for my application.

From my Mac terminal, I connect to my VM:

```bash
ssh -p 2222 kevin@127.0.0.1
```

### 2. Clone the repository

After installing Git and GitHub CLI, I authenticate with GitHub.

```bash
gh auth login
```

I configure my Git username and email before making any changes.

```bash
git clone https://github.com/vo000183-rgb/inet4031-kevin.git
cd inet4031-kevin
```

### 3. Install the tools

I follow the installation instructions from my previous labs in the same order.

- [Week 3 - Docker and Docker Compose](https://github.com/INET4031-Labs/inet4031-week3/wiki)
- [Week 4 - k3s and kubectl](https://github.com/INET4031-Labs/inet4031-week4/wiki)
- [Week 5 - OpenTofu](https://github.com/INET4031-Labs/inet4031-week5/wiki)
- [Week 6 - Helm and Prometheus](https://github.com/INET4031-Labs/inet4031-week6/wiki)
- [Week 7 - Automated deployment and cron](https://github.com/INET4031-Labs/inet4031-week7/wiki)
- [Week 10 - k6](https://github.com/INET4031-Labs/inet4031-week10/wiki)
- [Cybersecurity and Governance - Security tools](https://github.com/INET4031-Labs/inet4031-track-cybersecurity-governance)

I follow the Local VM instructions and use sudo where required for installation.

I also configure my Kubernetes access using the Week 4 instructions.

I use the course's [Rebuild Guide](https://github.com/INET4031-Labs/inet4031-capstone-guide/blob/main/REBUILD.md) when setting up my new VM.

During my rebuild, I used k3s v1.36.5+k3s1 to match my original VM.

I encountered an AppArmor issue that prevented PostgreSQL from becoming ready. If the same issue occurs, I follow the recovery instructions in `capstone/cybersecurity-governance/REBUILD-GAPS.md`.

I keep AppArmor and its kernel security restriction enabled.

### 4. Configure OpenTofu and Docker

I recreate my local configuration files using the example files from Weeks 4 and 5.

```bash
cp week-4/.env.example week-4/.env
cp week-5/terraform.tfvars.example week-5/terraform.tfvars
chmod 600 week-4/.env week-5/terraform.tfvars
```

I update both files with my own configuration values and secrets before building and deploying my application.

These files are excluded from my Git repository because they contain sensitive information.

### 5. Build and import my application image

My current OpenTofu configuration uses `week-4-web:v3`.

```bash
docker pull python:3.12-slim
docker compose -f week-4/docker-compose.yml build web
docker tag week-4-web:latest week-4-web:v3
docker save week-4-web:v3 -o /tmp/web-v3.tar
sudo k3s ctr images import /tmp/web-v3.tar
rm /tmp/web-v3.tar
sudo k3s crictl images | grep week-4-web
```

### 6. Deploy my application

I initialize OpenTofu before running my deployment script.

```bash
cd week-5
tofu init
tofu validate
cd ..
./week-7/deploy.sh
```

I check whether my application and monitoring services are running.

```bash
kubectl get nodes
kubectl get pods
kubectl get pods -n monitoring
```

### 7. Restore my deployment schedule

From the repository root, I add my deployment cron job.

```bash
( crontab -l 2>/dev/null; echo "*/2 * * * * $PWD/week-7/deploy.sh >> $HOME/deploy.log 2>&1" ) | crontab -
```

I follow my Week 8 README to restore my file permissions and verify that my GitHub branch protection ruleset is still active.

### 8. Restore my database and backups

I follow the rebuild instructions in `week-9/README.md`.

```bash
mkdir -m 700 ~/backups
```

I copy a saved database backup from my Mac to the new VM and restore it using `week-9/restore.sh`.

I also add my backup cron job.

```bash
( crontab -l 2>/dev/null; echo "*/5 * * * * $PWD/week-9/backup.sh >> $HOME/backup.log 2>&1" ) | crontab -
```
I restrict access to my deployment and backup logs.

```bash
touch ~/deploy.log ~/backup.log
chmod 600 ~/deploy.log ~/backup.log
```

I verify that both cron jobs are configured.

```bash
crontab -l
```

### 9. Set up my security tools

I install Trivy, Gitleaks, kube-score, jq, and the Python packages using the Cybersecurity and Governance course wiki.

I recreate my Python virtual environment for Checkov.

```bash
python3 -m venv ~/cybersecurity-governance-venv
~/cybersecurity-governance-venv/bin/pip install -r capstone/cybersecurity-governance/requirements.txt
```

I compare my installed tool versions with `TOOL-VERSIONS.txt`.

### 10. Collect security evidence

After confirming that my application is running, I run my evidence collection script.

```bash
cd ~/inet4031-kevin/capstone/cybersecurity-governance
time ./collect-evidence.sh
```

I check that a new timestamped folder was created in my evidence directory and compare the results with my control matrix.

## Check on it

```bash
cd ~/inet4031-kevin
kubectl get nodes
kubectl get pods
kubectl get pods -n monitoring
kubectl get networkpolicy
crontab -l
tail -n 20 ~/deploy.log
tail -n 20 ~/backup.log
curl -s http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080/health
```

## Capstone documentation

My capstone files are located in `capstone/cybersecurity-governance/`.

- RUNBOOK.md - How I operate, check, and recover my environment.
- ARCHITECTURE.md - My architecture diagram and components.
- controls.csv - My security controls and their results.
- risk-register.md - My identified risks and treatments.
- collect-evidence.sh - My automated security evidence collection script.
- policies/ - My three security policies.
- evidence/ - My security scans and test results.
- NOTES.md - My progress and troubleshooting notes.
- REBUILD-GAPS.md - Problems I encountered during my rebuild, recovery instructions, and verification results.

My QA test cases and results are documented in `docs/qa-report-final.md`.

## Known limitations

My database backups, local configuration files, secrets, cron jobs, and imported container images need to be restored or recreated on a new VM.

My Week 13 security scan still shows seven HIGH findings with available fixes. These findings are documented in my control matrix and risk register.

I successfully rebuilt my environment on a separate Ubuntu VM. My evidence collection script completed in 1 minute and 30.105 seconds, and my control matrix results remained at 14 passing controls and 1 failing control.

I also restarted my rebuilt VM and verified that my application, database, monitoring services, and AppArmor configuration continued to work.

My rebuild problems and solutions are documented in `capstone/cybersecurity-governance/REBUILD-GAPS.md`. My rebuilt security evidence is saved in `capstone/cybersecurity-governance/evidence/2026-12-09-025037/`.
