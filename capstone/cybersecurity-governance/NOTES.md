# Week 11 Capstone Notes

## Business Problem

Harborlight Logistics needs to prove that its systems are secure before renewing a contract with one of its customers. Even though the company already has security measures in place, there isn't enough documentation or evidence to show that everything is working properly. This could be an issue when an external auditor comes in to review the company's security.

For this project, I want to look at the security of the current system and see if there are any risks or areas that need improvement. I'll be using different free security tools to scan the system, check its configurations, and collect evidence of the security measures already in place. I also want to document any problems I find and explain what could be done to fix them. This way, the company will have a better understanding of its security and have the evidence needed for the audit.

## Week 11 - Commands That Worked

### Environment Checkpoint

Before starting my security scans, I checked to make sure my Kubernetes cluster and application were still working properly. I checked the nodes, pods, and NetworkPolicies to make sure everything was running as expected.

Commands:
- `kubectl get nodes`
- `kubectl get pods -A`
- `kubectl get networkpolicies -A`

I saved the results in `evidence/environment-checkpoint.txt`.

### Security Tools

I installed and checked the security tools I would be using for this project, including Trivy, Gitleaks, Checkov, kube-score, and Lynis. I recorded the versions in `TOOL-VERSIONS.txt` and saved the Python dependencies in `requirements.txt`.

### Trivy Image Scan

I used Trivy to scan my `week-4-web:v2` Docker image to see if there were any known security vulnerabilities.

The scan found 285 vulnerabilities in the Debian packages and 7 vulnerabilities in the Python packages. There were no critical vulnerabilities reported, but there were still several high and medium findings that I will need to review.

I saved the results in `evidence/trivy-image-baseline.txt`.

### Gitleaks Secrets Scan

I used Gitleaks to check my Git history to see if any passwords, tokens, or other sensitive information were accidentally committed.

Command:
`gitleaks git --redact --report-format json --report-path capstone/cybersecurity-governance/evidence/gitleaks-report.json .`

The scan checked 38 commits and did not find any leaked secrets.

I saved the results in `evidence/gitleaks-report.json`.

### Checkov Configuration Scan

I used Checkov to scan my Week 5 OpenTofu configuration files and check for possible security issues.

The scan showed 65 passed checks and 24 failed checks. This gives me an idea of which configurations might need to be improved as I continue working on the project.

I saved the results in `evidence/checkov-report.txt`.

### Trivy Configuration Scan

I also used Trivy to check my Week 5 infrastructure configuration for security misconfigurations.

The scan did not detect any misconfigurations, but it did give a warning about missing variable values. I will need to keep that in mind when reviewing the results.

I saved the results in `evidence/trivy-config-baseline.txt`.

### GitHub Issues and Project Board

I created five GitHub issues based on the success criteria for the Cybersecurity and Governance track. I also created a project board and added all five issues so I can keep track of what I have completed and what still needs to be done.

The issues are #26, #27, #28, #29, and #30.


## Week 11 - Additional Commands

These are the commands I used to run my security scans and save the results. I wanted to keep track of them so I could run the same scans again later and compare the results.

### Check Tool Versions

```bash
trivy --version
gitleaks version
kube-score version
~/cybersecurity-governance-venv/bin/checkov --version
lynis show version
```

I checked that the tools were installed and working before running the scans.

### Trivy Image Scan

```bash
trivy image --scanners vuln --format table --output capstone/cybersecurity-governance/evidence/trivy-image-baseline.txt week-4-web:v2
```

This scanned my Docker image and saved the results so I could review the vulnerabilities.

### Gitleaks Scan

```bash
gitleaks git --redact --report-format json --report-path capstone/cybersecurity-governance/evidence/gitleaks-report.json .
```

This checked my Git history for any exposed secrets.

### Checkov Scan

```bash
~/cybersecurity-governance-venv/bin/checkov -d week-5 --framework terraform --output cli --output-file-path capstone/cybersecurity-governance/evidence/checkov-baseline.txt
```

I used this to check my OpenTofu configuration for security issues.

I also moved the generated report into my evidence folder:

```bash
mv capstone/cybersecurity-governance/evidence/checkov-baseline.txt/results_cli.txt capstone/cybersecurity-governance/evidence/checkov-report.txt
rmdir capstone/cybersecurity-governance/evidence/checkov-baseline.txt
```

### Trivy Configuration Scan

```bash
trivy config \
  --skip-files "week-5/terraform.tfvars" \
  --skip-files "week-5/terraform.tfstate" \
  --skip-files "week-5/terraform.tfstate.backup" \
  --skip-dirs "week-5/.terraform" \
  --format table \
  --output capstone/cybersecurity-governance/evidence/trivy-config-baseline.txt \
  week-5
```

This checked my infrastructure configuration while excluding local state files and sensitive variable files.


## Application Changes

For this capstone, I decided to keep my existing Flask incident tracker instead of adding new features. Since I'm doing the Cybersecurity and Governance track, I want to focus more on checking the security of my application and finding areas that could be improved.

Based on my first scans, there are already some vulnerabilities and configuration issues that I can look into. I plan to review those findings and make security improvements while keeping the application working the same way.

I'm also keeping the five original success criteria, so I won't be replacing any of them.

## Week 12 - Image Vulnerability Remediation

### Trivy Image Scan

In Week 11, I used Trivy to scan my Docker image and found several vulnerabilities that needed to be reviewed. This week, I wanted to see which of those vulnerabilities could be fixed without making changes to my existing Flask incident tracker.

I pulled a newer version of the Python base image, rebuilt my application, and tagged the new image as `week-4-web:v3`.

Commands:

- `docker pull python:3.12-slim`
- `docker compose -f week-4/docker-compose.yml build web`
- `docker tag week-4-web:latest week-4-web:v3`

### Troubleshooting

When I first tried rebuilding my Docker image, I ran into an SSL certificate error. After checking the date and time on my Ubuntu VM, I found that the system clock was incorrect.

I restarted NTP synchronization to correct the time and was able to successfully rebuild my Docker image.

Since my system clock was incorrect, the timestamp from my first Trivy scan does not reflect the actual date and time when I ran it.

Commands:

- `timedatectl status`
- `sudo timedatectl set-ntp false`
- `sudo timedatectl set-ntp true`

### Before and After Scan Results

I used Trivy again to scan my updated Docker image and see if the number of vulnerabilities decreased.

Since Trivy updated its vulnerability database, I also rescanned my original v2 image so that both images were checked using the same database.

Commands:

- `trivy image --scanners vuln --format json --output capstone/cybersecurity-governance/evidence/trivy-image-before.json week-4-web:v2`
- `trivy image --scanners vuln --format json --output capstone/cybersecurity-governance/evidence/trivy-image-after.json week-4-web:v3`
- `trivy image --scanners vuln --skip-db-update --format json --output capstone/cybersecurity-governance/evidence/trivy-image-before-rescan.json week-4-web:v2`

| Measurement | Before (v2) | After (v3) |
|---|---|---|
| Debian version | 13.7 | 13.8 |
| HIGH and CRITICAL findings | 61 | 54 |
| Findings with available fixes | 8 | 1 |
| Findings without listed fixes | 53 | 53 |

After updating my Docker image, the number of HIGH and CRITICAL findings decreased by 7, which is about an 11.5% decrease. The number of findings with available fixes also decreased from 8 to 1.

I saved the results in:

- `evidence/trivy-image-before.json`
- `evidence/trivy-image-before-rescan.json`
- `evidence/trivy-image-after.json`

### Remaining Vulnerabilities

There is still one HIGH vulnerability with an available fix, which is CVE-2026-124851 in the libzstd1 package.

There are also 53 findings that do not have fixes listed in the scan report. I will need to review these findings and document the remaining risks in my risk register.

### Kubernetes Image Update

Similar to what I did in previous weeks, I imported my new Docker image into k3s and kept the previous image in case I needed to roll back.

Commands:

- `docker save week-4-web:v3 -o /tmp/web-v3.tar`
- `sudo k3s ctr images import /tmp/web-v3.tar`
- `rm /tmp/web-v3.tar`
- `sudo k3s crictl images | grep week-4-web`

I checked to make sure both v2 and v3 were available in k3s.

### OpenTofu Configuration

I updated my `week-5/web.tf` file to use the new v3 image instead of v2.

I then checked my OpenTofu configuration to make sure the changes were valid before creating a pull request.

Commands:

- `tofu fmt -check`
- `tofu validate`
- `tofu plan`

The deployment plan showed 0 resources to add, 1 to change, and 0 to destroy. This confirmed that the web deployment was the only resource that needed to be updated.

I will use the same Deploy pipeline from my previous labs to deploy the updated image after all required checks pass.

## Week 12 Final Deployment and Verification

After completing my vulnerability remediation and security configuration changes, I waited for all four pull request checks to pass before merging PR #31. My automated deployment pipeline successfully applied my OpenTofu changes and updated my web application from v2 to v3.

I verified that my web deployment successfully rolled out and that all application and monitoring pods were running. I also checked my application's health endpoint, which returned `{"status":"ok"}`.

After reviewing my updated security context, I confirmed that both the pod and container enforced non-root execution using UID and GID 10001. Privilege escalation was disabled, and all capabilities were dropped.

I also corrected another clock synchronization issue on my VM before collecting my final deployment evidence. Some earlier timestamps may be inaccurate because of this issue.

### Final Week 12 Results

- 15 security controls documented
- 14 controls passed and 1 failed
- 10 risks documented in my risk register
- HIGH and CRITICAL image findings reduced from 61 to 54
- Findings with available fixes reduced from 8 to 1
- 0 CRITICAL image vulnerabilities
- 0 unresolved secrets in the scanned Git history
- All 8 RBAC checks matched my predictions
- Both unauthorized database connection tests were blocked
- All 4 pull request checks passed
- Automated deployment completed successfully

### Final Deployment Evidence

- `evidence/deploy-gate-passed.txt`
- `evidence/deployment-verification.txt`
- `evidence/workload-security-after.txt`

My remaining failed control is C03 because there is still one HIGH vulnerability with an available fix. I documented this issue under R02 in my risk register. I also kept my original scan reports and failed test results so I can show what changed throughout my remediation process.

## Week 13 - Consolidation and Rebuild

### Security Policies

For Week 13, I started by creating three security policies for Harborlight Logistics. I wanted to document how access, vulnerabilities, and sensitive information should be managed based on the security concerns I identified during the previous weeks.

I created the following files:

- `policies/access-control.md`
- `policies/vulnerability-management.md`
- `policies/secrets-handling.md`

### Automated Evidence Collection

Instead of running each security scan and test individually like I did during Weeks 11 and 12, I created a script called `collect-evidence.sh`.

My script runs the following checks:

- Trivy image scan
- Gitleaks repository scan
- Checkov infrastructure scan
- Trivy configuration scan
- kube-score Kubernetes scan
- Sensitive configuration file checks
- Workload security checks
- RBAC permission checks
- NetworkPolicy connection tests
- GitHub branch protection and deployment checks

I wanted to make sure that each time I ran my script, the results would be saved in a new folder instead of replacing my previous evidence.

My script completed in 1 minute and 14.698 seconds, which was within the five-minute requirement.

### Clock Synchronization

Similar to Week 12, I noticed that the system time on my Ubuntu VM was incorrect again. Before collecting my evidence, I synchronized my system clock.

Commands:

- `timedatectl status`
- `sudo timedatectl set-ntp false`
- `sudo timedatectl set-ntp true`
- `sleep 30`
- `timedatectl status`

I confirmed that my system clock was synchronized before running my scans. However, my hardware clock still differs from my system clock.

### Updated Security Scan Results

After running my evidence collection script, I compared my latest results with the results I collected during Week 12.

| Measurement | Week 12 | Week 13 |
|---|---|---|
| HIGH and CRITICAL findings | 54 | 54 |
| CRITICAL findings | 0 | 0 |
| Findings with available fixes | 1 | 7 |
| Findings without listed fixes | 53 | 47 |
| Checkov passed checks | 65 | 65 |
| Checkov failed checks | 24 | 24 |
| Unresolved Gitleaks findings | 0 | 0 |

Although the total number of image findings stayed the same, I noticed that more findings now have available fixes. I updated my risk register to include the affected packages.

My Gitleaks scan covered 56 commits and showed the same six false positives that I documented during Week 12.

### Updated Control Matrix and Risk Register

I updated my control matrix with the evidence collected from my script. I also checked that all 15 controls were still present and that every referenced evidence file existed.

My control matrix still contains 14 passing controls and 1 failing control. C03 remains failed because there are seven HIGH findings with available fixes.

I also updated my existing 10 risks to reflect my latest findings. I kept my original risk ratings and owners.

### Capstone Documentation

To prepare for rebuilding my environment on a new VM, I updated my RUNBOOK and created an ARCHITECTURE.md file containing a diagram of my environment.

I also created a README.md file at the root of my repository. I used the instructions from my previous labs to document how to set up my environment, deploy my application, restore my database, and run my security tests.

### Current Week 13 Results

- 3 security policies created
- Evidence collection script completed in 1 minute and 14.698 seconds
- 15 security controls documented
- 14 controls passed and 1 failed
- 10 risks documented
- 0 CRITICAL image vulnerabilities
- 7 HIGH findings with available fixes
- 0 unresolved secrets in the scanned Git history
- All 8 RBAC checks matched my predictions
- Both unauthorized database connection tests were blocked
- RUNBOOK updated
- ARCHITECTURE.md created
- Top-level README.md created

My latest evidence is saved in `evidence/2026-12-08-235145/`.

My next step is to rebuild my environment on a new Ubuntu VM and see if I can bring everything back up using my repository and documentation.

### Final Evidence Collection

After committing my Week 13 work, I ran my evidence collection script again to make sure everything was still working.

My final results were:

- Script runtime: 1 minute and 12.860 seconds
- Evidence files created: 14
- HIGH findings: 54
- CRITICAL findings: 0
- Findings with available fixes: 7
- Git commits scanned: 57
- Gitleaks false positives: 10
- Unresolved Gitleaks findings: 0
- RBAC checks passed: 8 out of 8
- Unauthorized database connections blocked: 2 out of 2

I also confirmed that my web application uses the default ServiceAccount and that my security configurations are still in place.

My final evidence is saved in `evidence/2026-12-09-002949/`. I updated my control matrix and risk register to reference these results.

## December 8, 2026 - Final Rebuild

### What I completed

- Created a separate Ubuntu Server VM without removing my original VM.
- Installed the required tools and cloned my repository.
- Rebuilt my application, database, and monitoring services.
- Restored my database backup and verified all 3 original tickets.
- Recreated and verified my deployment and backup cron jobs.
- Ran my evidence collection script on the rebuilt VM.
- Restarted my VM and verified that my services continued to work.

### Problems I encountered

My new VM initially had limited root filesystem space. I extended the logical volume to use the remaining available disk space.

My biggest issue was getting PostgreSQL to become ready. I found that the container runtime's AppArmor profile was blocking signals between processes. I corrected the profile without disabling AppArmor or its kernel security restriction.

I documented my rebuild problems and recovery steps in REBUILD-GAPS.md.

### Final results

- Evidence collection runtime: 1 minute and 30.105 seconds
- Security controls: 14 Pass and 1 Fail
- HIGH vulnerabilities: 54
- CRITICAL vulnerabilities: 0
- Fixable HIGH vulnerabilities: 7
- Unresolved Gitleaks findings: 0
- RBAC checks: 8 out of 8 matched expected results
- Unauthorized database connections: Both blocked

My rebuilt evidence is saved in evidence/2026-12-09-025037/.

I updated my README, control matrix, QA report, tool versions, and Gitleaks triage documentation to include my rebuild results.

My first clean VM rebuild and reboot verification were successful. A second clean rebuild using my updated instructions has not yet been performed.
