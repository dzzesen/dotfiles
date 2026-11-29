# Tasks

## 1. Review the working system

- [x] 1.1 Inventory every tracked app or component with settings or extras, including `idle_configs/` and unmapped extras. Compare package/provider presence, effective config, Dotter targets, service/process or integration evidence, and alternatives. Verify the review covers every tracked config owner and distinguishes observed use from unknown use.
- [x] 1.2 Present keep/remove/defer recommendations and ask about ambiguous use, fallbacks, and manual imports. Verify each removal candidate has its own confirmed disposition for config retirement and package uninstall; leave undecided items intact.
- [x] 1.3 Reconcile the repository lists with explicit and foreign pacman packages and live global-manager inventories. Verify all overlapping entries are deduplicated, every live-only item is reviewed, and each omitted explicit install has an explained base-provided, unmanaged, or retirement disposition.

## 2. Implement and verify the package installer

- [x] 2.1 Add executable `install.sh` using the reconciled inventory, one helper call per entry, and the required manager order. Verify its executable bit, uniqueness and group order, shell syntax and ShellCheck results, and operation without `packages/` present.
- [x] 2.2 Validate with local manager stubs: each attempt prints the manager and package before invocation, an early failure returns nonzero and prevents all subsequent calls, a corrected rerun tolerates earlier successes, and empty manager groups require no executable. Exercise missing prerequisites and a failure in a later group without installing real packages.
- [x] 2.3 Document the package bootstrap sequence in the README, including home Dotter deployment before pnpm globals, the global bin directory/PATH, and Cargo setup as applicable. Verify the order against manager behavior, and check a sample successful and failed Zed package maintenance operation against the specification without modifying host packages.

## 3. Reorganize and verify managed configuration

- [x] 3.1 Move shared global agent instructions under `configs/agents/`, retain app-owned Zed and Claude Code settings, and share only the selected overlapping skills. Verify through the mapping and a staged or approved deployment that both instruction paths resolve to the same source and that generated skills and unrelated local state are preserved.
- [x] 3.2 Rehome retained configs and manual extras by owner and centralize Dotter mappings while preserving profile selection, privilege boundaries, and separate caches. Update the corresponding README deployment commands and any retained import instructions; verify the profile previews contain only intended targets and changes.
- [x] 3.3 Check the live versus tracked pacman repository configuration and resolve the incompatible default mapping. Test the relevant profiles without replacing the live file or running hooks; verify the home profile has no privileged target or service action and the system profile does not propose an incompatible pacman override.
- [x] 3.4 Retire only approved obsolete configs, removing or migrating Dotter references as appropriate. Verify no active includes, bindings, or profiles still reference them and that formerly deployed targets are accounted for in the migration preview or an approved cleanup.

## 4. Complete the recovery entry point and retire old inventories

- [x] 4.1 Trace the Dux/Niri include files and other retained local prerequisites. Verify Niri syntax with files obtained by the documented restoration or generation route, and record only the essential local-state handoffs and safe privileged steps in the short README.
- [x] 4.2 Remove the superseded TXT inventories and historical package lists after the installer and new README cover their retained information. Verify there are no remaining consumers of the old lists and that the root README points to the installer and Dotter without duplicating their contents.

## 5. Review the integrated recovery path

- [x] 5.1 Walk through the documented sequence from a compatible base using staged or read-only checks. Verify the package, user-config, and privileged-config steps have no circular prerequisites, and report any check that still needs a real reinstall or live smoke test.
- [x] 5.2 Review the final deployment and uninstall decisions with the owner. Verify the outcome distinguishes validated repository changes, separately approved live work with confirmed results, and any intentionally deferred live actions; do not treat this change as blanket approval to run them.
