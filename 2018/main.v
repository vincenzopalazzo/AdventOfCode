module main

import os
import flag
import dayone
import daytwo
import daythree
import dayfour
import dayfive

struct AdventureOfCode {
mut:
	day     string
	problem string
	input   string
}

fn configure_cmd_args() AdventureOfCode {
	mut fp := flag.new_flag_parser(os.args)
	fp.application('Adventure of code 2018')
	fp.version('v0.0.1')
	fp.description('Adventure of Code 2018 solution')

	day_str := fp.string('day', `d`, '1', 'The day of the problem in the adventure code list')
	problem_str := fp.string('problem', `b`, '1', 'The problem of the day')
	input_str := fp.string('input', `i`, '', 'The input for the problem')

	fp.finalize() or {
		eprintln(err)
		println(fp.usage())
		exit(1)
	}

	return AdventureOfCode{
		day: day_str
		problem: problem_str
		input: input_str
	}
}

fn main() {
	conf := configure_cmd_args()
	target := conf.day + '_' + conf.problem

	match target {
		'1_1' {
			println(dayone.frequency_sum(conf.input))
		}
		'1_2' {
			println(dayone.first_duplicate_frequency(conf.input))
		}
		'2_1' {
			println(daytwo.checksum(conf.input))
		}
		'2_2' {
			println(daytwo.common_letters(conf.input))
		}
		'3_1' {
			println(daythree.overlapping_inches(conf.input))
		}
		'3_2' {
			println(daythree.intact_claim(conf.input))
		}
		'4_1' {
			println(dayfour.sleepiest_guard_minute(conf.input))
		}
		'4_2' {
			println(dayfour.most_frequent_sleep_minute(conf.input))
		}
		'5_1' {
			println(dayfive.reacted_length(conf.input))
		}
		'5_2' {
			println(dayfive.shortest_removal(conf.input))
		}
		else {
			println('Error, the day $conf.day and problem $conf.problem are not supported')
			exit(1)
		}
	}
}
