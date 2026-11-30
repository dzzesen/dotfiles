# system-recovery Specification

## Purpose

Provide a short recovery path from a compatible base system that uses the repository's installer and configuration sources without losing essential restore steps.

## Requirements

### Requirement: Concise recovery entry point
The root README SHALL explain the prerequisites and ordered steps for installing packages, deploying user configuration with Dotter, and installing system configuration explicitly from a compatible base system. It SHALL point to the relevant repository paths without duplicating package descriptions, package lists, or Dotter mappings.

#### Scenario: Restore after a reinstall
- **WHEN** the owner opens the README on a fresh compatible base system
- **THEN** it is clear which tools must already be available, which install and deployment commands to run and in what order, and which commands require elevated privileges

#### Scenario: Inspect what the repository installs or deploys
- **WHEN** the owner or an agent wants to know which packages or configs are managed
- **THEN** the README points to the executable package inventory and Dotter user mappings, and identifies the tracked sources for the system install commands

### Requirement: Necessary local-state restore information
For local state or generated files required by the retained configuration, the recovery procedure SHALL state how to restore or regenerate them when that information cannot be inferred from tracked files. It SHALL NOT include secret values or private state.

#### Scenario: A retained config includes generated files
- **WHEN** an active configuration depends on local include files that a clean install does not yet have
- **THEN** the recovery procedure identifies how to obtain them and when they must be present to validate or start the session

#### Scenario: A tool requires credentials or local preferences
- **WHEN** a restored application needs authentication or machine-local data the repository intentionally excludes
- **THEN** the recovery procedure identifies the external restore or setup step where necessary without putting that data into Git

### Requirement: Keep host-specific actions explicit
The recovery procedure SHALL distinguish automated package and config restoration from host-specific or potentially disruptive setup. It SHALL NOT rely on package installation to change disks, switch the running desktop, or deploy privileged config.

#### Scenario: Apply privileged configuration
- **WHEN** the owner reaches a privileged deployment step after package installation
- **THEN** the file install and service commands are shown separately for each system component, along with prerequisites and precautions for disruptive actions