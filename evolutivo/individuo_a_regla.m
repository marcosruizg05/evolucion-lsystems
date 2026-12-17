function [regla, L] = individuo_a_regla(genes)
%INDIVIDUO_A_REGLA Traduce el cromosoma de un individuo a la regla del L-system.
%
%   [regla, L] = individuo_a_regla(genes)
%
%   Codificacion: 16 genes con valores 1 = 'F', 2 = '+', 3 = '-', 4 = '&'.
%   La regla son los genes anteriores al '&' (fin de regla); los posteriores
%   no se usan.
%
%   ENTRADAS
%     genes : vector 1 x 16 (individuo valido).
%
%   SALIDAS
%     regla : regla efectiva (solo F, + y -).
%     L     : longitud de la regla (3..15).
%
%   EJEMPLO
%     individuo_a_regla([1 2 1 3 3 3 1 1 2 1 4 1 1 2 2 1])   % -> 'F+F---FF+F'

    simbolos = 'F+-&';
    posFin = find(genes == 4, 1);
    L = posFin - 1;
    regla = simbolos(genes(1:L));
end
