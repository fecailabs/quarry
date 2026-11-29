module Quarry
  Record = Struct.new(
    :source, :id, :title, :type, :platform, :cves, :date, :url, :path,
    keyword_init: true
  ) do
    def matches?(terms, title_only: false, exact: false)
      haystack = (title_only ? title.to_s : "#{title} #{id} #{path}").downcase
      if exact
        return haystack.include?(terms.join(" ").downcase)
      end

      terms.all? { |term| haystack.include?(term.downcase) }
    end

    def excluded?(terms, title_only: false)
      return false if terms.nil? || terms.empty?

      haystack = (title_only ? title.to_s : "#{title} #{id} #{path}").downcase
      terms.any? { |term| haystack.include?(term.downcase) }
    end

    def has_cve?(cve)
      Array(cves).any? { |value| value.casecmp?(cve) }
    end
  end
end
