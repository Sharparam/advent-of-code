#!/usr/bin/env ruby
# frozen_string_literal: true

require 'matrix'

locations = ARGF.readlines.to_h do |line|
  case line
  when /([A-Z]+) is at (\d+),(\d+)/
    name = $1.to_sym
    [name, { type: :absolute, name: name, pos: Vector[$2.to_i, $3.to_i] }]
  when /([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/
    name = $1.to_sym
    [name, { type: :relative, name: name, delta: Vector[eval($2), eval($3)], other: $4.to_sym}]
  when /([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/
    name = $1.to_sym
    [name, { type: :between, name: name, a: $2.to_sym, b: $3.to_sym }]
  end
end

def get(locations, name)
  location = locations[name]
  return location if location[:type] == :absolute

  case location[:type]
  when :relative
    other = get(locations, location[:other])
    location[:pos] = other[:pos] + location[:delta]
    location[:type] = :absolute
    location.delete :delta
    location.delete :other
  when :between
    a = get(locations, location[:a])
    b = get(locations, location[:b])
    min_x, max_x = [a[:pos][0], b[:pos][0]].minmax
    min_y, max_y = [a[:pos][1], b[:pos][1]].minmax
    location[:pos] = Vector[min_x + ((max_x - min_x) / 2), min_y + ((max_y - min_y) / 2)]
    location[:type] = :absolute
    location.delete :a
    location.delete :b
  end

  location
end

puts get(locations, :SHOVEL)[:pos].to_a.join(',')

# TODO: Part 2 is evil and bad, see `solve.py`
