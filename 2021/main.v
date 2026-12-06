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
import daytwentyone
import daytwentytwo
import daytwentythree
import daytwentyfour
import daytwentyfive

struct AdventureOfCode {
mut:
	day     string
	problem string
	input   string
}

fn configure_cmd_args() AdventureOfCode {
	mut fp := flag.new_flag_parser(os.args)
	fp.application('Adventure of code 2021')
	fp.version('v0.0.1')
	fp.description('Adventure of Code 2021 solution')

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
			println(dayone.sonar_sweep(conf.input))
		}
		'1_2' {
			println(dayone.sonar_sweep_sliding_windows(conf.input))
		}
		'2_1' {
			println(daytwo.calculate_final_deep(conf.input))
		}
		'2_2' {
			println(daytwo.calculate_final_deep_evol(conf.input))
		}
		'3_1' {
			println(daythree.find_diagnostic_report(conf.input))
		}
		'3_2' {
			println(daythree.calculate_life_support(conf.input))
		}
		'4_1' {
			println(dayfour.bingo_first_score(conf.input))
		}
		'4_2' {
			println(dayfour.bingo_last_score(conf.input))
		}
		'5_1' {
			println(dayfive.hydrothermal_overlap_straight(conf.input))
		}
		'5_2' {
			println(dayfive.hydrothermal_overlap_all(conf.input))
		}
		'6_1' {
			println(daysix.lanternfish_80(conf.input))
		}
		'6_2' {
			println(daysix.lanternfish_256(conf.input))
		}
		'7_1' {
			println(dayseven.align_cheapest(conf.input))
		}
		'7_2' {
			println(dayseven.align_cheapest_crab(conf.input))
		}
		'8_1' {
			println(dayeight.count_easy(conf.input))
		}
		'8_2' {
			println(dayeight.sum_outputs(conf.input))
		}
		'9_1' {
			println(daynine.risk_level_sum(conf.input))
		}
		'9_2' {
			println(daynine.largest_basins_product(conf.input))
		}
		'10_1' {
			println(dayten.syntax_error_score(conf.input))
		}
		'10_2' {
			println(dayten.middle_autocomplete_score(conf.input))
		}
		'11_1' {
			println(dayeleven.flashes_after_100(conf.input))
		}
		'11_2' {
			println(dayeleven.first_sync_step(conf.input))
		}
		'12_1' {
			println(daytwelve.count_paths_once(conf.input))
		}
		'12_2' {
			println(daytwelve.count_paths_twice(conf.input))
		}
		'13_1' {
			println(daythirteen.count_after_first_fold(conf.input))
		}
		'13_2' {
			println(daythirteen.folded_code(conf.input))
		}
		'14_1' {
			println(dayfourteen.polymer_difference_10(conf.input))
		}
		'14_2' {
			println(dayfourteen.polymer_difference_40(conf.input))
		}
		'15_1' {
			println(dayfifteen.lowest_risk(conf.input))
		}
		'15_2' {
			println(dayfifteen.lowest_risk_tiled(conf.input))
		}
		'16_1' {
			println(daysixteen.packet_version_sum(conf.input))
		}
		'16_2' {
			println(daysixteen.packet_expression_value(conf.input))
		}
		'17_1' {
			println(dayseventeen.max_height(conf.input))
		}
		'17_2' {
			println(dayseventeen.velocity_count(conf.input))
		}
		'18_1' {
			println(dayeighteen.sum_magnitude(conf.input))
		}
		'18_2' {
			println(dayeighteen.max_magnitude(conf.input))
		}
		'19_1' {
			println(daynineteen.beacon_count(conf.input))
		}
		'19_2' {
			println(daynineteen.max_manhattan(conf.input))
		}
		'20_1' {
			println(daytwenty.lit_twice(conf.input))
		}
		'20_2' {
			println(daytwenty.lit_fifty(conf.input))
		}
		'21_1' {
			println(daytwentyone.practice_game(conf.input))
		}
		'21_2' {
			println(daytwentyone.dirac_dice(conf.input))
		}
		'22_1' {
			println(daytwentytwo.cubes_on_init(conf.input))
		}
		'22_2' {
			println(daytwentytwo.cubes_on_all(conf.input))
		}
		'23_1' {
			println(daytwentythree.min_energy(conf.input))
		}
		'23_2' {
			println(daytwentythree.min_energy(conf.input))
		}
		'24_1' {
			println(daytwentyfour.largest_model(conf.input))
		}
		'24_2' {
			println(daytwentyfour.smallest_model(conf.input))
		}
		'25_1' {
			println(daytwentyfive.stop_step(conf.input))
		}
		else {
			println('Error, the day $conf.day and problem $conf.problem are not supported')
			exit(1)
		}
	}
}
