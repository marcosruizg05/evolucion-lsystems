function D = evaluar_fitness(regla, angulo, objetivo, param, cache)
%EVALUAR_FITNESS Funcion objetivo de un individuo (a MINIMIZAR).
%
%   D = evaluar_fitness(regla, angulo, objetivo, param)
%   D = evaluar_fitness(regla, angulo, objetivo, param, cache)
%
%   Dibuja el fractal de la regla y calcula su distancia a la forma
%   objetivo (metrica_fitness). Si se pasa una cache, las reglas ya
%   evaluadas no se recalculan.
%
%   ENTRADAS
%     regla    : regla del individuo (solo F, + y -).
%     angulo   : angulo de giro en grados.
%     objetivo : struct de forma_objetivo.
%     param    : struct de parametros.
%     cache    : (opcional) containers.Map('KeyType','char','ValueType','double').
%
%   SALIDAS
%     D : valor de la funcion objetivo (0 = dibujo identico al objetivo).
%
%   EJEMPLO
%     param = parametros_por_defecto();
%     obj   = forma_objetivo('koch_cuadrada', struct(), param);
%     cache = containers.Map('KeyType', 'char', 'ValueType', 'double');
%     D = evaluar_fitness('F+F-F+F', 90, obj, param, cache)

    % (un containers.Map vacio devuelve isempty = true, por eso se usa isa)
    usar_cache = nargin >= 5 && isa(cache, 'containers.Map');

    if usar_cache
        clave = sprintf('%s|%g', regla, angulo);
        if isKey(cache, clave)
            D = cache(clave);
            return
        end
    end

    celdas = fractal_a_celdas(regla, angulo, param);
    D = metrica_fitness(celdas, objetivo, param);

    if usar_cache
        cache(clave) = D;              %#ok<NASGU> (containers.Map es un handle)
    end
end
