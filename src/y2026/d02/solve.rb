#!/usr/bin/env ruby
# frozen_string_literal: true

MAP = {
  'r' => 0,
  'o' => 1,
  'y' => 2,
  'g' => 3,
  'b' => 4,
  'v' => 5
}

PROGRAM = ARGF.read.chomp.chars.map { |c| MAP[c] }

position = 0
distance = 0

def dist(a, b)
  if a == b
    6
  elsif a < b
    b - a
  else
    6 - a + b
  end
end

PROGRAM.each do |waypoint|
  distance += dist(position, waypoint)
  position = waypoint
end

puts distance

position = 0
distance = 0

bag = PROGRAM.tally
bag.default = 0

BEST = MAP.values.map { |a| MAP.values.sort_by { |b| dist(a, b) }.reverse }

PROGRAM.size.times do
  BEST[position].each do |best|
    next if bag[best] < 1
    bag[best] -= 1
    distance += dist(position, best)
    position = best
    break
  end
end

puts distance
