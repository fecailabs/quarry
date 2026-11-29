# Contributing

Contributions are welcome. Please open an issue to discuss significant changes before
sending a pull request.

## Development

```bash
for file in $(find lib test -name '*.rb') bin/quarry; do ruby -c "$file"; done
ruby test/run.rb
```

Every file must pass `ruby -c` and the test suite before a pull request.

## Structure

- `lib/quarry/cache.rb` downloads and caches the datasets.
- `lib/quarry/csvlite.rb` is a dependency-free CSV reader.
- `lib/quarry/exploitdb.rb` and `lib/quarry/metasploit.rb` load each source into records.
- `lib/quarry/search.rb` filters and orders the merged records.
- `lib/quarry/output.rb` renders the table and JSON.

Adding a source means adding a loader that returns `Quarry::Record` objects and
registering it in `Search::SOURCES`.

## Scope

quarry is for authorised security testing and research.
