# Reporting a problem

Keep policy reports, backups and LAPS output out of issues. A policy GUID and a made-up OU are enough to describe a mismatch. Use a fictional GUID.

For a bug you can reproduce with fictional data, open an issue with the commit, expected result and what you saw. For sensitive reports, use GitHub private vulnerability reporting if available. Otherwise contact me through [LinkedIn](https://www.linkedin.com/in/jacob-engel-system-administration/) to arrange a private channel. Send no credentials or device records. Revoke any exposed credentials first.

Before pushing, run `git diff --cached` and `python tools/check_publication.py` from the repo root. The script checks tracked working files for selected exports, credential patterns and personal email addresses. Review the staged changes separately for names, domains, screenshots and client details. CI runs after upload and cannot undo a disclosure.
