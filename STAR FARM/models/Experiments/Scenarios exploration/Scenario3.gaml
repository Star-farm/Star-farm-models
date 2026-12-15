/**
* Name: Scenario3_exploration
* Author: Patrick Taillandier
* Description: Exploration of Scenario 3 (Dynamic Salinity Threshold >4 g/L for >10 days: Continuous Rice vs Rice-Shrimp Rotation & Spatial Area Shift)
*/

model Scenario3_exploration

import "../../Global.gaml"

global {
    int start_year <- 2028;
    int end_year <- 2045;
    
    // Target provinces for Scenario 3
    string province <- AN_GIANG among: [AN_GIANG, VINH_LONG];

    // Weather Scenarios: Normal baseline vs Saline Intrusion Shock
    string BASELINE_WEATHER <- "Baseline_Weather";
    string SALINE_INTRUSION_SHOCK <- "Saline_Intrusion_Shock";
    string weather_scenario <- SALINE_INTRUSION_SHOCK among: [BASELINE_WEATHER, SALINE_INTRUSION_SHOCK];

    // Market Scenario
    string STANDARD <- "Standard";
    string market_scenario <- STANDARD;

    float shifted_area_pct() {
        float tot <- Plot sum_of each.surface_in_ha;
        return (tot > 0.0) ? (((Plot where each.has_shifted_to_shrimp) sum_of each.surface_in_ha) / tot * 100.0) : 0.0;    
    }

    action init_action() {
        switch weather_scenario {
            match BASELINE_WEATHER {
                // Standard climate baseline
                do generate_scenario(BASELINE_WEATHER, start_year, end_year, 0.5, 1.0, 1.2, 0.0, 0, 0, prob_el_nino, prob_la_nina, el_nino_temp_offset, el_nino_rain_modifier);
            }
            match SALINE_INTRUSION_SHOCK {
                // Intensified dry-season saline intrusion & El Niño drought deficit (0.55) to test the >4 g/L for >10 days dynamic conversion rule
                do generate_scenario(SALINE_INTRUSION_SHOCK, start_year, end_year, 2.0, 5.5, 1.5, 0.05, 30, 25, 0.35, 0.15, 1.2, 0.55);
            }
        }

        switch market_scenario {
            match STANDARD {
                create Market {
                    market_id <- "Standard";
                    corr_water <- 0.8; 
                    trend_water <- 0.0;
                    corr_fertilizer <- 0.9; 
                    trend_fertilizer <- 0.0;
                    the_market <- self;
                }
            }
        }

        ask the_market {
            do generate_data(start_year, end_year);
        }
        
        output_folder <- "../../../scenario 3/" + province + "/" + first(possible_practices.keys) + "-" + weather_scenario;
    }
}

// ----------------------------------------------------------------------
// 1. BATCH EXPERIMENT: Static Continuous Rice vs Dynamic Salinity Threshold Rule
// ----------------------------------------------------------------------
experiment explore_scenario3 mode: batch until: end_of_sim repeat: 20 keep_seed: true {
    parameter "Practice Strategy" var: possible_practices <- [STRAT_S3_CONTINUOUS_RICE::1.0] among: [
        [STRAT_S3_CONTINUOUS_RICE::1.0], 
        [STRAT_S3_ADAPTIVE_RICE::1.0]
    ];
    parameter "Weather Scenario" var: weather_scenario;
    parameter "Province" var: province;

	parameter mode_batch var:mode_batch init: true explore: false;
	parameter save_yield_income_per_plots var:save_yield_income_per_plots init: true explore: false;
	parameter save_results var:save_results init: true explore: false;
	parameter write_results var:write_results init: false explore: false;
	
	parameter innovation_diffusion_model var:innovation_diffusion_model init: NONE explore: false;
	parameter starting_date var:starting_date init: date([start_year,1,1]) explore: false;
	parameter use_weather_generator var:use_weather_generator init: true explore: false;
	parameter use_dynamic_market var:use_dynamic_market init: true explore: false;
	
	init { 
		gama.pref_parallel_threads <- 20;
	}
}

// ----------------------------------------------------------------------
// 2. SPATIAL GUI EXPERIMENT (GAMA 2026 syntax): Live Map of Land-Use Shift
// ----------------------------------------------------------------------
experiment spatial_shift_scenario3 mode: gui {
    parameter "Province" var: province <- AN_GIANG among: [AN_GIANG, VINH_LONG];
    parameter "Weather Scenario" var: weather_scenario <- SALINE_INTRUSION_SHOCK among: [BASELINE_WEATHER, SALINE_INTRUSION_SHOCK];
    parameter "Initial Strategy" var: possible_practices init: [STRAT_S3_ADAPTIVE_RICE::1.0];
    parameter "Starting Date" var: starting_date init: date([start_year, 1, 1]);
    parameter "Use Weather Generator" var: use_weather_generator init: true;
    parameter "Use Dynamic Market" var: use_dynamic_market init: true;

    output {
        display "Spatial Land-Use Conversion" renderer: 2d axes: false toolbar: false {
            graphics "Salinity Background" {
                ask unit_cell {
                    float raw_sal <- salinity_level / max(0.1, (1.0 - current_protection_coefficient));
                    float eff_sal <- raw_sal * (1.0 - 0.5 * local_protection_coefficient);
                    float intensity <- min(1.0, eff_sal / 8.0);
                    draw shape color: rgb(255, int(255 * (1.0 - 0.55 * intensity)), int(255 * (1.0 - 0.75 * intensity)));
                }
            }
            graphics "Plots Conversion Status" {
                ask Plot {
                    rgb fill_col <- has_shifted_to_shrimp ? rgb(230, 126, 34) : (pending_shift_to_shrimp ? rgb(241, 196, 15) : rgb(46, 204, 113));
                    draw shape color: fill_col border: rgb(44, 62, 80);
                }
            }
            overlay position: {15#px, 15#px} size: {330#px, 185#px} background: #white transparency: 0.15 border: #gray rounded: true {
                font hFont <- font("SansSerif", 15, #bold);
                font bFont <- font("SansSerif", 13, #bold);
                string d_str <- "" + current_date.year + "-" + (current_date.month < 10 ? "0" : "") + current_date.month + "-" + (current_date.day < 10 ? "0" : "") + current_date.day;
                int nb_shifted <- Plot count each.has_shifted_to_shrimp;

                draw "SCENARIO 3 - " + province + " (" + d_str + ")" at: {15#px, 25#px} color: #black font: hFont;
                draw "Base Estuary Salinity: " + (the_weather.salinity with_precision 2) + " g/L" at: {15#px, 52#px} color: rgb(41, 128, 185) font: bFont;
                draw "Shifted Area: " + (shifted_area_pct() with_precision 1) + " % (" + nb_shifted + "/" + length(Plot) + " plots)" at: {15#px, 78#px} color: rgb(211, 84, 0) font: bFont;

                draw square(14#px) at: {22#px, 110#px} color: rgb(46, 204, 113) border: #black;
                draw "Continuous Rice (Unshifted)" at: {40#px, 115#px} color: #black font: bFont;

                draw square(14#px) at: {22#px, 138#px} color: rgb(241, 196, 15) border: #black;
                draw "Threshold Crossed (>4 g/L >10d)" at: {40#px, 143#px} color: #black font: bFont;

                draw square(14#px) at: {22#px, 166#px} color: rgb(230, 126, 34) border: #black;
                draw "Converted to Rice-Shrimp (Lua-Tom)" at: {40#px, 171#px} color: #black font: bFont;
            }
        }

        display "Area Shift Dynamics" renderer: 2d toolbar: false {
            chart "Cumulative Area Shifted to Rice-Shrimp (%)" kind: series {
                data "Rice-Shrimp Area (%)" value: shifted_area_pct() color: rgb(230, 126, 34) marker: false;
            }
        }
    }
}
