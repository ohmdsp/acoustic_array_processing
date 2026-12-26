function P = beam_pattern(pos, look, bearing, f, c)
%BEAM_PATTERN  Response in dB at each bearing for a beam pointed at look.
w = steering(pos, look, f, c)/size(pos, 1);
P = 20*log10(max(abs(w'*steering(pos, bearing, f, c)), 1e-6));
end
