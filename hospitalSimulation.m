function results = hospitalSimulation(numDoctors)
    % 1. Simulation Setup (24 hours = 1440 minutes for realism)
    simulationTime = 1440; 
    
    % Track patient states
    arrivalTimes = [];
    serviceTimes = [];
    priorities = [];
    
    t = 0;
    % Seed for consistency across comparison runs
    rand('seed', 42); 

    %% Generate Patients with Peak vs Non-Peak Dynamics
    while t < simulationTime
        % Implement Peak vs Non-Peak Arrival Rates (Level 4 Requirement)
        % Peak hours: Noon to 8:00 PM (Minute 720 to 1200)
        if t >= 720 && t <= 1200
            arrivalRate = 18/60; % Busy peak: 18 patients per hour
        else
            arrivalRate = 6/60;  % Off-peak: 6 patients per hour
        end
        
        interArrival = -log(rand)/arrivalRate;
        t = t + interArrival;
        
        if t <= simulationTime
            arrivalTimes(end+1) = t;
            
            % Assign Priority Status (1 = Critical, 2 = Normal)
            if rand < 0.3
                prio = 1; % Critical
                % Critical patients take longer to stabilize
                srvTime = -log(rand) * 45; 
            else
                prio = 2; % Normal
                srvTime = -log(rand) * 20; 
            end
            
            priorities(end+1) = prio;
            serviceTimes(end+1) = srvTime;
        end
    end

    numPatients = length(arrivalTimes);
    waitingTimes = zeros(1, numPatients);
    
    % Structure the patient master list: [Arrival Time, Priority, Service Duration, Patient ID]
    patientMasterList = [arrivalTimes', priorities', serviceTimes', (1:numPatients)'];
    
    % Active waiting queue array
    waitingQueue = [];
    
    % Track when each doctor becomes available
    doctorAvailable = zeros(1, numDoctors);
    doctorBusyTime = zeros(1, numDoctors);
    
    current_time = 0;
    arrival_idx = 1;

    %% 2. Process Patients Using True Priority Sorting Logic (Level 4 Requirement)
    % Loop until all patients are handled and the queue is completely empty
    while arrival_idx <= numPatients || ~isempty(waitingQueue)
        
        % If queue is empty, jump directly to the next arriving patient
        if isempty(waitingQueue) && arrival_idx <= numPatients
            current_time = patientMasterList(arrival_idx, 1);
            waitingQueue = [waitingQueue; patientMasterList(arrival_idx, :)];
            arrival_idx = arrival_idx + 1;
        end
        
        % Pull in all patients who have arrived up to the current clock time
        while arrival_idx <= numPatients && patientMasterList(arrival_idx, 1) <= current_time
            waitingQueue = [waitingQueue; patientMasterList(arrival_idx, :)];
            arrival_idx = arrival_idx + 1;
        end
        
        % CRITICAL RE-ORDERING: Sort the queue by Priority column (Column 2) 
        % This forces Critical (1) patients to jump ahead of Normal (2) patients!
        if ~isempty(waitingQueue)
            [~, sortIdx] = sort(waitingQueue(:, 2), 'ascend');
            waitingQueue = waitingQueue(sortIdx, :);
        end
        
        % Find which doctor is free first
        [nextFreeDoctorTime, doctorID] = min(doctorAvailable);
        
        if ~isempty(waitingQueue)
            % Pull the highest priority patient from the top of the sorted queue
            currentPatient = waitingQueue(1, :);
            waitingQueue(1, :) = []; % Remove from queue
            
            p_arrival  = currentPatient(1);
            p_service  = currentPatient(3);
            p_id       = currentPatient(4);
            
            % Clock tracks either current time or when the selected doctor is ready
            startService = max(current_time, nextFreeDoctorTime);
            
            % Calculate wait time metric
            waitingTimes(p_id) = startService - p_arrival;
            
            % Update Doctor schedules
            doctorAvailable(doctorID) = startService + p_service;
            doctorBusyTime(doctorID) = doctorBusyTime(doctorID) + p_service;
            
            % Advance clock time smoothly
            current_time = startService;
        else
            % If waiting loop is empty but patients are still left to arrive later
            if arrival_idx <= numPatients
                current_time = patientMasterList(arrival_idx, 1);
            end
        end
    end

    %% 3. Calculate Accurate Metrics
    results.avgWait = mean(waitingTimes);
    results.avgQueue = sum(waitingTimes) / simulationTime;
    results.utilization = (sum(doctorBusyTime) / (numDoctors * simulationTime)) * 100;
    results.patientsServed = numPatients;
end