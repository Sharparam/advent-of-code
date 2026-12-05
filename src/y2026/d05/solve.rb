#!/usr/bin/env ruby
# frozen_string_literal: true

buttons = []
opers = []
func = :push
ARGF.read.chars.each do |char|
  case char
  when /\d/
    opers.push char.to_i
  when ?*
    func = :mul
  when ?/
    func = :div
  when ?-
    func = :sub
  when ?o
    func = :oct
  when ?b
    func = :del
  when ?]
    buttons.push [func, *opers]
    opers.clear
    func = :push
  end
end

class Microwave
  attr_reader :number

  def initialize(number)
    @number = number || 0
  end

  def push(digit)
    @number = if @number.zero?
                digit
              else
                "#{@number}#{digit}".to_i
              end
  end

  def mul(digit)
    @number *= digit
  end

  def div(digit)
    @number /= digit
  end

  def sub(a, b)
    @number = @number.to_s.gsub(a.to_s, b.to_s).to_i
  end

  def oct
    @number = @number.to_s(8).to_i
  end

  def del
    @number = if @number < 10
                0
              else
                @number.to_s.chop.to_i
              end
  end

  def reset
    @number = 0
  end
end

numbers = Set.new [0]

microwave = Microwave.new

sequences = buttons.map { |b| [b] }
sequences.concat buttons.repeated_permutation(2).to_a
sequences.concat buttons.repeated_permutation(3).to_a

dbg = []

sequences.each do |sequence|
  microwave.reset
  sequence.each { |btns| microwave.send(*btns) }
  if numbers.add?(microwave.number)
    dbg.push [microwave.number, sequence]
  end
end

dbg.sort_by { |d| d[0] }.each do |d|
  # puts "#{d[0]}: #{d[1]}"
end

puts numbers.sum
