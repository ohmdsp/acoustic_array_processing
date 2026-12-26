function p = locate(B, t, centers, east, north, t0, c)
%LOCATE  Position of a source from the bearing-time maps of two or more arrays.
%   B{i} and t{i} are outputs of BEARING_TIME for bearings 0:359, and row i of
%   centers is the [east north] position of array i in meters. For each time in
%   t0, every point of the grid is scored by the sum of the logs of the maps.
%   Each map is read when sound made at t0 would reach that array.
[E, N] = meshgrid(east, north);  p = zeros(numel(t0), 2);
for i = 1:numel(B)
    L{i} = log(bsxfun(@rdivide, B{i}, sum(B{i}, 1)));  %#ok<AGROW>
    [b, ~, r] = gps_bearing(E, N, 0, centers(i,:), c);
    row{i} = mod(round(b), 360) + 1;  lag{i} = r/c;    %#ok<AGROW>
end
for k = 1:numel(t0)
    s = 0;
    for i = 1:numel(B)
        dt  = t{i}(2) - t{i}(1);
        col = round((t0(k) + lag{i} - t{i}(1))/dt) + 1;
        col = min(max(col, 1), numel(t{i}));
        s   = s + L{i}(row{i} + 360*(col - 1));
    end
    [~, j] = max(s);  p(k,:) = [E(j) N(j)];
end
end
