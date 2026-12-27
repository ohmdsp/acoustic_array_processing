function P = stmv(S, f, pos, bearing, c, opt)
%STMV  Steered minimum variance, a wideband beamformer.
%   S and f are the output of SNAPSHOTS. For each bearing, every frequency is
%   steered to that bearing and added into one covariance matrix. Each frequency
%   counts as a snapshot, so a short recording is enough.
%   opt.load  diagonal loading as a fraction of the average power (0.01)
%
%   J. Krolik and D. Swingler, "Multiple broad-band source location using steered
%   covariance matrices," IEEE Trans. ASSP, vol. 37, no. 10, pp. 1481-1494, 1989.
if nargin < 6 || ~isfield(opt, 'load'), opt.load = 0.01; end
[nf, N, K] = size(S);  P = zeros(numel(bearing), 1);  R = zeros(N, N, nf);
for k = 1:nf, X = reshape(S(k,:,:), N, K);  R(:,:,k) = X*X'/K; end
for k = 1:nf, V(:,:,k) = steering(pos, bearing, f(k), c); end      %#ok<AGROW>
for b = 1:numel(bearing)
    D  = reshape(V(:,b,:), N, nf);
    Rs = zeros(N);
    for k = 1:nf, Rs = Rs + (conj(D(:,k))*D(:,k).').*R(:,:,k); end
    Rs = Rs + (opt.load*real(trace(Rs))/N + realmin)*eye(N);
    P(b) = 1/real(sum(sum(inv(Rs))));
end
end
