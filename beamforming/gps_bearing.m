function [bearing, t_heard, range] = gps_bearing(east, north, t, center, c)
%GPS_BEARING  Bearing from an array to a GPS track, and when the sound arrives.
%   east, north and center = [east north] are in meters, t in seconds.
%   The bearing is in degrees clockwise from north. Sound made at time t is
%   heard at t_heard, so plot bearing against t_heard.
dE = east(:) - center(1);  dN = north(:) - center(2);
range   = hypot(dE, dN);
bearing = mod(atan2(dE, dN)*180/pi, 360);
t_heard = t(:) + range/c;
end
