%ARRAY_DEMO  Two simulated vehicles passing a seven microphone array.
rand('seed', 3);  randn('seed', 3); %#ok<RAND>
c = sound_speed(20);  fs = 2000;  T = 60;  brg = 0:359;
pos = ring_array(6, 1.2);
[x1, b1] = sim_vehicle(pos, fs, T, [-300  60], [ 10 0], 21, 1.0, c);
[x2, b2] = sim_vehicle(pos, fs, T, [ 200 -90], [ -7 0], 27, 1.0, c);
x = x1 + x2 + 1.0*randn(size(x1));
opt = struct('band', [40 140], 'block', 1, 'step', 0.5);
names = {'cbf', 'mvdr', 'music'};  opt.nsrc = 2;
figure
for k = 1:3
    [B, t, pk] = bearing_time(x, fs, pos, brg, c, names{k}, opt);
    subplot(3, 1, k)
    imagesc(t, brg, 10*log10(bsxfun(@rdivide, B, max(B))), [-10 0]);  axis xy;  hold on
    plot((0:numel(b1)-1)/fs, b1, 'w:', (0:numel(b2)-1)/fs, b2, 'w:')
    title(upper(names{k}));  ylabel('Bearing (degrees)');  colorbar
end
xlabel('Time (s)')
