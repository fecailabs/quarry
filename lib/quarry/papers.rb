require_relative "cache"
require_relative "csvlite"
require_relative "record"
require_relative "exploitdb"

module Quarry
  module Papers
    URL = "https://gitlab.com/exploit-database/exploitdb-papers/-/raw/main/files_papers.csv".freeze

    module_function

    def records
      data = Cache.fetch("files_papers.csv", URL)
      return [] unless data

      out = []
      Csvlite.each_hash(data) do |row|
        id = row["id"]
        next if id.nil? || id.empty?

        out << Record.new(
          source: "paper",
          id: id,
          title: row["description"],
          type: "paper",
          platform: row["platform"],
          cves: Exploitdb.extract_cves(row["codes"]),
          date: row["date_published"],
          url: "https://www.exploit-db.com/papers/#{id}",
          path: row["file"]
        )
      end
      out
    end
  end
end
