#!/usr/bin/env ruby
# frozen_string_literal: true

seed, start, length = ARGF.read.scan(/\w+$/)

start = start.to_i
length = length.to_i

generated = seed

puts seed

(1..).each do |step|
  # puts "Step #{step}"
  break if generated.size > start + length
  section = generated[step - 1, step]
  # puts section
  generated = "#{generated}#{section.reverse}"
  puts generated[(seed.size)..] if step < 11
end

puts generated[start - 1, length]

start += 100_000_000_000_000
