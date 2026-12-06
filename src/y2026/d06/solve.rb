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

corner_dists = corners.to_h { [corner, bfs(it, lights)] }

puts lights.keys.find { |l| corner_dists.values.map { it[l] }.uniq.size == 1 }
