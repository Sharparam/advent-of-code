#!/usr/bin/env ruby
# frozen_string_literal: true

SEED, start, length = ARGF.read.scan(/\w+$/)

start = start.to_i
length = length.to_i

generated = SEED

(1..).each do |step|
  break if generated.size > start + length
  section = generated[step - 1, step]
  generated = "#{generated}#{section.reverse}"
end

puts generated[start - 1, length]

SIZES = 14_142_140.times.map { |step| SEED.size + (step * (step + 1) / 2) }

def decode_step(n)
  offset = n - SEED.size - 1
  tr = (Math.sqrt((8 * offset) + 1).floor - 1) / 2
  tr + 1
end

def decode(n)
  return SEED[n - 1] if n <= SEED.size
  step = decode_step(n)
  offset = n - SIZES[step - 1]

  source_pos = step + (step - offset)

  decode source_pos
end

start += 100_000_000_000_000

puts start.upto(start + length - 1).map { decode it }.join
