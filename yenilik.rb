#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative "lib/yenilik/cli"

exit(Yenilik::CLI.new.run || 0)
