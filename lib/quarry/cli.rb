require "optparse"
require_relative "version"
require_relative "banner"
require_relative "search"
require_relative "output"
require_relative "cache"
require_relative "nmap"
require_relative "fetch"

module Quarry
  module CLI
    module_function

    def run(argv)
      options = defaults
      terms = parser(options).parse(argv)

      warn Banner.render(VERSION, color: options[:color]) unless options[:quiet]
      refresh if options[:update]

      if options[:examine] || options[:mirror]
        download(options)
        return
      end

      if options[:nmap]
        emit(nmap_search(options), options)
        return
      end

      if terms.empty? && options[:cve].nil?
        warn "error: provide search terms or --cve"
        exit 2
      end

      results = Search.new(sources: options[:sources]).run(
        terms: terms,
        cve: options[:cve],
        platform: options[:platform],
        type: options[:type],
        exclude: options[:exclude],
        title_only: options[:title_only],
        exact: options[:exact]
      )
      emit(results, options)
    end

    def emit(results, options)
      results = results.first(options[:limit]) if options[:limit]
      if options[:json]
        puts Output.json(results)
      else
        puts Output.table(results, color: options[:color])
      end
    end

    def nmap_search(options)
      xml = File.read(options[:nmap])
      search = Search.new(sources: options[:sources])
      collected = []
      seen = {}
      Nmap.queries(xml).each do |terms|
        search.run(terms: terms, exclude: options[:exclude]).each do |record|
          key = "#{record.source}:#{record.id}"
          next if seen[key]

          seen[key] = true
          collected << record
        end
      end
      collected
    rescue SystemCallError
      warn "error: cannot read #{options[:nmap]}"
      exit 1
    end

    def download(options)
      id = options[:examine] || options[:mirror]
      record = locate(id)
      unless Fetch.downloadable?(record)
        warn "error: no downloadable exploit with id #{id}"
        exit 1
      end
      content = Fetch.content(record)
      unless content
        warn "error: could not fetch #{record.path}"
        exit 1
      end
      if options[:examine]
        puts content
      else
        name = File.basename(record.path)
        File.binwrite(name, content)
        warn "saved #{name}"
      end
    end

    def locate(id)
      Search.new(sources: %w[edb shellcode paper]).records.find { |record| record.id.to_s == id.to_s }
    end

    def defaults
      {
        sources: Search::DEFAULTS,
        color: $stdout.tty? && ENV["NO_COLOR"].nil?,
        limit: nil,
        exclude: [],
        title_only: false,
        exact: false,
        quiet: false
      }
    end

    def parser(options)
      OptionParser.new do |parser|
        parser.banner = "Usage: quarry [options] [terms...]"
        parser.on("-c", "--cve CVE", "filter by CVE identifier") { |value| options[:cve] = value }
        parser.on("-p", "--platform NAME", "filter by platform") { |value| options[:platform] = value }
        parser.on("-t", "--type NAME", "filter by exploit type") { |value| options[:type] = value }
        parser.on("-s", "--source LIST", "comma-separated sources (edb,msf,shellcode,paper)") { |value| options[:sources] = value.split(",") }
        parser.on("-x", "--exclude LIST", "exclude results matching these terms") { |value| options[:exclude] = value.split(/[|,]/) }
        parser.on("--title", "match terms against the title only") { options[:title_only] = true }
        parser.on("--exact", "match the full phrase instead of each term") { options[:exact] = true }
        parser.on("-l", "--limit N", Integer, "maximum results") { |value| options[:limit] = value }
        parser.on("--nmap FILE", "search for services found in an nmap XML report") { |value| options[:nmap] = value }
        parser.on("-m", "--mirror ID", "download the exploit with this id to the current directory") { |value| options[:mirror] = value }
        parser.on("-X", "--examine ID", "print the exploit with this id to stdout") { |value| options[:examine] = value }
        parser.on("--json", "write results as JSON") { options[:json] = true }
        parser.on("--update", "refresh the cached datasets") { options[:update] = true }
        parser.on("--no-color", "disable coloured output") { options[:color] = false }
        parser.on("-q", "--quiet", "suppress the banner") { options[:quiet] = true }
        parser.on("--version", "print the version and exit") do
          puts VERSION
          exit
        end
        parser.on("-h", "--help", "show this help") do
          puts parser
          exit
        end
      end
    end

    def refresh
      %w[files_exploits.csv msf.json files_shellcodes.csv files_papers.csv].each do |name|
        path = File.join(Cache.dir, name)
        File.delete(path) if File.exist?(path)
      end
    end
  end
end
