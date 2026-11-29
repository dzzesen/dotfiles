# configuration-management Specification

## Purpose

Make the configuration used by this setup easy to locate, deploy, and review. Keep retained fallbacks explicit and share global agent files without duplicating state.

## Requirements

### Requirement: Discoverable configuration ownership
The repository SHALL keep retained configuration sources under a clearly named owner and identify every managed destination and its deployment profile through Dotter. A retained but manually imported extra SHALL be distinguishable from automatically deployed configuration.

#### Scenario: Locate a configured application
- **WHEN** a maintainer wants to change a managed application setting
- **THEN** the configuration tree identifies the owning application or shared concern and the Dotter configuration identifies where it is deployed and whether it is part of the default profile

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
The repository SHALL use Dotter for managed config changes and preview each affected profile before deployment. It SHALL preserve unrelated destination files and require separate approval before replacing an unexpected target or changing privileged live state.

#### Scenario: An unexpected target already exists
- **WHEN** the dry run reports a conflicting target
- **THEN** the maintainer reviews the existing file and does not overwrite it without explicit approval

#### Scenario: Deploy user configuration independently
- **WHEN** a maintainer deploys only the user configuration
- **THEN** that deployment does not write to privileged targets or invoke the privileged profile's service actions
