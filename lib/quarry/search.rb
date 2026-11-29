require_relative "exploitdb"
require_relative "metasploit"
require_relative "shellcodes"
require_relative "papers"

module Quarry
  class Search
    SOURCES = {
      "edb" => Exploitdb,
      "msf" => Metasploit,
      "shellcode" => Shellcodes,
      "paper" => Papers
    }.freeze
    DEFAULTS = %w[edb msf].freeze

    def initialize(sources: DEFAULTS)
      @sources = sources & SOURCES.keys
      @sources = DEFAULTS if @sources.empty?
    end

    def records
      @records ||= @sources.flat_map { |name| SOURCES[name].records }
    end

    def run(terms: [], cve: nil, platform: nil, type: nil, exclude: [], title_only: false, exact: false)
      results = records.select do |record|
        next false unless terms.empty? || record.matches?(terms, title_only: title_only, exact: exact)
        next false if record.excluded?(exclude, title_only: title_only)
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
