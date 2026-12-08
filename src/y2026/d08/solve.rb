#!/usr/bin/env ruby
# frozen_string_literal: true

seed, start, length = ARGF.read.scan(/\w+$/)

start = start.to_i
length = length.to_i

generated = seed

(1..).each do |step|
  break if generated.size > start + length
  section = generated[step - 1, step]
  generated = "#{generated}#{section.reverse}"
end

puts generated[start - 1, length]

SIZES = 14_142_140.times.map { |step| seed.size + (step * (step + 1) / 2) }
STEP_CACHE = {}

def decode_step(n)
  STEP_CACHE[n] if STEP_CACHE.key?(n)
  SIZES.each_with_index do |size, step|
    next unless size >= n
    return STEP_CACHE[n] = step
  end
  nil
end

def decode(seed, n)
  return seed[n - 1] if n <= seed.size
  step = decode_step(n)
  offset = n - SIZES[step - 1]

  source_pos = step + (step - offset)

  decode(seed, source_pos)
end

start += 100_000_000_000_000

puts start.upto(start + length - 1).map { decode(seed, it) }.join
