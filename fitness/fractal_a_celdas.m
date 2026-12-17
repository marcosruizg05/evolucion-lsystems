function [celdas, x, y] = fractal_a_celdas(regla, angulo, param)
%FRACTAL_A_CELDAS Regla -> cadena S -> dibujo -> normalizar -> celdas ocupadas.
%
%   [celdas, x, y] = fractal_a_celdas(regla, angulo, param)
%
%   Encadena lsys_expandir, lsys_coordenadas, normalizar_puntos y
%   rasterizar_dibujo. Se usa tanto para los individuos como para las
%   formas objetivo definidas por una regla.
%
%   ENTRADAS
%     regla  : regla del L-system (solo F, + y -).
%     angulo : angulo de giro en grados.
%     param  : (opcional) struct con .axioma ('F+F+F'), .longitud (10000)
%              y .G (64).
%
%   SALIDAS
%     celdas : K x 2 con los centros de las celdas ocupadas.
%     x, y   : vertices normalizados del dibujo (para dibujarlo).

    if nargin < 3; param = struct(); end
    if ~isfield(param, 'axioma');   param.axioma   = 'F+F+F'; end
    if ~isfield(param, 'longitud'); param.longitud = 10000;   end
    if ~isfield(param, 'G');        param.G        = 64;      end

    S      = lsys_expandir(regla, param.axioma, param.longitud);
    [x, y] = lsys_coordenadas(S, angulo);
    [x, y] = normalizar_puntos(x, y);
    celdas = rasterizar_dibujo(x, y, param.G);
end
