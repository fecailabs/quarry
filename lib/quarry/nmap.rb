module Quarry
  module Nmap
    SERVICE = /<service\b[^>]*>/.freeze
    DAEMONS = %w[httpd smbd sshd ftpd named daemon].freeze

    module_function

    def queries(xml)
      out = []
      seen = {}
      xml.to_s.scan(SERVICE) do |tag|
        product = attribute(tag, "product")
        name = attribute(tag, "name")
        version = attribute(tag, "version")
        terms = terms_for(product, name, version)
        next if terms.empty?

        key = terms.join(" ").downcase
        next if seen[key]

        seen[key] = true
        out << terms
      end
      out
    end

    def terms_for(product, name, version)
      base = product.empty? ? name : product
      return [] if base.empty? || base == "tcpwrapped"

      tokens = base.split(/\s+/).reject { |token| DAEMONS.include?(token.downcase) }
      tokens = [base] if tokens.empty?
      tokens << version if !product.empty? && !version.empty?
      tokens
    end

    def attribute(tag, key)
      match = tag.match(/\b#{key}="([^"]*)"/)
      match ? match[1] : ""
    end
  end
end
