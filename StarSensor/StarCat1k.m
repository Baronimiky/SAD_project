clc
clear
close all


% Inertia values
    I_x = 8; % [kg m2]
    I_y = 6; % [kg m2]
    I_z = 4; % [kg m2]
    I = diag([I_x, I_y, I_z]);

% Initial conditions
    w_0x = 0; % [rad/s]
    w_0y = 0; % [rad/s]
    w_0z = 0; % [rad/s]
    w_0 = [w_0x; w_0y; w_0z];

    th = deg2rad(-33.77); % [deg]
    psi = deg2rad(161.21);   % [deg]
    phi = deg2rad(0);   % [deg]
    R3 = [cos(th), sin(th), 0;
          -sin(th), cos(th), 0;
          0, 0, 1];
    R2 = [cos(psi), 0, -sin(psi);
          0, 1, 0; 
          sin(psi), 0, cos(psi)];
    R1 = [1, 0, 0; 
          0, cos(phi), sin(phi);
          0, -sin(phi), cos(phi)];

    A_BN_0 = (R1 * R3 * R2)';
    % A_BN_0 = eye(3);

% Camera to body rot. matrix
    A_CB = eye(3);

% Orbit parameters (chosen)
a = 45000; 
e = 0.216;
inc = deg2rad(98); 
raan = 4.8800e-05;
om = 5.7594;
th = 0;
orb_par_kepl = [a, e, inc, raan, om, th]; % single array

% Camera geometric parameters
    FOV = 10; % [deg]
    f_lens = 50; % focal distance [???]
    f = 50;
    epsilon = 0.1;
    Camera_ax = [1; 0; 0];
    A_CCx = [0, 1, 0; -1, 0, 0; 0, 0, 1];
    R_cam = eye(3);
    epsilon_mag = 0.01;
    epsilon_foc = 0.1;
    eps_track = 0.001;

% Building star catalogue
    N_stars =   1000;
    StarCat = StarCatV2('asu.tsv', N_stars); 

%% Simulation

% Simulation options
    sim_options.SolverType = 'Fixed-step';      % Set the solver type to Fixed-step
    sim_options.Solver = 'ode4';                % Select ode4 as solver
    sim_options.FixedStep = '0.1';              % Select a time step of 0.1 s
    sim_options.StartTime = '0';                % Start from 0 seconds [default]
    sim_options.StopTime = '20';               % End the simulation at t=100s

    results = sim("StarSensor.slx", sim_options);

    t_series = results.t;
    A_BN = results.A_BN;
    DataINPUT = results.DataINPUT;
    StarsSeen = results.StarsSeen;
    N_seens = results.N_seens;
    TargetStarIndex = results.TargetStarIndex;
    R_cam_tilted = results.R_cam_tilted;
    LIS_success = results.LIS_success;
    A_CB_tilted = results.A_CB_tilted;
    A_BN_computed = results.A_BN_computed;
    A_BN_guess = results.A_BN_guess;
    A_CB_curr = results.A_CB_curr;

%% Animation

    % Camera_ax = [1, 0, 0]';
    % StarData = struct('StarPos', StarCat, ...
    %                    'StarView', squeeze(StarsSeen(:, 1, 2:end)), ...
    %                    'A_CB', A_CB, ...
    %                    'Camera_ax', Camera_ax, ...
    %                    'FOV', FOV);
    % 
    % A_BL = 0 * A_BN;
    % S_N = ones(3, length(t_series));
    % animationV6_1(t_series(1:end), A_BN(:, :, :), A_BL(:, :, 1:end), S_N(:, 1:end), '', orb_par_kepl', StarData, '', '');
    % 
