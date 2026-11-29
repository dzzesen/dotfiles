# Spec Delta

## ADDED Requirements

### Requirement: Scoped file association changes
During live cleanup, the maintainer SHALL change only the approved per-user file associations. The replacement application SHALL be installed and advertise support for the affected file types. The maintainer SHALL preserve a way to restore the prior defaults and verify the resulting associations before retiring an app that handled those files.

#### Scenario: A user selects a replacement image viewer or media player
- **WHEN** the owner approves switching specific file types to a replacement app
- **THEN** the approved types resolve to the replacement, representative files open with it, and folder, browser, and other unrelated defaults remain unchanged

#### Scenario: A replacement fails verification
- **WHEN** an approved association does not resolve to the replacement or the replacement cannot open a representative file
- **THEN** the maintainer stops before the related uninstall and can restore the prior associations for the affected types without reverting unrelated preferences

### Requirement: Exact live uninstall transactions
The maintainer SHALL preview each live uninstall batch on the target machine and obtain approval for the exact package set before running it. A transaction that would remove an unapproved package, affect a retained dependency, or leave a required replacement unverified SHALL NOT proceed. The maintainer SHALL verify installed state and the affected replacements after each batch.

#### Scenario: A retained replacement was installed as a dependency
- **WHEN** an app slated for removal currently pulls in a replacement that the owner intends to keep
- **THEN** the maintainer verifies that the replacement is explicitly retained before the uninstall and still installed afterward

#### Scenario: A transaction differs from its approved scope
- **WHEN** the removal preview or the live transaction includes an unapproved package or the package manager reports a dependency conflict
- **THEN** the batch is not executed as proposed, and the maintainer reports the difference without forcing removal or broadening its scope

#### Scenario: A retained app fails after the uninstall
- **WHEN** the verified installed state differs from the requested outcome or a retained app fails its post-removal smoke test
- **THEN** the maintainer stops further batches and offers the rollback for the affected change before continuing

### Requirement: Preserve user state during package cleanup
Uninstall approval SHALL NOT authorize removing app profiles, configuration, credentials, documents, or project and game data from the user's home. App-specific settings cleanup SHALL require separate approval of the paths and a recoverable backup, and SHALL preserve shared settings and user data.

#### Scenario: A retired app leaves local settings behind
- **WHEN** a package uninstall finishes but the app still has files in the user's home
- **THEN** those files remain intact unless they are separately approved app-specific settings with a verified backup
