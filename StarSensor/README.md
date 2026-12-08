STAR SENSOR



&#x20;                                                                                                                         \[unit]            \[dim]



*INPUT*:



A\_BN\_DKE: s/c attitude matrix in the real world                                                                        \[-]               \[3x3]

A\_BN\_guess: s/c attitude matrix computed at each pulse time step                                                       \[-]               \[3x3]



*OUTPUT*:



uv\_ID\_matched: matrix of the observed stars matched with their focal-plane coordinates and magnitude                     \[misc]            \[25x4]

ID\_matched: vector containing the IDs (w.r.t. StarCat) of the matched stars                                              \[-]               \[25x1]

A\_CB\_curr: attitude matrix of the star sensor's camera w.r.t. the body frame                                             \[-]               \[-]





*HOW IT WORKS*

First of all, a star catalogue is computed using the function 'StarCatV2' (for now, N\_star is set to 1000). As described in the function header, in addition to ID, HIP, magnitude, RA and DE, each star's row also includes the spherical triangle it forms with its two closest stars: columns 6-7-8 contain the arc lengths of the triangle's sides, while columns 9-10 contain the IDs of the other two stars of the triangle (this information is key to understanding the LIS logic).

The 'StarSensor' Simulink block is made up of two sub-blocks: LIS (Lost In Space algorithm, run when no reference is available) and TRACKING (star matching performed once an estimatation of A\_BN is already available).

To test the model, we implemented an additional attitude determination block based on the algebraic method (it will later be replaced by a QUEST-method block).

Both the two sub-blocks are built in triggered subsystems, joined to a 'pulse' block in order to simulate the descrete time at which measurements acquisitions are made by the sensors (setting parameters will be better defined further).



**LIS algorithm**:

* receives as input the uv\_magnitudes matrix \[25x3], where 'u' and 'v' are the stars' horizontal and vertical distances measured on the focal plane (columns 1 and 2), while column 3 contains the measured stars magnitude;
* selects the star closest to the centre of the FOV (this increases the chances of finding a catalogued triangle rather than a non-catalogued one), computes the arc lengths of the spherical triangle it forms with its two closest stars and compares this triplet with the catalogued ones;
* if one or more matches are found --> an additional check is performed on the star magnitudes;

&#x20;         if it succeeds --> 3 of the N observed stars are identified => a first guess of A\_BN is computed from the 3 matched measurements

&#x20;  else (=> no catalogued triangle matches the computed one) -->

&#x20;         R\_cam is computed (R\_cam is the rotation matrix that aligns the centre of the camera's FOV with the star closest to it)

&#x20;         at the next time step:

&#x20;           A\_CB is rotated

&#x20;           LIS is run again --> star matching --> first guess of A\_BN --> ...

&#x20;           A\_CB --> remains tilted until the next LIS (when A\_CB is reset to its initial configuration)



**TRACKING**

* receives as input a guess of A\_BN, computed either by the LIS or at the previous tracking time step
* uses A\_BN\_guess to determine the portion of sky the sensor is looking at (or rather, the portion it thinks it is looking at) --> estimation of the IDs of the stars in the FOV
* the focal-plane distances are compared with those computed using A\_BN\_DKE (i.e. from the attitude propagation)

&#x20;  if they match --> all the stars in the FOV are matched with their counterparts in the StarCat





Both sub-blocks produce the same output: the uv\_magnitude\_ID matrix \[25x4], where u and v (columns 1 and 2) are the focal-plane distances, while columns 3 and 4 contain, respectively, the magnitude and the catalogue ID of the star corresponding to those measurements.





*HOW TO RUN THE MODEL*

The script 'StarCat1k.m' runs the simulink model 'StarSensor'. In this scripts are contained:

* s/c geometrical info and its orbital parameters; 
* initial angular velocity conditions (set to 0 so that it was easier testing the model);
* initial s/c attitude matrix configuration. 

&#x20;  Tests were performed using two different A\_BN\_0:

&#x20;  - A\_BN\_0 = (R1\*R2\*R3) --> 7 stars are seen in the FOV, with the target one having a value of 3 for the StarCat ID;

&#x20;  - A\_BN\_0 = eye(3) --> 4 stars are seen in the FOV and, at the first time step, a wrong triangle is computed => at the next time step LIS is performed again with the camera tilted, so that now 5 stars are seen in the FOV and a catalogued triangle is computed;

* camera initial orientation wrt body frame (A\_CB) and its geometrical parameters (where 'epsilon'/'eps' refer to the tollerances used in comparisons).





*GENERAL NOTES*

* LIS can be run at most twice (if the first attempt finds a non-catalogued triangle, it is repeated with the camera pointed directly at the target star)

&#x20;   - if it succeeds --> tracking is performed

&#x20;   - else --> measurements from other sensors are used

* The uv\_magn\_ID output matrix is not full: it contains a variable number of valid rows (equal to the number of stars in the FOV), while the remaining rows are filled with 'NaN' (for u and v), '999' (for magnitude) and '0' (for IDs).
* Most of the 'toWorkspace' blocks were used actually for debugging reasons.

