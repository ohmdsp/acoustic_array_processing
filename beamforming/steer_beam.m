function y = steer_beam(x, fs, pos, bearing, c)
%STEER_BEAM  Listen in one direction. Delay and sum with exact fractional delays.
[n, N] = size(x);
nz  = 2^nextpow2(n + ceil(4*max(abs(pos(:)))/c*fs) + 1);
f   = (0:nz/2)'*fs/nz;
b   = bearing*pi/180;  tau = pos*[sin(b); cos(b)]/c;
X   = fft(x, nz);
Y   = sum(X(1:nz/2+1,:).*exp(-2i*pi*f*tau.'), 2)/N;
Y(end) = real(Y(end));
y   = real(ifft([Y; conj(Y(end-1:-1:2))]));
y   = y(1:n);
end
