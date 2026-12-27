function [B, t, pk] = bearing_time(x, fs, pos, bearing, c, method, opt)
%BEARING_TIME  Wideband power against bearing and time.
%   Each frequency is processed by itself and then combined, so loud and quiet
%   frequencies count the same. pk is the bearing of the strongest peak.
%   opt.band   [low high] in Hz ([40 200])      opt.nfft   FFT length (512)
%   opt.block  seconds per output line (2)      opt.step   seconds between lines (1)
%   opt.nfreq  use only this many of the strongest frequencies (all)
%   opt.load, opt.nsrc  see BEAM_MAP
%   method is one of those in BEAM_MAP, or 'stmv' (see STMV)
if nargin < 7, opt = struct; end
d = struct('band', [40 200], 'nfft', 512, 'block', 2, 'step', 1, 'nfreq', inf);
for n = fieldnames(d)', if ~isfield(opt, n{1}), opt.(n{1}) = d.(n{1}); end, end
nb = round(opt.block*fs);  ns = round(opt.step*fs);
nt = floor((size(x,1) - nb)/ns) + 1;
B  = zeros(numel(bearing), nt);  t = ((0:nt-1)*ns + nb/2)/fs;  pk = zeros(1, nt);
for k = 1:nt
    [S, f] = snapshots(x((k-1)*ns + (1:nb), :), fs, opt.nfft);
    use = find(f >= opt.band(1) & f <= opt.band(2));
    pw  = mean(mean(abs(S(use,:,:)).^2, 3), 2);
    if opt.nfreq < numel(use)
        [~, ord] = sort(pw, 'descend');  use = use(ord(1:opt.nfreq));
        pw = pw(ord(1:opt.nfreq));
    end
    if strcmpi(method, 'stmv')
        B(:,k) = stmv(S(use,:,:), f(use), pos, bearing, c, opt);
        [~, i] = max(B(:,k));  pk(k) = bearing(i);  continue
    end
    P = beam_map(S(use,:,:), f(use), pos, bearing, c, method, opt);
    if strcmpi(method, 'music')
        B(:,k) = 1./mean(1./P, 2);
    elseif strcmpi(method, 'phat')
        B(:,k) = mean(P, 2);
    else
        B(:,k) = mean(bsxfun(@rdivide, P, pw.'), 2);
    end
    [~, i] = max(B(:,k));  pk(k) = bearing(i);
end
end
