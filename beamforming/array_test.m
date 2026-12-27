%ARRAY_TEST  Checks every method against sources with known bearings.
c = sound_speed(20);  fs = 2000;  T = 4;  brg = 0:359;
rand('seed', 1);  randn('seed', 1); %#ok<RAND>
opt = struct('band', [40 140], 'block', T);
for a = {ring_array(6, 1.2), ring_array(7, 1.85)}
    pos = a{1};  f = [55 85 120];  t = (0:T*fs-1)'/fs;
    for truth = [0 37 70 181 299]
        b = truth*pi/180;  tau = (pos*[sin(b); cos(b)]/c).';  x = zeros(numel(t), size(pos,1));
        for k = 1:3, x = x + cos(2*pi*f(k)*bsxfun(@plus, t, tau) + k); end
        y = x + 0.5*randn(size(x));
        for m = {'cbf', 'phat', 'mvdr', 'music', 'stmv'}
            [~, ~, pk] = bearing_time(y, fs, pos, brg, c, m{1}, setfield(opt, 'nfreq', 6)); %#ok<SFLD>
            err = abs(mod(pk - truth + 180, 360) - 180);
            assert(err <= 2, sprintf('%s missed %d by %d degrees', m{1}, truth, err));
        end
        s = steer_beam(x, fs, pos, truth, c);  mid = 200:numel(s)-200;   % beam keeps the signal
        assert(max(abs(s(mid) - x(mid,1))) < 0.02);
    end
end
% Two arrays, 500 m apart, find the position of a vehicle between them
pos = ring_array(6, 1.2);  ctr = [0 0; 0 -500];  o = struct('band', [40 140], 'block', 1);
for i = 1:2
    x = sim_vehicle(pos, fs, 40, [100 -100] - ctr(i,:), [0 -8], 21, 1, c);
    [B{i}, tb{i}] = bearing_time(x + 0.3*randn(size(x)), fs, pos, brg, c, 'mvdr', o); %#ok<SAGROW>
end
t0 = 5:5:35;  p = locate(B, tb, ctr, -300:5:300, -600:5:100, t0, c);
assert(max(sqrt(sum((p - [100*ones(7,1), -100 - 8*t0']).^2, 2))) < 25);
disp('All checks passed.')
