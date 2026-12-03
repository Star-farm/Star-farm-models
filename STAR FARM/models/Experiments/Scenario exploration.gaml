/**
* Name: Scenarioexploration
* Author: Patrick Taillandier
* Tags: 
*/


model Scenarioexploration

import "../Global.gaml" 


global  {
	int start_year <- 2026;
    int end_year <- 2050;
     string province <- DONG_THAP_OLD;
   
    string OPTIMISTIC <- "Optimistic" ; 
    string BASELINE <- "Baseline" ;
    string PESSIMISTIC <- "Pessimistic";
     
    string STANDARD <- "Standard";
    string RESOURCE_CRISIS <- "Crisis"; 
     
      
	string weather_scenario <- OPTIMISTIC among: [OPTIMISTIC, PESSIMISTIC]   ;
	string market_scenario <- STANDARD among: [STANDARD, RESOURCE_CRISIS]   ;
	
	action init_action() {
		switch weather_scenario {
			match OPTIMISTIC {
				// el_nino_salinity_modifier <- 1.5; // Minor salinity increase
				do generate_scenario(OPTIMISTIC,start_year, end_year, 0.5, 1.0, 1.2, 0.0,0,0,prob_el_nino,prob_la_nina,el_nino_temp_offset,el_nino_rain_modifier);
			}
			
			match PESSIMISTIC{
		
              	do generate_scenario(PESSIMISTIC,start_year, end_year, 2.5, 4.5, 1.6, 0.06,30,20,0.35,0.15,0.5,2.0);
			}
		} 
		
		switch market_scenario {
			match STANDARD {
				create Market { 
					market_id <- "Standard";
            		// Setup: We leave specific trends at 0.0 (neutral)
            		// We set high correlation (0.8) with the global economy
            		corr_water <- 0.8; trend_water <- 0.0;
            		corr_fertilizer <- 0.9; trend_fertilizer <- 0.0; // Follows oil/gas prices
            		the_market <- self;
        		}
			}
			match RESOURCE_CRISIS {
				create Market {
					
           			market_id <- "Resource-Crisis";
           			
		            // WATER: Becomes expensive (+5% per year ON TOP of inflation) and uncorrelated (0.2)
		            corr_water <- 0.2; 
		            trend_water <- 0.05; 
		            volatility_water <- 0.15; // Very unstable (random droughts)
		
		            // FERTILIZERS: Carbon taxes or shortages (+4% per year)
		            corr_fertilizer <- 0.5;
		            trend_fertilizer <- 0.04;
		
		            
		            
		            the_market <- self;
        		}
			}
		}
		ask the_market { 
			do generate_data(start_year,end_year);
		}	
	}
	
		
}  


experiment basic_exploration mode: batch until: end_of_sim {
	parameter "weather scenario" var: weather_scenario  ;
	
	parameter "market scenario" var: market_scenario   ;
	
	parameter mode_batch var:mode_batch init: true explore: false;
	parameter save_results var:save_results init: true explore: false;
	parameter save_yield_income_per_plots var:save_yield_income_per_plots init: true explore: false;
	parameter write_results var:write_results init: false explore: false;
	
	parameter innovation_diffusion_model var:innovation_diffusion_model init: NONE explore: false;
	parameter starting_date var:starting_date init: date([start_year,1,1]) add_days (day_start_of_year -1) explore: false;
	parameter use_weather_generator var:use_weather_generator init: true explore: false;
	parameter use_dynamic_market var:use_dynamic_market init: true explore: false;
	
	init { 
		gama.pref_parallel_threads <- 20;
	}
	
}

experiment test_strategy parent: basic_exploration mode: batch until: end_of_sim repeat: 20 keep_seed: true {
	method exploration 
	with: ([["possible_practices"::[simulation.OMRH::1.0], "weather_scenario"::simulation.PESSIMISTIC,	"market_scenario"::simulation.STANDARD]]);
	
	
	parameter possible_practices var: possible_practices <- [BAU_3S_AWD::1.0] among:[[BAU_3S_AWD::1.0]];
	
} 

experiment explore_strategies  parent: basic_exploration mode: batch until: end_of_sim repeat: 20 keep_seed: true {
	//method exploration;
	parameter possible_practices var: possible_practices <- [BAU_3S::1.0] among:[[BAU_3S:: 1.0],[OMRH::1.0],[BAU_3S_AWD::1.0],[BAU_2S::1.0]];
	
	
}