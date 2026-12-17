function [hijo1, hijo2] = cruce_un_punto(padre1, padre2, param)
%CRUCE_UN_PUNTO Cruce en un punto sobre los cromosomas de 16 genes.
%
%   [hijo1, hijo2] = cruce_un_punto(padre1, padre2, param)
%
%   Elige un punto de corte c al azar (1..15) e intercambia las colas:
%       hijo1 = [padre1(1:c), padre2(c+1:end)]
%       hijo2 = [padre2(1:c), padre1(c+1:end)]
%   Los hijos se reparan (pueden quedar con 0 o 2 simbolos '&').
%
%   ENTRADAS
%     padre1, padre2 : vectores 1 x 16.
%     param          : struct (para reparar_individuo).
%
%   SALIDAS
%     hijo1, hijo2 : hijos validos.

    nGenes = numel(padre1);
    c = randi(nGenes - 1);

    hijo1 = [padre1(1:c), padre2(c+1:end)];
    hijo2 = [padre2(1:c), padre1(c+1:end)];

    hijo1 = reparar_individuo(hijo1, param);
    hijo2 = reparar_individuo(hijo2, param);
end
