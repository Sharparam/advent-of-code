#!/usr/bin/env ruby
# frozen_string_literal: true

grid = ARGF.map { it.chomp.chars }

HEIGHT = grid.size
WIDTH = grid[0].size

TRACE_TIMES = {
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13
}.freeze

def pos_factor(x, y)
  1 + y + (1000 * x)
end

def print_time(x, y, trace)
  return 0 if trace == '.' || trace == '#'
  TRACE_TIMES[trace] * pos_factor(x, y)
end

def filled?(grid)
  HEIGHT.times do |y|
    WIDTH.times do |x|
      return false if grid[y][x] == '.'
    end
  end
  true
end

def closed?(grid)
  start_x = 0
  start_y = 0
  start = [start_x, start_y]
  start_x = WIDTH.times.find { grid[start_y][it] != '#' } if grid[start_x][start_y] == '#'

  queue = [[start_x, start_y]]
  seen = Set.new

  while queue.any?
    x, y = queue.shift
    next unless seen.add? [x, y]
    neighbors = case grid[y][x]
                when '|'
                  [[x, y - 1], [x, y + 1]]
                when '-'
                  [[x - 1, y], [x + 1, y]]
                when 'F'
                  [[x + 1, y], [x, y + 1]]
                when '7'
                  [[x - 1, y], [x, y + 1]]
                when 'L'
                  [[x, y - 1], [x + 1, y]]
                when 'J'
                  [[x, y - 1], [x - 1, y]]
                end

    return false if neighbors.nil?

    has_start = false
    neighbors.reject! do |neighbor|
      has_start = true if neighbor == start
      seen.include?(neighbor) || neighbor[0] < 0 || neighbor[0] >= WIDTH || neighbor[1] < 0 || neighbor[1] >= HEIGHT
    end

    return true if neighbors.empty? && has_start

    queue.push(seen.include?(neighbors[0]) ? neighbors[1] : neighbors[0])
  end

  false
end

def render(grid)
  HEIGHT.times.each do |y|
    WIDTH.times.each do |x|
      print grid[y][x]
    end
    puts
  end
end

loop do
  fixed = 0
  HEIGHT.times.each do |y|
    above = grid[y - 1] || []
    below = grid[y + 1] || []
    is_top = y == 0
    is_bottom = y == HEIGHT - 1
    WIDTH.times.each do |x|
      left = grid[y][x - 1]
      right = grid[y][x + 1]
      is_left = x == 0
      is_right = x == WIDTH - 1
      left_blocked = left =~ /[#7J|]/ || is_left
      left_connects = !is_left && left =~ /[FL-]/
      right_blocked = right =~ /[#FL|]/ || is_right
      right_connects = !is_right && right =~ /[7J-]/
      above_blocked = above[x] =~ /[#LJ-]/ || is_top
      above_connects = !is_top && above[x] =~ /[F7|]/
      below_blocked = below[x] =~ /[#F7-]/ || is_bottom
      below_connects = !is_bottom && below[x] =~ /[LJ|]/
      next if grid[y][x] != '.'
      if (left_blocked && right_blocked) || (above_connects && below_connects)
        grid[y][x] = '|'
        fixed += 1
      elsif (above_blocked && below_blocked) || (right_connects && left_connects)
        grid[y][x] = '-'
        fixed += 1
      elsif (left_blocked && above_blocked) || (right_connects && below_connects)
        grid[y][x] = 'F'
        fixed += 1
      elsif (right_blocked && above_blocked) || (left_connects && below_connects)
        grid[y][x] = '7'
        fixed += 1
      elsif (left_blocked && below_blocked) || (right_connects && above_connects)
        grid[y][x] = 'L'
        fixed += 1
      elsif (right_blocked && below_blocked) || (left_connects && above_connects)
        grid[y][x] = 'J'
        fixed += 1
      end
    end
  end
  break if fixed.zero?
end

part1 = HEIGHT.times.sum do |y|
  WIDTH.times.sum do |x|
    print_time(x, y, grid[y][x])
  end
end

puts part1
