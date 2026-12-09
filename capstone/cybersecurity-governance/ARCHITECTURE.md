# Cybersecurity and Governance Architecture

## Overview

My capstone project focuses on improving the security of my existing Flask application and collecting evidence to show whether my security controls are working.

My environment runs on an Ubuntu VM in VirtualBox. I use Docker to build my application image, k3s to run my Kubernetes environment, and OpenTofu to manage my infrastructure.

## Architecture Diagram

```mermaid
flowchart TD
    GitHub["GitHub Repository"] --> Gate["GitHub Actions Deploy Gate"]
    Gate --> Deploy["Automated Deployment Script"]

    subgraph VM["Ubuntu VirtualBox VM"]
        Docker["Docker - Flask Image v3"]
        Deploy --> Tofu["OpenTofu"]
        Docker --> Web
        Tofu --> Cluster

        subgraph Cluster["k3s Kubernetes Cluster"]
            subgraph Default["Default Namespace"]
                Web["Flask Web Application"]
                DB["PostgreSQL Database"]
                Exporter["Database Exporter"]
                Policy["db-clients NetworkPolicy"]
                Web --> DB
                Exporter --> DB
                Policy -.-> DB
            end

            subgraph Monitoring["Monitoring Namespace"]
                Prometheus["Prometheus"]
                Metrics["Kube-state-metrics and Node Exporter"]
                Prometheus --> Metrics
            end

            Prometheus --> Exporter
        end

        Backup["Database Backup Script"]
        DB --> Backup

        Script["collect-evidence.sh"]
        Scanners["Trivy, Gitleaks, Checkov, kube-score"]
        Checks["RBAC, NetworkPolicy and GitHub Checks"]
        Evidence["Timestamped Evidence Folder"]

        Script --> Scanners
        Script --> Checks
        Scanners --> Evidence
        Checks --> Evidence
    end

    Evidence --> Controls["Control Matrix"]
    Evidence --> Risks["Risk Register"]
    Policies["Security Policies"] --> Controls
```

## Main Components

- Ubuntu VM: Hosts my application, Kubernetes cluster, and security tools.
- Docker: Builds the container image for my Flask application.
- k3s: Runs my application, database, and monitoring services.
- OpenTofu: Manages my Kubernetes infrastructure.
- GitHub Actions: Checks my changes before they are merged.
- Prometheus: Collects metrics from my environment.
- Backup script: Creates backups of my PostgreSQL database.

## Security Components

- Trivy: Scans my container image and infrastructure configuration.
- Gitleaks: Checks my Git history for exposed secrets.
- Checkov: Reviews my infrastructure configuration for security issues.
- kube-score: Reviews my Kubernetes deployments.
- RBAC: Controls what my ServiceAccounts have permission to do.
- NetworkPolicy: Restricts access to my PostgreSQL database.
- Branch protection: Requires deployment checks before merging changes.

## Evidence Collection

My collect-evidence.sh script combines my security scans and verification tests into one process. The results are saved in a new timestamped evidence folder each time the script runs.

I use these results to update my control matrix and risk register. My security policies document how access, vulnerabilities, and sensitive information should be managed.

## Rebuild

My repository contains the configuration files, scripts, and documentation needed to rebuild my environment. I use my README and RUNBOOK when setting up a new Ubuntu VM and document any missing steps in my rebuild gap log.
