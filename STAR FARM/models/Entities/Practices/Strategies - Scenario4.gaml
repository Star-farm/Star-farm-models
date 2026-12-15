/**
* Name: Strategy Scenario 4
* Author: patricktaillandier
* Tags: 
*/

model STARFARM

import "Strategies.gaml"

global {
	// Strategies IDs tested in Scenario 4 (ceteris paribus: only commercialization / contracting changes)
    string STRAT_SPOT_MIDDLEMEN <- "Spot_Market_Middlemen";
    string STRAT_COOP_CONTRACT <- "Formal_Cooperative_Contract";
}

/**
 * Scenario 4 - Branch A (Spot Market / Middlemen):
 * Standard 2-season rice (OM18, BAU practices) sold at harvest to informal local collectors (thuong lai),
 * exposed to harvest-time middlemen discounts/volatility and market price crashes.
 */
species Spot_Market_Middlemen parent: Agricultural_strategy {
    string id <- STRAT_SPOT_MIDDLEMEN;
    string short_name <- "Branch A: Spot Market (Middlemen)";
    rgb color <- rgb(211, 84, 0);

    bool has_cooperative_contract <- false;
    float quality_price_premium <- 0.0;
    float guaranteed_floor_multiplier <- 0.0;
    float perennial_net_income_bonus <- 0.0;

    init {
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

/**
 * Scenario 4 - Branch B (Formal Value Chain / Cooperative Off-take Contract):
 * Strictly identical agronomic practices and cultivar (OM18, CF irrigation, manual seeding, BAU inputs, no fruit bonus),
 * isolating purely the cooperative contract effect: elimination of middlemen harvest discounts/volatility
 * and a guaranteed floor price (at least 100% of baseline reference price during market downturns).
 */
species Formal_Cooperative_Contract parent: Agricultural_strategy {
    string id <- STRAT_COOP_CONTRACT;
    string short_name <- "Branch B: Cooperative Off-take Contract";
    rgb color <- rgb(39, 174, 96);

    bool has_cooperative_contract <- true;
    float quality_price_premium <- 0.0;        // Pure contracting focus (no certification quality premium confound)
    float guaranteed_floor_multiplier <- 1.00; // Cooperative guarantees at least the baseline reference price (buffers crashes < 1.0)
    float perennial_net_income_bonus <- 0.0;

    init {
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