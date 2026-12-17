function dmin = distancia_minima(A, B)
%DISTANCIA_MINIMA Distancia de cada punto de A a su punto mas cercano de B.
%
%   dmin = distancia_minima(A, B)
%
%   Se calcula por bloques de filas de A para limitar la memoria usada.
%
%   ENTRADAS
%     A : NA x 2 puntos.
%     B : NB x 2 puntos.
%
%   SALIDAS
%     dmin : NA x 1, distancia euclidea de cada punto de A al mas cercano de B.

    tam_bloque = 1000;
    NA   = size(A, 1);
    dmin = zeros(NA, 1);
    Bx = B(:, 1)';
    By = B(:, 2)';

    for ini = 1:tam_bloque:NA
        fin = min(NA, ini + tam_bloque - 1);
        d2 = (A(ini:fin, 1) - Bx).^2 + (A(ini:fin, 2) - By).^2;   % bloque x NB
        dmin(ini:fin) = sqrt(min(d2, [], 2));
    end
end
