/**
* Name: Scenario2_exploration
* Author: Patrick Taillandier
* Description: Exploration of Scenario 2 (Crop Protection: Preventive Calendar Spraying vs. Adaptive Threshold Rule)
*/

model Scenario2_exploration

import "../../Global.gaml"



global {
    int start_year <- 2028;
    int end_year <- 2045;
  
  // Normal climate baseline to isolate the effect of agronomic practices (no El Nino shock needed here)
    string BASELINE_WEATHER <- "Baseline_Weather";
    string weather_scenario <- BASELINE_WEATHER;

    string STANDARD_MARKET <- "Standard";
    string market_scenario <- STANDARD_MARKET;

    action init_action() {
        do generate_scenario(BASELINE_WEATHER, start_year, end_year, 0.5, 1.0, 1.2, 0.0, 0, 0, prob_el_nino, prob_la_nina, el_nino_temp_offset, el_nino_rain_modifier);

        create Market {
            market_id <- "Standard";
            corr_water <- 0.8; trend_water <- 0.0;
            corr_fertilizer <- 0.9; trend_fertilizer <- 0.0;
            the_market <- self;
        }

        ask the_market { 
            do generate_data(start_year, end_year);
        }
        output_folder <- "../../../scenario 2/" + province+ "/"+ first(possible_practices.keys) + "-"+weather_scenario;
	
    }
    
}

// ----------------------------------------------------------------------
// EXPERIMENT: Explore Preventive vs Adaptive (3 Seasons) in Dong Thap
// ----------------------------------------------------------------------
experiment explore_scenario2 mode: batch until: end_of_sim repeat: 20 keep_seed: true {
    
    // Compare the two crop protection branches (ceteris paribus)
    parameter "Evaluated Practice" var: possible_practices <- [STRAT_BAU_PREVENTIVE::1.0] among: [
        [STRAT_BAU_PREVENTIVE::1.0], 
        [STRAT_BAU_ADAPTIVE::1.0]
    ];
    
    parameter "Weather Scenario" var: weather_scenario <- BASELINE_WEATHER;
    parameter "Province" var: province <- DONG_THAP;

	parameter mode_batch var:mode_batch init: true explore: false;
	parameter save_yield_income_per_plots var:save_yield_income_per_plots init: true explore: false;
	parameter save_results var:save_results init: true explore: false;
	parameter write_results var:write_results init: false explore: false;
	
	parameter innovation_diffusion_model var:innovation_diffusion_model init: NONE explore: false;
	parameter starting_date var:starting_date init: date([start_year,1,1]) add_days (day_start_of_year -1) explore: false;
	parameter use_weather_generator var:use_weather_generator init: true explore: false;
	parameter use_dynamic_market var:use_dynamic_market init: true explore: false;
	
	init { 
		gama.pref_parallel_threads <- 20;
	}
}