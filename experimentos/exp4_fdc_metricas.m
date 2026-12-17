%% EXPERIMENTO 4: CORRELACION FITNESS-DISTANCIA (FDC) DE LAS METRICAS
% Para una muestra de reglas a distintas distancias de edicion de la
% solucion, calcula con cada metrica:
%   FDC    : correlacion entre D y la distancia a la solucion.
%   Engano : % de reglas a distancia >= 4 con menor D que la mediana de
%            las reglas a distancia 1.
% Objetivos: Koch cuadrada y Koch triangular. Resultados en
% resultados/fdc_metricas/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'));
carpeta = fullfile(raiz, 'resultados', 'fdc_metricas');
if ~exist(carpeta, 'dir'); mkdir(carpeta); end

%% Metricas candidatas: { nombre, {parametro, valor, ...} }
metricas = {
    'Chamfer G64',          {'metrica', 'chamfer', 'G', 64}
    'Chamfer G128',         {'metrica', 'chamfer', 'G', 128}
    'Chamfer+tinta l=0.05', {'metrica', 'chamfer_tinta', 'lambda_tinta', 0.05}
    'Chamfer+tinta l=0.2',  {'metrica', 'chamfer_tinta', 'lambda_tinta', 0.2}
    'Chamfer+F1 l=0.1',     {'metrica', 'chamfer_f1', 'lambda_f1', 0.1}
    'Chamfer+F1 l=0.3',     {'metrica', 'chamfer_f1', 'lambda_f1', 0.3}
};

%% Objetivos (los dos de validacion)
objetivos = {
    'Koch cuadrada',   'F+F-F-F+F', 90
    'Koch triangular', 'F-F++F-F',  60
};

base = parametros_por_defecto();
n_por_distancia = 50;        % reglas por cada numero de cambios (1..8)
n_aleatorias    = 100;       % reglas totalmente aleatorias
simbolos = 'F+-';

resultados = struct();
for o = 1:size(objetivos, 1)
    sol = objetivos{o, 2};  ang = objetivos{o, 3};
    rng(123);   % misma muestra en cada ejecucion del experimento

    % ---------- 1) Muestra de reglas ----------
    reglas = {};
    for k = 1:8
        for r = 1:n_por_distancia
            regla = sol;
            for paso = 1:k
                regla = editar_aleatorio(regla, base, simbolos);
            end
            reglas{end+1, 1} = regla; %#ok<SAGROW>
        end
    end
    for r = 1:n_aleatorias
        L = randi([base.long_min, base.long_max]);
        regla = simbolos(randi(3, 1, L));
        if ~any(regla == 'F'); regla(randi(L)) = 'F'; end
        reglas{end+1, 1} = regla; %#ok<SAGROW>
    end
    reglas = unique(reglas);
    reglas = reglas(~strcmp(reglas, sol));        % la solucion no cuenta
    dist = cellfun(@(r) distancia_edicion(r, sol), reglas);

    fprintf('\n=== %s (%s, %d grados): %d reglas, distancias %d..%d ===\n', ...
            objetivos{o, 1}, sol, ang, numel(reglas), min(dist), max(dist));
    fprintf('%-22s %7s %9s %12s\n', 'Metrica', 'FDC', 'Engano', 'ms/eval');

    % ---------- 2) y 3) D con cada metrica, FDC y engano ----------
    figure('Name', objetivos{o, 1}, 'Position', [40 80 1500 650]);
    for m = 1:size(metricas, 1)
        param = base;
        cambios = metricas{m, 2};
        for c = 1:2:numel(cambios); param.(cambios{c}) = cambios{c + 1}; end
        param.angulo = ang;
        obj = forma_objetivo('regla', struct('regla', sol, 'angulo', ang), param);

        t = tic;
        D = cellfun(@(r) evaluar_fitness(r, ang, obj, param), reglas);
        ms = 1000 * toc(t) / numel(reglas);

        C = corrcoef(D, dist);
        fdc = C(1, 2);
        mediana_d1 = median(D(dist == 1));
        engano = 100 * mean(D(dist >= 4) < mediana_d1);

        fprintf('%-22s %7.3f %8.1f%% %12.2f\n', metricas{m, 1}, fdc, engano, ms);
        resultados(o, m).objetivo = objetivos{o, 1};
        resultados(o, m).metrica  = metricas{m, 1};
        resultados(o, m).fdc      = fdc;
        resultados(o, m).engano   = engano;
        resultados(o, m).ms       = ms;

        % Grafica de dispersion D vs distancia (con un poco de ruido
        % horizontal para que los puntos no se tapen)
        subplot(2, 3, m);
        scatter(dist + 0.25 * (rand(size(dist)) - 0.5), D, 8, [0 0.3 0.8], 'filled', ...
                'MarkerFaceAlpha', 0.35);
        hold on; yline(mediana_d1, 'r--');
        grid on; box on;
        xlabel('Distancia de edicion a la solucion'); ylabel('D');
        title(sprintf('%s\nFDC = %.3f   engano = %.1f%%', metricas{m, 1}, fdc, engano));
    end
    sgtitle(sprintf('Correlacion fitness-distancia: %s (%s, %d grados)', ...
            objetivos{o, 1}, sol, ang));
    saveas(gcf, fullfile(carpeta, sprintf('fdc_%d.png', o)));
end

save(fullfile(carpeta, 'fdc.mat'), 'resultados', 'metricas', 'objetivos');
fprintf('\nResultados guardados en %s\n', carpeta);

%% ---------------- Funcion auxiliar ----------------
function regla = editar_aleatorio(regla, param, simbolos)
% Aplica UN cambio aleatorio valido (sustitucion, insercion o borrado),
% manteniendo la longitud entre long_min y long_max y al menos una F.
    for intento = 1:20
        nueva = regla;
        op = randi(3);
        L = numel(nueva);
        if op == 1                                          % sustitucion
            i = randi(L);
            otros = simbolos(simbolos ~= nueva(i));
            nueva(i) = otros(randi(2));
        elseif op == 2 && L < param.long_max                % insercion
            i = randi(L + 1);
            nueva = [nueva(1:i-1), simbolos(randi(3)), nueva(i:end)];
        elseif op == 3 && L > param.long_min                % borrado
            nueva(randi(L)) = [];
        else
            continue
        end
        if any(nueva == 'F')
            regla = nueva;
            return
        end
    end
end
