function [] = Array_BTR(data,Fs)
% Filename:         Array_BTR.m
% Author:           D.R.Ohm
%
% Computes and displays bearing-time grams for a circular array using delay
% and sum in the time domain. Assumes the center sensor is channel 1 and the
% ring starts at channel 2.
%
% Bearings point toward the source and run from -180 to 180 degrees. The
% offset is the bearing of channel 2. It is added to every bearing.
%
% Needed Files:
%   blockinterp.m, sound_speed.m
%   plot_BTR_log_wholegram.m
%   plot_BTR_linear_normgram.m
%==========================================================================

N   = size(data,2);
phi = 2*pi/(N-1);                       % angle between ring sensors (rad)
r   = input('Input radius in meters of circular array (example: 1.85): ');
c   = sound_speed(input('Input air temperature in Celsius (example: 20): '));

interp_factor = 2;
Ts = 1/(Fs*interp_factor);
x  = zeros(interp_factor*size(data,1),N);
for k = 1:N
    x(:,k) = blockinterp(data(:,k),interp_factor);
end
M = size(x,1);

offset     = input('Enter offset (in degrees) for bearing plots: ');
angle_step = 4.5;                       % degrees
b_axis     = -180:angle_step:180;       % bearings that are plotted
max_delay  = ceil(r/c/Ts) + 1;          % largest delay in samples
center     = (1 + max_delay:M - max_delay)';

seg_size = input('Enter # of samples in analysis interval duration (example: 2048): ');
overlap  = input('Enter overlap (# samples) between analysis intervals (example: 512): ');
shift    = seg_size - overlap;
num_segs = fix((numel(center) - seg_size)/shift) + 1;
if num_segs < 1, error('The recording is shorter than one analysis interval.'); end

btr_energy = zeros(numel(b_axis),num_segs);
for ib = 1:numel(b_axis)
    th  = (b_axis(ib) - offset)*pi/180; % bearing relative to channel 2
    sum_beam = x(center,1);
    for i = 2:N
        % A sensor nearer the source hears it early, so read it early.
        n_delay  = -round(r/c*cos(th - (i-2)*phi)/Ts);
        sum_beam = sum_beam + x(center + n_delay,i);
    end
    e = [0; cumsum(sum_beam.^2)];
    first = (0:num_segs-1)*shift + 1;
    btr_energy(ib,:) = (e(first + seg_size) - e(first)).'/seg_size;
end
t_axis = (max_delay + (0:num_segs-1)*shift + seg_size/2)*Ts;   % center times

disp(' Plot Selection:  1--Log Whole Gram , 2--Line-Normalized Linear Gram ');
source = input('Enter plot type selection: ');
if source == 1
    plot_BTR_log_wholegram(btr_energy,b_axis,t_axis)
else
    plot_BTR_linear_normgram(btr_energy,b_axis,t_axis)
end
