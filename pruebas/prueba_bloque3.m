%% PRUEBA 3: OPERADORES DEL ALGORITMO EVOLUTIVO
% Comprueba que la inicializacion, la reparacion, el cruce y la mutacion
% producen siempre individuos validos (es_valido).

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'evolutivo'));

% Probabilidades altas para probar mucho todos los operadores
param = struct('long_min', 3, 'long_max', 15, 'N', 5000, ...
               'p_mut_gen', 1/15, 'p_mut_fin', 0.5, ...
               'p_mut_insercion', 0.3, 'p_mut_borrado', 0.3, ...
               'p_mut_espejo', 0.3, 'p_mut_duplicacion', 0.3);
rng(0);
nPruebas = 20000;

% 1) Poblacion inicial
pob = inicializar_poblacion(param);
validos = arrayfun(@(i) es_valido(pob(i, :)), 1:param.N);
assert(all(validos), 'La poblacion inicial tiene individuos invalidos');
longitudes = arrayfun(@(i) find(pob(i, :) == 4, 1) - 1, 1:param.N);
fprintf('1) Poblacion inicial: %d individuos validos. Longitud media = %.2f (min %d, max %d)\n', ...
        param.N, mean(longitudes), min(longitudes), max(longitudes));

% 2) Reparacion de cromosomas totalmente aleatorios (valores 1..4)
for t = 1:nPruebas
    g = reparar_individuo(randi(4, 1, 16), param);
    assert(es_valido(g), 'Reparacion fallida');
end
fprintf('2) Reparacion: %d cromosomas aleatorios reparados correctamente\n', nPruebas);

% 3) Cruce
for t = 1:nPruebas
    p1 = pob(randi(param.N), :);  p2 = pob(randi(param.N), :);
    [h1, h2] = cruce_un_punto(p1, p2, param);
    assert(es_valido(h1) && es_valido(h2), 'Cruce genera individuos invalidos');
end
fprintf('3) Cruce: %d cruces, todos los hijos validos\n', nPruebas);

% 4) Mutacion (aplicada muchas veces seguidas sobre el mismo individuo)
g = pob(1, :);
for t = 1:nPruebas
    g = mutacion(g, param);
    assert(es_valido(g), 'Mutacion genera individuos invalidos');
end
fprintf('4) Mutacion: %d mutaciones encadenadas, siempre valido\n', nPruebas);

% Ejemplo de traduccion genes -> regla
[r, L] = individuo_a_regla([1 2 1 3 3 3 1 1 2 1 4 1 1 2 2 1]);
assert(strcmp(r, 'F+F---FF+F') && L == 10);
fprintf('5) individuo_a_regla: [1 2 1 3 3 3 1 1 2 1 4 1 1 2 2 1] -> %s\n', r);

fprintf('\nBLOQUE 3 (operadores) OK.\n');
