module main

import os
import flag
import dayone
import daytwo
import daythree
import dayfour
import dayfive
import daysix
import dayseven
import dayeight
import daynine
import dayten
import dayeleven
import daytwelve
import daythirteen
import dayfourteen
import dayfifteen
import daysixteen
import dayseventeen
import dayeighteen
import daynineteen
import daytwenty
import daytwentyfour
import daytwentyfive
import daytwentyone
import daytwentythree
import daytwentytwo

struct AdventureOfCode {
mut:
	day     string
	problem string
	input   string
	limit   int
	workers int
	extra   int
}

fn configure_cmd_args() AdventureOfCode {
	mut fp := flag.new_flag_parser(os.args)
	fp.application('Adventure of code 2018')
	fp.version('v0.0.1')
	fp.description('Adventure of Code 2018 solution')

	day_str := fp.string('day', `d`, '1', 'The day of the problem in the adventure code list')
	problem_str := fp.string('problem', `b`, '1', 'The problem of the day')
	input_str := fp.string('input', `i`, '', 'The input for the problem')
	limit_str := fp.int('limit', `l`, 10000, 'Total distance limit for day 6 part 2')
	workers_str := fp.int('workers', `w`, 5, 'Number of workers for day 7 part 2')
	extra_str := fp.int('extra', `e`, 60, 'Base seconds per step for day 7 part 2')

	fp.finalize() or {
		eprintln(err)
		println(fp.usage())
		exit(1)
	}

	return AdventureOfCode{
		day: day_str
		problem: problem_str
		input: input_str
		limit: limit_str
		workers: workers_str
		extra: extra_str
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
		'6_1' {
			println(daysix.largest_finite_area(conf.input))
		}
		'6_2' {
			println(daysix.total_distance_region(conf.input, conf.limit))
		}
		'7_1' {
			println(dayseven.instruction_order(conf.input))
		}
		'7_2' {
			println(dayseven.construction_time(conf.input, conf.workers, conf.extra))
		}
		'8_1' {
			println(dayeight.tree_metadata_sum(conf.input))
		}
		'8_2' {
			println(dayeight.root_node_value(conf.input))
		}
		'9_1' {
			println(daynine.high_score(conf.input))
		}
		'9_2' {
			println(daynine.high_score_hundred_times(conf.input))
		}
		'10_1' {
			print(dayten.message(conf.input))
		}
		'10_2' {
			println(dayten.seconds_to_message(conf.input))
		}
		'11_1' {
			println(dayeleven.best_square(conf.input))
		}
		'11_2' {
			println(dayeleven.best_square_any_size(conf.input))
		}
		'12_1' {
			println(daytwelve.plant_sum_after_twenty(conf.input))
		}
		'12_2' {
			println(daytwelve.plant_sum_after_fifty_billion(conf.input))
		}
		'13_1' {
			println(daythirteen.first_crash(conf.input))
		}
		'13_2' {
			println(daythirteen.last_cart_standing(conf.input))
		}
		'14_1' {
			println(dayfourteen.ten_scores(conf.input))
		}
		'14_2' {
			println(dayfourteen.recipes_before(conf.input))
		}
		'15_1' {
			println(dayfifteen.combat_outcome(conf.input))
		}
		'15_2' {
			println(dayfifteen.combat_outcome2(conf.input))
		}
		'16_1' {
			println(daysixteen.three_plus_opcode_samples(conf.input))
		}
		'16_2' {
			println(daysixteen.test_program_register_zero(conf.input))
		}
		'20_1' {
			println(daytwenty.furthest_doors(conf.input))
		}
		'20_2' {
			println(daytwenty.rooms_1000_doors_or_more(conf.input))
		}
		'21_1' {
			println(daytwentyone.part1(conf.input))
		}
		'21_2' {
			println(daytwentyone.part2(conf.input))
		}
		'22_1' {
			println(daytwentytwo.total_risk(conf.input))
		}
		'22_2' {
			println(daytwentytwo.fastest_path(conf.input))
		}
		'23_1' {
			println(daytwentythree.in_range_of_strongest(conf.input))
		}
		'23_2' {
			println(daytwentythree.min_origin_distance(conf.input))
		}
		'24_1' {
			println(daytwentyfour.winning_army_units(conf.input))
		}
		'24_2' {
			println(daytwentyfour.immune_win_with_boost(conf.input))
		}
		'25_1' {
			println(daytwentyfive.constellation_count(conf.input))
		}
		'19_1' {
			println(daynineteen.register_zero_part1(conf.input))
		}
		'19_2' {
			println(daynineteen.register_zero_part2(conf.input))
		}
		'18_1' {
			println(dayeighteen.after_ten_minutes(conf.input))
		}
		'18_2' {
			println(dayeighteen.after_billion_minutes(conf.input))
		}
		'17_1' {
			println(dayseventeen.tiles_reached(conf.input))
		}
		'17_2' {
			println(dayseventeen.settled_count(conf.input))
		}
		else {
			println('Error, the day $conf.day and problem $conf.problem are not supported')
			exit(1)
		}
	}
}
