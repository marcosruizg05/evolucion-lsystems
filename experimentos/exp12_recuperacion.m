%% EXPERIMENTO 12: RECUPERACION DE FRACTALES DESCONOCIDOS
% Genera 10 reglas aleatorias, cada una con un angulo aleatorio del
% conjunto 360/k (k = 3..12), las dibuja y las usa como forma objetivo.
% El metodo completo (barrido de angulos + modelo final, igual que main.m)
% intenta descubrir la regla y el angulo de cada una.
%
% Cada caso se clasifica en:
%   exacta      : D = 0 con la misma regla (tras simplificar los giros) y el mismo angulo.
%   equivalente : D = 0 con otra regla u otro angulo (dibujo identico en la rejilla).
%   angulo      : angulo correcto pero D > 0.
%   fallo       : angulo incorrecto y D > 0.
% Una regla con la misma forma simplificada puede no dar D = 0: los giros
% sobrantes alargan la cadena y el recorte a 10000 simbolos cae en otro punto.
%
% Se descartan como objetivo las reglas con una sola F (tras simplificar),
% porque solo dibujan un poligono o una linea.
%
% Resultados en resultados/recuperacion/. Con recalcular = false se cargan
% los casos ya guardados (unos 45 minutos para calcularlos desde cero).

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

n_objetivos       = 10;     % numero de fractales objetivo
semilla_objetivos = 2026;   % semilla para generar los objetivos
ks                = 3:12;   % angulos 360/k (los mismos que main.m)
semillas          = 1:3;    % semillas por angulo
recalcular        = false;

carpeta = fullfile(raiz, 'resultados', 'recuperacion');
if ~exist(carpeta, 'dir'); mkdir(carpeta); end
param = parametros_modelo_final();
param.mostrar_cada = 0;

%% ---------- 1) Generar los objetivos ----------
rng(semilla_objetivos);
p1 = param;  p1.N = 1;
reglas_obj = cell(n_objetivos, 1);  angulos_obj = zeros(n_objetivos, 1);
n = 0;  descartadas = 0;
while n < n_objetivos
    regla = individuo_a_regla(inicializar_poblacion(p1));
    ang   = 360 / ks(randi(numel(ks)));
    simple = simplificar_regla(regla, ang);
    if sum(simple{1} == 'F') < 2
        descartadas = descartadas + 1;      % una sola F: poligono o linea
        continue
    end
    n = n + 1;
    reglas_obj{n} = regla;  angulos_obj(n) = ang;
end
fprintf('Objetivos generados: %d (descartadas %d reglas con una sola F)\n\n', ...
        n_objetivos, descartadas);

%% ---------- 2) Metodo completo sobre cada objetivo ----------
casos = struct('regla', reglas_obj, 'angulo', num2cell(angulos_obj));
for i = 1:n_objetivos
    archivo = fullfile(carpeta, sprintf('caso_%02d.mat', i));
    objetivo = forma_objetivo('regla', struct('regla', reglas_obj{i}, ...
                              'angulo', angulos_obj(i)), param);
    if exist(archivo, 'file') && ~recalcular
        load(archivo, 'sol');
    else
        fprintf('######## Caso %d/%d: %s ########\n', i, n_objetivos, objetivo.nombre);
        sol = metodo_completo(objetivo, param, ks, semillas, 'minima', true);
        save(archivo, 'sol');
    end
    casos(i).objetivo   = objetivo;
    casos(i).sol        = sol;
    casos(i).celdas     = size(objetivo.celdas, 1);
    casos(i).L          = numel(reglas_obj{i});
    casos(i).nF         = sum(reglas_obj{i} == 'F');

    % Clasificacion
    mismo_angulo = abs(sol.angulo - angulos_obj(i)) < 1e-9;
    misma_regla  = mismo_angulo && ~isempty(intersect( ...
        simplificar_regla(sol.regla, sol.angulo), simplificar_regla(reglas_obj{i}, angulos_obj(i))));
    if misma_regla && sol.D == 0
        casos(i).clase = 'exacta';
    elseif sol.D == 0
        casos(i).clase = 'equivalente';
    elseif mismo_angulo
        casos(i).clase = 'angulo';
    else
        casos(i).clase = 'fallo';
    end
end

%% ---------- 3) Tabla de resultados ----------
fprintf('\n%3s %-16s %7s | %-16s %7s %8s %7s %7s  %s\n', '#', 'Regla objetivo', 'Angulo', ...
        'Regla encontrada', 'Angulo', 'D', 'Celdas', 'Tiempo', 'Resultado');
for i = 1:n_objetivos
    c = casos(i);
    fprintf('%3d %-16s %7.4g | %-16s %7.4g %8.4f %7d %6.0fs  %s\n', i, c.regla, c.angulo, ...
            c.sol.regla, c.sol.angulo, c.sol.D, c.celdas, c.sol.tiempo, c.clase);
end

% Intervalo de confianza de Wilson al 95% para una proporcion
wilson = @(k, n) deal( ...
    (k/n + 1.96^2/(2*n) - 1.96*sqrt(k/n*(1-k/n)/n + 1.96^2/(4*n^2))) / (1 + 1.96^2/n), ...
    (k/n + 1.96^2/(2*n) + 1.96*sqrt(k/n*(1-k/n)/n + 1.96^2/(4*n^2))) / (1 + 1.96^2/n));

clases = {casos.clase};
exitos = sum(ismember(clases, {'exacta', 'equivalente'}));
angulo_ok = sum(arrayfun(@(c) abs(c.sol.angulo - c.angulo) < 1e-9, casos));
fprintf('\nResultado por clase:\n');
for nombre = {'exacta', 'equivalente', 'angulo', 'fallo'}
    fprintf('  %-12s %2d\n', nombre{1}, sum(strcmp(clases, nombre{1})));
end
[lo, hi] = wilson(exitos, n_objetivos);
fprintf('Exito (D = 0): %d/%d = %.0f %% [IC 95%%: %.0f-%.0f %%]\n', exitos, n_objetivos, ...
        100 * exitos / n_objetivos, 100 * lo, 100 * hi);
[lo, hi] = wilson(angulo_ok, n_objetivos);
fprintf('Angulo correcto: %d/%d = %.0f %% [IC 95%%: %.0f-%.0f %%]\n', angulo_ok, n_objetivos, ...
        100 * angulo_ok / n_objetivos, 100 * lo, 100 * hi);
ok = ismember(clases, {'exacta', 'equivalente'});
fprintf('Celdas del objetivo (mediana): exitos %d | no exitos %d\n', ...
        round(median([casos(ok).celdas])), round(median([casos(~ok).celdas])));
fprintf('Tiempo total: %.1f min\n', sum(arrayfun(@(c) c.sol.tiempo, casos)) / 60);

%% ---------- 4) Galeria: objetivo (gris) y fractal encontrado (azul) ----------
f = figure('Name', 'Recuperacion', 'Position', [20 20 1500 700]);
t = tiledlayout(2, 5, 'TileSpacing', 'compact', 'Padding', 'compact');
for i = 1:n_objetivos
    c = casos(i);
    [~, xb, yb] = fractal_a_celdas(c.sol.regla, c.sol.angulo, param);
    nexttile(t);
    plot(c.objetivo.x, c.objetivo.y, '-', 'Color', [0.75 0.75 0.75], 'LineWidth', 2); hold on;
    plot(xb, yb, '-', 'Color', [0 0.3 0.8], 'LineWidth', 0.5);
    axis equal; axis([0 1 0 1]); box on; set(gca, 'XTick', [], 'YTick', []);
    title({sprintf('%d. Objetivo: %s (%.4g°)', i, c.regla, c.angulo), ...
           sprintf('Hallada: %s (%.4g°)', c.sol.regla, c.sol.angulo), ...
           sprintf('D = %.4f  |  %s', c.sol.D, c.clase)}, ...
          'Interpreter', 'none', 'FontSize', 9, 'FontWeight', 'normal');
end
title(t, 'Recuperacion de fractales desconocidos (gris = objetivo, azul = encontrado)');
saveas(f, fullfile(carpeta, 'galeria_recuperacion.png'));
save(fullfile(carpeta, 'resumen.mat'), 'casos');
fprintf('Resultados guardados en %s\n', carpeta);
