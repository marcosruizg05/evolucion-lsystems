function d = distancia_edicion(a, b)
%DISTANCIA_EDICION Distancia de Levenshtein entre dos reglas.
%
%   d = distancia_edicion(a, b)
%
%   Numero minimo de sustituciones, inserciones y borrados de un simbolo
%   para convertir la regla 'a' en la regla 'b'.
%
%   EJEMPLO
%     distancia_edicion('F+F--F+F', 'F+F-F-F+F')   % -> 1

    na = numel(a);  nb = numel(b);
    M = zeros(na + 1, nb + 1);
    M(:, 1) = 0:na;
    M(1, :) = 0:nb;
    for i = 1:na
        for j = 1:nb
            coste = double(a(i) ~= b(j));
            M(i+1, j+1) = min([M(i, j+1) + 1, ...      % borrado
                               M(i+1, j) + 1, ...      % insercion
                               M(i, j) + coste]);      % sustitucion
        end
    end
    d = M(end, end);
end
