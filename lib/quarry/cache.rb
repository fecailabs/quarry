require "fileutils"
require "net/http"
require "uri"

module Quarry
  module Cache
    module_function

    def dir
      base = ENV["XDG_CACHE_HOME"] || File.join(Dir.home, ".cache")
      path = File.join(base, "quarry")
      FileUtils.mkdir_p(path)
      path
    end

    def fetch(name, url, max_age: 86_400)
      path = File.join(dir, name)
      return File.binread(path) if fresh?(path, max_age)

      data = download(url)
      if data
        File.binwrite(path, data)
        data
      elsif File.exist?(path)
        File.binread(path)
      end
    end

    def fresh?(path, max_age)
      File.exist?(path) && (Time.now - File.mtime(path)) < max_age
    end

    def download(url, limit: 5)
      return nil if limit.zero?

      uri = URI(url)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 20, read_timeout: 120) do |http|
        http.get(uri.request_uri, "User-Agent" => "quarry")
      end
      case response
      when Net::HTTPSuccess
        response.body
      when Net::HTTPRedirection
        download(response["location"], limit: limit - 1)
      end
    rescue StandardError
      nil
    end
  end
end
