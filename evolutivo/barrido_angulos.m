function res = barrido_angulos(objetivo, param, ks, semilla, parada_exacta)
%BARRIDO_ANGULOS Ejecuta el evolutivo con cada angulo de un conjunto y elige el mejor.
%
%   res = barrido_angulos(objetivo, param, ks, semilla)
%   res = barrido_angulos(objetivo, param, ks, semilla, parada_exacta)
%
%   Para cada k de ks ejecuta el evolutivo con el angulo 360/k (todos con
%   la misma semilla) y devuelve el angulo y la regla con menor D.
%   Con parada_exacta = true, si una ejecucion obtiene D = 0 no se prueban
%   los angulos restantes (quedan como NaN).
%
%   ENTRADAS
%     objetivo      : struct de forma_objetivo.
%     param         : parametros (param.angulo y param.angulo_evolutivo se ignoran).
%     ks            : vector de enteros k (angulos 360/k), p.ej. 3:12.
%     semilla       : semilla aleatoria.
%     parada_exacta : (opcional) por defecto false.
%
%   SALIDAS
%     res : struct con
%        .ks, .angulos  : angulos del conjunto
%        .D             : mejor D obtenida con cada angulo (NaN si no se ejecuto)
%        .reglas        : mejor regla obtenida con cada angulo
%        .tiempos       : segundos de cada ejecucion
%        .mejor_angulo, .mejor_regla, .mejor_D : el elegido (menor D)
%        .exacta        : true si se encontro una solucion exacta
%        .tiempo        : tiempo total del barrido
%        .resultados    : cell con el resultado completo de cada angulo

    if nargin < 5; parada_exacta = false; end

    param.angulo_evolutivo = false;
    nK = numel(ks);
    res.ks      = ks(:)';
    res.angulos = 360 ./ res.ks;
    res.D       = nan(1, nK);
    res.reglas  = cell(1, nK);
    res.tiempos = nan(1, nK);
    res.resultados = cell(1, nK);

    t = tic;
    for i = 1:nK
        param.angulo = res.angulos(i);
        rng(semilla);
        r = algoritmo_evolutivo(objetivo, param);
        res.D(i)       = r.mejor_D;
        res.reglas{i}  = r.mejor_regla;
        res.tiempos(i) = r.tiempo;
        res.resultados{i} = r;
        if parada_exacta && r.mejor_D <= param.tolerancia
            break                       % solucion exacta: no puede mejorarse
        end
    end
    res.tiempo = toc(t);

    [res.mejor_D, imej] = min(res.D);   % min ignora los NaN (angulos no ejecutados)
    res.mejor_angulo = res.angulos(imej);
    res.mejor_regla  = res.reglas{imej};
    res.exacta       = res.mejor_D <= param.tolerancia;
end
