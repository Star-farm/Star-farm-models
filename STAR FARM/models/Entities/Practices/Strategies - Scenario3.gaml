/**
* Name: Strategy Scenario 3
* Author: patricktaillandier
* Tags: 
*/

model STARFARM

import "Strategies.gaml"


global {
	// Strategies IDs tested in Scenario 3 (ceteris paribus: static continuous rice vs dynamic >4 g/L >10d threshold shift to Rice-Shrimp)
    string STRAT_S3_CONTINUOUS_RICE <- "Continuous_Rice_2S";
    string STRAT_S3_ADAPTIVE_RICE   <- "Adaptive_Threshold_Rice_2S";
    string STRAT_RICE_SHRIMP_ROTATION <- "Rice_Shrimp_Rotation";
}

/**
 * Scenario 3 - Baseline: Static 2-season Continuous Rice (Dry season DOY 35 + Wet season DOY 210).
 * Farmers remain in continuous rice regardless of saline intrusion (allow_salinity_shift = false).
 */
species Continuous_Rice_S3 parent: Agricultural_strategy {
    string id <- STRAT_S3_CONTINUOUS_RICE;
    string short_name <- "Baseline: Continuous Rice (Static)";
    rgb color <- rgb(46, 204, 113);
    bool allow_salinity_shift <- false;

    init {
        map<int, bool> s3_rice_calendar <- [35::true, 210::false];

        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = OM5451), s3_rice_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);
            map<int, float> ftr;
            map<int, float> fta;
            map<int, float> pta;
            loop i from: 0 to: length(s3_rice_calendar) - 1 {
                int s_day <- s3_rice_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_2_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_2_seasons[i];
                pta[s_day] <- bau_pesticide_threshold * pesticide_thresholds_2_seasons[i];
            }
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, false);
        }
        do initialize();
    }
}

/**
 * Scenario 3 - Dynamic Threshold Rule (Initial State):
 * Starts 100% identical to Continuous_Rice_S3, but enables the plot-level salinity threshold rule:
 * if canal water salinity exceeds 4 g/L for >10 consecutive days, the plot converts dynamically to Rice_Shrimp_Rotation.
 */
species Adaptive_Threshold_Rice_S3 parent: Agricultural_strategy {
    string id <- STRAT_S3_ADAPTIVE_RICE;
    string short_name <- "Dynamic Rule: Rice (Pre-shift)";
    rgb color <- rgb(46, 204, 113);
    bool allow_salinity_shift <- true;

    init {
        map<int, bool> s3_rice_calendar <- [35::true, 210::false];

        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = OM5451), s3_rice_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);
            map<int, float> ftr;
            map<int, float> fta;
            map<int, float> pta;
            loop i from: 0 to: length(s3_rice_calendar) - 1 {
                int s_day <- s3_rice_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_2_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_2_seasons[i];
                pta[s_day] <- bau_pesticide_threshold * pesticide_thresholds_2_seasons[i];
            }
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, false);
        }
        do initialize();
    }
}

/**
 * Scenario 3 - Target Converted System: Pure Rice-Shrimp (Lua-Tom) Rotation (no perennial bonus).
 * Dry/saline season (DOY 35): Brackish shrimp (Penaeus monodon).
 * Wet season (DOY 210): Rainfed/flushed rice (OM5451) with reduced N (shrimp organic sediment bonus)
 * and complete suspension of synthetic chemical biocides to protect subsequent shrimp cohorts.
 */
species Rice_Shrimp_Rotation_S3 parent: Agricultural_strategy {
    string id <- STRAT_RICE_SHRIMP_ROTATION;
    string short_name <- "Converted: Rice-Shrimp (Lua-Tom)";
    rgb color <- #darkorange;
    float perennial_net_income_bonus <- 0.0;

    init {
        int shrimp_day <- 35; // Dry/saline season stocking (early February)
        int rice_day <- 210;  // Wet season sowing (late July)

        // 1. Wet Season Rice Practices (same cultivar OM5451 and manual seeding/straw/CF baseline)
        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = OM5451), [rice_day::true], false);
        harvesting <- world.create_harvesting_practice(false);

        // 2. Dry Season Aquaculture Practices (Brackish Shrimp)
        Aqua_species shrimp_sp <- Aqua_species first_with (each.name = "PENAEUS_MONODON");
        aqua_stocking <- world.create_aqua_stocking_practice(shrimp_sp, [shrimp_day::true]);
        aqua_harvesting <- world.create_aqua_harvesting_practice();

        ask world {
            do add_CF_practice(myself);
            do add_aqua_irrigating_practice(myself);
            do add_aqua_feeding_practice(myself, 10.0, 20.0, 60.0);

            // Reduced synthetic nitrogen target on wet-season rice thanks to shrimp organic sediment bonus
            do add_input_use_practice(
                cp: myself,
                trigger_thresholds_: [rice_day::(bau_n_trigger_threshold * fert_trigger_thresholds_coeff_2_seasons[1])],
                base_dose_: bau_n_dose_amount,
                targets: [rice_day::(bau_nitrogen_goal * 0.6)],
                mech: false
            );

            // Complete suspension of synthetic chemical biocides in the aquatic rotation parcel
            do add_pesticide_practice(myself, [rice_day::999.0], false, false);
        }
        do initialize();
    }
}
