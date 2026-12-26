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
        for m = {'cbf', 'phat', 'mvdr', 'music'}
            [~, ~, pk] = bearing_time(y, fs, pos, brg, c, m{1}, setfield(opt, 'nfreq', 6)); %#ok<SFLD>
            err = abs(mod(pk - truth + 180, 360) - 180);
            assert(err <= 2, sprintf('%s missed %d by %d degrees', m{1}, truth, err));
        end
        s = steer_beam(x, fs, pos, truth, c);  mid = 200:numel(s)-200;   % beam keeps the signal
        assert(max(abs(s(mid) - x(mid,1))) < 0.02);
    end
end
disp('All checks passed.')
