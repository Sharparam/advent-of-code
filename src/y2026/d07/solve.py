#!/usr/bin/env python

import fileinput

import z3

solver = z3.Solver()
vars = {}

def var(name):
    return (vars.setdefault(name + "_x", z3.Real(name + "_x")), vars.setdefault(name + "_y", z3.Real(name + "_y")))

with fileinput.input() as input:
    for line in input:
        match line.split():
            case [name, "is", "at", pos]:
                x, y = tuple(map(int, pos.split(',')))
                nx, ny =  var(name)
                solver.add(nx == x, ny == y)
            case [name, "is", delta, "from", other]:
                dx, dy = tuple(map(int, delta.split(',')))
                nx, ny, ox, oy = *var(name), *var(other)
                solver.add(nx == ox + dx, ny == oy + dy)
            case [name, "is", "between", a, "and", b]:
                nx, ny, ax, ay, bx, by = *var(name), *var(a), *var(b)
                solver.add(nx == (ax + bx) / 2, ny == (ay + by) / 2)

solver.check()
model = solver.model()

shovel_x = model[vars["SHOVEL_x"]]
shovel_y = model[vars["SHOVEL_y"]]
x_x = model[vars["X_x"]]
x_y = model[vars["X_y"]]

print(f"{shovel_x},{shovel_y}")
print(f"{x_x},{x_y}")
