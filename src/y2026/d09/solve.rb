#!/usr/bin/env ruby
# frozen_string_literal: true

DEBUG = ENV.fetch('DEBUG', false)

grid = ARGF.map { it.chomp.chars }

HEIGHT = grid.size
WIDTH = grid[0].size

FULL_TRACE_COUNT = (HEIGHT * WIDTH) - grid.flatten.count('#')

TRACE_TIMES = {
  '#' => 0,
  '.' => 0,
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13
}.freeze

PRETTY = {
  '#' => '░',
  '.' => ' ',
  '|' => '│',
  '-' => '─',
  'F' => '╭',
  '7' => '╮',
  'L' => '╰',
  'J' => '╯'
}

def print_time(grid)
  HEIGHT.times.sum do |y|
    WIDTH.times.sum do |x|
      TRACE_TIMES[grid[y][x]] * (1 + y + (1000 * x))
    end
  end
end

def incomplete?(grid, x, y, dx, dy, dx2, dy2)
  cx = x
  cy = y

  count = 1

  loop do
    cx += dx
    cy += dy
    count += 1
    break if cx == x + dx2 && cy == y + dy2
    c = grid[cy][cx]
    break if c == '.'

    if c =~ /[LJ|]/ && dy != 1
      dx = 0
      dy = -1
    elsif c =~ /[F7|]/ && dy != -1
      dx = 0
      dy = 1
    elsif c =~ /[7J-]/ && dx != 1
      dx = -1
      dy = 0
    elsif c =~ /[FL-]/ && dx != -1
      dx = 1
      dy = 0
    end
  end

  cx == x + dx2 && cy == y + dy2 && count < FULL_TRACE_COUNT
end

def up?(grid, x, y)
  return 'N' if y == 0
  return 'N' if grid[y - 1][x] =~ /[#LJ-]/
  return 'Y' if grid[y - 1][x] =~ /[F7|]/
  '?'
end

def down?(grid, x, y)
  return 'N' if y == HEIGHT - 1
  return 'N' if grid[y + 1][x] =~ /[#F7-]/
  return 'Y' if grid[y + 1][x] =~ /[LJ|]/
  '?'
end

def left?(grid, x, y)
  return 'N' if x == 0
  return 'N' if grid[y][x - 1] =~ /[#7J|]/
  return 'Y' if grid[y][x - 1] =~ /[FL-]/
  '?'
end

def right?(grid, x, y)
  return 'N' if x == WIDTH - 1
  return 'N' if grid[y][x + 1] =~ /[#FL|]/
  return 'Y' if grid[y][x + 1] =~ /[7J-]/
  '?'
end

def render(grid)
  return unless DEBUG
  HEIGHT.times.each do |y|
    WIDTH.times.each do |x|
      print PRETTY[grid[y][x]]
    end
    puts
  end
end

def process(grid, part2)
  iters = 0
  loop do
    iters += 1
    fixed = 0
    HEIGHT.times.each do |y|
      WIDTH.times.each do |x|
        next if grid[y][x] != '.'

        up = up?(grid, x, y)
        down = down?(grid, x, y)
        left = left?(grid, x, y)
        right = right?(grid, x, y)

        if part2
          if up == 'Y'
            left = 'N' if incomplete?(grid, x, y, 0, -1, -1, 0)
            right = 'N' if incomplete?(grid, x, y, 0, -1, 1, 0)
            down = 'N' if incomplete?(grid, x, y, 0, -1, 0, 1)
          end

          if down == 'Y'
            left = 'N' if incomplete?(grid, x, y, 0, 1, -1, 0)
            right = 'N' if incomplete?(grid, x, y, 0, 1, 1, 0)
            up = 'N' if incomplete?(grid, x, y, 0, 1, 0, -1)
          end

          if left == 'Y'
            right = 'N' if incomplete?(grid, x, y, -1, 0, 1, 0)
            up = 'N' if incomplete?(grid, x, y, -1, 0, 0, -1)
            down = 'N' if incomplete?(grid, x, y, -1, 0, 0, 1)
          end

          if right == 'Y'
            left = 'N' if incomplete?(grid, x, y, 1, 0, -1, 0)
            up = 'N' if incomplete?(grid, x, y, 1, 0, 0, -1)
            down = 'N' if incomplete?(grid, x, y, 1, 0, 0, 1)
          end
        end

        if left + right == 'NN' || up + down == 'YY'
          grid[y][x] = '|'
          fixed += 1
        elsif up + down == 'NN' || right + left == 'YY'
          grid[y][x] = '-'
          fixed += 1
        elsif left + up == 'NN' || right + down == 'YY'
          grid[y][x] = 'F'
          fixed += 1
        elsif right + up == 'NN' || left + down == 'YY'
          grid[y][x] = '7'
          fixed += 1
        elsif left + down == 'NN' || right + up == 'YY'
          grid[y][x] = 'L'
          fixed += 1
        elsif right + down == 'NN' || left + up == 'YY'
          grid[y][x] = 'J'
          fixed += 1
        end
      end
    end
    break if fixed.zero?
  end
  puts "processing took #{iters} iterations" if DEBUG
end

render(grid)

process(grid, false)

render(grid)

puts print_time(grid)

process(grid, true)

render(grid)

puts print_time(grid)
