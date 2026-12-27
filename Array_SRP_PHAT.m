function [P, t_axis] = Array_SRP_PHAT(data,Fs)
% Filename:         Array_SRP_PHAT.m
% Author:           D.R.Ohm
%
% Steered response power with phase transform (SRP-PHAT) bearing-time gram for
% a circular array with the center sensor in channel 1.
%
% This is delay and sum on every pair of microphones, with the magnitude of
% each cross spectrum thrown away. Only the phase is kept, and the phase holds
% the delay. All frequencies count the same, so one loud engine tone can't
% take over. Frequencies with only noise also count the same, so choose a band
% where there is signal.
%
%   P(b) = average over pairs m~=n and f of  real( Rmn/|Rmn| * steering )
%
% P is 1 when every pair agrees at every frequency, and near 0 for noise.
%
% References:
%   C. Knapp and G. Carter, "The generalized correlation method for estimation
%   of time delay," IEEE Trans. Acoustics, Speech, and Signal Processing,
%   vol. 24, no. 4, pp. 320-327, 1976.
%   J. DiBiase, "A high-accuracy, low-latency technique for talker localization
%   in reverberant environments using microphone arrays," Ph.D. thesis, Brown
%   University, 2000.
%
% Needed Files:
%   sound_speed.m, steered_covariance.m
%   plot_MUSIC_log_wholegram.m
%==========================================================================
N = size(data,2);
r = input('Input radius in meters of circular array (example: 1.85): ');
c = sound_speed(input('Input air temperature in Celsius (example: 20): '));
band(1) = input('Enter lowest frequency to use in Hz (example: 30): ');
band(2) = input('Enter highest frequency to use in Hz (example: 300): ');
seglen  = input('Enter analysis window length in seconds (example: 1): ');
step    = seglen/2;

[Rs,t_axis] = steered_covariance(data,Fs,r,c,band,seglen,step,true);
pairs = ~eye(N);                        % leave out each microphone with itself
nfreq = real(Rs(1,1,1));                % each of those adds one per frequency
P = reshape(sum(real(Rs(pairs(:),:,:)),1),360,[])/(nfreq*sum(pairs(:)));
gram = max(P,0)./repmat(max(P,[],1),360,1) + eps;
plot_MUSIC_log_wholegram(sqrt(gram).',1/Fs,pi/180,round(seglen*Fs),round((seglen-step)*Fs),10,'SRP-PHAT Beamformer Gram')
end
