require "json"
require_relative "cache"
require_relative "record"

module Quarry
  module Metasploit
    URL = "https://raw.githubusercontent.com/rapid7/metasploit-framework/master/db/modules_metadata_base.json".freeze

    module_function

    def records
      data = Cache.fetch("msf.json", URL)
      return [] unless data

      parsed = parse(data)
      return [] unless parsed

      parsed.map do |fullname, meta|
        Record.new(
          source: "msf",
          id: meta["fullname"] || fullname,
          title: meta["name"],
          type: meta["type"],
          platform: Array(meta["platform"]).join(","),
          cves: extract_cves(meta["references"]),
          date: meta["disclosure_date"],
          url: nil,
          path: meta["path"]
        )
      end
    end

    def parse(data)
      JSON.parse(data)
    rescue JSON::ParserError
      nil
    end

    def extract_cves(references)
      Array(references).select do |reference|
        reference.is_a?(String) && reference.start_with?("CVE-")
      end
    end
  end
end
