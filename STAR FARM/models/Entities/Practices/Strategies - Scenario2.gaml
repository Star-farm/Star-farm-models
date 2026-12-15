/**
* Name: Strategy Scenario 2
* Author: patricktaillandier
* Tags: 
*/

model STARFARM

import "Strategies.gaml"


global {
	// Strategies IDs tested in Scenario 2 (ceteris paribus: only crop protection decision rule changes)
	string STRAT_BAU_PREVENTIVE <- "BAU_Preventive";
    string STRAT_BAU_ADAPTIVE <- "BAU_Adaptive";
}
 
 
/**
 * Scenario 2 - Branch A (Preventive / Calendar): 
 * 3 intensive rice cycles under standard BAU management (OM18, CF irrigation, manual seeding, BAU N)
 * with prophylactic calendar-based chemical spraying.
 */
species BAU_Intensive_Preventive parent: Agricultural_strategy {
    string id <- STRAT_BAU_PREVENTIVE;
    string short_name <- "Branch A: Preventive Spray (Calendar)";
    rgb color <- rgb("#e74c3c");

    init {
        // 3 Intensive rice cycles aligned with calibrated Dong Thap 3-season calendar (DOY 320, 95, 215)
        map<int, bool> sowing_calendar <- [int(season_spring_3s)::true, int(season_autumn_3s)::false, int(season_winter_3s)::false];
        
        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = "OM18"), sowing_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);

            map<int, float> ftr; 
            map<int, float> fta; 
            map<int, float> pta;
            
            loop i from: 0 to: length(sowing_calendar) - 1 {
                int s_day <- sowing_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_3_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_3_seasons[i];
                
                // Preventive / Prophylactic strategy: 
                // Negative threshold guarantees fixed calendar spraying every cooldown period, ignoring pest density
                pta[s_day] <- -1.0;
            }
            
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, false);
        }
        do initialize();
    }
}

/**
 * Scenario 2 - Branch B (Adaptive / Threshold): 
 * Strictly identical BAU management (OM18, CF irrigation, manual seeding, BAU N, no straw collection, manual spray),
 * changing ONLY the crop protection rule to threshold-based spraying (IPM scouting & economic damage threshold).
 */
species BAU_Intensive_Adaptive parent: Agricultural_strategy {
    string id <- STRAT_BAU_ADAPTIVE;
    string short_name <- "Branch B: Adaptive Spray (Threshold)";
    rgb color <- rgb(46, 204, 113);

    init {
        // Identical calibrated 3-season rice calendar (DOY 320, 95, 215)
        map<int, bool> sowing_calendar <- [int(season_spring_3s)::true, int(season_autumn_3s)::false, int(season_winter_3s)::false];
        // Agronomic IPM Economic Damage Thresholds across the 3 seasons (12% to 20% pest load, avoiding severe S3 yield loss)
        list<float> ipm_seasonal_thresholds <- [0.12, 0.16, 0.20];
        
        sowing <- world.create_sowing_practice(Cultivar first_with (each.name = "OM18"), sowing_calendar, false);
        harvesting <- world.create_harvesting_practice(false);

        ask world {
            do add_CF_practice(myself);

            map<int, float> ftr; 
            map<int, float> fta; 
            map<int, float> pta;
            
            loop i from: 0 to: length(sowing_calendar) - 1 {
                int s_day <- sowing_calendar.keys[i];
                ftr[s_day] <- bau_n_trigger_threshold * fert_trigger_thresholds_coeff_3_seasons[i];
                fta[s_day] <- bau_nitrogen_goal * fert_targets_coeff_3_seasons[i];
                
                // Adaptive / Threshold-based strategy:
                // Spraying triggered exclusively when pest load crosses the seasonal economic damage threshold
                pta[s_day] <- ipm_seasonal_thresholds[i];
            }
            
            do add_input_use_practice(cp: myself, trigger_thresholds_: ftr, base_dose_: bau_n_dose_amount, targets: fta, mech: false);
            do add_pesticide_practice(myself, pta, false, true);
        }
        do initialize();
    }
}