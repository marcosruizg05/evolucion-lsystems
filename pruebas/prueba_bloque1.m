%% PRUEBA 1: EXPANSION Y DIBUJO DE L-SYSTEMS
% Comprueba lsystem/: dibujo de la Koch cuadrada, longitud de S = 10000
% para varias reglas y el caso de una regla con una sola F.

clear; close all; clc;

% Anadir las carpetas del proyecto al path (funciona desde cualquier sitio)
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'));

carpeta_res = fullfile(raiz, 'resultados', 'pruebas');
if ~exist(carpeta_res, 'dir'); mkdir(carpeta_res); end

%% 1) Koch cuadrada con el axioma 'F' (niveles 1 a 3)
reglaKoch = 'F+F-F-F+F';
figure('Name', 'Prueba bloque 1', 'Position', [100 100 1200 400]);
for n_iter = 1:3
    % Expandimos "a mano" n_iter veces para comparar con las figuras b, c, d
    S = 'F';
    for k = 1:n_iter
        S = strrep(S, 'F', reglaKoch);
    end
    [x, y] = lsys_coordenadas(S, 90);
    subplot(1, 4, n_iter);
    lsys_dibujar(x, y, sprintf('Axioma F, n = %d', n_iter));
end

%% 2) Koch cuadrada con el axioma de la practica y S de 10000 simbolos
tic;
[S, n] = lsys_expandir(reglaKoch);           % axioma 'F+F+F', 10000 simbolos
[x, y] = lsys_coordenadas(S, 90);
t = toc;
subplot(1, 4, 4);
lsys_dibujar(x, y, sprintf('Axioma F+F+F, |S| = %d (n = %d)', numel(S), n));
saveas(gcf, fullfile(carpeta_res, 'prueba_bloque1_koch.png'));

fprintf('Koch cuadrada: |S| = %d, n = %d, numero de F = %d, tiempo = %.4f s\n', ...
        numel(S), n, sum(S == 'F'), t);
assert(numel(S) == 10000, 'La longitud de S deberia ser 10000');

%% 3) Varias reglas de prueba: longitud correcta y tiempo de calculo
reglas = {'F+F', 'F-F++F-F', 'F+F---FF+F', '+F-FFF++F-F+F', 'FF+++F', ...
          'F++', '+-F', 'F+F+F+F+F+F+F+F'};
fprintf('\n%-18s %8s %5s %8s %10s\n', 'Regla', '|S|', 'n', 'num F', 'tiempo(s)');
for i = 1:numel(reglas)
    tic;
    [S, n] = lsys_expandir(reglas{i});
    [x, y] = lsys_coordenadas(S, 90);
    t = toc;
    fprintf('%-18s %8d %5d %8d %10.5f\n', reglas{i}, numel(S), n, sum(S == 'F'), t);
    assert(numel(S) == 10000, 'Longitud incorrecta para la regla %s', reglas{i});
end

%% 4) Comprobacion del caso especial (una sola F) contra la expansion directa
% Para una regla con una sola F, la formula analitica debe dar exactamente
% lo mismo que expandir iteracion a iteracion (con una longitud pequena).
regla = '+F--';
[S_formula, n_formula] = lsys_expandir(regla, 'F+F+F', 200);
S_directa = 'F+F+F';
for k = 1:n_formula
    S_directa = strrep(S_directa, 'F', regla);
end
S_directa = S_directa(1:200);
assert(isequal(S_formula, S_directa), 'El caso especial no coincide con la expansion directa');
fprintf('\nCaso especial (una sola F) verificado: coincide con la expansion directa.\n');

fprintf('\nBLOQUE 1 OK. Figura guardada en %s\n', carpeta_res);
