# QuantumShield Analyzer

QuantumShield Analyzer reviews local cryptography and helps plan post-quantum migration. v0.5.0 adds project-folder discovery, file-level evidence and exportable cryptographic inventories. The computer scan and traffic observation remain available under **Scan Computer**.

## Open the desktop application on Windows and Linux

Extract the ZIP into a folder you can write to. Use Python 3.12 or later with Tk support. The package includes the full source and launchers for both operating systems.

| Platform | Start the interface |
|---|---|
| Windows | Double-click `launch_windows.cmd`, or run `py -3 .\main.py gui` from PowerShell. The official Windows installer includes Tcl/Tk when the corresponding feature is selected. |
| Linux | Open a terminal in the extracted folder from a graphical desktop and run `sh launch_linux.sh`, or `python3 main.py gui`. On Debian and Ubuntu, install the distribution's `python3-tk` package if Tk is missing, for example `sudo apt install python3-tk`. For another Python installation, use Tk support built for that interpreter. |

`python -m tkinter` opens a small Tk test window when your interpreter and display are configured.

1. Open **Catalog** to search and filter the 20 entries.
2. Open **Assess CSV** and select **Try sample** or **Choose CSV**.
3. Select a result to read its guidance. Enter a project name and select **Save to history** if you want to keep the result, or select **Export JSON** to save a report file.
4. Open **History** to retrieve and export a saved report.

The desktop interface initializes the default database the first time it starts. Select **Open database** to connect to an existing v0.1.0 `data/quantumshield.db`. You can also start with a specific database from the command line:

```powershell
py -3 .\main.py --db "C:\Projects\QuantumShield-Analyzer\data\quantumshield.db" gui
```

```sh
python3 main.py --db "$HOME/projects/QuantumShield-Analyzer/data/quantumshield.db" gui
```

## Scan a project folder

1. Launch the desktop app and choose **Scan Project → Try sample project**.
2. Select a finding to see the source location, evidence and recommendation. The sample scans three files and produces seven findings.
3. Choose **Choose Folder…** to scan your own project. Export **HTML** for a readable report, **JSON** for detailed findings or **CBOM** for a CycloneDX 1.6 inventory.

| Evidence | Coverage in this version |
|---|---|
| Python source | AST-based detection for selected cryptographic API calls and explicit parameters, with supported module-level imports and aliases. |
| C/C++ source and headers | Selected OpenSSL, libsodium and liboqs API patterns with recognizable angle-bracket includes. Comments and literals are excluded. |
| Dependencies | Selected declarations from requirements files, pyproject.toml, package.json, Cargo.toml and go.mod. |
| Public certificates | The first public X.509 certificate in a supported PEM or DER file. Requires the OpenSSL command. |

The project scan reads files locally without executing source or resolving dependencies. Exports contain relative file paths and evidence fields. Public certificate metadata includes the subject, issuer, expiration, signature algorithm and SHA-256 fingerprint when available. The scan skips common build and dependency directories, hidden directories, symlinks and Windows junctions. It reports skipped files and caps inspection at 4,000 eligible files, 1 MiB per file and 32 public certificate files.

Source locations indicate where to investigate. Consider runtime use, protocol support, data lifetime and system criticality before planning a migration. Scan Computer still measures local host settings and traffic separately.

### البدء السريع على ويندوز

بعد فك الضغط، شغّل `launch_windows.cmd` وافتح **Scan Project → Try sample project**. اضغط على أي نتيجة لرؤية اسم الملف ورقم السطر والتوصية. لفحص مشروعك، اختر **Choose Folder…**. ويمكنك فتح تقرير **HTML** في المتصفح أو تصدير جرد الأصول التشفيرية بصيغة **CBOM**.

### Run from a terminal

From the directory containing `main.py`, use the following commands.

```powershell
py -3 .\main.py scan --path .\examples\sample_project
py -3 .\main.py scan --path "C:\Projects\MyProject" --format html --output project-report.html
py -3 .\main.py scan --path "C:\Projects\MyProject" --format cbom --output project-cbom.json
```

```sh
python3 main.py scan --path examples/sample_project
python3 main.py scan --path /home/user/my-project --format json --output project-findings.json
```

The format argument also accepts `text`. Choose a new filename when using `--output`.

## Scan this computer

1. Open **Scan Computer → Scan Settings** to read local socket, configuration and certificate information directly from the computer.
2. For network evidence, install TShark with packet-capture support. On Windows, select **TShark** and **Npcap** in the Wireshark installer. On Linux, install the distribution's TShark package and enable packet capture for your account using your distribution's Wireshark setup.
3. Open **Observe Traffic…**, select the local adapter or adapters you use, and start the observation. Reconnect applications you want to review during the 25-second window. On Linux, the listed `any` adapter can aggregate local interface traffic.
4. Read **Recommended changes and checks** and review the associated evidence. Select **Export TXT** for a readable report or **Export JSON** for structured data.

| Platform | Local evidence |
|---|---|
| Windows | TCP/UDP sockets and processes, Firewall profiles, explicit Schannel TLS overrides, common OpenSSH settings, and Personal certificate-store metadata. |
| Linux | TCP/UDP sockets, IP forwarding, selected OpenSSH, OpenSSL, nginx and Apache directives, and public PEM certificates referenced by covered web configurations when OpenSSL is available. |
| Traffic observation | Visible TLS and DTLS ServerHello version, cipher and key exchange group, with QUIC/TLS where decoded. SSH algorithm offers, cleartext protocol indications, and protocol-only evidence for supported VPN traffic. |

A Windows Firewall profile setting reports the configured profile state. Check which profiles are active and which policy is intended before making a change. Use the scan without administrator access first. Permission limits and unavailable data sources appear in the report. Linux process names and PIDs are unavailable when the scan uses `/proc/net` as its fallback.

Observation uses a capture filter based on the computer's current IP addresses. It does not actively connect to other systems. The export includes protocol and endpoint metadata, not raw packets, secrets, or application contents. Already-open sessions may have negotiated before the observation. A protocol label can identify a VPN without revealing the algorithms inside it. TLS 1.3 certificate details, app-internal encryption, and uncovered configurations require application or endpoint evidence.

Recommendations identify their source. A protocol selected in a ServerHello, an advertised SSH algorithm and a written configuration directive are different kinds of evidence. Review recommendations and verify the effective policy before changing a production service.

The command line works without a graphical desktop and needs no database initialization. From the folder containing `main.py`, run:

```powershell
py -3 .\main.py scan-computer
py -3 .\main.py scan-computer --list-interfaces
py -3 .\main.py scan-computer --observe 1 --json > computer-report.json
```

```sh
python3 main.py scan-computer
python3 main.py scan-computer --list-interfaces
python3 main.py scan-computer --observe 1 --json > computer-report.json
```

Replace `1` with an interface number shown by `--list-interfaces`. Repeat `--observe` to use multiple local adapters. The basic scan works without TShark. See [Wireshark for Windows](https://www.wireshark.org/docs/wsug_html_chunked/ChBuildInstallWinInstall.html) and [capture permissions](https://wiki.wireshark.org/capturesetup/captureprivileges) if observation is unavailable.

## Run the inventory command line on Windows

Install Python 3.12 or later. Extract the ZIP and open PowerShell in the folder containing `main.py`. The commands below use the Python executable inside the virtual environment directly.

```powershell
py -3.12 -m venv .venv
.\.venv\Scripts\python.exe .\main.py init
.\.venv\Scripts\python.exe .\main.py stats
.\.venv\Scripts\python.exe .\main.py assess .\examples\inventory.csv
```

Use the version installed on your system in the first command, for example `py -3.13`. The sample inventory is fictional. The expected result is six assessed entries, including two quantum-vulnerable entries, one legacy entry, one NIST PQC entry, one entry needing parameter review and one unknown.

## Explore the catalog

Below, `python` refers to your virtual environment’s Python executable.

| Command | Result |
|---|---|
| `python main.py list` | Display the 20 entries. |
| `python main.py info ML-KEM-768` | Show the matched catalog entry, aliases, and references. |
| `python main.py search lattice` | Search names, aliases, families, and purposes. |
| `python main.py vulnerable` | Show quantum-vulnerable public-key schemes. |
| `python main.py pqc` | Show ML-KEM, ML-DSA, and SLH-DSA. |
| `python main.py legacy` | Show legacy entries. |
| `python main.py stats` | Count catalog entries by classification. |
| `python main.py version` | Show the application version. |

## Assess your own inventory

Prepare a UTF-8 CSV with `asset` and `algorithm` headers and an optional `purpose` column. Enter one algorithm per row. Separate the functions of a protocol into separate rows when you know the algorithms used. Use descriptive asset labels and omit keys, credentials, and plaintext.

```powershell
python main.py assess .\my-inventory.csv
python main.py assess .\my-inventory.csv --json
python main.py assess .\my-inventory.csv --project "Local pilot"
python main.py history "Local pilot"
```

By default, assessment results go to the terminal. Passing `--project` also saves the input labels, findings, and catalog version in `data/quantumshield.db`. `init` refreshes the catalog and preserves saved assessments. To use a separate database, place `--db PATH` before the command.

The classification uses exact catalog names and known aliases. An unrecognized entry, including an unrecognized hybrid suite, returns `unknown`. A symmetric algorithm can return `parameters-review` because its effective posture depends on such details as the key size, mode, and use. `nist-pqc` identifies the catalog entry as a NIST standardized algorithm. Deployment assurance requires checking the implementation, parameter set, and protocol separately. The tool reviews supplied inventory entries and does not discover cryptographic use automatically.

## Verify the application

```powershell
python -m unittest discover -s tests -v
```

The desktop smoke test runs when a graphical display is available. The catalog, CSV, database and export tests also run without a display.

Primary catalog references include [NIST IR 8547](https://csrc.nist.gov/pubs/ir/8547/final), [FIPS 203](https://csrc.nist.gov/pubs/fips/203/final), [FIPS 204](https://csrc.nist.gov/pubs/fips/204/final), and [FIPS 205](https://csrc.nist.gov/pubs/fips/205/final). Use `info` to see the references for each entry.
