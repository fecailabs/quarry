module Quarry
  Record = Struct.new(
    :source, :id, :title, :type, :platform, :cves, :date, :url, :path,
    keyword_init: true
  ) do
    def matches?(terms)
      haystack = "#{title} #{id} #{path}".downcase
      terms.all? { |term| haystack.include?(term.downcase) }
    end

    def has_cve?(cve)
      Array(cves).any? { |value| value.casecmp?(cve) }
    end
  end
end
