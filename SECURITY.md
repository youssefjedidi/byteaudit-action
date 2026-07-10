# Security

Report wrapper or distribution vulnerabilities privately through GitHub's
security-advisory interface for this repository. Do not include private audited
source code in a public issue.

The wrapper requires only `contents: read`, does not use `pull_request_target`,
verifies the engine SHA-256 before execution, and writes generated reports to
runner-temporary storage. Repository owners should pin the action to a full
commit SHA and review report-artifact retention for their privacy requirements.
