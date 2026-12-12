# Advent of Code 2015

Status: all 25 days complete (day 25 has only part 1; 49 stars, verified 2026-12-12).

Solved with [Roc](https://github.com/roc-lang/roc) (0.1.0) and the [basic-cli](https://github.com/roc-lang/basic-cli) platform (0.28.1).

- Day 1: [Not Quite Lisp](day1/main.roc) - reads the instructions on stdin and prints
  `part1 <floor>` and `part2 <position>`.
- Day 2: [I Was Told There Would Be No Math](day2/main.roc) - reads the box dimensions
  on stdin and prints `part1 <paper ft²>` and `part2 <ribbon ft>`.
- Day 3: [Perfectly Spherical Houses in a Vacuum](day3/main.roc) - reads the moves on
  stdin and prints `part1 <houses>` and `part2 <houses with Robo-Santa>`.
- Day 4: [The Ideal Stocking Stuffer](day4/main.roc) - reads the secret key on
  stdin and prints `part1 <lowest n>` and `part2 <lowest n for six zeroes>`.
  MD5 implemented in pure Roc (no Crypto builtin for MD5 in 0.1.0).
- Day 5: [Doesn't He Have Intern-Elves For This?](day5/main.roc) - reads the
  strings on stdin and prints `part1 <nice count>` and `part2 <nice count>`.
- Day 6: [Probably a Fire Hazard](day6/main.roc) - reads the light instructions on
  stdin and prints `part1 <lit count>` and `part2 <total brightness>`.
- Day 7: [Some Assembly Required](day7/main.roc) - reads the circuit instructions
  on stdin and prints `part1 <wire a>` and `part2 <wire a with b overridden>`.
- Day 8: [Matchsticks](day8/main.roc) - reads the string literals on stdin and
  prints `part1 <code minus memory>` and `part2 <encoded increase>`.
- Day 9: [All in a Single Night](day9/main.roc) - reads the distances on stdin and
  prints `part1 <shortest route>` and `part2 <longest route>`.
- Day 10: [Elves Look, Elves Say](day10/main.roc) - reads the digit string on
  stdin and prints `part1 <length after 40>` and `part2 <length after 50>`.
- Day 11: [Corporate Policy](day11/main.roc) - reads the seed on stdin and prints
  `part1 <next password>` and `part2 <the one after that>`.
- Day 12: [JSAbacusFramework.io](day12/main.roc) - reads the JSON document on stdin
  and prints `part1 <sum of all numbers>` and `part2 <sum, ignoring objects with a
  "red" property>`. Hand-rolled JSON parser (no JSON builtin in 0.1.0).
- Day 13: [Knights of the Dinner Table](day13/main.roc) - reads the happiness pairs
  on stdin and prints `part1 <optimal arrangement>` and `part2 <optimal with you added>`.
- Day 14: [Reindeer Olympics](day14/main.roc) - reads the reindeer specs on stdin and
  prints `part1 <winning distance after 2503s>` and `part2 <points of the leader>`.
- Day 15: [Science for Hungry People](day15/main.roc) - reads the ingredients on stdin and
  prints `part1 <best score>` and `part2 <best 500-calorie score>`.
- Day 16: [Aunt Sue](day16/main.roc) - reads the sue memories on stdin and prints
  `part1 <which sue>` and `part2 <which sue with ranged-out reads>`.
- Day 17: [No Such Thing as Too Much](day17/main.roc) - reads the container sizes on stdin and
  prints `part1 <number of combinations>` and `part2 <number using the fewest containers>`.
- Day 18: [Like a GIF For Your Yard](day18/main.roc) - reads the light grid on stdin and
  prints `part1 <number of lit lights after 100 steps>` and `part2 <lit with corners stuck on>`.
- Day 19: [Medicine for Rudolph](day19/main.roc) - reads the replacement rules and the molecule on
  stdin and prints `part1 <number of distinct molecules>` and `part2 <fewest steps from e>`.
- Day 20: [Infinite Elves and Infinite Houses](day20/main.roc) - reads the threshold on
  stdin and prints `part1 <lowest house for 10x presents>` and `part2 <lowest house with 50-house cap>`.
- Day 21: [RPG Simulator 20XX](day21/main.roc) - reads the boss stats on
  stdin and prints `part1 <cheapest gold spent to win>` and `part2 <most gold spent and still lose>`.
- Day 22: [Wizard Simulator 20XX](day22/main.roc) - reads the boss stats on
  stdin and prints `part1 <least mana spent to win>` and `part2 <least mana spent to win on hard>`.
- Day 23: [Opening the Turing Lock](day23/main.roc) - reads the bytecode on
  stdin and prints `part1 <register b with a=0>` and `part2 <register b with a=1>`.
- Day 24: [It Hangs in the Balance](day24/main.roc) - reads the package weights on
  stdin and prints `part1 <quantum entanglement of ideal 3-way split>` and `part2 <same split into 4 groups>`.
- Day 25: [Let It Snow](day25/main.roc) - reads the weather-machine console message on
  stdin and prints `part1 <code for the requested grid cell>`.

```bash
roc run day1/main.roc < inputs/aoc2015_day1.in
roc run day2/main.roc < inputs/aoc2015_day2.in
roc run day3/main.roc < inputs/aoc2015_day3.in
roc run day4/main.roc < inputs/aoc2015_day4.in
roc run day5/main.roc < inputs/aoc2015_day5.in
roc run day6/main.roc < inputs/aoc2015_day6.in
roc run day7/main.roc < inputs/aoc2015_day7.in
roc run day8/main.roc < inputs/aoc2015_day8.in
roc run day9/main.roc < inputs/aoc2015_day9.in
roc run day10/main.roc < inputs/aoc2015_day10.in
roc run day11/main.roc < inputs/aoc2015_day11.in
roc run day12/main.roc < inputs/aoc2015_day12.in
roc run day13/main.roc < inputs/aoc2015_day13.in
roc run day14/main.roc < inputs/aoc2015_day14.in
roc run day15/main.roc < inputs/aoc2015_day15.in
roc run day16/main.roc < inputs/aoc2015_day16.in
roc run day17/main.roc < inputs/aoc2015_day17.in
roc run day18/main.roc < inputs/aoc2015_day18.in
roc run day19/main.roc < inputs/aoc2015_day19.in
roc run day20/main.roc < inputs/aoc2015_day20.in
roc run day21/main.roc < inputs/aoc2015_day21.in
roc run day22/main.roc < inputs/aoc2015_day22.in
roc run day23/main.roc < inputs/aoc2015_day23.in
roc run day24/main.roc < inputs/aoc2015_day24.in
roc run day25/main.roc < inputs/aoc2015_day25.in
```

## License

<div align="center">
  <img src="https://opensource.org/files/osi_keyhole_300X300_90ppi_0.png" width="150" height="150"/>
</div>

Copyright (c) 2021 Vicnenzo Palazzo vincenzopalazzodev@gmail.com

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
