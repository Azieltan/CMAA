function results = hospitalSimulation(numDoctors)
    % 1. Simulation Setup
    simulationTime = 1440; % Total simulation duration in minutes (24 hours)
    
    % Arrays to store individual patient data
    arrivalTimes = [];
    serviceTimes = [];
    priorities = [];
    
    t = 0; % Initialize simulation clock
    
    % Set random seed to ensure consistent results for comparison
    rand('seed', 42); 

    %% 2. Patient Generation
    while t < simulationTime
        % Set dynamic arrival rates based on the time of day
        % Peak hours: Noon to 8:00 PM (Minutes 720 to 1200)
        if t >= 720 && t <= 1200
            arrivalRate = 18/60; % 18 patients per hour
        else
            arrivalRate = 6/60;  % Off-peak: 6 patients per hour
        end
        
        % Calculate next arrival time using exponential distribution
        interArrival = -log(rand)/arrivalRate;
        t = t + interArrival;
        
        if t <= simulationTime
            arrivalTimes(end+1) = t; % Record arrival time
            
            % Determine patient priority and service time
            if rand < 0.3
                prio = 1; % Critical priority (30% probability)
                srvTime = -log(rand) * 45; % Mean service time of 45 minutes
            else
                prio = 2; % Normal priority (70% probability)
                srvTime = -log(rand) * 20; % Mean service time of 20 minutes
            end
            
            priorities(end+1) = prio;
            serviceTimes(end+1) = srvTime;
        end
    end

    numPatients = length(arrivalTimes);
    waitingTimes = zeros(1, numPatients); % Array to track wait time per patient
    
    % Consolidate patient data: [Arrival Time, Priority, Service Time, Patient ID]
    patientMasterList = [arrivalTimes', priorities', serviceTimes', (1:numPatients)'];
    
    % Initialize the waiting queue
    waitingQueue = [];
    
    % Arrays to track doctor availability and total workload
    doctorAvailable = zeros(1, numDoctors);
    doctorBusyTime = zeros(1, numDoctors);
    
    current_time = 0; % Current system time during processing
    arrival_idx = 1;  % Index of the next arriving patient

    %% 3. Queue Processing Logic
    % Loop until all patients are processed and the queue is empty
    while arrival_idx <= numPatients || ~isempty(waitingQueue)
        
        % Fast-forward time if the queue is empty
        if isempty(waitingQueue) && arrival_idx <= numPatients
            current_time = patientMasterList(arrival_idx, 1);
            waitingQueue = [waitingQueue; patientMasterList(arrival_idx, :)];
            arrival_idx = arrival_idx + 1;
        end
        
        % Add all patients who have arrived up to the current_time into the queue
        while arrival_idx <= numPatients && patientMasterList(arrival_idx, 1) <= current_time
            waitingQueue = [waitingQueue; patientMasterList(arrival_idx, :)];
            arrival_idx = arrival_idx + 1;
        end
        
        % Sort the queue based on Priority (Critical patients move to the front)
        if ~isempty(waitingQueue)
            [~, sortIdx] = sort(waitingQueue(:, 2), 'ascend');
            waitingQueue = waitingQueue(sortIdx, :);
        end
        
        % Identify the next available doctor
        [nextFreeDoctorTime, doctorID] = min(doctorAvailable);
        
        if ~isempty(waitingQueue)
            % Extract the highest-priority patient from the queue
            currentPatient = waitingQueue(1, :);
            waitingQueue(1, :) = []; % Remove patient from the queue
            
            p_arrival  = currentPatient(1);
            p_service  = currentPatient(3);
            p_id       = currentPatient(4);
            
            % Service starts when the patient arrives or when the doctor is free
            startService = max(current_time, nextFreeDoctorTime);
            
            % Calculate individual waiting time
            waitingTimes(p_id) = startService - p_arrival;
            
            % Update the selected doctor's schedule and workload
            doctorAvailable(doctorID) = startService + p_service;
            doctorBusyTime(doctorID) = doctorBusyTime(doctorID) + p_service;
            
            % Advance the system clock to the start of this service
            current_time = startService;
        else
            % If no patients are waiting, jump to the next scheduled arrival
            if arrival_idx <= numPatients
                current_time = patientMasterList(arrival_idx, 1);
            end
        end
    end

    %% 4. Performance Metrics Calculation
    results.avgWait = mean(waitingTimes); % Calculate average waiting time
    results.avgQueue = sum(waitingTimes) / simulationTime; % Calculate average queue length
    results.utilization = (sum(doctorBusyTime) / (numDoctors * simulationTime)) * 100; % Calculate doctor utilization percentage
    results.patientsServed = numPatients; % Total number of patients processed
end
