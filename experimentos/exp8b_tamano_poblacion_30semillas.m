%% EXPERIMENTO 8b: TAMANO DE LA POBLACION CON 30 SEMILLAS
% Amplia el experimento 8 a 30 semillas para N = 20, 30 y 50 (reutiliza
% las semillas 1..10 y ejecuta las 11..30). Cada tasa de exito se da con
% su intervalo de confianza al 95% (Wilson).

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

Ns          = [20 30 50];
semillas_nuevas = 11:30;
presupuesto = 12000;
carpeta     = fullfile(raiz, 'resultados', 'tamano_poblacion');

todas = configuraciones_ablacion();
cambiosH = todas{strcmp(todas(:, 1), 'H_reinicios'), 3};

objetivos = {
    'koch_cuadrada',   'F+F-F-F+F', 90
    'koch_triangular', 'F-F++F-F',  60
};

% Intervalo de confianza de Wilson al 95% para una proporcion
wilson = @(k, n) deal( ...
    (k/n + 1.96^2/(2*n) - 1.96*sqrt(k/n*(1-k/n)/n + 1.96^2/(4*n^2))) / (1 + 1.96^2/n), ...
    (k/n + 1.96^2/(2*n) + 1.96*sqrt(k/n*(1-k/n)/n + 1.96^2/(4*n^2))) / (1 + 1.96^2/n));

exitos_total = zeros(1, numel(Ns));  n_total = zeros(1, numel(Ns));
for o = 1:size(objetivos, 1)
    base = parametros_por_defecto();
    for c = 1:2:numel(cambiosH); base.(cambiosH{c}) = cambiosH{c + 1}; end
    base.mostrar_cada = 0;
    base.angulo = objetivos{o, 3};
    base.max_evaluaciones = presupuesto;
    objetivo = forma_objetivo('regla', struct('regla', objetivos{o, 2}, ...
                              'angulo', objetivos{o, 3}), base);
    fprintf('\n################ %s ################\n', objetivo.nombre);

    for n = 1:numel(Ns)
        archivo30 = fullfile(carpeta, sprintf('%s_N%d_30semillas.mat', objetivos{o, 1}, Ns(n)));
        if exist(archivo30, 'file')
            load(archivo30, 'resumen', 'resultados');
            fprintf('[N = %d] 30 semillas cargadas de disco.\n', Ns(n));
        else
            % Semillas 1..10 del experimento 8
            d10 = load(fullfile(carpeta, sprintf('%s_N%d.mat', objetivos{o, 1}, Ns(n))));
            param = d10.param;
            fprintf('\n[N = %d] semillas %d..%d\n', Ns(n), semillas_nuevas(1), semillas_nuevas(end));
            [r2, res2] = ejecutar_semillas(objetivo, param, semillas_nuevas);
            [resumen, resultados] = unir_resumenes(d10.resumen, d10.resultados, r2, res2);
            save(archivo30, 'resumen', 'resultados', 'param');
        end
        k = sum(resumen.exito);  nS = numel(resumen.exito);
        [lo, hi] = wilson(k, nS);
        fprintf('N = %3d | exito %2d/%d = %3.0f%%  [IC95%%: %3.0f%% - %3.0f%%] | D = %.4f +- %.4f | %.1f s\n', ...
                Ns(n), k, nS, 100*k/nS, 100*lo, 100*hi, mean(resumen.mejor_D), ...
                std(resumen.mejor_D), mean(resumen.tiempo));
        exitos_total(n) = exitos_total(n) + k;
        n_total(n) = n_total(n) + nS;
    end
end

fprintf('\n=========== TOTAL (las dos figuras) ===========\n');
for n = 1:numel(Ns)
    [lo, hi] = wilson(exitos_total(n), n_total(n));
    fprintf('N = %3d | exito %2d/%d = %3.0f%%  [IC95%%: %3.0f%% - %3.0f%%]\n', Ns(n), ...
            exitos_total(n), n_total(n), 100*exitos_total(n)/n_total(n), 100*lo, 100*hi);
end
