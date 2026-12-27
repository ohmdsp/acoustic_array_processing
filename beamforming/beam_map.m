function P = beam_map(S, f, pos, bearing, c, method, opt)
%BEAM_MAP  Power against bearing and frequency.
%   P = beam_map(S, f, pos, bearing, c, method, opt) uses the output of SNAPSHOTS.
%   method:  'cbf'    conventional (delay and sum)
%            'phat'   SRP-PHAT: conventional, using only the phase between microphones
%            'mvdr'   minimum variance distortionless response (Capon)
%            'music'  MUSIC pseudospectrum. It is not a power.
%   opt.load  diagonal loading as a fraction of the average power (0.01)
%   opt.nsrc  number of sources for MUSIC (1)
if nargin < 7, opt = struct; end
if ~isfield(opt, 'load'), opt.load = 0.01; end
if ~isfield(opt, 'nsrc'), opt.nsrc = 1; end
[nf, N, K] = size(S);
P = zeros(numel(bearing), nf);
for k = 1:nf
    X = reshape(S(k,:,:), N, K);
    R = X*X'/K;                                     % spatial covariance
    p = real(trace(R))/N;
    if p <= 0, continue; end
    V = steering(pos, bearing, f(k), c);
    switch lower(method)
        case 'cbf'
            q = real(sum(conj(V).*(R*V), 1))/N^2;
        case 'phat'
            q = real(sum(conj(V).*((R./max(abs(R), eps*p))*V), 1))/N^2;
        case 'mvdr'
            q = 1./real(sum(conj(V).*((R + opt.load*p*eye(N))\V), 1));
        case 'music'
            [U, D]   = eig((R + R')/2);
            [~, ord] = sort(real(diag(D)), 'descend');
            Un = U(:, ord(opt.nsrc+1:end));         % noise subspace
            q  = N./sum(abs(Un'*V).^2, 1);
        otherwise
            error('Unknown method: %s', method);
    end
    P(:,k) = q(:);
end
end
