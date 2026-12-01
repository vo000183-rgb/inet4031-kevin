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

**Status:** Completed. Some vulnerabilities still need to be addressed, and the updated image has not been deployed yet.

**Evidence:** `trivy-image-before-rescan.json` and `trivy-image-after.json`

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

**Tool:** kube-score

**Actual Result:** I scanned my web and database deployments using kube-score. The results showed several areas that could be improved, including storage limits, security contexts, image pull policies, and read-only root filesystems.

The scan also reported missing NetworkPolicies. However, my existing database NetworkPolicy was not included in the kube-score command, and I was able to verify its restrictions separately.

I also reviewed my web deployment's security context and noticed that non-root execution was not enforced at the container level. I updated my OpenTofu configuration to address this issue.

**Status:** Testing completed. Some configuration issues remain, and my non-root configuration change still needs to be deployed and verified.

**Evidence:** `kube-score-report.txt` and `workload-security.txt`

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

Throughout this week, I was able to complete all six of my planned tests and collect evidence for my control matrix. I created 15 security controls and a risk register containing 10 risks that I identified in my environment.

I also ran into an issue with my VM's system time, which prevented me from rebuilding my container image at first. After correcting the system time, I was able to rebuild and scan my updated image successfully.

One issue I am still working on is the Prometheus chart check in my deployment pipeline. The check failed because of an expired token error when downloading the chart. I was able to render the chart successfully on my local VM, but I have not merged my pull request because I want all required checks to pass before deploying my changes.

Moving forward, I want to address the remaining security concerns, verify my updated deployment, and make my security testing process easier to repeat for future audits.
