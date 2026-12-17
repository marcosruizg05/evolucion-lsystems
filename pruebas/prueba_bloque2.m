%% PRUEBA 2: FUNCION OBJETIVO
% Comprueba que la Koch cuadrada comparada consigo misma da D = 0, que
% otras reglas dan D > 0, y mide el tiempo de evaluacion con y sin cache.

clear; close all; clc;

raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'));
carpeta_res = fullfile(raiz, 'resultados', 'pruebas');
if ~exist(carpeta_res, 'dir'); mkdir(carpeta_res); end

% Parametros comunes (los mismos que usara el evolutivo)
param = struct('axioma', 'F+F+F', 'longitud', 10000, 'G', 64);

%% Forma objetivo: Koch cuadrada
obj = forma_objetivo('regla', struct('regla', 'F+F-F-F+F', 'angulo', 90), param);
fprintf('Objetivo: %s -> %d celdas ocupadas de %d\n', obj.nombre, size(obj.celdas, 1), obj.G^2);

%% 1) y 2) Distancia de varias reglas candidatas
candidatos = {
    'F+F-F-F+F',  90     % la propia regla objetivo -> D debe ser 0
    'F+F-F-F+F',  60     % misma regla, otro angulo
    'F-F+F+F-F',  90     % regla "espejo" (+ <-> -): dibujo reflejado
    'F+F-F-F+FF', 90     % regla casi igual (una F de mas)
    'F+F-F+F',    90     % regla parecida
    'F-F++F-F',   60     % Koch triangular
    'F+F',        90     % regla muy sencilla
    'F++',       120     % una sola F: triangulo
};
nC = size(candidatos, 1);
D = zeros(nC, 1);  d1 = D;  d2 = D;

fprintf('\n%-14s %7s %9s %9s %9s\n', 'Regla', 'Angulo', 'D', 'dib->obj', 'obj->dib');
for i = 1:nC
    celdas = fractal_a_celdas(candidatos{i,1}, candidatos{i,2}, param);
    [D(i), info] = metrica_fitness(celdas, obj, param);
    d1(i) = info.d_dib_obj;  d2(i) = info.d_obj_dib;
    fprintf('%-14s %7g %9.4f %9.4f %9.4f\n', candidatos{i,1}, candidatos{i,2}, D(i), d1(i), d2(i));
end
assert(D(1) < 1e-12, 'La forma objetivo comparada consigo misma deberia dar D = 0');
assert(all(D(2:end) > 0), 'Las reglas distintas deberian dar D > 0');

%% Figura: forma objetivo (gris) frente a cada candidato (azul)
figure('Name', 'Prueba bloque 2', 'Position', [50 50 1400 700]);
for i = 1:nC
    subplot(2, 4, i);
    [~, x, y] = fractal_a_celdas(candidatos{i,1}, candidatos{i,2}, param);
    plot(obj.x, obj.y, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 2); hold on;
    plot(x, y, '-', 'Color', [0 0.3 0.8], 'LineWidth', 0.5);
    axis equal; axis([0 1 0 1]); box on; set(gca, 'XTick', [], 'YTick', []);
    title(sprintf('%s (%g°)\nD = %.4f', candidatos{i,1}, candidatos{i,2}, D(i)), ...
          'Interpreter', 'none', 'FontSize', 9);
end
sgtitle('Gris: objetivo (Koch cuadrada, 90°)   Azul: candidato');
saveas(gcf, fullfile(carpeta_res, 'prueba_bloque2_chamfer.png'));

%% Figura: mapa de distancias precalculado del objetivo
figure('Name', 'Mapa de distancias', 'Position', [100 100 500 450]);
imagesc([0 1], [0 1], obj.mapa_dist); axis xy equal tight; colorbar;
hold on; plot(obj.x, obj.y, 'w-', 'LineWidth', 0.5);
title('Mapa de distancias a la forma objetivo');
saveas(gcf, fullfile(carpeta_res, 'prueba_bloque2_mapa_distancias.png'));

%% 3) Coste computacional y cache
rng(1);
simbolos = 'F+-';
nEval = 300;
reglas_aleatorias = cell(nEval, 1);
for i = 1:nEval
    L = randi([3 15]);
    r = simbolos(randi(3, 1, L));
    if ~any(r == 'F'); r(randi(L)) = 'F'; end   % al menos una F
    reglas_aleatorias{i} = r;
end

% Sin cache
tic;
for i = 1:nEval
    evaluar_fitness(reglas_aleatorias{i}, 90, obj, param);
end
t_sin = toc;

% Con cache: primera pasada (rellena la cache) y segunda pasada (todo repetido)
cache = containers.Map('KeyType', 'char', 'ValueType', 'double');
tic;
for i = 1:nEval
    evaluar_fitness(reglas_aleatorias{i}, 90, obj, param, cache);
end
t_cache1 = toc;
tic;
for i = 1:nEval
    evaluar_fitness(reglas_aleatorias{i}, 90, obj, param, cache);
end
t_cache2 = toc;

fprintf('\nCoste de evaluacion (%d reglas aleatorias):\n', nEval);
fprintf('  Sin cache                  : %.3f s  (%.2f ms por individuo)\n', t_sin, 1000*t_sin/nEval);
fprintf('  Con cache, 1a pasada       : %.3f s\n', t_cache1);
fprintf('  Con cache, 2a pasada (hits): %.4f s  (%.3f ms por individuo)\n', t_cache2, 1000*t_cache2/nEval);
fprintf('  Entradas en cache          : %d\n', cache.Count);

fprintf('\nBLOQUE 2 OK. Figuras guardadas en %s\n', carpeta_res);
