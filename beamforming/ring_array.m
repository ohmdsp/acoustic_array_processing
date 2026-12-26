function pos = ring_array(nring, radius)
%RING_ARRAY  Microphone positions [east north] in meters, center microphone first.
%   The ring starts at north and goes clockwise, like a compass.
b   = 2*pi*(0:nring-1)'/nring;
pos = [0 0; radius*sin(b) radius*cos(b)];
end
