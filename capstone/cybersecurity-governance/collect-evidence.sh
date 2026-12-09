#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1

# Create a new folder to save my evidence.
timestamp=$(date -u +%Y-%m-%d-%H%M%S)
evidence="capstone/cybersecurity-governance/evidence/$timestamp"

mkdir -p "$evidence"

# Record the date and current Git commit.
date -u > "$evidence/run-info.txt"
git rev-parse HEAD >> "$evidence/run-info.txt"

# Scan my current container image.
echo "Running Trivy image scan"

trivy image --scanners vuln --format json \
    --output "$evidence/trivy-image.json" week-4-web:v3

echo "Trivy image exit code: $?" >> "$evidence/exit-codes.txt"

# Check my Git history for exposed secrets.
echo "Running Gitleaks"

gitleaks git --redact --report-format json \
    --report-path "$evidence/gitleaks-report.json" .

echo "Gitleaks exit code: $?" >> "$evidence/exit-codes.txt"

# Check my OpenTofu configuration using Checkov.
echo "Running Checkov"

~/cybersecurity-governance-venv/bin/checkov \
    -d week-5 --framework terraform \
    > "$evidence/checkov-report.txt" 2>&1

echo "Checkov exit code: $?" >> "$evidence/exit-codes.txt"

# Check my OpenTofu configuration using Trivy.
echo "Running Trivy config scan"

trivy config \
    --skip-files "week-5/terraform.tfvars" \
    --skip-files "week-5/terraform.tfstate" \
    --skip-files "week-5/terraform.tfstate.backup" \
    --skip-dirs "week-5/.terraform" week-5 \
    > "$evidence/trivy-config-report.txt" 2>&1

echo "Trivy config exit code: $?" >> "$evidence/exit-codes.txt"

# Check my Kubernetes deployments.
echo "Running kube-score"

kubectl get deploy web db -o yaml | kube-score score - \
    > "$evidence/kube-score-report.txt" 2>&1

echo "kube-score exit code: $?" >> "$evidence/exit-codes.txt"

# Check whether sensitive configuration files are tracked.
echo "Checking tracked files"

git ls-files | grep -E '(^|/)(\.env|terraform\.tfvars|terraform\.tfstate(\.backup)?)$' \
    > "$evidence/repo-file-checks.txt"

echo "Tracked file check exit code: $?" >> "$evidence/exit-codes.txt"

# Check my web application's security context.
echo "Checking workload security"

kubectl get deploy web \
    -o jsonpath='{.spec.template.spec.securityContext}{"\n"}{.spec.template.spec.containers[*].securityContext}{"\n"}' \
    > "$evidence/workload-security.txt" 2>&1

# Verify which ServiceAccount my application uses.
kubectl get pods -l app=web \
    -o jsonpath='{.items[*].spec.serviceAccountName}{"\n"}' \
    >> "$evidence/workload-security.txt" 2>&1

# Check the permissions of my application and Prometheus.
echo "Running RBAC checks"

{
    date -u

    echo "Test 1: Get secrets - Expected: no"
    kubectl auth can-i get secrets --as=system:serviceaccount:default:default -n default

    echo "Test 2: List pods - Expected: no"
    kubectl auth can-i list pods --as=system:serviceaccount:default:default -n default

    echo "Test 3: Create pods - Expected: no"
    kubectl auth can-i create pods --as=system:serviceaccount:default:default -n default

    echo "Test 4: Delete deployments - Expected: no"
    kubectl auth can-i delete deployments --as=system:serviceaccount:default:default -n default

    echo "Test 5: List pods - Expected: yes"
    kubectl auth can-i list pods --as=system:serviceaccount:monitoring:prometheus-server -n monitoring

    echo "Test 6: List services - Expected: yes"
    kubectl auth can-i list services --as=system:serviceaccount:monitoring:prometheus-server -n monitoring

    echo "Test 7: Get secrets - Expected: no"
    kubectl auth can-i get secrets --as=system:serviceaccount:monitoring:prometheus-server -n monitoring

    echo "Test 8: Delete pods - Expected: no"
    kubectl auth can-i delete pods --as=system:serviceaccount:monitoring:prometheus-server -n monitoring

} > "$evidence/rbac-checks.txt" 2>&1

# Test whether unauthorized pods can access my database.
echo "Running NetworkPolicy tests"

db_ip=$(kubectl get service db -o jsonpath='{.spec.clusterIP}')

{
    date -u

    kubectl get networkpolicy db-clients -o yaml

    echo "Checking database readiness"
    kubectl exec deployment/db -- pg_isready

    for namespace in default monitoring
    do
        echo "Testing namespace: $namespace"
        echo "Expected: Blocked"

        kubectl apply -n "$namespace" -f - <<EOF
apiVersion: v1
kind: Pod
metadata:
  name: netpol-test-$namespace
  labels:
    app: netpol-test
spec:
  restartPolicy: Never
  containers:
  - name: test
    image: postgres:16
    imagePullPolicy: IfNotPresent
    command: ["sleep", "600"]
    resources:
      requests:
        cpu: 10m
        memory: 16Mi
      limits:
        cpu: 100m
        memory: 32Mi
EOF

        if kubectl wait -n "$namespace" \
            --for=condition=Ready pod/netpol-test-$namespace \
            --timeout=60s
        then
            kubectl exec -n "$namespace" netpol-test-$namespace \
                -- pg_isready -h "$db_ip" -p 5432 -t 5

            echo "Connection test exit code: $?"
        else
            echo "Test incomplete: pod was not ready"
        fi

        kubectl delete pod netpol-test-$namespace \
            -n "$namespace" --ignore-not-found --timeout=60s
    done

} > "$evidence/netpol-tests.txt" 2>&1

# Check whether my branch protection ruleset is active.
echo "Checking branch protection"

gh api repos/vo000183-rgb/inet4031-kevin/rulesets \
    --jq '.[] | "\(.id) \(.name) \(.enforcement)"' \
    > "$evidence/branch-protection.txt" 2>&1

echo "Branch protection check exit code: $?" >> "$evidence/exit-codes.txt"

# Check the deployment gate results.
echo "Checking deployment gate"

gh pr checks 31 \
    > "$evidence/deploy-gate-checks.txt" 2>&1

echo "Deployment gate check exit code: $?" >> "$evidence/exit-codes.txt"

# Record when my scans finished.
date -u >> "$evidence/run-info.txt"

echo "Evidence saved to $evidence"
cat "$evidence/exit-codes.txt"
