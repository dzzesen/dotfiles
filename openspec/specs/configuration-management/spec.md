# configuration-management Specification

## Purpose

Make the configuration used by this setup easy to locate, deploy, and review. Keep retained fallbacks explicit and share global agent files without duplicating state.

## Requirements

### Requirement: Discoverable configuration ownership
The repository SHALL keep retained configuration sources under a clearly named owner. Dotter SHALL identify destinations for managed user configuration, and the README SHALL identify destinations for managed system configuration. Manually imported extras SHALL remain distinct from managed configuration.

#### Scenario: Locate a configured application
- **WHEN** a maintainer wants to change a managed application setting
- **THEN** the configuration tree identifies the owning application or shared concern, and either the Dotter mappings or the README's system install commands identify where it is deployed

#### Scenario: Find a retained manual extra
- **WHEN** the owner keeps a browser import or another extra that Dotter does not deploy
- **THEN** its location and how it is applied are clear without implying that it is deployed by default

### Requirement: Evidence and approval for cleanup
Before removing a tracked config or uninstalling a package during cleanup, the maintainer SHALL review live installation, deployment and use evidence, dependencies or references, and alternatives where relevant. Uncertain use or fallback status SHALL be referred to the owner, and removal SHALL require approval for the specific action.

#### Scenario: An alternative is present but not observed in use
- **WHEN** an editor, desktop, shell, or related config appears redundant but may serve as a fallback
- **THEN** it is marked for review rather than removed based on package presence or a process snapshot alone

#### Scenario: Approve config cleanup without uninstalling
- **WHEN** the owner approves removing obsolete tracked settings but has not approved uninstalling the corresponding package
- **THEN** the settings can be retired after checking references and live deployment, but the package remains installed

### Requirement: Shared global agent configuration
The repository SHALL manage global settings for Zed and Claude Code without storing their project-specific settings or machine-local state in the shared agent area. Where both use the same global instructions or skill content, their supported paths SHALL resolve to one canonical source.

#### Scenario: Update global agent instructions
- **WHEN** a maintainer updates the shared agent instructions and deploys the configuration
- **THEN** Zed and Claude Code read the updated instructions from the same canonical tracked file via their respective paths

#### Scenario: Preserve app-specific settings and local state
- **WHEN** the global agent configuration is deployed
- **THEN** each application retains its own settings where their formats differ, and credentials, history, and machine-local agent state remain outside version control and are not replaced

### Requirement: Safe Dotter deployment
The repository SHALL use Dotter only for managed user configuration and preview changes before deployment. It SHALL preserve unrelated destination files and require explicit approval before replacing an unexpected target.

#### Scenario: An unexpected target already exists
- **WHEN** the dry run reports a conflicting target
- **THEN** the maintainer reviews the existing file and does not overwrite it without explicit approval

#### Scenario: Deploy user configuration independently
- **WHEN** a maintainer deploys only the user configuration
- **THEN** that deployment does not write to privileged targets or invoke system service actions

### Requirement: Explicit system configuration installation
The repository SHALL install managed system settings, including NetworkManager, the xremap udev rule, and greetd, as regular files from tracked sources using explicit commands in the README, not Dotter. Changing privileged live state SHALL require separate approval.

#### Scenario: Apply one system configuration change
- **WHEN** the owner approves applying a changed system configuration
- **THEN** only the relevant destination is replaced, and any service activation or restart is an explicit separate action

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
