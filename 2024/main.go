package main

import (
	"fmt"
	"os"

	"github.com/charmbracelet/log"

	"github.com/vincenzopalazzo/AdventOfCode/2024/cmd"
	"github.com/vincenzopalazzo/AdventOfCode/2024/core"
	"github.com/vincenzopalazzo/AdventOfCode/2024/utils"
)

var Solutions = map[int]func(string) (*string, error){
	// Key is `day*10 + problem`
	// Day 1 - Problem 1 = 11
	11: core.SolveDay1ProblemOne,
	// Day 1 - Problem 2 = 12
	12: core.SolveDay1ProblemTwo,
	// Day 2 - Problem 1 = 21
	21: core.SolveDay2ProblemOne,
	// Day 2 - Problem 2 = 22
	22: core.SolveDay2ProblemTwo,
	// Day 3 - Problem 1 = 31
	31: core.SolveDay3ProblemOne,
	// Day 3 - Problem 2 = 32
	32: core.SolveDay3ProblemTwo,
	// Day 4 - Problem 1 = 41
	41: core.SolveDay4ProblemOne,
	// Day 4 - Problem 2 = 42
	42: core.SolveDay4ProblemTwo,
	// Day 5 - Problem 1 = 51
	51: core.SolveDay5ProblemOne,
	// Day 5 - Problem 2 = 52
	52: core.SolveDay5ProblemTwo,
	// Day 6 - Problem 1 = 61
	61: core.SolveDay6ProblemOne,
	// Day 6 - Problem 2 = 62
	62: core.SolveDay6ProblemTwo,
	// Day 7 - Problem 1 = 71
	71: core.SolveDay7ProblemOne,
	// Day 7 - Problem 2 = 72
	72: core.SolveDay7ProblemTwo,
	// Day 8 - Problem 1 = 81
	81: core.SolveDay8ProblemOne,
	// Day 8 - Problem 2 = 82
	82: core.SolveDay8ProblemTwo,
	// Day 9 - Problem 1 = 91
	91: core.SolveDay9ProblemOne,
	// Day 9 - Problem 2 = 92
	92: core.SolveDay9ProblemTwo,
	// Day 10 - Problem 1 = 101
	101: core.SolveDay10ProblemOne,
	// Day 10 - Problem 2 = 102
	102: core.SolveDay10ProblemTwo,
	// Day 11 - Problem 1 = 111
	111: core.SolveDay11ProblemOne,
	// Day 11 - Problem 2 = 112
	112: core.SolveDay11ProblemTwo,
	// Day 12 - Problem 1 = 121
	121: core.SolveDay12ProblemOne,
	// Day 12 - Problem 2 = 122
	122: core.SolveDay12ProblemTwo,
	// Day 13 - Problem 1 = 131
	131: core.SolveDay13ProblemOne,
	// Day 13 - Problem 2 = 132
	132: core.SolveDay13ProblemTwo,
	// Day 14 - Problem 1 = 141
	141: core.SolveDay14ProblemOne,
	// Day 14 - Problem 2 = 142
	142: core.SolveDay14ProblemTwo,
	// Day 15 - Problem 1 = 151
	151: core.SolveDay15ProblemOne,
	// Day 15 - Problem 2 = 152
	152: core.SolveDay15ProblemTwo,
	// Day 16 - Problem 1 = 161
	161: core.SolveDay16ProblemOne,
	// Day 16 - Problem 2 = 162
	162: core.SolveDay16ProblemTwo,
	// Day 17 - Problem 1 = 171
	171: core.SolveDay17ProblemOne,
	// Day 17 - Problem 2 = 172
	172: core.SolveDay17ProblemTwo,
	// Day 18 - Problem 1 = 181
	181: core.SolveDay18ProblemOne,
	// Day 18 - Problem 2 = 182
	182: core.SolveDay18ProblemTwo,
	// Day 19 - Problem 1 = 191
	191: core.SolveDay19ProblemOne,
	// Day 19 - Problem 2 = 192
	192: core.SolveDay19ProblemTwo,
	// Day 20 - Problem 1 = 201
	201: core.SolveDay20ProblemOne,
	// Day 20 - Problem 2 = 202
	202: core.SolveDay20ProblemTwo,
	// Day 21 - Problem 1 = 211
	211: core.SolveDay21ProblemOne,
	// Day 21 - Problem 2 = 212
	212: core.SolveDay21ProblemTwo,
	// Day 22 - Problem 1 = 221
	221: core.SolveDay22ProblemOne,
	// Day 22 - Problem 2 = 222
	222: core.SolveDay22ProblemTwo,
	// Day 23 - Problem 1 = 231
	231: core.SolveDay23ProblemOne,
	// Day 23 - Problem 2 = 232
	232: core.SolveDay23ProblemTwo,
	// Day 24 - Problem 1 = 241
	241: core.SolveDay24ProblemOne,
	// Day 24 - Problem 2 = 242
	242: core.SolveDay24ProblemTwo,
	// Day 25 - Problem 1 = 251
	251: core.SolveDay25ProblemOne,
}

func main() {
	args := cmd.Parse()

	inputPath := cmd.CLI.Input
	outputPath := cmd.CLI.Output
	switch args.Command() {
	case "run <day> <problem>":
		day := cmd.CLI.Run.Day
		problem := cmd.CLI.Run.Problem
		log.Infof("Running day `%d` problem `%d`", day, problem)

		// FIXME: we should be able to load also the example input file, before running
		// the solution. This is not implemented yet.
		inFileName := fmt.Sprintf("aoc2024_day%d", day)
		if cmd.CLI.Example {
			inFileName += "eg"
		}
		inFileName += fmt.Sprintf("_es%d.in", problem)
		contentString := ""
		if content, err := utils.ReadFile(inputPath, inFileName); err != nil {
			log.Errorf("Error reading file %s", err)
			os.Exit(1)
		} else {
			contentString = *content
		}

		sol, ok := Solutions[day*10+problem]
		if !ok {
			log.Errorf("Day %d problem %d not implemented", day, problem)
			os.Exit(1)
		}
		output, err := sol(contentString)
		if err != nil {
			log.Errorf("Error solving day %d: %s", day, err)
			os.Exit(1)
		}
		log.Infof("Solution: %s", *output)

		outFileName := fmt.Sprintf("aoc2024_day%d", day)
		if cmd.CLI.Example {
			outFileName += "eg"
		}
		outFileName += fmt.Sprintf("_es%d.in", problem)
		if err := utils.WriteFile(outputPath, outFileName, output); err != nil {
			log.Errorf("Error writing file %s", err)
			os.Exit(1)
		}
		log.Infof("File %s written", outFileName)
	default:
		log.Errorf("%s is not a valid command", args.Command())
	}
}
