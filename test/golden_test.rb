# frozen_string_literal: true

require_relative "test_helper"

def parse_test_case(content)
  tc = { mermaid: "", expected: "", padding_x: 5, padding_y: 5 }
  lines = content.split("\n")
  padding_regex = /\A(?:padding([xy]))\s*=\s*(\d+)\s*\z/i

  in_mermaid = true
  mermaid_started = false
  mermaid_lines = []
  expected_lines = []

  lines.each do |line|
    if line == "---"
      in_mermaid = false
      next
    end

    if in_mermaid
      trimmed = line.strip

      unless mermaid_started
        next if trimmed.empty?

        match = trimmed.match(padding_regex)
        if match
          value = match[2].to_i
          if match[1].downcase == "x"
            tc[:padding_x] = value
          else
            tc[:padding_y] = value
          end
          next
        end
      end

      mermaid_started = true
      mermaid_lines.push(line)
    else
      expected_lines.push(line)
    end
  end

  tc[:mermaid] = mermaid_lines.join("\n") + "\n"

  expected = expected_lines.join("\n")
  expected = expected.chomp
  tc[:expected] = expected

  tc
end

def normalize_whitespace(s)
  lines = s.split("\n")
  normalized = lines.map(&:rstrip)

  normalized.shift while !normalized.empty? && normalized[0].empty?
  normalized.pop while !normalized.empty? && normalized[-1].empty?

  normalized.join("\n")
end

def visualize_whitespace(s)
  s.gsub(" ", "\u00b7")
end

class AsciiRenderingTest < Minitest::Test
  testdata_dir = File.join(File.dirname(__FILE__), "testdata", "ascii")

  Dir.glob(File.join(testdata_dir, "*.txt")).map { |f| File.basename(f) }.sort.each do |file|
    test_name = file.sub(".txt", "")

    define_method("test_#{test_name}") do
      content = File.read(File.join(testdata_dir, file))
      tc = parse_test_case(content)

      actual = Merbmaid.render(tc[:mermaid],
        use_ascii: true,
        padding_x: tc[:padding_x],
        padding_y: tc[:padding_y])

      normalized_expected = normalize_whitespace(tc[:expected])
      normalized_actual = normalize_whitespace(actual)

      if normalized_expected != normalized_actual
        expected_vis = visualize_whitespace(normalized_expected)
        actual_vis = visualize_whitespace(normalized_actual)
        assert_equal(expected_vis, actual_vis)
      end
    end
  end
end

class UnicodeRenderingTest < Minitest::Test
  testdata_dir = File.join(File.dirname(__FILE__), "testdata", "unicode")

  Dir.glob(File.join(testdata_dir, "*.txt")).map { |f| File.basename(f) }.sort.each do |file|
    test_name = file.sub(".txt", "")

    define_method("test_#{test_name}") do
      content = File.read(File.join(testdata_dir, file))
      tc = parse_test_case(content)

      actual = Merbmaid.render(tc[:mermaid],
        use_ascii: false,
        padding_x: tc[:padding_x],
        padding_y: tc[:padding_y])

      normalized_expected = normalize_whitespace(tc[:expected])
      normalized_actual = normalize_whitespace(actual)

      if normalized_expected != normalized_actual
        expected_vis = visualize_whitespace(normalized_expected)
        actual_vis = visualize_whitespace(normalized_actual)
        assert_equal(expected_vis, actual_vis)
      end
    end
  end
end

class ConfigBehaviorTest < Minitest::Test
  MERMAID_INPUT = "graph LR\nA --> B"

  def test_ascii_and_unicode_outputs_should_differ
    ascii_output = Merbmaid.render(MERMAID_INPUT, use_ascii: true)
    unicode_output = Merbmaid.render(MERMAID_INPUT, use_ascii: false)
    refute_equal(ascii_output, unicode_output)
  end

  def test_ascii_output_should_not_contain_unicode_box_drawing_characters
    output = Merbmaid.render(MERMAID_INPUT, use_ascii: true)
    refute_includes(output, "\u250c") # ┌
    refute_includes(output, "\u2500") # ─
    refute_includes(output, "\u2502") # │
  end

  def test_unicode_output_should_contain_unicode_box_drawing_characters
    output = Merbmaid.render(MERMAID_INPUT, use_ascii: false)
    has_unicode = output.include?("\u250c") || output.include?("\u2500") || output.include?("\u2502")
    assert(has_unicode, "Expected Unicode box-drawing characters in output")
  end
end
