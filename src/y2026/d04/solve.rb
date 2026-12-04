#!/usr/bin/env ruby
# frozen_string_literal: true

barcodes = ARGF.readlines.map(&:chomp)

def solve(barcode, size = 1)
  return nil if size > barcode.size
  instructions = barcode[...size]

  0.step(barcode.size - 1, size) do |i|
    instructions.each_char.with_index do |c, j|
      target = barcode[i + j]
      next if target.nil?
      if c == "?" && target != "?"
        instructions[j] = target
      elsif c != "?" && target != "?" && target != c
        # mismatch, try with bigger size
        return solve(barcode, size + 1)
      end
    end
  end

  return size
end

part1 = barcodes.sum do |barcode|
  min_size = barcode.delete(??).chars.uniq.size
  solve(barcode, min_size == 0 ? 1 : min_size)
end

puts part1

long = barcodes.join
puts solve(long, long.delete(??).chars.uniq.size)
