/**
* Name: Parameters
* Based on the internal empty template. 
* Author: patrick taillandier
* Tags: 
*/


model STARFARM

import "Visual_Parameters.gaml"

global {
	string province <- DONG_THAP;
	
	float step <- 1 #day;
	
	bool write_results <- true;
	
	bool save_results <- false;
	
	bool save_yield_income_per_plots <- false;
	
	bool write_calibration_result <- false;     
	
	bool save_calibration_results <- false;
   
	int day_start_of_year <- 300;
	
	bool simple_spatial_data <- false;
	
   	bool custom_practices <- false;
  
  	bool add_market_retroaction <- false;
  	
	date starting_date <- date([2015,1,1]) add_days (day_start_of_year -1);
	
	date ending_date <-  nil;
   	
	image_file farmer_image <- image_file("../includes/Images/farmer.png");
	
	
	shape_file plots_shapefile <- shape_file("../includes/" + province+ "/plot_shapefile"+(simple_spatial_data ? "_simple":"")+ ".shp");
	
	grid_file vuln_map_file <- grid_file("../includes/" + province+ "/salinity_vulnerability_map"+(simple_spatial_data ? "_simple":"")+ ".tif");
	
	bool use_weather_generator <- false;
	string weather_id <- "Optimistic";
	string weather_file <- "../includes/General data/Weather Data - 01.01.2015 - 31.12.2025.csv";
	float default_salinity <- 0.0;
	bool use_dynamic_market <- false;
	string market_id <- "neutral";
 	string specific_parameter_file <-"../../includes/" + province+ "/specific_parameters.csv";
	

	
	string innovation_diffusion_model <- NONE; //NONE, NEIGHBORS
	
	float neighbor_distance <- 10.0;
	
	 	
    map<string, float> possible_practices <- [BAU_3S::0.5, OMRH::0.5, RICE_SHRIMP::0.0];
// map<string, float> possible_practices <- [BAU_3S::0.0, OMRH::0.0, RICE_SHRIMP::1.0];
   
   
	map<string,string> plots_to_keep <- [];
		
	string rice_grow_model <- LUA_MD;
	string aqua_species_grow_model <- AQUA_MD;
	
	
	csv_file cultivars_csv_file <- csv_file("../includes/General data/cultivars.csv", true);
	csv_file aquaspecies_csv_file <- csv_file("../includes/General data/aquaspecies.csv", true);
	
	string output_folder <- "../../results";
	
	string id_xp ;
     
    bool use_real_data <- true; // use real data for local salinity
   	float local_salinity_coefficient <- 0.1; //coefficient to apply to the local salinity
   	
    // =========================================================
    // 2. ECONOMIC PARAMETERS (Prices and Costs)
    // =========================================================
    float straw_market_price <- 0.035;//0.01;      // Selling price of rice straw ($/kg)
    float pumping_cost_per_mm <- 0.35;//0.3;      // Cost of electricity/fuel for pumping ($/mm/ha)
    float fertilizer_unit_price <- 1.55;//0.8;    // Cost of chemical nitrogen fertilizer ($/kg)
    float pesticide_unit_cost <- 16.0;//8.0;    // Cost of one pesticide application ($/spray/ha)

    // =========================================================
    // 3. ENVIRONMENTAL & CLIMATE PARAMETERS
    // =========================================================
     
    
    // Pollution and Salinity Dynamics
    float pollution_decay_rate <- 0.9;      // Daily pollution retention (10% natural degradation/day)
    float pollution_diffusion_prop <- 0.1;  // Amount of pollution shared with neighboring cells
    float salinity_diffusion_prop <- 0.1;   // Amount of salt shared with neighboring cells
  //  float max_geographic_salinity <- 5.0;   // Maximum salinity at the end of the delta gradient (g/L)
    float water_extraction_salt_impact <- 0.00002; // Impact of water pumping on salt intrusion
	float max_pumping_salinity <- 4.0; // Salinity threshold (g/L) above which the farmer refuses to pump water to avoid burning the rice crop
    float drought_water_scarcity_threshold <- 5.0; // If cumulative rainfall over 7 days is < 5 mm, water becomes scarce in the canals
  	
  	float protection_coefficient <- 0.7;
  	
  // --- Water Availability & Rain Memory Logic ---
    float max_water_capacity <- 79.0; //in mm
	float dilution_factor_coefficient <- 0.2; 
  	float lateral_leakage_coefficient <- 0.01;
  	float water_excess_coefficient <- 0.6;
  	float rainfall_memory_decay <- 0.9;    // Factor (0.0-1.0) determining how fast past rainfall is forgotten. 0.85 means 85% of yesterday's rain "memory" is kept.
    float min_rain_for_access <- 1.0;       // Threshold (mm) of accumulated rain memory required to consider canal water easily accessible/abundant.
  // Hydraulic network capacity (tertiary canals) per hectare.
    // 15.0 mm corresponds to a flow rate of ~1.7 l/s/ha, the standard in Dong Thap.
    float infrastructure_capacity_per_plot <- 15.0; 
   
   // =========================================================
    // 4. BIOLOGICAL & CROP MANAGEMENT PARAMETERS
    // =========================================================
    float rue_efficiency_factor <-0.9;// 0.56; // Correction factor to adjust theoretical RUE to field conditions (0.0 to 1.0)
    float daily_water_loss_mm <- 9.5;     // Sum of evapotranspiration and deep percolation (mm/day)
  	float straw_burn_emission_factor <- 0.0;// 1460.0; // kg CO2-eq emitted per ton of burned straw
   	
  
    float daily_ch4_base <- 2.9;   // Base daily emission for a normal flooded field (kg CH4/ha/day). Simulates root exudates and native soil carbon respiration      
    float ch4_straw_multiplier <-  1.6;// Extra daily CH4 emitted per kg of fresh straw decomposing
    float leftover_straw_decrease_coefficient <- 0.89;
   	float minimum_water_level_for_ch4 <- 10.0;
    float biomass_to_leftover_coeff <- 0.5;
   	// Seeding
   	float seed_density_kg_ha_mechanical <- 80.0; // Seeding density (kg) under mechanical seeding practices  
   	float seed_density_kg_ha_broadcast <- 150.0; // Seeding density (kg) under broadcast seeding practices    
   
    // Irrigation Thresholds
    float water_target_flooded <- 50.0;   // Targeted water depth for irrigation (mm)
    float awd_pumping_threshold <- -150.0; // Soil water depth that triggers pumping in AWD mode (mm)
    
    // Stress Monitoring Thresholds
    float drought_stress_threshold <- -200.0; // Water level below which plant growth stops (mm)
    float flood_stress_threshold <- 125.0;    // Water level triggering submergence stress (mm)
	   
    // Percentage of biomass that rots every day once flood tolerance is exceeded
    float flood_biomass_decay_rate <- 0.01; // 0.10 = 10% loss per extra day
   	float stress_days_flood_continuous_coeff <- 0.5; //coefficient to compute the minimum number of consicutive flood day for biomass decrease
    
    float n_boost_max_factor <- 0.2; //Defines the maximum growth boost achievable through nitrogen saturation. A value of 0.2 means a variety can grow 20% faster than its potential RUE if stock is high.
   
    float n_saturation_threshold <- 1.2 ; //The safety margin of nitrogen required to trigger the boost effect. 1.2 means the stock must be 20% higher than the daily requirement to be considered "optimal".
    
    float fAPAR_phase1 <- 0.2;
    float fAPAR_phase2 <- 0.7;
    float fAPAR_phase3 <- 0.9;
    float fAPAR_phase4 <- 0.85;
    
    // Minimum Biomass Threshold
    // The minimum amount of biomass (g/m²) required for the plant to stay alive.
    // If rotting reduces biomass below this level, the plant collapses completely.
    float min_biomass_survival_threshold <- 50.0;
    // Nitrogen (N) Management
    float n_application_dose <- 40.0;     // Quantity of nitrogen per application (kg/ha)
    float n_late_stage_limit <- 0.8;      // Maximum growth stage for N input (80% of cycle)
    float daily_n_consumption <- 0.85;     // Daily nitrogen uptake by the plant (kg/ha/day)
    
    // Pest and Disease Logic
    float min_k_pest <- 0.5;
    float pest_humidity_limit <- 80.0;    // Humidity threshold for pest infection (%)
    float pest_temp_limit <- 27.0;        // Minimum temperature for pest infection (°C)
    float pest_infection_prob <- 0.6;     // Probability of outbreak if weather conditions are met
    float pest_daily_increment <- 0.04;   // Daily increase in pest load during infection
    float pest_daily_decrease_coeff <- 0.9; 
    int pest_spray_cooldown_days <- 15;    // Minimum required delay between spray treatments (days)
    float pest_pollution_feedback <- 0.05;// Pollution impact on pest resurgence (killing natural predators)
    float pesticide_pollution_add <- 0.2; // Pollution units added to the cell per spray event (ratio plot area / cell area)
    float pest_reduction_fallow <- 0.9; //reduction factor of the pest for Fallow activity;
    // Yield Calibration
    float biomass_to_ton_conv <- 0.01;    // Unit conversion: g/m² to t/ha
    float harvest_moisture_adjust <- 0.86; // Adjustment for 14% commercial moisture content

	float drought_growth_reduction_factor <- 0.5; // Growth multiplier during drought stress (0.5 = 50% reduction)
    float salinity_sensitivity_slope <- 0.3;      // Yield reduction rate per unit of salinity above tolerance (e.g., 0.2 = 20% loss per g/L)
    
    // --- SALINITY-INDUCED STERILITY PARAMETERS ---
    // Cumulative salt stress threshold above which sterile grains start to form
    float salinity_sterility_threshold <- 2.7; 
    
    // Sterility/yield penalty rate per unit of cumulative salt stress exceeding the threshold (0.02 = 2% loss)
    float sterility_penalty_rate <- 0.095; 
    
    // Absolute cap of allowed yield loss due to late salinity sterility and heat (0.25 = 25% maximum loss)
    float max_sterility_penalty <- 0.7; 
    
    // Heat sterility penalty coefficient: fractional loss of Harvest Index (HI) per °C-day above heat_tolerance
    float heat_sterility_penalty_rate <- 0.03 ;
    
    // Abiotic thresholds during ripening phase
	float wet_harvest_water_threshold <- 30.0;     // Field water depth (mm) indicating muddy/flooded conditions at harvest
	float wet_harvest_rain_threshold <- 40.0;      // Cumulative rainfall (mm) during ripening signaling muddy soil conditions
	float high_humidity_harvest_threshold <- 82.0; // Average relative humidity (%) during ripening signaling high fungal risk
	float high_humidity_rain_threshold <- 20.0;    // Cumulative rainfall (mm) during ripening signaling high humidity risk



	
	// Economic penalty and surcharge multipliers
	float grain_quality_discount_factor <- 1.0;   // Price discount multiplier (1% reduction) under high ripening humidity
	float fungicide_surcharge_factor <- 1.0;      // Curative treatment cost multiplier (10% surcharge) under high ripening humidity
	float muddy_harvest_logistics_factor <- 1.0;  // Mechanization harvest surcharge multiplier (+40% surcharge) in flooded/muddy fields
	    
    float degradation_rate <- 0.001; // Loss of 0.5% potential per cultivation season
    float regeneration_rate <- 0.02; // Gain of 2% per fallow/flood season
    float min_soil_health <- 0.6;   // Soil never drops below 60% of its potential
    float max_soil_health <- 1.0;   // 
   
  // Number of days required for the soil to fully decompose the straw safely
    float safe_rest_period <- 30.0; 
    // Defines how much penalty 1 unit of straw generates
    float toxicity_per_straw_unit <- 0.001; 
    
     // --- Parameters to control the diffuse light effect ---
    float solar_rad_threshold <- 15.0; // Solar radiation threshold (MJ/m²) below which the sky is considered cloudy
    float max_diffuse_bonus <- 0.3;  // Maximum RUE increase under 100% overcast conditions
        // ------------------------------------------------------
 	  
 	float max_light_limit <- 18.5; // The absolute unbreakable ceiling (Asymptote)
    float steepness_factor <- 12.0; // Controls how fast it climbs. Lower value = steeper initial climb.
               
    // =========================================================
    // 5. STRATEGY-SPECIFIC CONSTANTS
    // =========================================================
    // Business As Usual (BAU - Conventional)
    float bau_seed_density <- 150.0;      // Traditional broadcast seeding rate (kg/ha)
    float bau_pesticide_threshold <- 0.20; // Aggressive/Preventive treatment threshold
    float bau_nitrogen_goal <- 110.0;     // High input nitrogen target (kg/ha)
    float pumping_capacity_bau <- 10.0; // mm/jour (Vieilles pompes)
   	float bau_n_trigger_threshold <- 20.0;  // The nitrogen stock level (kg/ha) that triggers fertilization for BAU farmers. High value (15.0) means they fertilize early to avoid any risk of deficiency (insurance behavior). 
	float bau_n_dose_amount <- 50.0 ;// The amount of nitrogen (kg/ha) applied per dose by BAU farmers. High value (50.0) implies bulk application, often leading to leaching/waste. 
	
   
    // Sustainable (1M_HA - Modern)
    float sust_seed_density <- 80.0;      // Precision mechanical seeding rate (kg/ha)
    float sust_pesticide_threshold <- 0.30;// Integrated Pest Management (IPM) threshold
    float sust_nitrogen_goal <- 80.0;      // Precise/Optimized nitrogen target (kg/ha)
    float pumping_capacity_sust <- 20.0; // mm/jour (Station de pompage moderne 1M_HA)
  	float sust_n_trigger_threshold <- 5.0 ;	// The nitrogen stock level (kg/ha) that triggers fertilization for OMRH farmers. Low value (5.0) implies precision timing (Just-in-Time), waiting until the plant truly needs it. */
	float sust_n_dose_amount <- 30.0;// The amount of nitrogen (kg/ha) applied per dose by OMRH farmers. Lower value (30.0) implies split application and higher efficiency. */
	
   
    // Capacité de pompage active (Pompes diesel vs électriques)
   // =========================================================
    // 6. SOCIO-ECONOMIC PARAMETERS (Labor & Mechanization)
    // =========================================================
    float labor_cost_per_hour <-1.35;//2.0; // Labor cost ($/h) - Rural Vietnam average
   	float harvest_loss_rate <- 0.09;    // 15% loss to rats, lodging, and transport drop
   
    // =========================================================
    // SERVICE COSTS (Technology vs Manual)
    // =========================================================
    
    // Fixed startup cost (Laser Leveling, Smart Sensors) - This is a heavy investment
    float mech_cost_sust_fixed <- 150.0; // $/ha (Increased to be realistic)
    float mech_cost_bau_fixed <- 30.0;  // $/ha (Just basic tillage)

    // Variable cost: DRONE SPRAY SERVICE
    // This is expensive: ~15$ per hectare per flight
    float cost_service_drone_spray <- 15.0; 
    
    // Variable cost: MECHANICAL SOWING (Drum Seeder / Machine) 
    float cost_service_machine_sowing <- 40.0; // $/ha
   
   // =========================================================
    // LABOR PARAMETERS FOR EVENTS (Hours per event per ha)
    // =========================================================
    
    // Land preparation: repairing bunds (diguettes), clearing canals, leveling mud before sowing
    float labor_land_prep_hours_manual <- 15.0; // ~2 days of hard work per ha
    float labor_land_prep_hours_meca <- 7.0; // ~1 day of hard work per ha
   
    // Manual field maintenance: weeding by hand, picking golden apple snails, rat catching
    float labor_pest_management_hours <- 14.0; // ~2 days spread over the season
    float labor_IMP_pest_management_hours <- 20.0; // IPM -> +6h/ha seasonal field scouting (~30 min/week)
     
    // --- SOWING ---
 	//  include seed soaking, incubation (24-48h process), transport, and broadcasting
    float labor_sowing_manual_hours <- 5.5; 
    // Drone/Machine: fast, but still requires bringing seeds to the field and supervision
    float labor_sowing_machine_hours <- 1.0;

    // --- FERTILIZER ---
    // Increased: Includes carrying heavy 50kg sacks across narrow muddy bunds, mixing, and spreading
    float labor_fertilizer_manual_hours <- 6.0; // per application
    float labor_fertilizer_machine_hours <- 1.0; // Supervision and loading

    // --- HARVEST ---
   // 99% cut by machine, BUT farmers must coordinate bags, carry them to boats/trucks, and negotiate
    float labor_harvest_supervision_logistics <- 16.0; // 2 full days of intense logistics per ha
   
     // --- Labor Hours (Time spent per day) ---
   // Farmers walk the field daily to check for leaks, crab holes, and run pumps.
    // AWD requires precise tube reading, opening/closing valves, and synchronized pumping but based on IOT.
    float daily_labor_water_awd <- 1.5; //per day for 1ha
    float daily_labor_water_cf <- 1.5;  // per day for 1ha (standard daily patrol)
    
   // include mixing toxic chemicals, washing equipment, and walking in deep mud
    float labor_spray_manual_hours <- 2.5; // per application
    float labor_spray_drone_hours <- 0.5;  // Calling the service provider and watching


	// =========================================================
	// 7. AQUACULTURE & RICE-SHRIMP PARAMETERS
	// =========================================================
	
	bool adpatative_to_shrimp <- false; 
	
	float initial_aqua_biomass <- 2.0;            // Initial biomass at stocking (g/m² = 20 kg/ha)
	float min_aqua_survival_biomass <- 0.5;       // Minimum biomass threshold before pond collapse (g/m²)
	float base_aqua_mortality_rate <- 0.003;      // Natural daily mortality rate (0.3%/day)
	float lethal_pollution_threshold <- 0.65;     // Grid cell pollution level causing immediate mass mortality
	float aqua_disease_prob <- 0.05;              // Daily probability of disease outbreak under environmental stress
	float aqua_disease_mortality_spike <- 0.10;   // Extra daily mortality during a disease outbreak (10%/day)
	
	// Feed & Agro-ecological Synergy
	float aqua_initial_feed_stock <- 20.0;        // Initial natural/supplied feed pool at stocking
	float daily_aqua_feed_consumption <- 0.6;     // Daily feed consumption rate
	float aqua_feed_growth_boost <- 0.25;         // Growth rate bonus when supplemental feed is available (+25%)
	float shrimp_organic_n_bonus <- 35.0;         // Free organic Nitrogen (kg N/ha) left in soil after shrimp harvest
	float aqua_harvest_loss_rate <- 0.05;         // Post-harvest handling losses for shrimp/fish (5%)
	
	// Economic & Labor Costs for Aquaculture
	float aqua_feed_unit_price <- 1.20;           // Price of commercial shrimp/fish feed ($/kg)
	float mech_cost_shrimp_pond_prep <- 220.0;    // Excavator cost for peripheral trench dredging and bund reinforcement ($/ha)
	float labor_pond_prep_hours <- 20.0;          // Manual labor for sluice gate & net installation (hours/ha)
	float daily_labor_aqua_water <- 2.0;          // Daily labor for water quality and dissolved oxygen monitoring (hours/ha/day)
	float labor_shrimp_harvest <- 24.0;           // Labor required for pond draining and net harvesting (hours/ha)
	    
}

