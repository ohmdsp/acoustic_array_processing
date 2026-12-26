function c = sound_speed(temp_c)
% Speed of sound in dry air (m/s) at a temperature in Celsius.
c = 331.3*sqrt(1 + temp_c/273.15);
