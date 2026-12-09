# Cybersecurity and Governance QA Report

## Week 11 Test Plan

For this capstone, I'll be checking the security of our current system to see if there are any problems that need to be fixed. I'll be using different security tools to scan our container image, GitHub repository, OpenTofu files, and Kubernetes configurations. I also want to make sure that permissions and network restrictions are set up correctly.

Since Harborlight Logistics needs to prepare for an external audit, these tests will help us see what security measures are already working and what areas might need improvement.

## Planned Tests

### Test 1: Container Image Security

**Tool:** Trivy

I'll use Trivy to scan our web application's container image and check if there are any known vulnerabilities.

**Expected Result:** The scan should show whether there are any vulnerabilities in the image and which ones might need to be addressed.

**Status:** Not tested yet.

### Test 2: Exposed Secrets

**Tool:** Gitleaks

I'll use Gitleaks to check our Git repository history and see if any passwords, API keys, or other sensitive information were accidentally committed.

**Expected Result:** The scan should tell me if there are any possible exposed secrets in our repository history.

**Status:** Not tested yet.

### Test 3: Infrastructure Configuration

**Tools:** Checkov and Trivy

I'll use Checkov and Trivy to scan the OpenTofu files in our `week-5` folder. I want to see if there are any security issues or settings that could be improved.

**Expected Result:** Both tools should give me results showing which configurations passed and which ones might have security concerns.

**Status:** Not tested yet.

### Test 4: Kubernetes Configuration

**Tool:** kube-score

I'll use kube-score to check our Kubernetes deployments and see if there are any problems with how they're configured.

**Expected Result:** The results should show if there are any configuration issues or recommendations that we should look into.

**Status:** Not tested yet.

### Test 5: Access Permissions

**Tool:** kubectl

I'll use kubectl to check what permissions different Kubernetes accounts have. I want to make sure that accounts aren't able to access or change things they shouldn't have permission to.

**Expected Result:** The permission checks should help me see what each account is allowed to do and whether anything needs to be restricted.

**Status:** Not tested yet.

### Test 6: Network Restrictions

**Tool:** kubectl

I'll check our existing NetworkPolicy to see how traffic to the database is being controlled. Since we already worked on restricting database access in previous labs, I want to make sure those restrictions are still in place.

**Expected Result:** The NetworkPolicy should show that only approved workloads are allowed to connect to the database.

**Status:** Not tested yet.

## Week 11 Notes

For Week 11, I'm starting by writing down the tests I plan to run before making any changes to the system. As I continue working on the capstone, I'll update this report with the results, any problems I find, and the evidence I collect. This will also help me keep track of what I've tested and what still needs to be done before the final audit.

## Week 12 Test Results

During Week 12, I continued working on the tests I planned last week. I was able to identify several security issues, make improvements to my container image, and verify the permissions and network restrictions in my Kubernetes environment.

### Test 1: Container Image Security

**Tool:** Trivy

**Actual Result:** I scanned my original container image and rebuilt it using a newer Python base image. When comparing both images using the same vulnerability database, I reduced the number of HIGH and CRITICAL findings from 61 to 54. I also reduced the number of findings with available fixes from 8 to 1. My updated image had no CRITICAL vulnerabilities.

After all the required deployment checks passed, I merged PR #31 and successfully deployed my updated v3 image through my automated deployment pipeline. I verified that my web application was running and that the health endpoint returned the expected result.

**Status:** Completed and successfully deployed. Some vulnerabilities still need to be addressed and are documented in my risk register.

**Evidence:** `trivy-image-before-rescan.json`, `trivy-image-after.json`, and `deployment-verification.txt`

### Test 2: Exposed Secrets

**Tool:** Gitleaks

**Actual Result:** My previous Gitleaks scan covered 47 commits and detected 6 potential leaks, which I determined were false positives related to the public Python GPG signing fingerprint.

After completing my additional Week 12 work, I ran Gitleaks again to check if any new sensitive information was accidentally committed. My final scan covered 54 commits and detected the same 6 false positives. There were no new findings or unresolved secrets in the scanned history.

**Status:** Pass - Completed with 0 unresolved findings in the scanned commits.

**Evidence:** `gitleaks-report.json`, `gitleaks-final.json`, and `gitleaks-triage.md`

### Test 3: Infrastructure Configuration

**Tools:** Checkov and Trivy

**Actual Result:** My original Checkov scan showed 65 passed checks and 24 failed checks. After making changes to my OpenTofu configuration, I ran both security scans again to see if there were any changes in the results.

My updated Checkov scan showed the same 65 passed checks and 24 failed checks. Trivy also reported 0 misconfigurations, but some variable values were still missing during the scan.

Although the number of failed checks did not decrease, I was able to verify that my configuration changes did not increase the number of reported findings. I also included several of the remaining security concerns in my risk register.

**Status:** Completed. Some infrastructure configurations still need improvement.

**Evidence:** `checkov-report.txt`, `checkov-after.txt`, `trivy-config-baseline.txt`, and `trivy-config-after.txt`

### Test 4: Kubernetes Configuration

**Tools:** kube-score and kubectl

**Actual Result:** I scanned my web and database deployments using kube-score. The results showed several areas that could be improved, including storage limits, security contexts, image pull policies, and read-only root filesystems.

The scan also reported missing NetworkPolicies. However, my existing database NetworkPolicy was not included in the kube-score command, and I was able to verify its restrictions separately.

I also reviewed my web deployment's security context and noticed that non-root execution was not enforced at the container level. I updated my OpenTofu configuration to address this issue and deployed the change through my automated deployment pipeline.

After deployment, I verified that both the pod and container enforced non-root execution using UID and GID 10001. I also confirmed that privilege escalation was disabled and all capabilities were dropped.

**Status:** Non-root remediation passed. Some other Kubernetes configuration issues still need improvement.

**Evidence:** `kube-score-report.txt`, `workload-security.txt`, and `workload-security-after.txt`

### Test 5: Access Permissions

**Tool:** kubectl

**Actual Result:** I performed 8 RBAC permission checks using my application's default ServiceAccount and the Prometheus ServiceAccount. All 8 results matched the predictions I made before testing. I confirmed that my application ServiceAccount did not have permission to read secrets or create pods.

**Status:** Passed.

**Evidence:** `rbac-checks.txt`

### Test 6: Network Restrictions

**Tool:** kubectl

**Actual Result:** I created two temporary pods in the default and monitoring namespaces to test whether unauthorized workloads could connect to my database. Both connection attempts received no response and returned an exit code of 2. This matched my expected results and showed that my existing database NetworkPolicy blocked both tested connections.

**Status:** Passed for both tested connections.

**Evidence:** `netpol-tests.txt`

## Week 12 Notes

Throughout this week, I was able to complete all six of my planned tests and collect evidence for my control matrix. I created 15 security controls and a risk register containing 10 risks that I identified in my environment. After completing my remediation and verifying the deployment, 14 of my controls passed and 1 failed.

I also ran into an issue with my VM's system time, which prevented me from rebuilding my container image at first. After correcting the system time, I was able to rebuild and scan my updated image successfully.

Another issue I encountered was the Prometheus chart check in my deployment pipeline. The check failed because of an expired token error when downloading the chart. I waited until all four checks passed before merging PR #31. My automated deployment then successfully updated my web application to v3 and applied my non-root security configuration without bypassing any required checks.

After deployment, I verified that my application and monitoring pods were running and that my application's health endpoint returned the expected result.

I noticed another clock synchronization issue when reviewing my deployment timestamps. I synchronized my system clock again before collecting my final verification evidence. Some earlier timestamps may be inaccurate, and my hardware clock still differs from my system clock.

The remaining failed control is C03 because my updated container image still has one HIGH vulnerability with an available fix. I documented this finding in my risk register instead of marking the control as passed.

Moving forward into Week 13, I want to make my security testing process easier to repeat, complete my security policies and documentation, and verify that my implementation can be rebuilt on a new VM.

## Week 12 QA Sign-Off

**Test Author:** Kevin Vo

**Tester:** Kevin Vo

**Date:** November 30, 2026 (CST)

**Overall Result:** All six planned tests were completed. My final control matrix contains 14 passing controls and 1 failing control. The remaining security concerns are documented in my risk register and supported by saved evidence.

## Week 13 Test Results

During Week 13, I wanted to make sure that the security tests I completed during the previous weeks could be repeated using my evidence collection script. I ran my script and compared the results with my previous findings.

All of the following Week 13 evidence files are located in `capstone/cybersecurity-governance/evidence/2026-12-08-235145/`.

### Test 1: Container Image Security

**Tool:** Trivy

**Actual Result:** My latest image scan showed 54 HIGH findings and 0 CRITICAL findings. Although the total number of findings stayed the same compared to Week 12, the number of findings with available fixes increased from 1 to 7.

**Status:** Completed. C03 remains failed because there are still HIGH findings with available fixes.

**Evidence:** `trivy-image.json`

### Test 2: Exposed Secrets

**Tool:** Gitleaks

**Actual Result:** My latest Gitleaks scan covered 56 commits and detected 6 potential leaks. I compared the fingerprints with my previous scan and confirmed that they were the same false positives I documented during Week 12.

**Status:** Pass - No unresolved findings in the scanned history.

**Evidence:** `gitleaks-report.json`

### Test 3: Infrastructure Configuration

**Tools:** Checkov and Trivy

**Actual Result:** My latest Checkov scan showed 65 passed checks, 24 failed checks, and 0 skipped checks. These were the same totals as my Week 12 scan. Trivy reported 0 misconfigurations, but there were still warnings about missing variable values.

**Status:** Completed. Some infrastructure configurations still need improvement.

**Evidence:** `checkov-report.txt` and `trivy-config-report.txt`

### Test 4: Kubernetes Configuration

**Tools:** kube-score and kubectl

**Actual Result:** I ran kube-score again to check my web and database deployments. There are still some configurations that need improvement.

I also checked my web deployment and confirmed that both the pod and container still enforce non-root execution using UID and GID 10001. Privilege escalation is disabled, and all Linux capabilities are dropped.

**Status:** Non-root security checks passed. Some other configurations still need improvement.

**Evidence:** `kube-score-report.txt` and `workload-security.txt`

### Test 5: Access Permissions

**Tool:** kubectl

**Actual Result:** My evidence collection script repeated all 8 RBAC checks that I performed during Week 12. All 8 results matched my predictions. My application's default ServiceAccount still does not have permission to read secrets or create pods.

**Status:** Passed.

**Evidence:** `rbac-checks.txt`

### Test 6: Network Restrictions

**Tool:** kubectl

**Actual Result:** My script created temporary pods in the default and monitoring namespaces and attempted to connect to my database. Both connection attempts received no response and returned an exit code of 2. Both temporary pods were deleted after the tests were completed.

**Status:** Passed for both tested connections.

**Evidence:** `netpol-tests.txt`

### Test 7: Automated Evidence Collection

**Tool:** collect-evidence.sh

**Expected Result:** My script should run all of my security scans and verification tests, save the results in a new timestamped folder, and finish within five minutes.

**Actual Result:** My script completed in 1 minute and 14.698 seconds. I verified that a new evidence folder was created and that it contained the results from my security scans and tests.

**Status:** Passed.

**Evidence:** `script-runtime.txt`, `run-info.txt`, and `exit-codes.txt`

### Test 8: Repository and Deployment Checks

**Tools:** Git and GitHub CLI

**Expected Result:** Sensitive configuration files should not be tracked, my branch protection ruleset should be active, and the required deployment checks should pass.

**Actual Result:** I confirmed that none of the tested sensitive configuration filenames were tracked. My protect-master ruleset was still active, and all four checks from my previous PR #31 passed.

**Status:** Passed for the checks performed. My Week 13 pull request still needs to be verified.

**Evidence:** `repo-file-checks.txt`, `branch-protection.txt`, and `deploy-gate-checks.txt`

## Week 13 Notes

Throughout this week, I was able to make my security testing process easier to repeat by creating an evidence collection script. I also updated my control matrix and risk register based on my latest results.

My control matrix still contains 14 passing controls and 1 failing control. I kept C03 marked as failed because my latest image scan showed seven HIGH findings with available fixes.

I also completed my three security policies, updated my RUNBOOK, and created my architecture diagram and top-level README.

I still need to test my documentation and scripts on a new Ubuntu VM to make sure my environment can be rebuilt.

## Week 13 QA Sign-Off

**Test Author:** Kevin Vo

**Tester:** Kevin Vo

**Date:** December 8, 2026 (CST)

**Overall Result:** My security scans and verification tests were completed on my original VM. My evidence collection script finished within five minutes, and my control matrix contains 14 passing controls and 1 failing control. My rebuild and final verification are still pending.

## Week 13 Final Retest

After committing my Week 13 work, I ran my evidence collection script again. My script completed in 1 minute and 12.860 seconds and created 14 evidence files.

My vulnerability counts stayed the same, all 8 RBAC checks matched my predictions, and both unauthorized database connections were blocked.

I also confirmed that my application uses the default ServiceAccount.

My control matrix still contains 14 passing controls and 1 failing control. My final evidence is saved in `capstone/cybersecurity-governance/evidence/2026-12-09-002949/`.

My rebuild was pending at the end of Week 13. The completed rebuild results are documented below.

## Final Rebuild Verification

Date: December 8, 2026 (CST)

Environment: Local Ubuntu Server VM

Author and Tester: Kevin Vo

I created a separate Ubuntu Server VM to verify that I could rebuild my environment using my repository, documentation, and scripts. I kept my original VM unchanged.

### Rebuild Test Results

- Kubernetes node ready: Pass
- Application and database deployment: Pass
- Application health endpoint: Pass
- Prometheus and monitoring services: Pass
- Database backup and restoration: Pass
- All 3 original database tickets restored: Pass
- Automated deployment every two minutes: Pass
- Automated backup every five minutes: Pass
- Sensitive file and log permissions: Pass
- AppArmor persistence after reboot: Pass
- Evidence collection under five minutes: Pass

### Security Test Results

- Trivy image: 54 HIGH and 0 CRITICAL findings
- Fixable HIGH findings: 7
- Gitleaks: 12 verified false positives and 0 unresolved findings
- Checkov: 65 passed, 24 failed, and 0 skipped
- Trivy configuration: 0 detected misconfigurations
- kube-score: 9 CRITICAL configuration check groups
- RBAC: All 8 checks matched the expected results
- NetworkPolicy: Both unauthorized database connections were blocked
- Branch protection: Active
- Deployment gate: Historical PR 31 checks passed

My Trivy configuration scan reported a warning about unavailable variable values. The kube-score findings are configuration recommendations rather than image vulnerabilities.

### Evidence Collection

My evidence collection script completed in 1 minute and 30.105 seconds, which met the five-minute requirement.

My rebuilt evidence is located in:

capstone/cybersecurity-governance/evidence/2026-12-09-025037/

My control matrix contains 15 controls with 14 passing and 1 failing. C03 remains failed because seven HIGH vulnerabilities still have available fixes.

### Rebuild Issues

I encountered problems with available disk space, tool versions, the kube-score checksum filename, and the container runtime's AppArmor profile.

I documented these issues and their solutions in REBUILD-GAPS.md. I also updated my README with the additional rebuild instructions.

### Final QA Result

I successfully rebuilt my application, infrastructure, monitoring services, and security controls on a separate VM.

I restarted my rebuilt VM and confirmed that my application, database, monitoring services, and AppArmor configuration continued to work.

A second clean rebuild using the updated documentation has not yet been performed.

Author: Kevin Vo

Tester: Kevin Vo
