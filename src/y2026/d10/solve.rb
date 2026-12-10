#!/usr/bin/env ruby
# frozen_string_literal: true

require 'bundler/setup'

require 'matrix'
require 'pairing_heap'

DEBUG = ENV.fetch('DEBUG', false)

DIRS = [Vector[1, 0], Vector[-1, 0], Vector[0, 1], Vector[0, -1]].freeze

regions = []

ARGF.read.split("\n\n").each_with_index do |r, i|
  grid = {}
  robots = []
  width = 0
  height = 0
  shelters = []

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
        shelters.push Vector[x, y]
      when ?@
        grid[Vector[x, y]] = :path
        robots.push Vector[x, y]
      end
    end
  end

  distances = Hash.new(Float::INFINITY)

  queue = shelters.map { [it, 0] }

  while queue.any?
    current, distance = queue.shift
    next if distances[current] < distance
    distances[current] = distance
    DIRS.map { current + it }.reject { grid[it] == :crystal || distances.key?(it) }.each do |next_pos|
      queue.push [next_pos, distance + 1]
    end
  end

  regions[i] = {
    grid: grid,
    robots: robots,
    width: width,
    height: height,
    distances: distances
  }
end

PRETTY = {
  crystal: '██', # █
  path: '  ',
  shelter: '🯟🯝', # ╳
  robot: '🮲🮳' # 🯅
}.freeze

def render(region, dists: false)
  return unless DEBUG
  region[:height].times do |y|
    region[:width].times do |x|
      p = Vector[x, y]
      if region[:robots].include?(p)
        print PRETTY[:robot]
      elsif region[:grid][p] == :path && dists
        dist = region[:distances][p]
        dist = '9+' if dist > 99
        print dist.to_s.rjust(2)
      else
        print PRETTY[region[:grid][p]]
      end
    end
    puts
  end
end

regions.each { render it, dists: true } if DEBUG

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

# All my love to Red Blob Games
# https://www.redblobgames.com/pathfinding/a-star/introduction.html#astar
# (I do have a pre-baked A* in this repo but it assumes a simple grid with one position,
# not several like we have here with the robots.)

def heuristic_p2(region, robots)
  robots.map { region[:distances][it] }.max
end

part2 = regions.map do |region|
  grid = region[:grid]

  queue = PairingHeap::MinPriorityQueue.new
  start = region[:robots].dup
  queue.push start, 0

  came_from = {}
  cost_so_far = {}
  cost_so_far[start] = 0

  min = Float::INFINITY

  while queue.any?
    robots = queue.extract_min

    if robots.all? { grid[it] == :shelter }
      puts 'robots reached goals' if DEBUG
      min = cost_so_far[robots]
      break
    end

    neighbors = DIRS.map do |dir|
      robots.map do |robot|
        new_robot = robot + dir
        grid[new_robot] == :crystal ? robot : new_robot
      end
    end.uniq

    neighbors.each do |new_robots|
      new_cost = cost_so_far[robots] + 1
      next unless !cost_so_far.key?(new_robots) || new_cost < cost_so_far[new_robots]
      cost_so_far[new_robots] = new_cost
      priority = new_cost + heuristic_p2(region, new_robots)
      if queue.include? new_robots
        queue.change_priority new_robots, priority
      else
        queue.push new_robots, priority
      end
      came_from[new_robots] = robots
    end
  end

  min
end.reduce(:*)

puts part2
