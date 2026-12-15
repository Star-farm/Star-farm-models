/**
* Name: Strategy Scenario 1
* Author: patricktaillandier
* Tags: 
*/

model STARFARM

import "Strategies.gaml"

global {
	// Strategies IDs tested in Scenario 1 (ceteris paribus: only Winter-Spring sowing date changes)
    string STRAT_BASE_OM18 <- "BAU_ElNino_Base";          // OM18, standard Winter-Spring sowing (DOY 320)
    string STRAT_ADAPT_SHIFT15D <- "Adapt_ElNino_Shift15d"; // OM18, Winter-Spring sowing advanced by 15 days (DOY 305)
}
	

/**
 * Scenario 1 - Baseline: Standard Winter-Spring sowing date (DOY 320) with cultivar OM18 and BAU practices
 */
species BAU_ElNino_Standard parent: Agricultural_strategy {
    string id <- STRAT_BASE_OM18;
    string short_name <- "Baseline OM18 (Standard Sowing)";
    rgb color <- #orange;

    init {
        // Standard sowing dates: Winter-Spring (Day 320), Summer-Autumn (Day 115)
        map<int, bool> sowing_calendar <- [320::true, 115::false];

        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = "OM18"), sowing_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);

            map<int, float> ftr;
            map<int, float> fta;
            map<int, float> pta;
            loop i from: 0 to: length(sowing_calendar) - 1 {
                int s_day <- sowing_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_2_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_2_seasons[i];
                pta[s_day] <- bau_pesticide_threshold * pesticide_thresholds_2_seasons[i];
            }
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, false);
            do add_fallow_practice(myself, fallow_day);
        }
        do initialize();
    }
}
 
/**
 * Scenario 1 - Adaptation: Winter-Spring sowing advanced by 15 days (DOY 305).
 * All other parameters (cultivar OM18, CF irrigation, manual seeding, BAU inputs/pesticides, straw & fallow)
 * remain strictly identical to BAU_ElNino_Standard to isolate the calendar shift effect.
 */
species Adaptation_ElNino_Shift parent: Agricultural_strategy {
    string id <- STRAT_ADAPT_SHIFT15D;
    string short_name <- "Adaptation OM18 (-15d Winter-Spring Sowing)";
    rgb color <- #dodgerblue;

    init {
        // Winter-Spring sowing advanced by 15 days (320 - 15 = 305); Summer-Autumn unchanged (Day 115)
        map<int, bool> sowing_calendar <- [305::true, 115::false];

        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = "OM18"), sowing_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);

            map<int, float> ftr;
            map<int, float> fta;
            map<int, float> pta;
            loop i from: 0 to: length(sowing_calendar) - 1 {
                int s_day <- sowing_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_2_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_2_seasons[i];
                pta[s_day] <- bau_pesticide_threshold * pesticide_thresholds_2_seasons[i];
            }
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, false);
            do add_fallow_practice(myself, fallow_day);
        }
        do initialize();
    }
}