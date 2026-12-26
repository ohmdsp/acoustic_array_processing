function [] = Array_MUSIC_Incoherent(data,Fs)
% Filename:         Array_MUSIC_Incoherent.m
% Author:           D.R.Ohm
%
% Incoherent wideband MUSIC bearing-time gram for a circular array with the
% center sensor in channel 1. In each block of data it finds the strongest
% spectral peaks, makes one covariance matrix for each of them, and adds the
% MUSIC spectra.
%
% Needed Files:
%   spec_pksearch.m, sound_speed.m
%   plot_MUSIC_log_wholegram.m
%==========================================================================

[MM,N] = size(data);
r   = input('Input radius of circular array (meters): ');
c   = sound_speed(input('Input air temperature in Celsius (example: 20): '));

nseg  = 512;                            % samples in each FFT segment
nfft  = 1024;
hop   = nseg/2;
Tm    = round(2*Fs);                    % stationary block size
step  = round(Fs/4);                    % step between blocks
nfreq = 2;                              % spectral peaks to use
ntgt  = 1;                              % number of targets
if Tm < N*hop + nseg, Tm = N*hop + nseg; end
num_seg  = fix((Tm - nseg)/hop) + 1;
num_blks = fix((MM - Tm)/step) + 1;
if num_blks < 1, error('The recording is shorter than one block.'); end

angle_step = pi/180;
th   = 0:angle_step:2*pi - angle_step;
ring = 2*pi*(0:N-2)'/(N-1);
tau  = [zeros(1,numel(th)); r/c*cos(repmat(th,N-1,1) - repmat(ring,1,numel(th)))];
wind = 0.5 - 0.5*cos(2*pi*(0:nseg-1)'/nseg);

Pn = zeros(num_blks,numel(th));
for kk = 1:num_blks
    Y = zeros(nfft,N,num_seg);
    for k = 1:num_seg
        seg = data((kk-1)*step + (k-1)*hop + (1:nseg),:);
        seg = seg - repmat(mean(seg),nseg,1);
        Y(:,:,k) = fft(repmat(wind,1,N).*seg,nfft);
    end
    pk = spec_pksearch(mean(mean(abs(Y).^2,3),2)/nfft^2,nfreq,nfft,Fs);
    for n = 1:numel(pk)
        X = reshape(Y(pk(n),:,:),N,num_seg);
        [U,~,~] = svd(X*X'/num_seg);            % one covariance per frequency
        Un = U(:,ntgt+1:end);                   % noise subspace
        v  = exp(2i*pi*(pk(n)-1)*Fs/nfft*tau);
        Pn(kk,:) = Pn(kk,:) + 1./(sum(abs(Un'*v).^2,1) + eps);
    end
end
plot_MUSIC_log_wholegram(Pn,1/Fs,angle_step,Tm,Tm-step,40,'Incoherent MUSIC Beamformer Gram')
