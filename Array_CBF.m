function [] = Array_CBF(data,Fs)
% Filename:         Array_CBF.m
% Author:           D.R.Ohm
%
% Computes and displays conventional beamforming (CBF) bearing-frequency
% grams for a circular array with the center sensor in channel 1.
%
% Power is averaged over 16 overlapped windows. (Averaging the complex
% FFTs would cancel most frequencies.)
%
% Needed Files:
%   sound_speed.m
%   plot_CBF_log_wholegram.m
%   plot_CBF_linear_normgram.m
%==========================================================================

N  = size(data,2);
r  = input('Input radius in meters of circular array (example: 1.85): ');
c  = sound_speed(input('Input air temperature in Celsius (example: 20): '));
psd = input('Choose data window length (example: 512): ');
Tc = input('Choose center time in seconds for analysis (example: 25): ');

num_shift  = 16;
shift      = 32;                         % short steps, so a passing vehicle does not smear
first      = round(Tc*Fs) - (num_shift - 1)*shift/2 - psd/2;
wind       = 0.5 - 0.5*cos(2*pi*(0:psd-1)'/psd);
if first < 1 || first + (num_shift - 1)*shift + psd - 1 > size(data,1)
    error('The center time is too close to the start or end of the data.');
end

S = zeros(psd/2,N,num_shift);
for m = 1:num_shift
    seg = data(first + (m-1)*shift + (0:psd-1),:);
    F   = fft(repmat(wind,1,N).*seg);
    S(:,:,m) = F(1:psd/2,:);
end

angle_step = 1;
angles = (0:angle_step:359)*pi/180;
ring   = 2*pi*(0:N-2)'/(N-1);
tau    = [zeros(1,numel(angles)); r/c*cos(repmat(angles,N-1,1) - repmat(ring,1,numel(angles)))];
cbf    = zeros(psd/2,numel(angles));
for k = 1:psd/2
    v = exp(2i*pi*(k-1)*Fs/psd*tau);            % bin k is at (k-1)*Fs/psd Hz
    X = reshape(S(k,:,:),N,num_shift);
    cbf(k,:) = mean(abs(X.'*conj(v)).^2,1)/N^2;
end

disp(' Plot Selection:  1--Log Whole Gram , 2--Line-Normalized Linear Gram ');
source = input('Enter number of data source choice (example: 1): ');
if source == 1
    plot_CBF_log_wholegram(cbf,Fs,angle_step,psd)
elseif source == 2
    plot_CBF_linear_normgram(cbf,Fs,angle_step,psd)
end
