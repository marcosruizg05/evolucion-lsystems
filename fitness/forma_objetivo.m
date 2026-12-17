function objetivo = forma_objetivo(tipo, opciones, param)
%FORMA_OBJETIVO Crea la forma objetivo que el algoritmo evolutivo debe imitar.
%
%   objetivo = forma_objetivo(tipo)
%   objetivo = forma_objetivo(tipo, opciones, param)
%
%   Genera el contorno de la forma objetivo, lo lleva a la rejilla GxG y
%   precalcula el mapa de distancias a la forma.
%
%   TIPOS DISPONIBLES
%   1) Fractal de una regla conocida, con el axioma F+F+F y S de 10000:
%        'koch_cuadrada'   : regla F+F-F-F+F, 90 grados
%        'koch_triangular' : regla F-F++F-F,  60 grados
%        'regla'           : cualquier regla: opciones.regla y opciones.angulo
%   2) Formas geometricas:
%        'triangulo', 'cuadrado', 'hexagono', 'estrella', 'circulo', 'corazon'
%   3) Fractales clasicos dibujados con su propio L-system:
%        'minkowski' : isla de Minkowski (axioma F+F+F+F, 90 grados, nivel 2)
%        'copo_koch' : copo de nieve de Koch (axioma F++F++F, 60 grados, nivel 3)
%
%   ENTRADAS
%     tipo     : char con el tipo de forma (ver arriba).
%     opciones : (opcional) struct; solo se usa con tipo 'regla'.
%     param    : (opcional) struct con .axioma, .longitud y .G.
%
%   SALIDAS
%     objetivo : struct con los campos
%        .nombre    : texto descriptivo
%        .G         : resolucion de la rejilla
%        .celdas    : K x 2, centros de las celdas ocupadas por la forma
%        .mapa_dist : G x G, distancia desde el centro de CADA celda de la
%                     rejilla hasta la celda de la forma mas cercana
%        .x, .y     : puntos normalizados de la forma (solo para dibujarla)
%
%   EJEMPLO
%     obj = forma_objetivo('estrella');

    if nargin < 2 || isempty(opciones); opciones = struct(); end
    if nargin < 3; param = struct(); end
    if ~isfield(param, 'G'); param.G = 64; end
    G = param.G;
    tipo = lower(tipo);

    switch tipo
        % ---------- 1) Regla conocida con nuestro axioma ----------
        case {'koch_cuadrada', 'koch_triangular', 'regla'}
            switch tipo
                case 'koch_cuadrada';   regla = 'F+F-F-F+F';  ang = 90;
                case 'koch_triangular'; regla = 'F-F++F-F';   ang = 60;
                case 'regla';           regla = opciones.regla;  ang = opciones.angulo;
            end
            [celdas, x, y] = fractal_a_celdas(regla, ang, param);
            nombre = sprintf('Regla %s (%g grados)', regla, ang);

        % ---------- 2) Formas geometricas ----------
        case {'triangulo', 'cuadrado', 'hexagono', 'estrella', 'circulo', 'corazon'}
            [x, y] = contorno_forma(tipo);              % poligonal cerrada
            [x, y] = normalizar_puntos(x, y);
            celdas = rasterizar_dibujo(x, y, G);
            nombre = tipo;

        % ---------- 3) Fractales clasicos (su axioma, expansion completa de nivel n) ----------
        case {'minkowski', 'copo_koch'}
            switch tipo
                case 'minkowski';  ax = 'F+F+F+F';  r = 'F+F-F-FF+F+F-F';  ang = 90;  n = 2;
                case 'copo_koch';  ax = 'F++F++F';  r = 'F-F++F-F';        ang = 60;  n = 3;
            end
            S = ax;
            for it = 1:n
                S = strrep(S, 'F', r);
            end
            [x, y] = lsys_coordenadas(S, ang);
            [x, y] = normalizar_puntos(x, y);
            celdas = rasterizar_dibujo(x, y, G);
            nombre = sprintf('%s (axioma %s, regla %s, %g grados, nivel %d)', ...
                             tipo, ax, r, ang, n);

        otherwise
            error('forma_objetivo:tipoDesconocido', ...
                  'Tipo de forma objetivo desconocido: "%s".', tipo);
    end

    % ---------- Mapa de distancias: celda de la rejilla -> forma ----------
    centros = ((1:G) - 0.5) / G;
    [CX, CY] = meshgrid(centros, centros);          % fila = y, columna = x
    dist = distancia_minima([CX(:), CY(:)], celdas);
    mapa_dist = reshape(dist, G, G);

    objetivo = struct('nombre', nombre, 'G', G, 'celdas', celdas, ...
                      'mapa_dist', mapa_dist, 'x', x, 'y', y);
end

function [x, y] = contorno_forma(tipo)
% Vertices (poligonal cerrada) del contorno de cada forma geometrica.
% El tamano y la posicion no importan (se normaliza despues).
    switch tipo
        case 'triangulo'                 % equilatero, con un vertice arriba
            t = 90 + [0 120 240 360];
            x = cosd(t);  y = sind(t);
        case 'cuadrado'
            x = [0 1 1 0 0];  y = [0 0 1 1 0];
        case 'hexagono'                  % regular
            t = 0:60:360;
            x = cosd(t);  y = sind(t);
        case 'estrella'                  % estrella de 5 puntas (contorno, 10 vertices)
            t = 90 + (0:10) * 36;        % puntas e interiores alternados
            r = repmat([1 0.382], 1, 6);  r = r(1:11);   % 0.382: proporcion del pentagrama
            x = r .* cosd(t);  y = r .* sind(t);
        case 'circulo'
            t = linspace(0, 360, 401);
            x = cosd(t);  y = sind(t);
        case 'corazon'                   % curva parametrica clasica del corazon
            t = linspace(0, 2*pi, 401);
            x = 16 * sin(t).^3;
            y = 13 * cos(t) - 5 * cos(2*t) - 2 * cos(3*t) - cos(4*t);
    end
end
