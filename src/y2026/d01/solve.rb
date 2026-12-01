#!/usr/bin/env ruby
# frozen_string_literal: true

tally = ARGF.map(&:to_i).tally.sort_by { |k, v| v }.map(&:first)
puts tally[-3..].reduce(:*), tally[..2].reduce(:*)
