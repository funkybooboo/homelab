# The knowledge base reorganization map (2026-12-02)

The USER-17 migration worksheet -- the full cartography of the
vault at `/home/nate/Documents/knowlege_base` into the granular
book model (amended
[ADR-0025](../../docs/adr/0025-writebook-knowledge-base.md)):
one topic per book, chapters are sub-topics, live books, pruning
rides the migration. The operator authors; this map is the
triage + the destination. The vault stays as the staging copy.

Survey facts grounding this map (2026-12-02): 469 files (413
md, 56 non-md) -- 86 stubs under 800 bytes, 72 tiny, 231 small,
80 real. The vault is ALIVE (339 md touched in 2026; newest
edits Aug 2026: regex, numerical bases, sql, valgrind).

## THE CLEANUP VERDICTS

### Prune outright (not worth a chapter)

- **~15 compiled binaries** checked into `Examples/C/` (the
  15-22K executables: `oop_demo`, `inspect_process`,
  `static_demo`, the five valgrind binaries, assembly
  binaries). Build artifacts, not knowledge. The .c sources and
  the .md lessons stay; the binaries go.
- **Zero/near-byte session stubs** (~12 files, 0-211 bytes):
  `thoughts.md` (0B, the very first file named in the old
  survey -- it never got a thought), School date-files at
  0B/15B/32B/51B/73B/163B/181B/211B.
- **Index READMEs** (`Protocols/README.md`, the `README.md`
  index files whose only job was listing their dir): writebook's
  library page IS the index. Content READMEs stay (many are
  real lessons -- check each before deleting; `c_static/README`
  is a 9.8K lesson, not an index).
- **`Protocols/ssl_tls_overview.md` + `SSL.md` + `TLS.md`** --
  not pruned but MERGED (see below).

### Collapse, do not migrate as-is

- **`Certifications/` (44 files, all ~300-700B link-stubs)**
  -- description + URLs, zero knowledge. Verdict: collapse to
  ONE shortlist (a single page listing the certs worth
  pursuing), or prune entirely. Never 44 chapters. The misfiled
  `make nixpkg for sasm project.md` refiles to the tooling
  notes.
- **`Apache/` (44 uniform 3-6K one-pagers, all the same
  "Apache X is a powerful..." AI-era shape)** -- keep ONLY the
  projects actually in play (candidates worth a real read:
  kafka, spark, airflow, maven, http server, flink; the rest
  are encyclopedia filler). Each survivor earns a chapter, not
  a book, under a single **Book: The Data Stack** (or its own
  book when it has real depth -- kafka might).

### Dedupe / merge (two drifted copies exist)

- **Bun**: `Programming/Bun/` and `Examples/Bun/` are the
  same tutorial series in two drifted copies (checksums differ,
  sizes near-identical). Merge to one source during authoring.
- **Valgrind**: `Tools/{valgrind_basics, advanced_usage,
  leak_detection, memory_errors}.md` and
  `Examples/C/valgrind/{same names}.md` -- the same doc pair
  twice. One source; the .c demos + outputs become chapter
  content.
- **System vs Examples/C**: `System/{elf_format,
  process_anatomy, loading_process}.md` duplicated (one as a
  488B stub) under `Examples/C/executable_process/`. Merge.
- **SSL/TLS trio**: `SSL.md`, `TLS.md`,
  `ssl_tls_overview.md` (also duplicated in
  `Examples/C/ssl_tls/`) -- ONE TLS book.
- **Git**: `git-remote-gcrypt` sits under Tools; the
  `SoftwareEngineering/Git Branches.md` (9.3K) belongs in the
  Git book.

### Keep, untouched

`Protocols/*` (all real), `Rust/*` (the jewel: 28 real notes +
3 PNG diagrams that prove writebook's picture pages), the
C lessons, the AWS + Firebase stacks, `Personal/Rules`,
`regex.md` + `numical_bases.md` (alive, recently edited),
`School/Thesis` + cheat sheets, `Daily/` (see open calls).

## THE LIBRARY MAP (granular books, in migration waves)

### Wave 1 -- Protocols (every file is real, 2-6K each)

| Book | From | Notes |
|---|---|---|
| **SSH** | `Protocols/SSH.md` (131 lines) | the exemplar; chapters: what/keys/tunneling/hardening |
| **TLS** | SSL.md + TLS.md + ssl_tls_overview.md merged | the dedupe test |
| **HTTP** | HTTP.md (+ REST.md as a chapter -- call below) | |
| **TCP/IP** | TCP.md, UDP.md, IP.md as chapters | one stack, one book -- call below |
| **Sockets** | Sockets.md | |
| **DHCP** | DHCP.md | |
| **NAT** | NAT.md | |
| **GraphQL** | GraphQL.md | |
| **SOAP + RPC** | SOAP.md, RPC.md -- one book or two tiny ones? | call below |
| **Email** | SMTP.md, IMAP.md, POP3.md | one transport book w/ 3 chapters, or 3 smalls -- call below |
| **FTP, RDP, OCPP** | each one small book | OCPP (EV charging) is the fun one |

### Wave 2 -- Tools + runtimes

| Book | From | Notes |
|---|---|---|
| **Docker** | `Linux/Tools/docker/*` (7 notes -> 7 chapters) | |
| **Kubernetes** | `Linux/Tools/k8s/*` (12 notes) | |
| **Git** | Git/{basic, reauthor}, git-remote-gcrypt, SE/Git Branches | the merge |
| **Valgrind** | the deduped Tools+Examples pair + .c demos | |
| **Bash** | `Tools/bash/basic.md` | |
| **GDB** | `Tools/gdb` | |
| **cloud-init** | `Tools/cloud-init/basic.md` | |
| **CLI Toolbox** | eza, bat, fish, fnm, glow, asciinema one-pagers | one book, a chapter each -- call below (they are ONE topic: the toolbox) |
| **Assembly** | `Programming/Assembly/*` + `Examples/C/assembly_examples/*` | |

### Wave 3 -- Languages

| Book | From | Notes |
|---|---|---|
| **Rust** | `Programming/Rust/*` (28 notes + 3 PNGs) | the jewel; images migrate as picture pages |
| **C** | `Programming/C/*` + the Examples/C md lessons (static, interfaces/OOP, executable_process deduped with System/) | the 23 .c files become inline chapter code; binaries pruned |
| **Java** | `Programming/Java/*` (15 notes) | chapters: JVM/JDK/JRE, JPA/Hibernate, Spring, JDBC, JMS... |
| **Bun** | the merged Programming+Examples copies | |
| **JavaScript** | basic, node, deno, typescript (chapters) | |
| **C++** | IO, Pointers, Random (3 chapters -- or fold into a C-family note) | small |
| **Kotlin** | Classes, Null handling | small |

### Wave 4 -- Cloud + infra

| Book | From | Notes |
|---|---|---|
| **AWS** | `Cloud/aws/*` (44 notes, nested) | chapters per service: IAM, EC2, VPC+networking, storage, lambda, the data stack |
| **Firebase** | `Cloud/firebase/*` (11 notes) | |
| **Apache / The Data Stack** | the collapse survivors from Apache/ | |
| **Linux hardening** | `Linux/Security/{aduitd(rename), Apparmor, systemd-analyze}` + systemd-analyze's 14.8K | |
| **Linux administration** | `Linux/Management/Mounting...`, k8s-adjacent system bits | small |

### Wave 5 -- The rest

| Book | From | Notes |
|---|---|---|
| **Markup reference** | `Markup/*` (17 uniform 2-4K one-pagers) | one book, a chapter per language (these are one topic: markup formats) -- same reasoning as CLI Toolbox |
| **Software engineering** | SE notes minus Git Branches (Testing Philosophy 7.3K, Conventions, IAC, Lessons, Problems, Automation) | |
| **AI memory platforms** | `AI/{Mem0 x2, Memory Platforms}` | a real Feb-2026 research cluster |
| **Personal Rules** | `Personal/Rules/*` | private; 2 chapters |
| **Numerical bases + Regex** | the two loose md (alive!) | two small books or one "Fundamentals" -- call below |
| **Coursework** | School survivors (cheat sheets, exam notes, Thesis, Gta dates, the defence) | private; chapter per course; the stubs pruned |
| **Journal** | `Daily/*` (13) | CALL: fold-in model vs retire |

## OPEN CALLS -- PROPOSED ANSWERS (2026-12-02, operator asked for
## the proposal; these are the defaults wave 1 runs with, veto
## cheaply at any first read)

1. **Email trio** -> ONE book, **Email Transport** (chapters:
   SMTP, IMAP, POP3). One topic: how mail moves.
2. **TCP/IP** -> ONE book (chapters: IP, TCP, UDP). One stack.
3. **SOAP/RPC** -> ONE book (chapters: RPC, SOAP).
4. **REST** -> a CHAPTER of the HTTP book (REST is an
   architectural style over HTTP, not a peer topic).
5. **CLI Toolbox + Markup reference** -> one book each, a
   chapter per tool/format ("my toolbox" and "markup formats"
   are each honestly ONE topic).
6. **Apache keep-list** -> keep: kafka, spark, airflow, maven,
   http server, flink. The rest prune (revisit cheaply at
   wave 4 -- veto any keep/drop then).
7. **School** -> migrate the SURVIVORS (cheat sheets, exam
   notes, the Thesis cluster, Gta dates, the defence) as one
   private **Coursework** book; the stubs prune; the mail
   already lives in bichon.
8. **Journal** -> the FOLD-IN model: capture dailies wherever
   friction is lowest, periodically fold into a **Journal**
   book (chapters per month); the existing 13 entries migrate
   as the first chapters.

## THE EXECUTION PLAN (operator-directive version, 2026-12-02)

Division of labor per the second amendment: the operator's
notes seed each book; THE AGENT COMPLETES IT (missing chapters,
thin spots -- e.g. the SSH book earns the agent-forwarding +
known_hosts + sshd-hardening chapters the original note never
had); the operator reads and owns every result.

- **Phase 0 -- the authoring path**: wire writebook's MCP
  server (writebook-cli, doc/mcp-server.md) -- MCP_SERVER_URL
  + MCP_SERVER_SECRET in the manifest env (secret to
  local/writebook.env), verified with a read + a no-op write.
- **Phase 1 -- the exemplar**: Book: SSH end-to-end (seeded
  from Protocols/SSH.md, completed, operator reads it live and
  blesses the SHAPE every other book follows). Then TLS (the
  merge test), then the rest of wave 1.
- **Phases 2-5** -- the waves as mapped. Each book: deduped
  seed -> completed chapters -> operator spot-read.
- **Phase 6 -- completion audit + VAULT RETIREMENT**:
  every kept note verified present in a book; the vault
  tarballed to the NAS archive as the COLD ARCHIVE OF RECORD
  (B2 rides it); the operator's final read; then
  ~/Documents/knowlege_base is deleted. Writebook vzdump is
  the live tier-0 from that moment.

## Mechanics (unchanged, on record)

The operator authors deliberately (the rewrite is the point);
the vault stays the laptop staging copy; writebook rides
vzdump. The optional writebook MCP server (writebook-cli) is a
post-migration follow-on for agent-assisted chapter editing --
not part of the migration itself.
