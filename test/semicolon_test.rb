# frozen_string_literal: true

require_relative "test_helper"

def normalize(s)
  s.split("\n").map(&:rstrip).reject(&:empty?).join("\n")
end

class SemicolonFlowchartTest < Minitest::Test
  def test_simple_lr_graph_matches_newline_version
    newline_input = <<~MERMAID
      graph LR
      A --> B
      B --> C
    MERMAID

    semicolon_input = "graph LR; A --> B; B --> C"

    assert_equal(
      normalize(Merbmaid.render(newline_input)),
      normalize(Merbmaid.render(semicolon_input))
    )
  end

  def test_td_graph_with_labels
    newline_input = <<~MERMAID
      graph TD
      A[Start] --> B{Decision}
      B -->|Yes| C[OK]
      B -->|No| D[Nope]
    MERMAID

    semicolon_input = "graph TD; A[Start] --> B{Decision}; B -->|Yes| C[OK]; B -->|No| D[Nope]"

    assert_equal(
      normalize(Merbmaid.render(newline_input)),
      normalize(Merbmaid.render(semicolon_input))
    )
  end

  def test_renders_a_semicolon_only_graph_from_scratch
    output = Merbmaid.render("graph LR; A --> B", use_ascii: true)
    assert_includes(output, "A")
    assert_includes(output, "B")
    assert_includes(output, "--->")
  end

  def test_node_shapes_work_with_semicolons
    semicolon_input = "graph LR; A(Rounded) --> B{Diamond} --> C[Rectangle]"
    output = Merbmaid.render(semicolon_input, use_ascii: true)
    assert_includes(output, "Rounded")
    assert_includes(output, "Diamond")
    assert_includes(output, "Rectangle")
  end

  def test_dotted_and_thick_edges
    newline_input = <<~MERMAID
      graph LR
      A -.-> B
      B ==> C
    MERMAID

    semicolon_input = "graph LR; A -.-> B; B ==> C"

    assert_equal(
      normalize(Merbmaid.render(newline_input)),
      normalize(Merbmaid.render(semicolon_input))
    )
  end

  def test_mixed_semicolons_and_newlines
    mixed_input = "graph LR; A --> B\nB --> C; C --> D"
    pure_newline = "graph LR\nA --> B\nB --> C\nC --> D"

    assert_equal(
      normalize(Merbmaid.render(pure_newline)),
      normalize(Merbmaid.render(mixed_input))
    )
  end

  def test_chained_edges
    semicolon_input = "graph LR; A --> B --> C --> D"
    output = Merbmaid.render(semicolon_input, use_ascii: true)
    assert_includes(output, "A")
    assert_includes(output, "B")
    assert_includes(output, "C")
    assert_includes(output, "D")
  end

  def test_all_direction_keywords_work
    %w[LR RL TD BT].each do |dir|
      output = Merbmaid.render("graph #{dir}; X --> Y", use_ascii: true)
      assert_includes(output, "X")
      assert_includes(output, "Y")
    end
  end
end

class SemicolonStateDiagramTest < Minitest::Test
  def test_simple_state_diagram_matches_newline_version
    newline_input = <<~MERMAID
      stateDiagram-v2
      [*] --> Idle
      Idle --> Running : start
      Running --> Idle : stop
    MERMAID

    semicolon_input = "stateDiagram-v2; [*] --> Idle; Idle --> Running : start; Running --> Idle : stop"

    assert_equal(
      normalize(Merbmaid.render(newline_input)),
      normalize(Merbmaid.render(semicolon_input))
    )
  end

  def test_state_diagram_with_direction
    semicolon_input = "stateDiagram-v2; direction LR; [*] --> Active; Active --> [*]"
    output = Merbmaid.render(semicolon_input, use_ascii: true)
    assert_includes(output, "Active")
  end
end
