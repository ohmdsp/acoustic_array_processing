function [Rs, t_axis] = steered_covariance(data, Fs, r, c, band, seglen, step, phase_only)
% Filename:         steered_covariance.m
% Author:           D.R.Ohm
%
% Steers every frequency toward each bearing and adds the covariance matrices.
% Used by Array_STMV.m and Array_SRP_PHAT.m.
%
%   Rs(b) = sum over f of  D(b,f)' * R(f) * D(b,f)
%
% D is diagonal and holds the steering vector. After steering, sound from
% bearing b has the same phase in every channel at every frequency. That is
% why the frequencies can be added, and no single phase shift has to be right
% for the whole band.
%
% data        one column per channel, center sensor in channel 1
% r, c        radius (m) and speed of sound (m/s)
% band        [low high] in Hz
% seglen,step length of each analysis window and the step between them (s)
% phase_only  true to keep only the phase of R(f), which is the PHAT weighting
%
% Rs          channel pairs x bearings (0:359 degrees) x windows
%==========================================================================
[M,N] = size(data);
nseg  = round(seglen*Fs);  nstep = max(1,round(step*Fs));
nfft  = 2^floor(log2(nseg));  nfft = min(nfft,512);
nwin  = floor((M - nseg)/nstep) + 1;
if nwin < 1, error('The recording is shorter than one analysis window.'); end
f = (0:nfft/2)*Fs/nfft;  use = find(f >= band(1) & f <= band(2) & f > 0);
if isempty(use), error('There are no FFT bins in that frequency band.'); end

angles = (0:359)*pi/180;  ring = 2*pi*(0:N-2)'/(N-1);
tau = [zeros(1,360); r/c*cos(repmat(angles,N-1,1) - repmat(ring,1,360))];
[m,n] = ndgrid(1:N,1:N);  m = m(:);  n = n(:);
W = cell(1,N*N);
for p = 1:N*N
    W{p} = exp(-2i*pi*f(use).'*(tau(m(p),:) - tau(n(p),:)));     % frequency x bearing
end

wind = 0.5 - 0.5*cos(2*pi*(0:nfft-1)'/nfft);
hop  = nfft/4;  nfr = floor((nseg - nfft)/hop) + 1;
Rs   = zeros(N*N,360,nwin);
for w = 1:nwin
    X = zeros(numel(use),N,nfr);
    for k = 1:nfr
        seg = data((w-1)*nstep + (k-1)*hop + (1:nfft),:);
        F   = fft(repmat(wind,1,N).*(seg - repmat(mean(seg,1),nfft,1)));
        X(:,:,k) = F(use,:);
    end
    for p = 1:N*N
        R = mean(X(:,m(p),:).*conj(X(:,n(p),:)),3);
        if phase_only, R = R./(abs(R) + realmin); end
        Rs(p,:,w) = R.'*W{p};
    end
end
t_axis = ((0:nwin-1)*nstep + nseg/2)/Fs;
end
