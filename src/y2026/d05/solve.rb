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

  def initialize(number = 0)
    @number = number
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

def part1(size, buttons, number = 0, numbers = Set.new)
  numbers.add number

  if size > 0
    buttons.each do |button|
      new_number = Microwave.new(number).tap { it.send(*button) }.number
      part1(size - 1, buttons, new_number, numbers)
    end
  end

  numbers.sum
end

puts part1(3, buttons)

states = buttons.map { [0, it] }
numbers = Set.new [0]

while states.any?
  number, button = states.pop
  numbers.add number
  new_number = Microwave.new(number).tap { it.send(*button) }.number
  next if new_number > 9999
  next if numbers.include? new_number
  buttons.each { |b| states.push [new_number, b] }
end

puts numbers.sum
