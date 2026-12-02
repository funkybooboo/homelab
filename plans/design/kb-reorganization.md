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
| **HTTP** | HTTP.md | |
| **REST** | REST.md | its own book |
| **IP / TCP / UDP** | one book EACH | |
| **Sockets** | Sockets.md | |
| **DHCP** | DHCP.md | |
| **NAT** | NAT.md | |
| **GraphQL** | GraphQL.md | |
| **SOAP, RPC** | a book EACH | |
| **SMTP, IMAP, POP3** | a book EACH | |
| **FTP, RDP, OCPP** | a book EACH | OCPP (EV charging) is the fun one |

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
| **CLI tools** | eza, bat, fish, fnm, glow, asciinema -- a book EACH | the toolbox dissolves into its tools |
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
| **Apache kept projects** | kafka, spark, airflow, maven, http server, flink -- a book EACH | |
| **Linux hardening** | `Linux/Security/{aduitd(rename), Apparmor, systemd-analyze}` + systemd-analyze's 14.8K | |
| **Linux administration** | `Linux/Management/Mounting...`, k8s-adjacent system bits | small |

### Wave 5 -- The rest

| Book | From | Notes |
|---|---|---|
| **Markup** | `Markup/*` (17 uniform 2-4K one-pagers) | a book EACH per the same doctrine |
| **Software engineering** | SE notes minus Git Branches (Testing Philosophy 7.3K, Conventions, IAC, Lessons, Problems, Automation) | |
| **AI memory platforms** | `AI/{Mem0 x2, Memory Platforms}` | a real Feb-2026 research cluster |
| **Personal Rules** | `Personal/Rules/*` | private; 2 chapters |
| **Numerical bases + Regex** | the two loose md (alive!) | two small books or one "Fundamentals" -- call below |
| **Coursework** | School survivors (cheat sheets, exam notes, Thesis, Gta dates, the defence) | private; chapter per course; the stubs pruned |
| **Journal** | `Daily/*` (13) | CALL: fold-in model vs retire |

## CALLS -- OPERATOR-DECIDED 2026-12-02 (maximum granularity,
## final)

1. **Email** -> a book EACH: SMTP, IMAP, POP3.
2. **TCP/IP** -> a book EACH: IP, TCP, UDP.
3. **SOAP and RPC** -> a book EACH.
4. **REST and HTTP** -> a book EACH.
5. **CLI tools** -> a book EACH (eza, bat, fish, fnm, glow,
   asciinema...). Markup formats likewise: a book EACH
   (Markdown, AsciiDoc, LaTeX...), by the same doctrine.
6. **Apache** -> a book EACH (per kept project). Keep-list
   unchanged (kafka, spark, airflow, maven, http server,
   flink; veto cheaply at wave 4).
7. **School** -> one private **Coursework** book (the
   survivors; stubs pruned). CONFIRMED.
8. **Journal** -> the FOLD-IN model, one **Journal** book,
   month chapters. CONFIRMED.

## THE NAMING DOCTRINE (operator-directed 2026-12-02, four
## layers, all applied + audited)

1. **Titles are TOPICS, never stages**: no "basics", no
   "overview" -- a stage word promises the book will never
   grow. Applied retroactively (82 page + 6 book renames).
2. **FULL NAMES, no acronyms**: Secure Shell, Cascading Style
   Sheets, AWS Elastic Compute Cloud, Netwide Assembler --
   the expansion IS the name; prose mentions may abbreviate,
   titles do not.
3. **Maximum granularity**: one book per topic -- 42 AWS
   books, one per Apache project, one per CLI tool, one per
   command (mount, lsblk, auditd...).
4. **No invented prefixes**: just the name of the thing. A
   Networking/Programming/Markup prefix layer was applied and
   reversed the same evening by operator decision (AWS and
   Apache prefixes stand -- they are the things' own names).
5. **Plain direct names** (operator's final word, same
   evening): name the tool, nothing more -- Rust, Java, Git,
   Docker, Bash, auditd, LaTeX, BBCode. A descriptive-title
   layer ("The Rust Programming Language") was applied and
   REVERSED the same evening: just the name. The full protocol
   names (Secure Shell, Transport Layer Security, the AWS and
   Apache families) stand -- they are the things' names.
   Personal Notes + Journal are exempt -- personal books, not
   real books.

AUDITED 2026-12-02: all four layers verified against the live
120-book shelf -- zero prefixes, zero stage words, zero
acronym titles (the last one, NASM -> Netwide Assembler,
fixed in the audit pass), every kept note ported.

FOLDERS: writebook has none, by design -- the library is a
flat, alphabetically ordered shelf (BooksController#index ->
Book.ordered; no folder/collection model exists in the
source). A topic-prefix layer (Networking X, Programming X)
was applied and then REVERSED the same day by operator
decision: JUST THE NAME OF THE THING -- no invented grouping
prefixes (the AWS and Apache prefixes stand; they are the
things' own names). Search covers discovery at depth; if the
shelf ever outgrows browsing, the honest path is an upstream
feature ask via the artifact-sovereignty runbook.

## THE REFINEMENT PASS (2026-12-02, night -- the operator's final ask)

One book at a time, the agent read and refined every book:
random notes became genuine books. What was done:

- **A mechanical sweep first**: 222 pages repaired -- stripped
  contractions and eaten separator damage from the migration,
  dropped redundant headers repeating page titles, removed
  stage-word headers, cleaned horizontal-rule clutter.
- **Authored leads**: 65 books whose pages opened with a
  header or table got a plain-prose lead sentence.
- **Manual refinement, book by book**: every single-page book
  read and edited; roughly fifty fully re-authored; Ansible
  and Terraform rewritten from scratch (both had carried the
  identical generic IaC note). Multi-page books: swept,
  scanned for stubs and AI-era cruft (explanatory voice
  sections, citation dumps -- all removed), two content-free
  stub pages deleted from C.
- **Every page titled**: the sweep had wiped page titles
  (PATCH body without leaf resets the title -- TRAP);
  recovered from the pre-sweep survey dump and curated:
  129 titles, zero Untitled across 247 pages.
- **Course framing dissolved**: Numerical Bases and Regex
  lost their Module 1..N headers; titles are topics.
- Exempt by operator directive: Journal + Personal Notes
  (personal books, not real books).

Final shape: 119 books, 247 pages, every page titled and
read once. The library is the operator's to grow.

## THE RESTRUCTURE + THE RETIREMENT (2026-12-02, evening)

The operator's final shape, applied:

- **SE essays dissolved**: Conventions + Testing Philosophy
  became PI SKILLS (~/.pi/agent/skills/coding-conventions +
  testing-philosophy -- the doctrine now rides the harness,
  applied when the agent writes code and tests); the personal
  thoughts (Lessons Learned, Problems, Automation) live in ONE
  **Personal Notes** book.
- **IAC dissolved** into **Ansible** + **Terraform** books.
- **Coursework**: scanned (12 pages read; the operator's verdict
  stood -- internet-derivable, nothing irreplaceable) and
  DELETED.
- **Assembly x86** (renamed) + **NASM** split out as its own
  book.
- **Linux Administration dissolved** into per-command books:
  **mount** + **lsblk**.
- **Linux Hardening dissolved** into **auditd** + **AppArmor**
  + **systemd-analyze**.
- **THE VAULT RETIRED**: tarballed to the NAS as the cold
  archive of record
  (/mnt/truenas/nate/knowlege_base-archive-2026-12-02.tar.gz,
  547 entries, B2 rides home/nate) and then
  ~/Documents/knowlege_base was DELETED per the operator's
  directive. Writebook's vzdump is the live tier-0 now; the
  archive is the historical record.
- The library's final shape: **120 books**, every kept note
  ported, the seeds live for growth.

## THE START DOCTRINE (operator directive, same message)

Books are NOT exhaustively completed now. Each created book
gets a GOOD START: the vault note as the seed + a solid
chapter skeleton -- then the operator grows and edits them
over time ("I will add onto them and change them as I find
out more over time"). The agent's completion work makes the
START good, not the book finished.

## THE EXECUTION PLAN (operator-directive version, 2026-12-02)

Division of labor per the second amendment: the operator's
notes seed each book; THE AGENT COMPLETES IT (missing chapters,
thin spots -- e.g. the SSH book earns the agent-forwarding +
known_hosts + sshd-hardening chapters the original note never
had); the operator reads and owns every result.

- **Phase 0 -- the authoring path: CLOSED 2026-12-02.**
  Deployed (sidecar + the bridge-gateway TLS terminator + the
  dedicated serve PORT :8443 -- a path mount strips the prefix
  and 404s the exact /mcp endpoint), the writebook
  outside-apps gate opened by the administrator (the account
  enum defaults to off), and the OAuth sign-in completed:
  `pi mcp login writebook` -> agent token, 8 tools, read+write.
  The full chain: mcp.json (:8443) -> OAuth -> the harness holds
  the token. Wave 1 opens with Book: SSH.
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
