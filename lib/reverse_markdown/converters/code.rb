module ReverseMarkdown
  module Converters
    class Code < Base
      def convert(node, state = {})
        text = node.text
        # The delimiter must be longer than any backtick run inside the code
        # span, and backticks at its edges need a space to stay apart from it
        # (CommonMark 6.1).
        delimiter = '`' * (text.scan(/`+/).map(&:length).max.to_i + 1)
        padding = text.start_with?('`') || text.end_with?('`') ? ' ' : ''
        preserve_literal("#{delimiter}#{padding}#{text}#{padding}#{delimiter}", state)
      end
    end

    register :code, Code.new
  end
end
