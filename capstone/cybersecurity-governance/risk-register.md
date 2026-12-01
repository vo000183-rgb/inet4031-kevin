# Week 12 - Risk Register

## Purpose

While working on my capstone project, I came across several security concerns through my scans and testing. Even though I was able to fix some of the vulnerabilities, there are still areas within my system that need improvement.

I wanted to document these risks so I can keep track of what still needs to be addressed.

## Risk Scoring

Each risk is given a likelihood and impact rating from 1 to 5. I calculated the overall risk score by multiplying the two ratings together.

## Identified Risks

### R01 - Remaining Image Vulnerabilities

After updating my Docker image, there were still 53 HIGH or CRITICAL findings that did not have fixes listed in Trivy.

- Likelihood: 3
- Impact: 4
- Risk Score: 12
- Owner: Marcus Reyes
- Treatment: Accept temporarily and check for fixes in future scans.
- Evidence: `evidence/trivy-image-after.json`

### R02 - Vulnerability with an Available Fix

My second Trivy scan showed that there was still one HIGH vulnerability in the libzstd1 package that could be fixed.

- Likelihood: 3
- Impact: 4
- Risk Score: 12
- Owner: Sam Whitfield
- Treatment: Reduce by updating the package and running another scan.
- Evidence: `evidence/trivy-image-after.json`

### R03 - Database Security Configuration

When reviewing my Checkov results, I noticed that my database deployment failed several checks related to its security context and container capabilities.

- Likelihood: 3
- Impact: 4
- Risk Score: 12
- Owner: Sam Whitfield
- Treatment: Reduce by reviewing the failed checks and making changes to my database configuration where needed.
- Evidence: `evidence/checkov-report.txt`

### R04 - Pod Labels and Database Access

My current NetworkPolicy determines which pods can access the database based on their labels. If another pod were created with the app=web label in the default namespace, it could potentially connect to my database.

- Likelihood: 3
- Impact: 5
- Risk Score: 15
- Owner: Sam Whitfield
- Treatment: Reduce by restricting who can create pods and reviewing how database access is granted.
- Evidence: `evidence/netpol-tests.txt`

### R05 - Limited Network Restrictions

Although my database has a NetworkPolicy in place, I do not have a default-deny policy for the entire namespace. This means other pods may still be able to receive unwanted network traffic.

- Likelihood: 3
- Impact: 4
- Risk Score: 12
- Owner: Sam Whitfield
- Treatment: Reduce by adding more network restrictions while making sure my existing services can still communicate.
- Evidence: `evidence/environment-checkpoint.txt` and `evidence/netpol-tests.txt`

### R06 - Default ServiceAccount

My Flask application currently uses the default ServiceAccount. Although my RBAC tests passed, I think it would be better for my application to have its own ServiceAccount so its permissions can be managed separately.

- Likelihood: 2
- Impact: 3
- Risk Score: 6
- Owner: Sam Whitfield
- Treatment: Reduce by creating a separate ServiceAccount for my Flask application.
- Evidence: `evidence/rbac-checks.txt`

### R07 - Deployment Issues

When I tried deploying my updated Docker image this week, one of my GitHub Actions checks failed because it could not download the Prometheus chart. I waited until all four checks passed before merging PR #31. My automated deployment completed successfully, but similar issues could delay future security updates.

- Likelihood: 3
- Impact: 4
- Risk Score: 12
- Owner: Sam Whitfield
- Treatment: Reduce by troubleshooting failed checks and verifying that all required checks pass before merging changes.
- Evidence: GitHub Pull Request #31, `evidence/deploy-gate-checks.txt`, and `evidence/deploy-gate-passed.txt`

### R08 - Incorrect System Time

While rebuilding my Docker image, I ran into an issue where the date and time on my Ubuntu VM were incorrect. This affected the timestamp of my first Trivy scan and prevented my image from building at first. I also noticed another clock synchronization issue after deployment. I synchronized my system clock again before collecting my final evidence, but my hardware clock still differs from my system clock.

- Likelihood: 2
- Impact: 3
- Risk Score: 6
- Owner: Elena Brandt
- Treatment: Reduce by verifying that my system clock is synchronized before running security scans and collecting audit evidence.
- Evidence: `NOTES.md` and `evidence/deployment-verification.txt`

### R09 - Missing Liveness Probes

Checkov reported that my web, database, and database exporter deployments did not have liveness probes configured. Without these probes, Kubernetes may not detect when a container stops responding properly.

- Likelihood: 3
- Impact: 3
- Risk Score: 9
- Owner: Sam Whitfield
- Treatment: Reduce by configuring and testing liveness probes for each deployment.
- Evidence: `evidence/checkov-report.txt`

### R10 - Secrets in Environment Variables

Another failed Checkov check was related to how my web application and database receive their secrets. My current configuration uses environment variables instead of mounting secrets as files.

- Likelihood: 2
- Impact: 4
- Risk Score: 8
- Owner: Sam Whitfield
- Treatment: Reduce by looking into mounting Kubernetes secrets as files.
- Evidence: `evidence/checkov-report.txt`

## Risk Review

Based on my risk scores, I would focus on R04 first because of the potential impact of an unauthorized pod gaining access to my database.

I would also continue reviewing my Trivy and Checkov results to see what other improvements I can make without causing problems with my existing application.

These are the risk ratings and treatments I would recommend to Harborlight Logistics. Any risks that need to be accepted would still need approval from the appropriate risk owner.
