function V_ref = IncCond_MPPT(Vpv, Ipv)
% Incremental Conductance MPPT
% PV Array: 14 modules in series, 1 parallel string
% Vmp = 14 x 29   = 406 V
% Voc = 14 x 36.3 = 508.2 V
persistent Vold Iold Vref_old
% ---------------- INITIALIZATION ----------------
if isempty(Vold)
    Vold = Vpv;
    Iold = Ipv;
    Vref_old = 406;
end
% ---------------- MPPT PARAMETERS ----------------
dV_step = 1;       % MPPT voltage step (V)
Vmin = 360;          % Minimum Vref (V)
Vmax = 460;          % Maximum Vref (V)
tol = 1e-3;          % Numerical tolerance
% ---------------- ZERO-VOLTAGE PROTECTION ----------------
if abs(Vpv) < 1e-6
    V_ref = Vref_old;
    Vold = Vpv;
    Iold = Ipv;
    return;
end
% ---------------- INCREMENTAL CHANGES ----------------
dV = Vpv - Vold;
dI = Ipv - Iold;
% ---------------- INCREMENTAL CONDUCTANCE MPPT ----------------
if abs(dV) < tol
    % Voltage has almost not changed
    if abs(dI) < tol
        % Operating point is approximately unchanged
        Vref = Vref_old;
    elseif dI > 0
        % Increase PV voltage
        Vref = Vref_old + dV_step;
    else
        % Decrease PV voltage
        Vref = Vref_old - dV_step;
    end
else
    % Incremental conductance
    incCond  = dI / dV;
    % Instantaneous conductance
    instCond = -Ipv / Vpv;
    % -------- MPP CONDITION --------
    if abs(incCond - instCond) < tol
        % At maximum power point
        Vref = Vref_old;
    elseif incCond > instCond
        % Left of MPP
        % Increase PV voltage
        Vref = Vref_old + dV_step;
    else
        % Right of MPP
        % Decrease PV voltage
        Vref = Vref_old - dV_step;
    end
end
% ---------------- LIMIT REFERENCE VOLTAGE ----------------
Vref = min(max(Vref,Vmin),Vmax);
% ---------------- UPDATE PREVIOUS VALUES ----------------
Vold = Vpv;
Iold = Ipv;
Vref_old = Vref;
% ---------------- OUTPUT ----------------
V_ref = Vref;
end
