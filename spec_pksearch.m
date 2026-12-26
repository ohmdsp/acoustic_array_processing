function pk = spec_pksearch(Y,nfreq,nfft,Fs) %#ok<INUSD>
% Author:           D.R.Ohm
%
% Finds the strongest peaks in a power spectrum. Only one peak is taken from
% each resolution window.
%
% Y     - input power spectrum (nfft values, linear)
% nfreq - number of peaks to find
% nfft  - FFT size used to compute the power spectrum
% Fs    - sample frequency (not used, kept for older scripts)
% pk    - bin numbers of the peaks, strongest first. The frequency of a peak
%         is (pk-1)*Fs/nfft. There can be fewer than nfreq of them.
%==========================================================================
Y = Y(1:nfft/2);  Y = Y(:);
guard = max(2,round(nfft/256));         % bins blocked on each side of a peak
is_pk = [false; Y(2:end-1) >= Y(1:end-2) & Y(2:end-1) > Y(3:end); false];
Y(~is_pk) = -inf;
Y(1:guard) = -inf;                      % skip DC
pk = [];
while numel(pk) < nfreq
    [m,i] = max(Y);
    if m == -inf, break; end
    pk(end+1,1) = i; %#ok<AGROW>
    Y(max(1,i-guard):min(end,i+guard)) = -inf;
end
end
