# ❄️ Free Cooling and Ejector-Enhanced CO₂ Ground Source Heat Pump System for Data Center Cooling and Heat Recovery

An advanced simulation and evaluation framework implemented in MATLAB for multi-mode thermal management in data centers. This repository contains the source code for replicating the baseline transcritical $CO_2$ Direct Expansion Ground Source Heat Pump (DX-GSHP) system and evaluating the proposed ejector-enhanced configuration.

---

## 📖 Project Context & Background

This project represents the work completed during the **RISE-UP Internship Program (2026)** at the **Indian Institute of Technology (IIT) Jammu**.

*   **Student:** Gursimarjeet Singh (NIT Kurukshetra)
*   **Project Guide:** Dr. B. Satya Sekhar (Associate Professor, Department of Mechanical Engineering, IIT Jammu)

### 🔍 Project Scope
1.  **Replication (Baseline):** Replicates the $CO_2$ DX-GSHP system proposed by Wang et al. in the research paper:  
    > *Wang, X., Li, H., Wang, Y., Zhao, J., & co-authors. "Energy, Exergy, and Economic Analysis of a Data Center Energy System Driven by the CO₂ Ground Source Heat Pump: Prosumer Perspective."*
2.  **Proposed Enhancement:** Integrates a two-phase $CO_2$ ejector to replace the conventional throttling valves. By recovering expansion work, the ejector raises compressor suction pressure, decreases compressor power consumption, and increases overall energy and exergy efficiencies.

---

## ⚙️ System Architecture & Operating Modes

The system operates across three distinct modes depending on the heating season and ambient air temperature ($T_{air}$):

```
                       ┌───────────────────────────────┐
                       │ Is it the Heating Season?     │
                       │ (Nov 15 - Mar 15)             │
                       └──────────────┬────────────────┘
                                      │
                      ┌───────────────┴───────────────┐
                      │                               │
                     Yes                              No
                      ▼                               ▼
       ┌──────────────────────────────┐       ┌───────────────────────────────┐
       │   Mode 3: Heat Recovery      │       │     Is T_air < T_i?           │
       │   Data Center: cooled        │       └───────┬───────────────┬───────┘
       │   Building: heated directly  │               │               │
       └──────────────────────────────┘              Yes              No
                                                      ▼               ▼
                                       ┌──────────────────────────────┐ ┌──────────────────────────────┐
                                       │    Mode 1: Free Cooling      │ │      Mode 2: DX Cooling      │
                                       │   Data Center: cooled by     │ │   Data Center: cooled by DX  │
                                       │   ambient air economization  │ │   Condenser heat: rejected   │
                                       │   Building: heated by GSHP   │ │   to ground (soil bank charging)
                                       └──────────────────────────────┘ └──────────────────────────────┘
```

### 1. Mode 1: Free Cooling (Economizer Mode)
*   **Condition:** Non-heating season and $T_{air} < T_i$ (where $T_i$ is the transition temperature).
*   **Operation:** The data center is cooled using ambient outdoor air (free cooling), bypassing compressor work. If the building requires heating during this mode, it is supplied via the Ground Source Heat Pump (GSHP) drawing heat from the accumulated ground thermal bank.

### 2. Mode 2: Direct Expansion (DX) Cooling Mode
*   **Condition:** Non-heating season and $T_{air} \ge T_i$.
*   **Operation:** Free cooling is unavailable. A standard transcritical $CO_2$ refrigeration cycle cools the servers. The waste heat rejected at the gas cooler/condenser is injected into the soil via ground heat exchangers (GHE), "charging" the ground thermal reservoir.

### 3. Mode 3: Heat Recovery Mode
*   **Condition:** Heating season (November 15 to March 15, corresponding to hours 1 to 1776 and 7633 to 8760).
*   **Operation:** The rejected heat from the data center cooling cycle is directly utilized to meet the building's space heating demand. If the heating demand exceeds the recovered heat, the auxiliary GSHP extracts heat from the soil energy bank to bridge the deficit.

---

## 🧮 Thermodynamics & Proposed Ejector Enhancement

### Baseline System (Throttling Valve)
Refrigerant expansion is an isenthalpic throttling process ($h_4 = h_3$). High-pressure transcritical $CO_2$ is expanded to the evaporator pressure, resulting in large thermodynamic irreversibilities (throttling losses) and reduced cooling capacity.

### Proposed System (Ejector-Enhanced)
A two-phase ejector replaces the throttling valve. The ejector uses the energy of the high-pressure stream exiting the gas cooler (primary nozzle) to entrain and compress the low-pressure vapor exiting the evaporator (secondary flow). The mixed fluid recovers pressure in the diffuser, exiting at an intermediate pressure ($P_{diffuser} > P_{evap}$).

```
                             Transcritical Gas Cooler
                                  (State 3, P2)
                                       │
                                       ▼
                              ┌─────────────────┐
                              │ Primary Nozzle  │
                              └────────┬────────┘
                                       │ (State 9)
                                       ▼
    Evaporator Outlet ───────► Secondary Entrainment 
    (State 14, P14_base)               │
                                       ▼
                              ┌─────────────────┐
                              │ Constant-P Mix  │ (State 10)
                              └────────┬────────┘
                                       │
                                       ▼
                              ┌─────────────────┐
                              │    Diffuser     │
                              └────────┬────────┘
                                       │ (State 11, P11)
                                       ▼
                            Liquid-Vapor Separator
                                 ┌─────┴─────┐
                                 ▼           ▼
                           Sat. Vapor   Sat. Liquid
                           (to Comp.)   (to Evap.)
```

#### Ejector Governing Equations (Implemented in `ejector_block.m`):
1.  **Primary Nozzle Expansion:**  
    Refrigerant expands isentropically through the primary nozzle with nozzle efficiency $\eta_n = 0.80$:
    $$h_9 = h_3 - \eta_n (h_3 - h_{9s})$$
    $$u_9 = \sqrt{2(h_3 - h_9)}$$
2.  **Mixing Section:**  
    Primary and secondary flows mix at constant pressure ($P_{14}$) with mixing efficiency $\eta_m = 0.95$. Under an entrainment ratio $\mu$ (defined as mass flow rate ratio $\dot{m}_s/\dot{m}_p$):
    $$u_{10} = \frac{u_9}{1+\mu} \sqrt{\eta_m}$$
    $$h_{10} = h(P_{14}, Q=x) \quad \text{where } x = \frac{1}{1+\mu}$$
3.  **Diffuser Flow:**  
    Diffuser raises mixed flow enthalpy to $h_{11}$ and recovers pressure to $P_{11}$ with efficiency $\eta_d = 0.80$:
    $$h_{11} = h_{10} + 0.5 u_{10}^2$$
    $$h_{11s} = h_{10} + \eta_d (h_{11} - h_{10})$$
    $$P_{11} = P(h_{11s}, s_{10})$$
    The pressure lift ratio ($r_p$) is defined as:
    $$r_p = \frac{P_{11}}{P_{14\_base}}$$

#### Liquid-Vapor Separator Mass Balance & Scaling Factor:
A downstream liquid-vapor separator splits the mixed flow from the diffuser (State 11) into saturated vapor (going to the compressor) and saturated liquid (going to the evaporator). 

To satisfy the mass conservation of the loop at steady state, the vapor quality of the mixture entering the separator ($x_{11}$) must balance the entrainment ratio:
$$f(\mu) = x_{11} - \frac{1}{1+\mu} = 0$$
This non-linear equation is evaluated and solved in `separator_residual.m`. The model converges to an entrainment ratio of **$\mu = 0.84$**.

Because the evaporator is in the secondary loop of the ejector, the mass flow rate through the evaporator is $\dot{m}_{evap} = \dot{m}_s = \mu \dot{m}_p$. Therefore, the primary mass flow rate (and by extension, the compressor power and heat recovery capacity) is scaled by the factor:
$$\dot{m}_p = \frac{\dot{m}_{evap}}{\mu} = \frac{\dot{m}_{evap}}{0.84}$$
This scaling is applied in `run_annual_simulation.m` for the proposed configuration.

---

## 📂 File Directory & Architecture

### 1. Load Characterization & Input Data
These scripts generate or process the input loads for the simulation:
* **`Tianjin_Hourly_Temp_data.xlsx`**: Input Excel sheet containing 8760 hours of ambient temperature data for Tianjin, China.
* **`Tianjin_MonteCarlo_loads.m`**: Runs a Monte Carlo simulation based on normal distributions to generate hourly server utilization and network traffic.
* **`server_load_model.m`**: Computes hourly server power consumption based on server utilization using equations from the baseline paper (*DC-power consumption model.pdf*).
* **`network_load_model.m`**: Computes hourly network power consumption based on network traffic.
* **`distribution_load_model.m`**: Calculates power losses within the power distribution system (e.g., UPS efficiency and PDU losses).
* **`building_load_model.m`**: Computes hourly heat gains/losses through the building envelope for both Case 1 (Cabinet-level 26 degree celcius) and Case 2 (Room-level 18 degree celcius).
* **`building_heat_load.m`**: Determines the hourly space heating demand of the building based on standard heating seasons (November 15 to March 15) and a derived building UA value.
* **`cooling_load_cases.m`**: Combines server, network, distribution, and building envelope loads to compute total hourly cooling demands for Case 1 and Case 2.

### 2. Thermodynamic Cycle & System Models
These functions represent the physical models of the refrigeration cycles and ground source heat pump systems:
* **`gshp_model.m` / `gshp_ejector_model.m`**: Models the standard GSHP and the ejector-enhanced GSHP respectively, extracting heat stored in the soil to supply space heating.
* **`mode2_cycle_coolprop.m` / `mode2_cycle_ejector_coolprop.m`**: Models Mode 2 (Direct Expansion cooling mode) for the baseline (throttling valve) and proposed (ejector-integrated) cycles.
* **`mode3_cycle_coolprop.m` / `mode3_cycle_ejector_coolprop.m`**: Models Mode 3 (Heat Recovery mode) where condenser heat is directly supplied to meet building heating demand.
* **`ejector_block.m`**: Represents the mathematical equations governing the two-phase ejector (nozzle expansion, mixing section, and diffuser) to find the outlet pressure and pressure lift ratio.
* **`separator_residual.m`**: Evaluates the mass and energy balance residuals across the liquid-vapor separator to solve for the correct entrainment ratio (mu) of the ejector.

### 3. System Evaluation & Analysis Functions
* **`calculate_exergy.m`**: Computes hourly exergy efficiencies of the systems, accounting for cooling exergy, heating exergy, and total electrical power input.
* **`economic_analysis.m`**: Evaluates the hourly electricity cost using time-of-use tariff rates (valley, peak, normal periods).

### 4. Annual & Case Simulations
* **`run_annual_simulation.m`**: Performs the 8760-hour annual simulation for Case 1. **Crucial Note**: This script contains blocks for both the proposed ejector model and the baseline model. Toggle between them by commenting/uncommenting the designated sections.

* **`run_case2_simulation.m`**: Runs the annual simulation for Case 2 (Conventional cooling devices and an Air Source Heat Pump (ASHP) for space heating).
* **`run_parametric_study.m`**: Performs parametric sweeps over server occupancies (0.3 to 0.9) and transition temperatures (T_i) from -10 degree celcius to 7 degree celcius. It executes both Case 1 and Case 2 simulations for all configurations, saves results, and generates validation figures.

## 🚀 Execution & Replication Instructions

### Prerequisites
*   **MATLAB** (R2021a or newer recommended).
*   **CoolProp** library integrated with MATLAB (used via Python wrapper `py.CoolProp.CoolProp.PropsSI`). Ensure Python is installed and configured in your MATLAB environment (`pyenv`).

### 1. Running the Annual Simulation (Case 1)
Open and run `run_annual_simulation.m`. 

To toggle between the **Proposed Ejector-Enhanced** and **Replicated Baseline** models, modify the thermodynamic model definitions on **lines 109–122**:

```matlab
%% TO RUN THE EJECTOR-ENHANCED MODEL (Proposed)
mode2 = mode2_cycle_ejector_coolprop();
mode3 = mode3_cycle_ejector_coolprop();
gshp  = gshp_ejector_model();

%% TO RUN THE THROTTLING-VALVE MODEL (Baseline)
% mode2 = mode2_cycle_coolprop();
% mode3 = mode3_cycle_coolprop();
% gshp  = gshp_model();
```

Make sure to comment/uncomment the corresponding scaling loops throughout `run_annual_simulation.m` (for variables `Q_building_mode3`, `Q_soil_mode2`, `Q_soil_added`, `W_total`, and `Q_heat_recovered`).

### 2. Running the Parametric Sweeps & Generating Figures
Run `run_parametric_study.m`. This script:
1.  Sweeps transition temperature ($T_i$) from $-10^\circ\text{C}$ to $7^\circ\text{C}$.
2.  Sweeps average server occupancy from $0.3$ to $0.9$.
3.  Simulates both Case 1 (DX-GSHP) and Case 2 (conventional + ASHP).
4.  Generates and saves the comparison figures matching the paper:
    *   `Figure9.svg`: Energy changes with $T_i$.
    *   `Figure10(a).svg` & `Figure10(b).svg`: Energy consumption and heat-power ratios.
    *   `Figure11.svg`: 3D surface plot of annual exergy efficiency.
    *   `Figure12.svg`: Case 1 vs. Case 2 annual exergy comparison.
    *   `Figure13.svg`: 3D ribbon plot of annual electricity costs.
    *   `Figure14.svg`: Case 1 vs. Case 2 annual net cost comparison.

---

## 📈 Key Findings & Performance Benefits

Integrating the two-phase $CO_2$ ejector provides significant thermodynamic and economic improvements over the baseline system:

| Metric | Replicated Baseline System | Proposed Ejector-Enhanced System | Performance Improvement |
| :--- | :---: | :---: | :---: |
| **Annual Electricity Consumption** | $\approx 57 \times 10^3 \text{ MWh}$ | $\approx 42 \times 10^3 \text{ MWh}$ | **~25% Reduction** |
| **Annual Exergy Efficiency** | $27.0\% - 29.8\%$ | $32.6\% - 35.4\%$ | **~5.6% Absolute Increase** |
| **Heat-to-Power Ratio** | $5.54$ | $6.71$ | **~21.1% Increase** |
| **Annual Electricity Cost** | Baseline Cost | $\approx 25\%$ Savings | **~25% Reduction** |
