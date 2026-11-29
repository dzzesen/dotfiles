# package-provisioning Specification

## Purpose

Make the desired system packages and global tools readable in the same file that installs them, and keep that inventory aligned with deliberate changes to the machine.

## Requirements

### Requirement: One executable package inventory
The repository SHALL keep the managed system packages and global tools in one standalone install script. Each managed package SHALL have one readable manager-helper invocation on its own line. The installer SHALL NOT read separate package TXT lists or enumerate dependencies supplied by the package manager solely because they are installed.

#### Scenario: Look up a package or its install method
- **WHEN** a maintainer opens the installer to find an intentionally managed package or global tool
- **THEN** a single entry identifies the package and its manager, without consulting a second inventory

#### Scenario: A package exists in both legacy system lists
- **WHEN** the old system and AUR lists both name a package that is retained
- **THEN** the installer contains one entry for that package, using the same Paru section as other system packages

### Requirement: Deterministic manager order
The installer SHALL attempt Paru packages first, followed by pnpm, uv, Cargo, and then any remaining managers in an explicit order. A manager with no managed entries SHALL NOT be required to run the installer.

#### Scenario: Restore a mixed package inventory
- **WHEN** the inventory has entries in each of the first four manager groups
- **THEN** all Paru entries run before the first pnpm entry, all pnpm entries before the first uv entry, and all uv entries before the first Cargo entry

### Requirement: Visible fail-fast installation
The installer SHALL identify the package and manager before attempting each install and stop the entire run with a nonzero exit status on the first failed package. It SHALL NOT attempt later packages after a failure.

#### Scenario: A manager rejects a package
- **WHEN** a manager fails on an entry and there are later packages in the same or another group
- **THEN** the output identifies the failed entry, the installer exits nonzero, and no later package is attempted

#### Scenario: Correct the cause and rerun
- **WHEN** an earlier run installed some packages and then failed
- **THEN** those earlier installs are not undone, and a subsequent run can handle the already-installed entries and resume making progress

### Requirement: Keep the inventory aligned with package changes
When managing packages through the Zed agent in this project, the maintainer SHALL verify the result and update the installer in the same operation to reflect each successful explicit install or removal. The installer SHALL NOT record an intended change as completed when the manager did not carry it out.

#### Scenario: Install or remove a managed package
- **WHEN** an approved install or removal succeeds and the resulting state is verified
- **THEN** the corresponding entry is added or removed in the same maintenance operation, without creating a second inventory

#### Scenario: A requested operation fails
- **WHEN** an installation or removal fails without changing that package's installed state
- **THEN** the corresponding inventory entry stays unchanged and the failure is reported
