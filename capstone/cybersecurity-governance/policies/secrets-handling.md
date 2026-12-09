# Secrets Handling Policy

**Organization:** Harborlight Logistics  
**Prepared by:** Kevin Vo

## Purpose

The purpose of this policy is to prevent sensitive information from being exposed. Since my GitHub repository is public, I need to make sure that passwords, tokens, and other credentials are not accidentally uploaded to the repository.

## Scope

This policy applies to the individual Ubuntu VM, GitHub repository, Flask application, PostgreSQL database, Kubernetes Secrets, and OpenTofu configuration files.

## Policy Requirements

- Passwords, tokens, and other sensitive information must not be committed to the GitHub repository.
- Files containing sensitive information, such as .env, terraform.tfvars, and Terraform state files, must not be tracked by Git.
- Example configuration files should contain placeholder values instead of actual credentials.
- Kubernetes Secrets should be used to provide sensitive information to the workloads that need it.
- Gitleaks must be used to scan the entire Git history for exposed secrets.
- Each finding must be reviewed to determine whether it is an actual secret or a false positive.
- Actual credentials must not be included in documentation, screenshots, or evidence files.

## Verification

During Week 12, I used Gitleaks to check whether any sensitive information had been committed to my repository. The scan reported six findings. After reviewing each finding, I determined that they were public signing key fingerprints rather than actual secrets. There were no unresolved findings in the Git history that I scanned.

I also checked which files were tracked by Git and confirmed that none of the sensitive configuration or state filenames I tested were being tracked.

The following files provide evidence of these checks:

- evidence/gitleaks-report.json
- evidence/gitleaks-final.json
- evidence/gitleaks-triage.md
- evidence/repo-file-checks.txt
- controls.csv

## Handling Exposed Secrets

If a password or other credential is exposed, it must be replaced or revoked. Simply deleting it from a file does not completely solve the problem because it may still be found in the Git history.

The issue should be documented without including the actual credential. Gitleaks should then be used again to make sure there are no unresolved findings.
