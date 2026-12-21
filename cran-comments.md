## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new submission.

The local check also reported "checking for future file timestamps ...
unable to verify current time", which comes from the check machine being
unable to reach the time server, not from the package.

## Notes

The package bundles curated tables (about 100 KB of CSV) and makes no
network requests. Examples and tests run offline.
