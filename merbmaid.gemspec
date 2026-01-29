# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "merbmaid"
  spec.version       = "0.1.0"
  spec.authors       = ["Peter Cooper"]
  spec.summary       = "Render Mermaid diagrams as ASCII/Unicode text art"
  spec.description   = "Pure-Ruby library that renders Mermaid diagram syntax " \
                        "(flowcharts, sequence, class, ER) to ASCII or Unicode " \
                        "box-drawing art. No external dependencies."
  spec.homepage      = "https://github.com/peterc/merbmaid"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 3.4"

  spec.metadata = {
    "source_code_uri" => "https://github.com/peterc/merbmaid",
    "bug_tracker_uri" => "https://github.com/peterc/merbmaid/issues"
  }

  spec.files         = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  spec.bindir        = "bin"
  spec.executables   = ["merbmaid"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "minitest-reporters", "~> 1.6"
  spec.add_development_dependency "rake"
end
