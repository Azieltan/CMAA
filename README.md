# Hospital Emergency Department Simulation

This project simulates a hospital emergency department queuing system using MATLAB/Octave. 

## Files Included
- `main.m`: The main script that runs the simulation for two different scenarios (2 doctors vs. 3 doctors) and generates comparison metrics and graphs.
- `hospitalSimulation.m`: The core simulation function. It implements an M/M/c priority queuing model with non-stationary arrival rates.

## How to Run
1. Open MATLAB or GNU Octave.
2. Ensure both `main.m` and `hospitalSimulation.m` are in your current working directory.
3. Run the `main.m` script.
4. The console will output the comparison metrics (Average Wait, Average Queue, Doctor Utilization, Total Patients Served) for both 2-doctor and 3-doctor scenarios.
5. A bar chart comparing the average waiting times will be generated automatically.

## Model Features (Level 4 Implementation)
- **Priority Queue:** Patients are categorized into Critical (Priority 1) and Normal (Priority 2). Critical patients are served first.
- **Dynamic Arrival Rates:** Simulates peak hours (Noon to 8:00 PM) with high arrival rates and off-peak hours with lower rates.
- **Exponential Service Times:** Different mean service times for Critical and Normal patients.
