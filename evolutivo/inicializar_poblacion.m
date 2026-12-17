function poblacion = inicializar_poblacion(param)
%INICIALIZAR_POBLACION Genera la poblacion inicial aleatoria.
%
%   poblacion = inicializar_poblacion(param)
%
%   Para cada individuo se elige la longitud de la regla al azar
%   (uniforme entre long_min y long_max), se rellenan los genes con
%   simbolos aleatorios, se coloca el '&' y se repara.
%
%   ENTRADAS
%     param : struct con .N, .long_min y .long_max.
%
%   SALIDAS
%     poblacion : matriz N x 16 (una fila por individuo).

    nGenes = param.long_max + 1;
    poblacion = zeros(param.N, nGenes);

    for i = 1:param.N
        L = randi([param.long_min, param.long_max]);
        genes = randi(3, 1, nGenes);            % F, + o -
        genes(L + 1) = 4;                       % fin de la regla
        poblacion(i, :) = reparar_individuo(genes, param);
    end
end
