# quarry

```
  ____ ___  ______ _____________  __
 / __ `/ / / / __ `/ ___/ ___/ / / /
/ /_/ / /_/ / /_/ / /  / /  / /_/ /
\__, /\__,_/\__,_/_/  /_/   \__, /
  /_/                      /____/

                   github.com/fecailabs
```

quarry searches public exploits for a product, a keyword or a CVE. It queries two
sources at once — the **Exploit-DB** archive and the **Metasploit** module catalog — from
locally cached datasets, so it works offline and keyless. Think of it as searchsploit that
also knows which Metasploit module to load. Written in Ruby, it depends only on the
standard library.

## Installation

Requires Ruby 3.0 or newer.

```bash
git clone https://github.com/fecailabs/quarry
cd quarry
bin/quarry nginx
```

Or install it as a gem:

```bash
gem build quarry.gemspec
gem install quarry-*.gem
```

## Usage

Search by keyword (matches exploit titles and module paths):

```bash
quarry apache struts
```

Find every exploit and Metasploit module for a CVE:

```bash
quarry --cve CVE-2017-5638
```

Filter by platform or type, limit the results, and emit JSON:

```bash
quarry wordpress --platform php --type webapps --limit 20 --json
```

Search only one source:

```bash
quarry nginx --source msf
```

Refresh the cached datasets:

```bash
quarry --update
```

## Options

| Option | Description |
|--------|-------------|
| `TERMS...` | Keywords matched against titles and module paths |
| `-c, --cve CVE` | Filter by CVE identifier |
| `-p, --platform NAME` | Filter by platform |
| `-t, --type NAME` | Filter by exploit type |
| `-s, --source LIST` | Comma-separated sources: `edb`, `msf` (default: both) |
| `-l, --limit N` | Maximum number of results |
| `--json` | Write results as JSON |
| `--update` | Refresh the cached datasets |
| `--no-color` | Disable coloured output |
| `-q, --quiet` | Suppress the banner |
| `--version` | Print the version and exit |

## Output

Each result shows its source (`edb` or `msf`), title, platform, type, date, the CVEs it
references, and a reference — the Exploit-DB URL or the Metasploit module path you load in
`msfconsole`. JSON output is an array of the same records. Results are ordered newest
first.

## Data sources

- **Exploit-DB** — the `files_exploits.csv` index of the Exploit Database.
- **Metasploit Framework** — the module metadata catalog shipped with the framework.

Both are downloaded once and cached locally for a day; `--update` forces a refresh.

## Legal notice

quarry is intended for authorised security testing, bug bounty programs and educational
use only. Use the exploits it points to only against systems you own or are permitted to
test.

## License

MIT. See [LICENSE](LICENSE).
