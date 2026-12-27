function [P, t_axis] = Array_STMV(data,Fs)
% Filename:         Array_STMV.m
% Author:           D.R.Ohm
%
% Steered minimum variance (STMV) bearing-time gram for a circular array with
% the center sensor in channel 1.
%
% MVDR needs a covariance matrix at every frequency, and each one needs many
% snapshots. STMV steers all the frequencies toward one bearing first and adds
% them into one matrix. Every frequency then counts as a snapshot, so a short
% window is enough. This suits a vehicle that is moving. It is a wideband
% method, and it needs no first guess of the bearing.
%
%   P(b) = 1 / (1' * inv(Rs(b)) * 1),   1 is a vector of ones
%
% Reference:
%   J. Krolik and D. Swingler, "Multiple broad-band source location using
%   steered covariance matrices," IEEE Trans. Acoustics, Speech, and Signal
%   Processing, vol. 37, no. 10, pp. 1481-1494, 1989.
%
% Needed Files:
%   sound_speed.m, steered_covariance.m
%   plot_MUSIC_log_wholegram.m
%==========================================================================
N = size(data,2);
r = input('Input radius in meters of circular array (example: 1.85): ');
c = sound_speed(input('Input air temperature in Celsius (example: 20): '));
band(1) = input('Enter lowest frequency to use in Hz (example: 40): ');
band(2) = input('Enter highest frequency to use in Hz (example: 200): ');
seglen  = input('Enter analysis window length in seconds (example: 1): ');
step    = seglen/2;
loading = 0.01;                         % diagonal loading, fraction of power

[Rs,t_axis] = steered_covariance(data,Fs,r,c,band,seglen,step,false);
P = zeros(360,numel(t_axis));  e = ones(N,1);
for w = 1:numel(t_axis)
    for b = 1:360
        R = reshape(Rs(:,b,w),N,N);  R = (R + R')/2;
        R = R + (loading*real(trace(R))/N + realmin)*eye(N);
        P(b,w) = 1/real(e'*(R\e));
    end
end
gram = P./repmat(max(P,[],1),360,1);    % each line has its peak at 0 dB
plot_MUSIC_log_wholegram(sqrt(gram).',1/Fs,pi/180,round(seglen*Fs),round((seglen-step)*Fs),10,'STMV Beamformer Gram')
end
