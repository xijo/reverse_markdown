module ReverseMarkdown
  module Converters
    class Pre < Base
      def convert(node, state = {})
        content = treat_children(node, state).strip
        if ReverseMarkdown.config.github_flavored
          fence = fence_for(content)
          code = "#{fence}#{language(node)}\n#{content}\n#{fence}"
          "\n#{preserve_literal(code, state)}\n"
        else
          code = "    #{content.lines.to_a.join('    ')}"
          "\n\n#{preserve_literal(code, state)}\n\n"
        end
      end

      private

      # A line of backticks inside the code closes a fence that is not longer
      # than it, so the fence must be longer than any such line (CommonMark 4.5).
      def fence_for(content)
        longest = content.scan(/^ {0,3}(`{3,})/).map { |run| run.first.length }.max.to_i
        '`' * [3, longest + 1].max
      end

      # Highlighting wrappers are not prose: recurse without normalizing or
      # escaping their text, while preserving explicit HTML line breaks.
      def treat(node, state)
        if node.text? || node.cdata?
          node.text
        elsif node.name == 'br'
          "\n"
        else
          treat_children(node, state)
        end
      end

      def language(node)
        lang = language_from_highlight_class(node)
        lang || language_from_confluence_class(node)
      end

      def language_from_highlight_class(node)
        node.parent['class'].to_s[/highlight-([a-zA-Z0-9]+)/, 1]
      end

      def language_from_confluence_class(node)
        node['class'].to_s[/brush:\s?(:?.*);/, 1]
      end
    end

    register :pre, Pre.new
  end
end
