# Verification scope · 2026-12-22

| Check | Result |
|---|---|
| Terraform CLI 1.16.5 and Scaleway 2.95.0 Linux packages | Matched publisher SHA256 files. No independent signature verification. |
| Vendored files | Compared against the source archive named in NOTICE |
| Formatting | Root, test and Forta model files passed |
| Offline model | Validated. Eight Terraform cases passed |
| Review script | Four Python tests passed on synthetic plans |
| Init | Passed from local filesystem mirror with read-only lock |
| Provider validation | Blocked locally by unavailable Unix domain sockets |
| Root mock run | Pending provider validation on a runner |
| GitHub Actions | Workflow prepared. No hosted run attested |
| Cloud resources | No live deployment or acceptance test |

A pass on the model is not a pass on the cloud API. Run the full workflow on an unprivileged hosted runner, then record a separate reviewed sandbox plan.
