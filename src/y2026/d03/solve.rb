#!/usr/bin/env ruby
# frozen_string_literal: true

require 'matrix'

trees = Set.new

ARGF.readlines.each_with_index do |line, row|
  line.chomp.chars.each_with_index do |char, col|
    trees.add(Vector[col, row]) if char == '#'
  end
end

WIDTH = trees.map { it[0] }.max + 1
HEIGHT = trees.map { it[1] }.max + 1

part1 = 0

trees.each do |tree|
  x = tree[0]
  y = tree[1]
  right = WIDTH - x - 1
  bottom = HEIGHT - y - 1
  max_size = [right, bottom].min
  next if max_size.zero?
  tl = Vector[x, y]
  (1..max_size).each do |size|
    tr = Vector[x + size, y]
    bl = Vector[x, y + size]
    br = Vector[x + size, y + size]
    part1 += 1 if trees.include?(tl) && trees.include?(tr) && trees.include?(bl) && trees.include?(br)
  end
end

puts part1
