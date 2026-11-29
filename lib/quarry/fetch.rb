require_relative "cache"

module Quarry
  module Fetch
    module_function

    def content(record)
      return nil if record.nil? || record.path.to_s.empty?

      repo = record.source == "paper" ? "exploitdb-papers" : "exploitdb"
      url = "https://gitlab.com/exploit-database/#{repo}/-/raw/main/#{record.path}"
      Cache.download(url)
    end

    def downloadable?(record)
      return false if record.nil?

      %w[edb shellcode paper].include?(record.source) && !record.path.to_s.empty?
    end
  end
end
