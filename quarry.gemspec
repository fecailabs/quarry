require_relative "lib/quarry/version"

Gem::Specification.new do |spec|
  spec.name = "quarry"
  spec.version = Quarry::VERSION
  spec.authors = ["Fecai Labs"]
  spec.summary = "Search public exploits for a product, term or CVE across Exploit-DB and Metasploit."
  spec.description = "quarry searches public exploit sources (Exploit-DB and the Metasploit module catalog) by keyword, product or CVE, offline from locally cached datasets."
  spec.homepage = "https://github.com/fecailabs/quarry"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.0"
  spec.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md", "CHANGELOG.md"]
  spec.bindir = "bin"
  spec.executables = ["quarry"]
  spec.require_paths = ["lib"]
end
