# Changelog

All notable changes to this project are documented in this file. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0]

### Added
- Public exploit search across the Exploit-DB archive and the Metasploit module catalog,
  by keyword, product or CVE, from locally cached datasets.
- Platform, type and source filters, result limiting, coloured and JSON output, and a
  `--update` command to refresh the caches.
- A dependency-free CSV reader and a standard-library-only implementation.
