#!/usr/bin/env ruby
# frozen_string_literal: true

PROGRAM = ARGF.read

puts eval "acc = 2026;#{PROGRAM}" # rubocop:disable Style/EvalWithLocation

instructions = PROGRAM.lines.map { it.chomp.split }.map do |parts|
  op = parts[2] == 'acc' ? :add : :sub
  a = op == :add ? parts[4].to_i : parts[2].to_i
  cmp = parts[7]&.to_sym
  b = parts[8]&.to_i
  [op, a, cmp, b]
end

def compress(ranges)
  ranges = ranges.sort_by(&:minmax)
  i = 0
  while i < ranges.size - 1
    a, b = ranges[i], ranges[i + 1]
    if b.overlap?(a) || b.min == a.max + 1
      ranges[i] = a.min..[a.max, b.max].max
      ranges.delete_at i + 1
    else
      i += 1
    end
  end
  ranges
end

def apply(range, op, a)
  if op == :add
    (range.min - a)..(range.max - a)
  else
    (a - range.max)..(a - range.min)
  end
end

ranges = [2026..2026]

instructions.reverse_each do |op, a, cmp, b|
  new_ranges = []
  if cmp.nil?
    new_ranges = ranges.map { apply it, op, a }
  else
    ranges.each do |range|
      applied = apply(range, op, a)
      if cmp == :<
        outside = [b, range.min].max..range.max
        inside = applied.min..[b - 1, applied.max].min
      else # cmp == :>
        outside = range.min..[b, range.max].min
        inside = [b + 1, applied.min].max..applied.max
      end
      new_ranges.push outside if outside.first <= outside.last
      new_ranges.push inside if inside.first <= inside.last
    end
  end

  ranges = compress new_ranges
end

puts ranges.sum(&:size)
