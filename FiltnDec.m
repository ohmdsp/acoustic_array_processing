function [yy,Fs_out] = FiltnDec(data,Fs_in,Fs_out)
% Filename:         FiltnDec.m
% Author:           D.R.Ohm
%
% Filters array data and lowers its sample rate. The low pass filter prevents
% aliasing, and the high pass filter removes wind noise below about 20 Hz.
%
%   [yy,Fs] = FiltnDec(data,8000,2000);
%
% data    - array data in form X(data,channel)
% Fs_in   - sample rate of data
% Fs_out  - new sample rate. Fs_in must be a whole multiple of it.
%==========================================================================
M = Fs_in/Fs_out;
if M ~= round(M), error('Fs_in must be a whole multiple of Fs_out.'); end
yy = fir_filter(data,Fs_in,0.4*Fs_out,0.1*Fs_out);      % low pass
yy = yy(1:M:end,:);
yy = yy - fir_filter(yy,Fs_out,15,15);                  % high pass
