function [x, bearing] = sim_vehicle(pos, fs, T, start, velocity, f0, amp, c)
%SIM_VEHICLE  Sound of a passing vehicle at each microphone.
%   Engine harmonics of f0, with travel time, Doppler and 1/r spreading.
%   start and velocity are [east north] in m and m/s. bearing is where the
%   sound comes FROM, which lags where the vehicle is.
t  = (0:round(T*fs)-1)'/fs;
ph = 2*pi*rand(1, 12);
x  = zeros(numel(t), size(pos,1));
for m = 1:size(pos,1)
    te = t;
    for it = 1:8                                    % time the sound was made
        q  = [start(1) + velocity(1)*te - pos(m,1), start(2) + velocity(2)*te - pos(m,2)];
        r  = sqrt(sum(q.^2, 2));
        te = t - r/c;
    end
    if m == 1, bearing = mod(atan2(q(:,1), q(:,2))*180/pi, 360); end
    for h = 1:12
        x(:,m) = x(:,m) + amp*h^-0.5*cos(2*pi*h*f0*te + ph(h))*100./r;
    end
end
end
