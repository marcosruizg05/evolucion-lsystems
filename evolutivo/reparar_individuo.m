function genes = reparar_individuo(genes, param)
%REPARAR_INDIVIDUO Convierte cualquier cromosoma en un individuo valido.
%
%   genes = reparar_individuo(genes, param)
%
%   1) Conserva el primer '&' en posicion valida (4..16); si no hay ninguno,
%      coloca uno en una posicion aleatoria.
%   2) Sustituye los demas '&' por simbolos aleatorios (F, + o -).
%   3) Si la regla no tiene ninguna F, cambia un gen al azar por F.
%
%   ENTRADAS
%     genes : vector 1 x 16 con valores 1..4.
%     param : struct con .long_min y .long_max.
%
%   SALIDAS
%     genes : individuo valido (ver es_valido).

    pos_min = param.long_min + 1;     % posicion minima del '&'
    pos_max = param.long_max + 1;     % posicion maxima del '&'

    % 1) Posicion del '&' que se conserva
    posiciones = find(genes == 4);
    validas = posiciones(posiciones >= pos_min & posiciones <= pos_max);
    if ~isempty(validas)
        posFin = validas(1);
    else
        posFin = randi([pos_min, pos_max]);
    end

    % 2) Un unico '&'
    sobrantes = posiciones(posiciones ~= posFin);
    genes(sobrantes) = randi(3, 1, numel(sobrantes));
    genes(posFin) = 4;

    % 3) Al menos una F en la regla
    if ~any(genes(1:posFin-1) == 1)
        genes(randi(posFin - 1)) = 1;
    end
end
