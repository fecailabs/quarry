require_relative "exploitdb"
require_relative "metasploit"

module Quarry
  class Search
    SOURCES = { "edb" => Exploitdb, "msf" => Metasploit }.freeze

    def initialize(sources: SOURCES.keys)
      @sources = sources & SOURCES.keys
      @sources = SOURCES.keys if @sources.empty?
    end

    def records
      @records ||= @sources.flat_map { |name| SOURCES[name].records }
    end

    def run(terms: [], cve: nil, platform: nil, type: nil)
      results = records.select do |record|
        next false unless terms.empty? || record.matches?(terms)
        next false if cve && !record.has_cve?(cve)
        next false if platform && !includes?(record.platform, platform)
        next false if type && !includes?(record.type, type)

        true
      end
      results.sort_by { |record| [record.date.to_s, record.id.to_s] }.reverse
    end

    def includes?(value, needle)
      value.to_s.downcase.include?(needle.to_s.downcase)
    end
  end
end
