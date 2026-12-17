function ok = es_valido(genes, longitud_cromosoma)
%ES_VALIDO Comprueba si un individuo cumple las restricciones.
%
%   ok = es_valido(genes)
%   ok = es_valido(genes, longitud_cromosoma)
%
%   Un individuo es valido si tiene 16 genes con valores 1..4, exactamente
%   un '&' (4) en una posicion entre 4 y 16 (regla de 3 a 15 simbolos) y al
%   menos una F (1) en la regla.

    if nargin < 2; longitud_cromosoma = 16; end

    ok = numel(genes) == longitud_cromosoma ...
         && all(ismember(genes, 1:4)) ...
         && sum(genes == 4) == 1;
    if ~ok; return; end

    posFin = find(genes == 4, 1);
    ok = posFin >= 4 && posFin <= longitud_cromosoma ...
         && any(genes(1:posFin-1) == 1);
end
