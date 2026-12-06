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

part1 = lights.dup
while part1.size > 1
  edges = part1.select { |_, v| v.size < 4 }.map(&:first)
  edges.each do |edge|
    part1.delete edge
    part1.each_value { it.delete edge }
  end
end

puts part1.first.first
