function y = fir_filter(x,Fs,fc,width)
% Low pass filters each column of x with a windowed sinc. There is no delay.
% fc    - cutoff frequency in Hz (half amplitude)
% width - width of the transition in Hz
L = ceil(1.65*Fs/width);
n = (-L:L)';
h = 2*fc/Fs*ones(size(n));
k = n ~= 0;
h(k) = sin(2*pi*fc/Fs*n(k))./(pi*n(k));
h = h.*(0.54 + 0.46*cos(pi*n/L));                       % Hamming window
h = h/sum(h);
nz = 2^nextpow2(size(x,1) + 2*L);
y = zeros(size(x));
for c = 1:size(x,2)
    t = real(ifft(fft(x(:,c),nz).*fft(h,nz)));
    y(:,c) = t(L + (1:size(x,1)));
end
