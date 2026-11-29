module Quarry
  module Csvlite
    module_function

    def parse(data)
      rows = []
      field = +""
      record = []
      quoted = false
      index = 0
      length = data.length
      while index < length
        char = data[index]
        if quoted
          if char == '"'
            if data[index + 1] == '"'
              field << '"'
              index += 1
            else
              quoted = false
            end
          else
            field << char
          end
        elsif char == '"'
          quoted = true
        elsif char == ","
          record << field
          field = +""
        elsif char == "\n"
          record << field
          rows << record
          record = []
          field = +""
        elsif char != "\r"
          field << char
        end
        index += 1
      end
      unless field.empty? && record.empty?
        record << field
        rows << record
      end
      rows
    end

    def each_hash(data)
      rows = parse(data)
      return if rows.empty?

      header = rows.shift
      rows.each do |row|
        pairs = {}
        header.each_with_index { |name, position| pairs[name] = row[position] }
        yield pairs
      end
    end
  end
end
