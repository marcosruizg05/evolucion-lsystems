function vecinos = vecinos_regla(regla, param)
%VECINOS_REGLA Reglas que se obtienen con un solo cambio (vecindario).
%
%   vecinos = vecinos_regla(regla, param)
%
%   Un vecino se obtiene sustituyendo, insertando o borrando UN simbolo.
%   Solo se devuelven reglas validas (longitud long_min..long_max y al
%   menos una F), sin repetidos y distintas de la original.
%
%   ENTRADAS
%     regla : regla actual (solo F, + y -).
%     param : struct con .long_min y .long_max.
%
%   SALIDAS
%     vecinos : cell (columna) con las reglas vecinas.
%
%   EJEMPLO
%     v = vecinos_regla('F+F', struct('long_min', 3, 'long_max', 15));

    simbolos = 'F+-';
    L = numel(regla);
    vecinos = {};

    % Sustituciones
    for i = 1:L
        for s = simbolos(simbolos ~= regla(i))
            v = regla;  v(i) = s;
            vecinos{end+1, 1} = v; %#ok<AGROW>
        end
    end

    % Inserciones
    if L < param.long_max
        for i = 0:L
            for s = simbolos
                vecinos{end+1, 1} = [regla(1:i), s, regla(i+1:end)]; %#ok<AGROW>
            end
        end
    end

    % Borrados
    if L > param.long_min
        for i = 1:L
            vecinos{end+1, 1} = regla([1:i-1, i+1:end]); %#ok<AGROW>
        end
    end

    % Filtrar: al menos una F, sin repetidos y distintos de la original
    tieneF  = cellfun(@(r) any(r == 'F'), vecinos);
    vecinos = unique(vecinos(tieneF));
    vecinos = vecinos(~strcmp(vecinos, regla));
end
