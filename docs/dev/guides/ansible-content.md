# Ansible content under the 2.22 engine

For anyone writing or editing a playbook, role, or inventory variable in this repo -- human or agent.
When you would read it: before writing new Ansible content, before touching content written before ansible-core 2.19, or when a play fails on a templating or conditional error and the message table below names it.

The engine is hash-locked: ansible-core 2.22.1 rides the devenv pin ([devenv.nix](../../../devenv.nix), OPS-76), and the collections ride [ansible/requirements.yml](../../../ansible/requirements.yml).
Style is enforced, not remembered: the lint gate's ansible-lint leg ([tools/lint.sh](../../../tools/lint.sh), OPS-79) runs on every commit, and every skip it honors is an adjudicated exception recorded with its reason in [.ansible-lint](../../../.ansible-lint).

## What 2.19 changed (and why old habits break)

ansible-core 2.19 inverted the templating trust model (data tagging): a value that arrives from a task result, a lookup, or any runtime source is data, not a template, and Ansible no longer re-renders it.
It also removed multi-pass templating and the silent coercion that used to paper over non-boolean conditionals.
The fleet's content already follows the rules below; new content must too.

| Old habit (pre-2.19) | Write now |
|---|---|
| `when:` wrapping a `{{ var }}` expression | a bare expression -- the braces and the quotes both go |
| a truthy-string test (`when: inventory_hostname`) | a genuine boolean test -- non-boolean conditionals error now |
| `ansible_os_family`, `ansible_distribution_release` | `ansible_facts['os_family']` -- injected fact vars are gone in 2.24 |
| `with_items:` / `with_dict:` | `loop:`, with `dict2items` for mappings |
| `loop:` over a bare `range(...)` | convert to a list first -- no implicit coercion anymore |
| `bool` coercion of free-form input | `convert_bool` for input; `bool` for real booleans only |
| `{{ ansible_managed }}` raw into a file | through `comment` so it lands commented |
| a value from an untrusted source that must re-render | `trust_as_template` -- the deliberate escape hatch, never a default |
| `command` failing only on a non-zero `rc` | an explicit `changed_when:`/`failed_when:` -- 2.21 deprecated inferring failure from `rc` |

The exact rewrites:

```yaml
when: 1 + n == 2
when: inventory_hostname | length > 0
loop: "{{ d | dict2items }}"
loop: "{{ range(0, 3) | list }}"
converted: "{{ x | convert_bool }}"
managed: "{{ ansible_managed | comment }}"
forced: "{{ value | trust_as_template }}"
```

Sources: the ansible-core 2.19 and 2.21 porting guides (docs.ansible.com/ansible-core/2.19/porting_guide_2.19.html and the 2.21 equivalent); the same reasoning behind the repo's facts convention is recorded on the node_glue role itself.

## Error messages worth recognizing

| Message | Cause | Fix |
|---|---|---|
| `Conditional result was ... of type 'str'` | a non-boolean `when:` under 2.19+ | add a predicate -- a length test, an equality test, `is defined` |
| `failed at splitting arguments, either an unbalanced jinja2 block or quotes` | an apostrophe inside a shell block makes the quote count odd | plain wording, no apostrophes, inside shell blocks -- the first offense was a comment saying "grep's" |
| a template renders literally, braces intact | the value lost template trust under data tagging | the `trust_as_template` escape hatch, or move the rendering to where the value originates |
| `Type 'range' is unsupported` | 2.19 removed implicit conversion | pipe it through `list` |
| every run reports `changed` on a `command`/`shell` task | the module always reports changed | a module where one exists, else `changed_when:` with a marker echo (the house pattern below) |

## House patterns the gate keeps honest

- Relative `include_tasks` (`../../container_guest/tasks/docker.yml`), not `{{ playbook_dir }}/...`: relative paths resolve against the role's tasks dir at runtime -- the same mechanism container_guest's own main.yml uses -- and ansible-lint can resolve them too.
- Guarded shell probes echo a marker (`APPLIED`, `ENSURED`, `SWEPT`) and the task's `changed_when:` tests for it; the scripts run `set -euo pipefail`, and any grep whose no-match is a signal carries `|| true` (the nvidia-uvm probe in [guests.yml](../../../ansible/playbooks/guests.yml) is the worked example).
- One-shot, guard-gated tasks carry an explicit `changed_when: true` with a comment naming the guard; the guard is the idempotence, the comment says so.
- Restore copies carry `mode: preserve` (the dump's own modes ride through), with ownership set by a follow-up task.
- Task-level `vars:` sits beside the module key, never indented inside its args -- neither syntax-check nor ansible-lint flags the misplacement, and the task dies at runtime.
- A folded `>-` scalar is a plain scalar: it joins lines with single spaces but does not process backslash escapes the way a double-quoted scalar did. After folding anything escape-bearing (a regex), re-check the escapes and probe the render is byte-identical -- never assume it.

## The adjudicated exceptions

These live in [.ansible-lint](../../../.ansible-lint) and on `# noqa:` lines next to their reasons; grow that list only with a reason a reader can check:

- task names stay lowercase verb-first (house style since OPS-7; the casing rule would churn every role for nothing).
- register names stay short with a leading underscore (`_mp_apply`), not role-prefixed.
- ntfy rides `state: latest` on purpose: the backbone updates through converge, and the repo pin discipline does not apply to a Debian repo mirror.
- `apt-get clean` runs as a command because no module wraps it.
