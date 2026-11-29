require "json"

module Quarry
  module Output
    RESET = "\e[0m".freeze
    BOLD = "\e[1m".freeze
    DIM = "\e[90m".freeze
    CYAN = "\e[36m".freeze
    MAGENTA = "\e[35m".freeze
    GREEN = "\e[32m".freeze

    module_function

    def json(records)
      JSON.pretty_generate(records.map(&:to_h))
    end

    def table(records, color: true)
      return color ? "#{DIM}no matching exploits#{RESET}" : "no matching exploits" if records.empty?

      records.map { |record| row(record, color) }.join("\n")
    end

    def row(record, color)
      reference = record.url || record.path.to_s
      title = truncate(record.title.to_s, 60)
      cves = Array(record.cves).first(2).join(",")
      if color
        "#{tag(record.source)} #{BOLD}#{title}#{RESET}  #{meta(record)}  #{GREEN}#{cves}#{RESET}\n  #{DIM}#{reference}#{RESET}"
      else
        "[#{record.source}] #{title}  #{plain_meta(record)}  #{cves}\n  #{reference}"
      end
    end

    def tag(source)
      case source
      when "edb" then "#{CYAN}[edb]#{RESET}"
      when "msf" then "#{MAGENTA}[msf]#{RESET}"
      when "shellcode" then "#{GREEN}[shc]#{RESET}"
      when "paper" then "#{DIM}[ppr]#{RESET}"
      else "[#{source}]"
      end
    end

    def meta(record)
      "#{DIM}#{plain_meta(record)}#{RESET}"
    end

    def plain_meta(record)
      [record.platform, record.type, record.date].map(&:to_s).reject(&:empty?).join(" | ")
    end

    def truncate(text, length)
      return text if text.length <= length

      "#{text[0, length]}..."
    end
  end
end
