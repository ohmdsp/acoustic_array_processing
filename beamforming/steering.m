function V = steering(pos, bearing, f, c)
%STEERING  Steering vectors, one column for each bearing.
%   bearing points from the array TO the source, in degrees clockwise from north.
%   A microphone closer to the source hears it earlier, so its phase leads.
b   = bearing(:).'*pi/180;
tau = pos*[sin(b); cos(b)]/c;            % time advance at each microphone (s)
V   = exp(2i*pi*f*tau);
end
