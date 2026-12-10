#!/usr/bin/env ruby
# frozen_string_literal: true

require 'matrix'

DEBUG = ENV.fetch('DEBUG', false)

regions = []

ARGF.read.split("\n\n").each_with_index do |r, i|
  grid = {}
  robots = []
  width = 0
  height = 0

  r.lines.each_with_index do |line, y|
    height = y + 1
    line.chomp.chars.each_with_index do |cell, x|
      width = x + 1
      case cell
      when ?#
        grid[Vector[x, y]] = :crystal
      when ?.
        grid[Vector[x, y]] = :path
      when ?S
        grid[Vector[x, y]] = :shelter
      when ?@
        grid[Vector[x, y]] = :path
        robots.push Vector[x, y]
      end
    end
  end

  regions[i] = { grid: grid, robots: robots, width: width, height: height }
end

PRETTY = {
  crystal: '██', # █
  path: '  ',
  shelter: '🮥🮤', # ╳
  robot: '🮲🮳' # 🯅
}

def render(region)
  return unless DEBUG
  region[:height].times do |y|
    region[:width].times do |x|
      p = Vector[x, y]
      if region[:robots].include?(p)
        print PRETTY[:robot]
      else
        print PRETTY[region[:grid][p]]
      end
    end
    puts
  end
end

DIRS = [Vector[1, 0], Vector[-1, 0], Vector[0, 1], Vector[0, -1]].freeze

regions.each { render it }

part1 = regions.map do |region|
  grid = region[:grid]
  region[:robots].sum do |start|
    queue = [[start, 0]]
    seen = Set.new
    min = Float::INFINITY
    while queue.any?
      current, steps = queue.shift
      if grid[current] == :shelter
        min = steps if steps < min
        next
      end
      next unless seen.add? current
      next if steps >= min
      DIRS.map { current + it }.reject { grid[it] == :crystal || seen.include?(it) }.each do |next_pos|
        queue.push [next_pos, steps + 1]
      end
    end
    min
  end
end.reduce(:*)

puts part1
