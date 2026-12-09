# Cybersecurity and Governance RUNBOOK

## Overview

I created this RUNBOOK to document the steps I used to check the security of my environment, identify vulnerabilities, and make improvements to my application. This will also help me repeat my security tests and collect updated evidence when needed.

## Environment Verification

Before running any security tests, I want to make sure my Kubernetes environment and application are working correctly.

Commands:

```bash
cd ~/inet4031-kevin
kubectl get nodes
kubectl get pods
kubectl get pods -n monitoring
kubectl get networkpolicy
kubectl get serviceaccount default
curl -s http://$(kubectl get service web -o jsonpath='{.spec.clusterIP}'):8080/health
```

I should see that my Kubernetes node is Ready, my application pods are running, and my health endpoint returns a status of ok.

## Prometheus Verification

I can also check whether Prometheus is collecting metrics from my environment.

Commands:

```bash
kubectl port-forward --namespace monitoring service/prometheus-server 9090:80
```

In another terminal:

```bash
./week-6/pq.sh 'up'
```

I want to make sure my Prometheus targets return a value of 1. Once I finish checking the results, I can stop the port-forward using Ctrl+C.

## Container Image Scanning

I use Trivy to check my container image for known vulnerabilities.

Commands:

```bash
trivy image --scanners vuln --format json --output capstone/cybersecurity-governance/evidence/trivy-image-before.json week-4-web:v2
```

After rebuilding my image, I can scan the updated version.

```bash
trivy image --scanners vuln --format json --output capstone/cybersecurity-governance/evidence/trivy-image-after.json week-4-web:v3
```

When comparing the results, I want to make sure both images are scanned using the same vulnerability database. During Week 12, I rescanned my original image using the updated database.

```bash
trivy image --scanners vuln --skip-db-update --format json --output capstone/cybersecurity-governance/evidence/trivy-image-before-rescan.json week-4-web:v2
```

I can count the number of HIGH and CRITICAL findings using jq.

```bash
jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="HIGH" or .Severity=="CRITICAL")] | length' capstone/cybersecurity-governance/evidence/trivy-image-after.json
```

## Container Image Remediation

During Week 12, I updated my Python base image to reduce the number of vulnerabilities in my Flask application.

Commands:

```bash
docker pull python:3.12-slim
docker compose -f week-4/docker-compose.yml build web
docker tag week-4-web:latest week-4-web:v3
docker save week-4-web:v3 -o /tmp/web-v3.tar
sudo k3s ctr images import /tmp/web-v3.tar
rm /tmp/web-v3.tar
sudo k3s crictl images | grep week-4-web
```

I need to make sure I use a new image tag instead of replacing the image that is currently running. I also need to import the new image before updating my OpenTofu configuration and submitting my pull request.

The commands above document my Week 12 image update. For future updates, I need to check which image tags are already being used before choosing a new one.

## Git Repository Security

I use Gitleaks to check whether any sensitive information was accidentally committed to my Git repository.

Command:

```bash
gitleaks git --redact --report-format json --report-path capstone/cybersecurity-governance/evidence/gitleaks-report.json .
```

If Gitleaks finds anything, I need to review the findings and determine whether they are actual exposed secrets or false positives. I should not include any actual secret values in my documentation.

## Infrastructure Configuration Scanning

I use Checkov and Trivy to check my OpenTofu files for security issues.

Commands:

```bash
~/cybersecurity-governance-venv/bin/checkov -d week-5 --framework terraform
```

```bash
trivy config --skip-files "week-5/terraform.tfvars" --skip-files "week-5/terraform.tfstate" --skip-files "week-5/terraform.tfstate.backup" --skip-dirs "week-5/.terraform" week-5
```

I review the results to see which configurations passed and which ones might need improvement.

## Kubernetes Configuration Scanning

I use kube-score to review my Kubernetes deployments.

Command:

```bash
kubectl get deploy web db -o yaml | kube-score score -
```

I can also check the security context of my web deployment.

```bash
kubectl get deploy web -o jsonpath='{.spec.template.spec.securityContext}{"\n"}{.spec.template.spec.containers[*].securityContext}{"\n"}'
```

I want to make sure my web application runs as a non-root user, does not allow privilege escalation, and drops all Linux capabilities.

## RBAC Verification

I use kubectl to check what permissions different ServiceAccounts have in my Kubernetes environment.

Commands:

```bash
kubectl auth can-i get secrets --as=system:serviceaccount:default:default -n default
kubectl auth can-i list pods --as=system:serviceaccount:default:default -n default
kubectl auth can-i create pods --as=system:serviceaccount:default:default -n default
kubectl auth can-i delete deployments --as=system:serviceaccount:default:default -n default
kubectl auth can-i list pods --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
kubectl auth can-i list services --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
kubectl auth can-i get secrets --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
kubectl auth can-i delete pods --as=system:serviceaccount:monitoring:prometheus-server -n monitoring
```

I need to write down my expected results before running the tests and compare them with my actual results. My original predictions and results are documented in `evidence/rbac-checks.txt`.

## NetworkPolicy Verification

I check my existing NetworkPolicy to make sure unauthorized workloads cannot connect to my database.

Commands:

```bash
kubectl get networkpolicy
kubectl describe networkpolicy db-clients
kubectl get service db
kubectl exec deployment/db -- pg_isready
```

During Week 12, I created temporary pods in the default and monitoring namespaces and attempted to connect to my database using pg_isready.

Both connection attempts returned no response with an exit code of 2. I deleted both temporary pods after completing my tests.

My original results are documented in `evidence/netpol-tests.txt`. When repeating these tests, I need to check the current database service IP instead of assuming it will stay the same.

## Deployment Process

Any changes I make to my Kubernetes environment need to go through my OpenTofu configuration and GitHub deployment pipeline.

Before submitting my pull request, I check my configuration.

Commands:

```bash
cd week-5
tofu fmt -check
tofu validate
tofu plan
cd ..
```

After committing and pushing my changes, I check the results of my pull request.

```bash
gh pr checks
```

I need to make sure all required checks pass before merging my changes into master. My existing deployment script will then handle deploying the changes.

## Troubleshooting

### Incorrect VM System Time

During Week 12, I ran into an issue where my container image could not be rebuilt because of an SSL certificate error. I checked my VM and found that the system time was incorrect.

Commands:

```bash
date
timedatectl status
sudo timedatectl set-ntp false
sudo timedatectl set-ntp true
sleep 30
timedatectl status
```

After correcting my system time, I was able to rebuild my container image successfully.

### Prometheus Chart Download Failure

I also ran into an issue where my Deploy gate failed because of an expired token error when downloading the Prometheus chart.

I tested the chart locally using the same command from my deployment pipeline.

```bash
helm template prometheus prometheus-community/prometheus --version 29.35.0 --namespace monitoring --values week-6/prometheus-values.yaml > /dev/null
```

Although the chart rendered successfully on my VM, the GitHub check still failed. I need to make sure this check passes before merging my pull request.

## Evidence and Documentation

I keep my security scan results and testing evidence in the `capstone/cybersecurity-governance/evidence/` folder.

I also maintain the following files:

- `controls.csv` - My security controls, test results, and evidence.
- `risk-register.md` - The risks I identified and how I plan to address them.
- `NOTES.md` - My progress, commands, and troubleshooting notes.
- `docs/qa-report-final.md` - My planned tests and actual results.

## Automated Evidence Collection

During Week 13, I created a script to automate my security scans and verification tests instead of running each command individually.

Before running my script, I need to make sure my Kubernetes environment is running, my security tools are installed, and I am authenticated with GitHub.

```bash
cd ~/inet4031-kevin/capstone/cybersecurity-governance
time ./collect-evidence.sh
```

The script creates a new timestamped folder inside the evidence directory. It collects my Trivy, Gitleaks, Checkov, and kube-score results along with my repository, workload, RBAC, NetworkPolicy, and GitHub checks.

My Week 13 timed execution finished in 1 minute and 14.698 seconds, which meets the five-minute requirement.

Some scanners return a non-zero exit code when they identify security findings. I need to review the actual reports instead of assuming that every non-zero exit code means the script failed.

## Reviewing Evidence

After running my script, I review the generated reports and compare the results with my control matrix.

If any results change, I update controls.csv and risk-register.md to reflect the current findings.

My Week 13 results showed 54 HIGH findings, zero CRITICAL findings, and seven findings with available fixes. All eight RBAC tests matched my predictions, and both unauthorized database connection tests were blocked.

## Recovery and Rebuild

If my application stops working after a deployment, I check the deployment log, Kubernetes pods, and application health.

```bash
tail -n 50 ~/deploy.log
kubectl get pods
kubectl get pods -n monitoring
kubectl describe deployment web
kubectl logs deployment/web
```

Any lasting configuration changes need to go through my OpenTofu files and GitHub deployment pipeline.

If I need to recover my database, I follow the backup and restore procedures documented in my Week 9 README.

When rebuilding on a new VM, I follow the setup instructions in my repository README. I document any missing instructions or failed steps in REBUILD-GAPS.md and correct them through a pull request.

## Security Policies

I also maintain three security policies in the policies directory:

- access-control.md
- vulnerability-management.md
- secrets-handling.md

These policies document how I would manage access, vulnerabilities, and sensitive information within the Harborlight Logistics environment.
