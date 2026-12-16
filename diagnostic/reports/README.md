# Diagnostic reports

Generated reports are written here by diagnostic/run.sh.

- latest.md is replaced on every confirmed upload.
- services/<module>/latest.txt is replaced for each module.
- history/<UTC timestamp>/ preserves the complete report and each module's
  output for before/after comparison.

Reports contain infrastructure metadata and must remain in a private
repository. Do not manually add credentials, config files, or secrets here.
