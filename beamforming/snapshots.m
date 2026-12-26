function [S, f] = snapshots(x, fs, nfft, hop)
%SNAPSHOTS  Windowed FFTs of every channel. S is frequency x channel x frame.
if nargin < 4, hop = nfft/2; end
n = size(x, 1);  nch = size(x, 2);
nfr = floor((n - nfft)/hop) + 1;
if nfr < 1, error('The recording is shorter than one FFT.'); end
w = 0.5 - 0.5*cos(2*pi*(0:nfft-1)'/nfft);           % Hann window
S = zeros(nfft/2 + 1, nch, nfr);
for k = 1:nfr
    seg = x((k-1)*hop + (1:nfft), :);
    F   = fft(bsxfun(@times, bsxfun(@minus, seg, mean(seg, 1)), w));
    S(:,:,k) = F(1:nfft/2+1, :);
end
f = (0:nfft/2)'*fs/nfft;
end
