function [k, sigma] = mutacion_angulo(k, sigma, param)
%MUTACION_ANGULO Mutacion autoadaptativa del angulo (angulo evolutivo).
%
%   [k, sigma] = mutacion_angulo(k, sigma, param)
%
%   El angulo de giro es 360/k. Con probabilidad param.p_mut_angulo:
%       sigma' = sigma * exp(tau * N(0,1))
%       k'     = round(k + sigma' * N(0,1))
%   limitando sigma a [sigma_min, sigma_max] y k a [k_min, k_max].
%
%   ENTRADAS / SALIDAS
%     k, sigma : genes de angulo del individuo.
%     param    : struct con .p_mut_angulo, .tau, .sigma_min, .sigma_max,
%                .k_min y .k_max.

    if rand >= param.p_mut_angulo
        return
    end

    sigma = sigma * exp(param.tau * randn);
    sigma = min(max(sigma, param.sigma_min), param.sigma_max);

    k = round(k + sigma * randn);
    k = min(max(k, param.k_min), param.k_max);
end
