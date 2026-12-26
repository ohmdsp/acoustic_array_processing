function [] = Array_MVDR(data,Fs)
% Filename:         Array_MVDR.m
% Author:           D.R.Ohm
%
% Computes and displays minimum variance distortionless response (MVDR)
% bearing-frequency grams for a circular array with the center sensor in
% channel 1.
%
% Needed Files:
%   sound_speed.m
%   plot_MVDR_log_wholegram.m
%==========================================================================

N   = size(data,2);
r   = input('Input radius in meters of circular array (example: 1.85): ');
c   = sound_speed(input('Input air temperature in Celsius (example: 20): '));
Tc  = input('Choose center time in seconds for analysis (example: 25): ');

psd     = 512;
frames  = 3*N;                          % snapshots in the covariance estimate
shift   = 32;                           % short steps, so a passing vehicle does not smear
loading = 0.001;                         % diagonal loading, fraction of power
first   = round(Tc*Fs - (frames - 1)*shift/2 - psd/2);
wind    = 0.5 - 0.5*cos(2*pi*(0:psd-1)'/psd);
if first < 1 || first + (frames - 1)*shift + psd - 1 > size(data,1)
    error('The center time is too close to the start or end of the data.');
end

S = zeros(psd/2,N,frames);
for m = 1:frames
    seg = data(first + (m-1)*shift + (0:psd-1),:);
    F   = fft(repmat(wind,1,N).*seg);
    S(:,:,m) = F(1:psd/2,:);
end

angles = (0:359)*pi/180;
ring   = 2*pi*(0:N-2)'/(N-1);
tau    = [zeros(1,numel(angles)); r/c*cos(repmat(angles,N-1,1) - repmat(ring,1,numel(angles)))];
mvdr   = zeros(psd/2,numel(angles));
for k = 1:psd/2
    X = reshape(S(k,:,:),N,frames);
    R = X*X'/frames;
    R = R + (loading*real(trace(R))/N + eps)*eye(N);
    v = exp(2i*pi*(k-1)*Fs/psd*tau);            % bin k is at (k-1)*Fs/psd Hz
    mvdr(k,:) = 1./real(sum(conj(v).*(R\v),1));
end

plot_MVDR_log_wholegram(mvdr,Fs,1,psd)
