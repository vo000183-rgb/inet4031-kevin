# Week 12 - Gitleaks Findings

## Scan Results

During Week 11, I scanned my Git history using Gitleaks and did not find any leaked secrets. Since I made several changes to my repository this week, I wanted to run another scan.

My second scan checked 47 commits and found 6 potential leaks.

## Reviewing the Findings

After reviewing the Gitleaks report, I noticed that all six findings came from the Trivy JSON reports I committed this week.

The affected files were:

- `trivy-image-before.json` - Lines 64 and 151
- `trivy-image-before-rescan.json` - Lines 63 and 150
- `trivy-image-after.json` - Lines 64 and 151

All six findings were detected under the generic-api-key rule.

I looked into the affected lines and found that they contained the same GPG signing-key fingerprint from my Python Docker image. This is a public fingerprint used for software verification rather than a password or private API key.

## Final Results

- Commits scanned: 47
- Total findings: 6
- False positives: 6
- Unresolved findings: 0

I classified all six findings as false positives based on my review. I will keep my original scan report as evidence so the findings and my reasoning can be reviewed later.

## Week 12 Final Rescan

I ran Gitleaks again on December 1, 2026, at 03:10 UTC after completing my additional Week 12 documentation and security tests.

The commit at the time of my scan was `fb302f1c585555e49c37ebacd78666bcc1371aaf`.

My final scan results were:

- Commits scanned: 54
- Total findings: 6
- Previously documented false positives: 6
- New findings: 0
- Unresolved secrets: 0
- Exit code: 1
- Scan duration: 1.14 seconds

I compared the findings with my previous Gitleaks report and confirmed that all six findings were the same public Python GPG signing fingerprint that I previously documented. No new findings were reported after adding my Week 12 commits.

My final scan results are saved in `evidence/gitleaks-final.json`. Based on the Git history scanned, control C04 remains Pass.
