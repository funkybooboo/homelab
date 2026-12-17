{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

# The homelab's toolchain, hash-locked (OPS-76): gitleaks and
# ansible-core come from the pinned nixpkgs (devenv.lock), so no
# install ever resolves from PyPI at random -- the engine that
# converges the fleet is bit-for-bit the version this file pins.
# The galaxy collections stay on `devenv tasks run deps`: devenv
# locks the engine, not the collections.
# The task names match the fleet loop's history (mise-era names,
# OPS-27): `devenv tasks run <name>` is the front door.
{
  # https://devenv.sh/packages/
  # The repo's whole invoked runtime is locked (v2 doctrine): bash,
  # the text utilities, git, and systemd-analyze join the headliners
  # -- everything the tasks and guards execute comes from the lock,
  # never from the machine. Editors and human-shell conveniences
  # stay system concerns.
  packages = [
    pkgs.bashInteractive
    pkgs.coreutils
    pkgs.gnugrep
    pkgs.gnused
    pkgs.gawk
    pkgs.git
    # the unit-verify check: systemdMinimal lacks systemd-analyze;
    # full systemd carries it (262.2 on the pin)
    pkgs.systemd
    pkgs.gitleaks
    # ansible-lint 26.11.1, same nixpkgs pin as ansible-core: the
    # lint gate runs it over ansible/ (OPS-79), so the style rules
    # (FQCN, risky permissions, loops) have an enforcer, not a
    # convention. Profile: shared -- the production bar fights
    # adjudicated exceptions (ntfy rides state: latest on purpose;
    # cronmaster chains .changed by design); .ansible-lint records
    # the skips and the reasons.
    pkgs.ansible-lint
    # ansible-core 2.22.1 (the rolling pin carries the exact version
    # the galaxy pins were built against; rolls only via
    # `devenv tasks run pins`). withPackages, NOT the bare package:
    # it yields a real python whose imports work standalone (the
    # bare package's python is a runtime-bootstrapped wrapper whose
    # interpreter cannot import ansible -- the lint gate learned
    # this the hard way), and the same env serves ansible-playbook,
    # ansible-galaxy, and the jinja compile's interpreter.
    (pkgs.python314.withPackages (ps: [ ps.ansible-core ]))
  ];

  # Every fleet-loop task sources every local/*.env before running;
  # the preamble lives in each task so the semantics never depend on
  # the caller's shell.
  tasks = {
    "fleet:deps" = {
      exec = "cd \"$DEVENV_ROOT\" && ansible-galaxy collection install -r ansible/requirements.yml";
    };
    "fleet:converge" = {
      exec = ''
        cd "$DEVENV_ROOT"
        set -a
        for f in local/*.env; do [ -f "$f" ] && . "$f"; done
        set +a
        ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook -i ansible/inventory/hosts.yml ansible/playbooks/site.yml
      '';
    };
    "fleet:verify" = {
      exec = ''
        cd "$DEVENV_ROOT"
        set -a
        for f in local/*.env; do [ -f "$f" ] && . "$f"; done
        set +a
        ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook -i ansible/inventory/hosts.yml ansible/playbooks/site.yml --check --diff
      '';
    };
    "fleet:update" = {
      exec = ''
        cd "$DEVENV_ROOT"
        bash tools/roll-pins.sh
        set -a
        for f in local/*.env; do [ -f "$f" ] && . "$f"; done
        set +a
        ANSIBLE_CONFIG=ansible/ansible.cfg ansible-playbook -i ansible/inventory/hosts.yml ansible/playbooks/maintenance.yml
      '';
    };
    "fleet:pins" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/roll-pins.sh && devenv update";
    };
    "guard:lint" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/lint.sh";
    };
    "guard:rulebook-check" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/rulebook.sh check";
    };
    "guard:selftest" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/selftest.sh";
    };
    "guard:rulebook" = {
      exec = "cd \"$DEVENV_ROOT\" && bash tools/rulebook.sh";
    };
    "secrets:scan" = {
      exec = "cd \"$DEVENV_ROOT\" && gitleaks detect --no-banner --redact -v";
    };
    "secrets:scan-staged" = {
      exec = "cd \"$DEVENV_ROOT\" && gitleaks protect --staged --no-banner --redact -v";
    };
  };

  # Entering the shell is the one-time setup: it wires the git hooks
  # (the repo carries its own .githooks, so devenv's hook module
  # stays off) and puts the pinned tools on PATH.
  enterShell = ''
    git config core.hooksPath .githooks
  '';
}
