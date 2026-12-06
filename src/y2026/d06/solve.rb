#!/usr/bin/env ruby
# frozen_string_literal: true

require 'matrix'

lights = {}

ARGF.each_line do |line|
  from, tos = line.split '-'
  from = from.to_i
  lights[from] ||= []
  tos.split(',').each do |to|
    to = to.to_i
    lights[from].push to
    lights[to] ||= []
    lights[to].push from
  end
end

SIZE = Math.sqrt(lights.size).to_i
WIDTH = SIZE
HEIGHT = SIZE

corners = lights.select { |_, v| v.size == 2 }.map(&:first)

def bfs(start, lights)
  dists = { start => 0 }
  queue = [start]
  while queue.any?
    current = queue.shift
    lights[current].each do |neighbor|
      next if dists.key? neighbor
      dists[neighbor] = dists[current] + 1
      queue.push neighbor
    end
  end
  dists
end

corner_dists = corners.to_h { [it, bfs(it, lights)] }

puts lights.keys.find { |l| corner_dists.values.map { it[l] }.uniq.size == 1 }

top_left = corners.first
next_nearest = corners.reject { it == top_left }.min_by { corner_dists[top_left][it] }

grid = []

(0...HEIGHT).each do |y|
  grid[y] = []
  (0...WIDTH).each do |x|
    row_sum = WIDTH - 1 + (2 * y)
    row_lights = lights.keys.select { (corner_dists[top_left][it] + corner_dists[next_nearest][it]) == row_sum }
    tl_dist = y + x
    light = row_lights.find { corner_dists[top_left][it] == tl_dist }
    grid[y][x] = light
  end
end

def flip_h(a)
  a.map(&:reverse)
end

def flip_v(a)
  a.reverse
end

def rotate(a)
  a.transpose.map(&:reverse)
end

def find(a, light)
  (0...HEIGHT).each do |y|
    (0...WIDTH).each do |x|
      return Vector[x, y] if a[y][x] == light
    end
  end
  nil
end

def valid?(grid)
  one = find(grid, 1)
  two = find(grid, 2)
  three = find(grid, 3)

  # TODO: Only works for real input, example uses different values
  two[0] < one[0] && two[0] < three[0] && one[0] < three[0] && one[1] < two[1] && one[1] < three[1] && three[1] < two[1]
end

transformations = [
  method(:flip_h),
  # method(:flip_v), # same as flip horizontal + 2 rotate
  method(:rotate),
  ->(g) { rotate(rotate(g)) },
  ->(g) { rotate(rotate(rotate(g))) },
  ->(g) { rotate(flip_h(g)) },
  ->(g) { rotate(rotate(flip_h(g))) },
  ->(g) { rotate(rotate(rotate(flip_h(g)))) }
]

grid = transformations.map { it.call(grid) }.find { valid? it }

one = find(grid, 1)
ans = find(grid, 2026)

# TODO: only works for real input, example uses different values
offset = Vector[47 - one[0], 30 - one[1]]

puts (ans + offset).to_a.join(',')
