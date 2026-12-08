function [StarCat] = StarCatV2(file_name, N_stars)


% ----------------------------------------------------------------------------------------
% Create a star catalogue of the specified dimension, given a .tsv file generated with
% external online tools (VizieR). Also automatically proceed to:
%   (a) Sort the catalogue based on ascending magnitude (apparent luminosity from Earth);
%   (b) Eliminate blank rows from the original file;
%   (c) Assign a incremental ID number to every star;
%   (d) Re-order the columns in the below-specified format;
%   (e) Compute, for each star, the spherical triangle formed with the two closest stars;
%   (f) Humph...just need an H to complete the acronym.
% ----------------------------------------------------------------------------------------
%
%
% Input:                                                            Unit:       Dimension:  
%
% file_name: name of import file ('AAA.tsv')                        [str]              [-]
% N_stars: number of stars to include in the catalogue                [-]            [1x1]
%
% Output:
% StarCat: the complete star catalogue (see notes)                 [misc]           [Nx10]
%
% Notes:
%   - The resulting output has the following format:
%     [ | ID | HIP | V_mag | RA_J2000 | DE_J2000 | alfa | beta | gamma | IDa | IDc]
%     
%     Where:
%       - ID: Progressive star ID, from 1 to N_stars [-];
%       - HIP: HIP star code [-];
%       - V_mag: magnitude in Johnson V (ascending) [-];
%       - RA_J2000: Right Ascension at epoch J2000 [deg];
%       - DE_J2000: Declination at epoch J2000 [deg];
%       - alfa: spherical arch length, from target star to the closest one [-];
%       - beta: spherical arch length, from closest-to-target star to the second 
%               closest-to-target one [-];
%       - gamma: spherical arch length, from second closed-to-target star to the target one [-];
%       - IDa: ID of the closest-to-target star;
%       - IDc: ID of the second closest-to-target star;
%
%   - If the number of the desired catalogue exceed the number of stars in the input file,
%     the largest possible number of stars is putted in the final catalogue and a warning
%     is given to the user.
%
%
% To do for future versions:
%   - 
%
% -------------------------------------------------------------------------
% Version 1.0
% Date: 17-11-2026
% Editors: Matteo Baisotti
% Patch note: 
% First version. A new function is born!
%
% Version 2.0
% Date: 01-12-2026
% Editors: Matteo Baisotti
% Patch note: 
% Added IDa and IDc columns.
% -------------------------------------------------------------------------


% Import raw catalogue
    Raw_Cat = importCatalogue(file_name);

% Sort by ascending magnitude
    Sorted_Cat = sortrows(Raw_Cat, 4, 'ascend');

% Trim catalogue to desired dimension (if possible)
    if size(Sorted_Cat, 1) > N_stars
        Trimmed_Cat = Sorted_Cat(1:N_stars, :);
    else
        Trimmed_Cat = Sorted_Cat;
        warning('Desired catalogue size exceed available number of data in the raw file!')
    end

% Assign incremental ID number
    ID_list = (1:N_stars)';

% Re-order column order
    Ordered_Cat = [ID_list, ...
                   Trimmed_Cat(:, 3), ...
                   Trimmed_Cat(:, 4), ...
                   Trimmed_Cat(:, 1:2)];


% Compute angular distances in the spherical triangle
    RA_vect = Ordered_Cat(:, 4);
    DE_vect = Ordered_Cat(:, 5);
    [dist_deg_mat] = ang_sep(RA_vect, DE_vect, RA_vect', DE_vect'); % Output: [NxN] matrix

    % Set diagonal values to 999 to exclude from minimum search
    dist_deg_mat = dist_deg_mat + diag(999*ones(N_stars, 1));

% Search closest-to-target star and second closest-to-target star and compute arch lengths

    % Initialize arrays
        alfa_col = zeros(N_stars, 1);
        gamma_col = zeros(N_stars, 1);
        beta_col = zeros(N_stars, 1);
        IDa = zeros(N_stars, 1);
        IDc = zeros(N_stars, 1);

    for j = 1:N_stars
        % Compute alfa column
            [first_min_arch, idx1] = min(dist_deg_mat(j, :));
            alfa_col(j) = first_min_arch;
        % Compute gamma column
            dist_deg_mat(j, idx1) = 999;  % Suppress value to find second minimum    
            [second_min_arch, idx2] = min(dist_deg_mat(j, :));
            gamma_col(j) = second_min_arch;
            dist_deg_mat(j, idx1) = alfa_col(j);  % Restore first minimum
        % Compute beta column
            beta_col(j) = dist_deg_mat(idx1, idx2);
        % Compute IDa and IDc columns
            IDa(j) = Ordered_Cat(idx1, 1);
            IDc(j) = Ordered_Cat(idx2, 1);
    end

% Assemble final catalogue
    StarCat = [Ordered_Cat, alfa_col, beta_col, gamma_col, IDa, IDc];

end

% ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
%% Helper functions
% ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function asu = importCatalogue(filename, dataLines)
%IMPORTFILE Import data from a text file
%  ASU = IMPORTFILE(FILENAME) reads data from text file FILENAME for the
%  default selection.  Returns the numeric data.
%
%  ASU = IMPORTFILE(FILE, DATALINES) reads data for the specified row
%  interval(s) of text file FILENAME. Specify DATALINES as a positive
%  scalar integer or a N-by-2 array of positive scalar integers for
%  dis-contiguous row intervals.
%
%  Example:
%  asu = importfile("C:\PERSONALE (no onedrive)\POLIMI\Matlab\SAD\project\Star sensor\asu.tsv", [33, Inf]);
%
%  See also READTABLE.
%
% Auto-generated by MATLAB on 17-Nov-2026 22:50:23

% Input handling
    
    % If dataLines is not specified, define defaults
    if nargin < 2
        dataLines = [33, Inf];
    end

% Set up the Import Options and import the data
    opts = delimitedTextImportOptions("NumVariables", 4);
    
    % Specify range and delimiter
    opts.DataLines = dataLines;
    opts.Delimiter = ";";
    
    % Specify column names and types
    opts.VariableNames = ["RA_J2000", "DE_J2000", "HIP", "V_mag"];
    opts.VariableTypes = ["double", "double", "double", "double"];
    
    % Specify file level properties
    opts.ImportErrorRule = "omitrow";
    opts.MissingRule = "omitrow";
    opts.ExtraColumnsRule = "ignore";
    opts.EmptyLineRule = "read";
    
    % Specify variable properties
    opts = setvaropts(opts, ["RA_J2000", "DE_J2000", "HIP", "V_mag"], "ThousandsSeparator", ",");
    
    % Import the data
    asu = readtable(filename, opts);

% Convert to output type
    asu = table2array(asu);
end

% ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

function [dist_deg] = ang_sep(ra1, de1, ra2, de2)

% ----------------------------------------------------------------------------------------
% Compute angular distance (arch length) given two points on the sphere.
% ----------------------------------------------------------------------------------------
%
%
% Input:                                                            Unit:       Dimension:  
%
% ra1: right ascension of the first point                           [deg]           [misc]
% de1: declination of the first point                               [deg]           [misc]
% ra2: right ascension of the second point                          [deg]           [misc]
% de1: declination of the second point                              [deg]           [misc]

% Output:
% dist_deg: angular distance (arch length)                          [deg]           [misc]
%
% Notes:
%   - the function accept both single values [1x1] and arrays [1xN] as inputs. So its
%     possible to obtain an output array [1xN] with every arch distance of N-1 stars from
%     the single target star, or a complete [NxN] matrix with every arch distance.
% ----------------------------------------------------------------------------------------

% Convert input to radians
    ra1  = deg2rad(ra1);
    de1 = deg2rad(de1);
    ra2  = deg2rad(ra2);
    de2 = deg2rad(de2);

% Compute input angular distances 
    dra  = ra2 - ra1;
    dde = de2 - de1;

% Haversine formula (max stability for near stars)
    a = sin(dde / 2).^2 + cos(de1) .* cos(de2) .* sin(dra / 2).^2;

% Compute arch length
    dist_rad = 2 * asin(min(1, sqrt(a)));

% Convert to [deg]
    dist_deg = rad2deg(dist_rad);
end