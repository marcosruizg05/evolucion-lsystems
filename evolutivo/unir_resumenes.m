function [r, res] = unir_resumenes(r1, res1, r2, res2)
%UNIR_RESUMENES Une los resultados de dos tandas de semillas del mismo experimento.
%
%   [r, res] = unir_resumenes(r1, res1, r2, res2)
%
%   Concatena los campos con una fila por semilla y recalcula la tasa de
%   exito. Sirve para ampliar un experimento con mas semillas.
%
%   ENTRADAS
%     r1, res1 : resumen y resultados de la primera tanda (ejecutar_semillas).
%     r2, res2 : idem de la segunda tanda.
%
%   SALIDAS
%     r, res   : resumen y resultados unidos.

    nS1 = numel(r1.semillas);
    r = r1;
    campos = fieldnames(r1);
    for i = 1:numel(campos)
        c = campos{i};
        if isfield(r2, c) && size(r1.(c), 1) == nS1 && ~strcmp(c, 'tasa_exito')
            r.(c) = [r1.(c); r2.(c)];
        end
    end
    r.tasa_exito = 100 * mean(r.exito);
    res = [res1(:); res2(:)];
end
