# frozen_string_literal: true

require "minitest/autorun"
require "minitest/reporters"
require "merbmaid"

Minitest::Reporters.use! Minitest::Reporters::SpecReporter.new
