module Quarry
  module Banner
    ART = <<~ART.freeze
                                          \s
        ____ ___  ______ _____________  __
       / __ `/ / / / __ `/ ___/ ___/ / / /
      / /_/ / /_/ / /_/ / /  / /  / /_/ /\s
      \\__, /\\__,_/\\__,_/_/  /_/   \\__, /\s
        /_/                      /____/   \s
    ART

    TAGLINE = "github.com/fecailabs".freeze

    module_function

    def render(version, color: true)
      if color
        "\n\e[33;1m#{ART}\e[0m  \e[90mv#{version}\e[0m\n\t\t\e[90m#{TAGLINE}\e[0m\n"
      else
        "\n#{ART}  v#{version}\n\t\t#{TAGLINE}\n"
      end
    end
  end
end
