# 05 – Recovery Test (Not Yet Performed)

## Status
**Not performed.** The user intentionally stopped after completing backup and integrity verification to prepare documentation.

## Planned objective
In a later session, perform a controlled restoration test using the verified backup file, without risking the working router configuration.

## Before any recovery action
1. Confirm console access to R2.
2. Preserve the original `R2-running-config.txt` and `R2-startup-config.txt` files unchanged.
3. Create a separate working copy of the backup file if modifications are needed.
4. Review the exact IOS restore method supported by this IOL image.
5. Define the expected configuration and rollback procedure before changing the router.
6. Do not reload or erase the router as part of an unplanned test.

## Evidence to add after the future test
- The restore method and exact commands actually used.
- Before-and-after configuration evidence.
- Connectivity verification.
- Any errors and their resolution.
- A new timestamped backup after successful recovery.

Do not mark this stage complete until a restore has actually been performed and verified.
