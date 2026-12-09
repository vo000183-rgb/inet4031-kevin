# Access Control Policy

**Organization:** Harborlight Logistics  
**Prepared by:** Kevin Vo

## Purpose

The purpose of this policy is to prevent unauthorized access to the statustracker platform. Users and services should only have access to the resources they need. Limiting unnecessary permissions helps reduce the chances of unauthorized changes or access to sensitive information.

## Scope

This policy applies to the individual Ubuntu VM, k3s cluster, Flask application, PostgreSQL database, Prometheus monitoring services, and GitHub repository.

## Policy Requirements

- Users and services must only have the permissions they need to perform their tasks.
- ServiceAccounts should not have unnecessary permissions to read secrets, create pods, or delete workloads.
- Database connections on port 5432 must be restricted through the db-clients NetworkPolicy. Only the web and db-exporter workloads should be allowed to connect.
- The web container must run as a non-root user with privilege escalation disabled and all Linux capabilities dropped.
- Infrastructure changes must be made through the OpenTofu files and submitted through a pull request.
- All required deployment checks must pass before changes are merged into the master branch.

## Verification

I use kubectl auth can-i to check the permissions of the default and prometheus-server ServiceAccounts. I also use temporary test pods to verify that unauthorized workloads cannot connect to the database.

During Week 12, I completed eight RBAC checks and two unauthorized database connection tests. All of the results matched my predictions.

The following files provide evidence of these controls:

- evidence/rbac-checks.txt
- evidence/netpol-tests.txt
- evidence/workload-security-after.txt
- evidence/branch-protection.txt
- controls.csv

## Handling Access Control Issues

If an access control test fails, the issue must be investigated and documented. Any issue that cannot be fixed should be added to the risk register with an explanation of the risk and how it will be handled.

Access controls should be tested again after changes are made to make sure they are still working as intended.
