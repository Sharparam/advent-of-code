#!/usr/bin/env ruby
# frozen_string_literal: true

PROGRAM = ARGF.read

def run(acc = 2026) # rubocop:disable Lint/UnusedMethodArgument
  eval PROGRAM
end

puts run

instructions = PROGRAM.lines.map { it.chomp.split }.map do |parts|
  op = parts[2] == 'acc' ? :add : :sub
  a = op == :add ? parts[4].to_i : parts[2].to_i
  cmp = parts[7]&.to_sym
  b = parts[8]&.to_i
  [op, a, cmp, b]
end

p instructions[..5]

# found by human binary search
MAX = 27_039_613_096_620
#     27_039_518_340_383

# 100.times do |id|
#   acc = id
#   eval PROGRAM
#   puts "#{start.to_s.rjust(10)}: #{acc.to_s.rjust(5)}"
# end

# puts MAX - MIN + 1 # 27_039_595_818_405

def find_range(start, dir)
  interval = 1_000_000 * dir
  current = start
  min = nil # inclusive

  loop do
    acc = run current
    if acc == 2026 && (interval * dir) == 1
      min = current
      break
    end

    interval /= 10 while (interval * dir) > 1 && run(current + interval) == 2026
    current += interval
  end

  puts "min (incl): #{min}"

  interval = 1_000_000_000_000 * dir
  max = nil # exclusive

  loop do
    acc = run current
    if acc != 2026 && (interval * dir) == 1
      max = current
      break
    end

    interval /= 10 while (interval * dir) > 1 && run(current + interval) != 2026
    current += interval
  end

  puts "max (excl): #{max}"

  count = (max * dir) - (min * dir)
  puts "count: #{count}"

  [min, max, count]
end

_, max, count1 = find_range 0, 1
_, _, count2 = find_range max, 1
_, max, count3 = find_range 0, -1
_, _, count4 = find_range max, -1

# find_range(-10_000_000, -1)

puts count1 + count2 + count3 + count4

puts run(-6380037153559)
puts run(-6380037153560)
puts run(-6380037153561)

tests = [
  '-1_000_000_000_000_000_000',
  '-100_000_000_000_000_000',
  '-10_000_000_000_000_000',
  '-1_000_000_000_000_000',
  '-140_000_000_000_000',
  '-130_000_000_000_000',
  '-120_000_000_000_000',
  '-110_000_000_000_000',
  '-100_000_000_000_000',
  '-30_000_000_000_000',
  '-20_000_000_000_000',
  '-10_000_000_000_000',
  '-1_000_000_000_000',
  '-100_000_000_000',
  '-10_000_000_000',
  '-1_000_000_000',
  '-100_000_000',
  '-10_000_000',
  '-1_000_000',
  '-100_000',
  '-10_000',
  '-1_000',
  '-100',
  '-10',
  '0',
  '10',
  '100',
  '1_000',
  '10_000',
  '100_000',
  '1_000_000',
  '10_000_000',
  '100_000_000',
  '1_000_000_000',
  '10_000_000_000',
  '100_000_000_000',
  '1_000_000_000_000',
  '10_000_000_000_000',
  '100_000_000_000_000',
  '1_000_000_000_000_000',
  '10_000_000_000_000_000',
  '100_000_000_000_000_000',
  '1_000_000_000_000_000_000'
]

puts "-----"

tests.each { puts "#{it.rjust(30)}: #{run(it.to_i).to_s.rjust(20)}" }
# puts run 0
# puts run 10
# puts run 100
# puts run 1_000
# puts run 10_000
# puts run 100_000
# puts run 1_000_000
# puts run 10_000_000
# puts run 100_000_000
# puts run 1_000_000_000
# puts run 10_000_000_000
# puts run 100_000_000_000
# puts run 1_000_000_000_000
# puts run 10_000_000_000_000
# puts run 100_000_000_000_000
# puts run 1_000_000_000_000_000
# puts run 10_000_000_000_000_000
# puts run 100_000_000_000_000_000
# puts run 1_000_000_000_000_000_000

# puts "-----"
# puts run(-0)
# puts run(-10)
# puts run(-100)
# puts run(-1_000)
# puts run(-10_000)
# puts run(-100_000)
# puts run(-1_000_000)
# puts run(-10_000_000)
# puts run(-100_000_000)
# puts run(-1_000_000_000)
# puts run(-10_000_000_000)
# puts run(-100_000_000_000)
# puts run(-1_000_000_000_000)
# puts run(-10_000_000_000_000)
# puts run(-100_000_000_000_000)
# puts run(-1_000_000_000_000_000)
# puts run(-10_000_000_000_000_000)
# puts run(-100_000_000_000_000_000)
# puts run(-1_000_000_000_000_000_000)
