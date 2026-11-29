require_relative "../lib/quarry"

$failures = 0

def check(name)
  yield
  puts "ok   #{name}"
rescue StandardError => error
  $failures += 1
  puts "FAIL #{name}: #{error.message}"
end

def assert(condition, message = "assertion failed")
  raise message unless condition
end

check("csvlite parses quoted fields") do
  rows = Quarry::Csvlite.parse(%(id,description,codes\n1,"Foo, bar ""baz""",CVE-2021-1\n))
  assert(rows.length == 2, "expected 2 rows")
  assert(rows[1][1] == %(Foo, bar "baz"), "quoted field mismatch: #{rows[1][1]}")
  assert(rows[1][2] == "CVE-2021-1", "codes mismatch")
end

check("csvlite each_hash maps headers") do
  seen = nil
  Quarry::Csvlite.each_hash("id,description\n7,Example\n") { |row| seen = row }
  assert(seen["id"] == "7" && seen["description"] == "Example", "hash mapping failed")
end

check("record matching and cve lookup") do
  record = Quarry::Record.new(source: "edb", id: "42", title: "Apache Struts RCE", cves: ["CVE-2017-5638"])
  assert(record.matches?(%w[struts rce]), "term match failed")
  assert(!record.matches?(%w[nginx]), "false term match")
  assert(record.has_cve?("cve-2017-5638"), "case-insensitive cve match failed")
end

check("metasploit extracts cve references") do
  cves = Quarry::Metasploit.extract_cves(["CVE-2007-4387", "OSVDB-37667", "URL-https://example.com"])
  assert(cves == ["CVE-2007-4387"], "unexpected cves: #{cves.inspect}")
end

check("exploitdb extracts cves from codes") do
  cves = Quarry::Exploitdb.extract_cves("CVE-2019-11043;OSVDB-1;CVE-2019-11044")
  assert(cves == %w[CVE-2019-11043 CVE-2019-11044], "unexpected: #{cves.inspect}")
end

check("record title-only and exact matching") do
  record = Quarry::Record.new(source: "edb", id: "42", title: "Apache Struts RCE", path: "exploits/multiple/webapps/42.rb")
  assert(record.matches?(%w[webapps]), "path term should match the default haystack")
  assert(!record.matches?(%w[webapps], title_only: true), "path term should not match title-only")
  assert(record.matches?(["struts rce"], exact: true), "exact phrase should match")
  assert(!record.matches?(["rce struts"], exact: true), "wrong-order phrase should not match")
end

check("record exclusion") do
  record = Quarry::Record.new(source: "edb", id: "1", title: "Linux Kernel DoS")
  assert(record.excluded?(%w[dos]), "should be excluded by dos")
  assert(!record.excluded?(%w[rce]), "should not be excluded by rce")
end

check("nmap xml yields service queries") do
  xml = %(<nmaprun><host><ports><port portid="80"><service name="http" product="Apache httpd" version="2.4.49"/></port>) +
        %(<port portid="22"><service name="ssh" product="OpenSSH" version="8.2"/></port></ports></host></nmaprun>)
  queries = Quarry::Nmap.queries(xml)
  assert(queries.include?(%w[Apache 2.4.49]), "expected apache query without daemon token, got #{queries.inspect}")
  assert(queries.include?(%w[OpenSSH 8.2]), "expected openssh query, got #{queries.inspect}")
end

puts($failures.zero? ? "\nall tests passed" : "\n#{$failures} test(s) failed")
exit($failures.zero? ? 0 : 1)
