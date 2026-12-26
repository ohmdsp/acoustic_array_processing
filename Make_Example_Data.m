% Filename:         Make_Example_Data.m
%
% Simulates two vehicles passing a seven microphone array and saves the result
% in example.mat, so the toolbox can be tried without a recording.
%
% Radius 1.2 m, 20 degrees Celsius, 2000 samples per second, 60 seconds.
%==========================================================================
addpath(fullfile(fileparts(mfilename('fullpath')),'beamforming'));
Fs  = 2000;
pos = ring_array(6,1.2);
c   = sound_speed(20);
data = sim_vehicle(pos,Fs,60,[-300 60],[10 0],21,1,c) ...
     + sim_vehicle(pos,Fs,60,[200 -90],[-7 0],27,1,c);
data = data + randn(size(data));
save('example.mat','data','Fs','-v7')
disp('Saved example.mat')
