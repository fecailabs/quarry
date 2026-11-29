require_relative "cache"
require_relative "csvlite"
require_relative "record"
require_relative "exploitdb"

module Quarry
  module Shellcodes
    URL = "https://gitlab.com/exploit-database/exploitdb/-/raw/main/files_shellcodes.csv".freeze

    module_function

    def records
      data = Cache.fetch("files_shellcodes.csv", URL)
      return [] unless data

      out = []
      Csvlite.each_hash(data) do |row|
        id = row["id"]
        next if id.nil? || id.empty?

        type = row["type"].to_s.empty? ? "shellcode" : row["type"]
        out << Record.new(
          source: "shellcode",
          id: id,
          title: row["description"],
          type: type,
          platform: row["platform"],
          cves: Exploitdb.extract_cves(row["codes"]),
          date: row["date_published"],
          url: "https://www.exploit-db.com/shellcodes/#{id}",
          path: row["file"]
        )
      end
      out
    end
  end
end
