function [xspect, xsp2] = Array_MUSIC_coh(data,fsamp)
% Filename:         Array_MUSIC_coh.m
% Author:           D.R.Ohm
%
% Wideband MUSIC bearing-time gram for a circular array with the center
% sensor in channel 1. Uses the strongest frequencies in the recording.
%
% Each frequency has its own covariance matrix, and the noise subspace
% projections are added. This is INCOHERENT wideband MUSIC. The coherent
% method would first focus all frequencies into one covariance matrix. The
% file name is kept so that older scripts still work.
%
% xspect  sum of the MUSIC spectra
% xsp2    one over the sum of the projections (this one is plotted)
%
% Needed Files:
%   sound_speed.m
%   plot_cohMUSIC_gram.m
%==========================================================================

[nsamp,nchan] = size(data);
arrad = input('Input radius in meters of circular array (example: 1.85): ');
cee   = sound_speed(input('Input air temperature in Celsius (example: 20): '));

lenblock = 128;                         % FFT length
nsnap    = 2*nchan;                     % snapshots in each covariance
nfreq    = 4;                           % number of frequencies to use
ntgt     = 1;                           % number of targets
ncov     = floor(nsamp/lenblock/nsnap); % number of output lines
nblock   = ncov*nsnap;
if ncov < 1, error('The recording is too short.'); end

NPHI = 360;
phi  = 2*pi*(0:NPHI-1)'/NPHI;
ring = 2*pi*(0:nchan-2)/(nchan-1);
tdelay = [zeros(NPHI,1), arrad/cee*cos(repmat(phi,1,nchan-1) - repmat(ring,NPHI,1))];

% Windowed FFTs of every channel
wind = 0.5 - 0.5*cos(2*pi*(0:lenblock-1)'/lenblock);
F = zeros(lenblock,nblock,nchan);
for ii = 1:nchan
    yy = reshape(data(1:nblock*lenblock,ii),lenblock,nblock);
    F(:,:,ii) = fft(repmat(wind,1,nblock).*yy);
end

% Locate the strongest frequencies
pwr = sum(sum(abs(F).^2,3),2);
[~,isort] = sort(pwr(2:lenblock/2),'descend');
idxfreq = 1 + isort(1:nfreq)';

xspect = zeros(NPHI,ncov);
xacc   = zeros(NPHI,ncov);
for ifreq = idxfreq
    asteer = exp(-2i*pi*fsamp*(ifreq-1)/lenblock*tdelay);   % conjugated steering vectors
    zz = reshape(F(ifreq,:,:),nblock,nchan).';
    zz = zz./repmat(sqrt(sum(abs(zz).^2,2)) + eps,1,nblock); % equal channel power
    for ii = 1:ncov
        aa = zz(:,(ii-1)*nsnap + (1:nsnap));
        rr = aa*aa';
        [uu,lam] = eig((rr + rr')/2);
        [~,order] = sort(real(diag(lam)));                  % smallest first
        bb = asteer*uu(:,order(1:nchan-ntgt));
        p  = sum(abs(bb).^2,2);
        xspect(:,ii) = xspect(:,ii) + 1./(eps + p);
        xacc(:,ii)   = xacc(:,ii) + p;
    end
end
xsp2 = 1./(eps + xacc);
plot_cohMUSIC_gram(xsp2,1/fsamp,nblock,lenblock,ncov)
