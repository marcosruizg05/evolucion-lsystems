%% EXPERIMENTO 8: TAMANO DE LA POBLACION
% Configuracion H con N = 20, 30, 50, 75 y 100 sobre las dos curvas de
% Koch, 10 semillas y el mismo presupuesto de evaluaciones (12000) para
% todas las N. Resultados en resultados/tamano_poblacion/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

Ns          = [20 30 50 75 100];
semillas    = 1:10;
presupuesto = 12000;          % evaluaciones por ejecucion
recalcular  = false;
carpeta     = fullfile(raiz, 'resultados', 'tamano_poblacion');
if ~exist(carpeta, 'dir'); mkdir(carpeta); end

% Configuracion H
todas = configuraciones_ablacion();
cambiosH = todas{strcmp(todas(:, 1), 'H_reinicios'), 3};

objetivos = {
    'koch_cuadrada',   'F+F-F-F+F', 90
    'koch_triangular', 'F-F++F-F',  60
};

colores = lines(numel(Ns));
figure('Name', 'Tamano de poblacion', 'Position', [40 60 1500 800]);

for o = 1:size(objetivos, 1)
    base = parametros_por_defecto();
    for c = 1:2:numel(cambiosH); base.(cambiosH{c}) = cambiosH{c + 1}; end
    base.mostrar_cada = 0;
    base.angulo = objetivos{o, 3};
    base.max_evaluaciones = presupuesto;
    objetivo = forma_objetivo('regla', struct('regla', objetivos{o, 2}, ...
                              'angulo', objetivos{o, 3}), base);

    fprintf('\n################ %s ################\n', objetivo.nombre);
    tabla = zeros(numel(Ns), 7);
    for n = 1:numel(Ns)
        archivo = fullfile(carpeta, sprintf('%s_N%d.mat', objetivos{o, 1}, Ns(n)));
        if exist(archivo, 'file') && ~recalcular
            load(archivo, 'resumen', 'resultados');
            fprintf('[N = %d] cargado de disco.\n', Ns(n));
        else
            param = base;
            param.N = Ns(n);
            param.generaciones = 10 * ceil(presupuesto / Ns(n));   % tope holgado: manda el presupuesto
            fprintf('\n[N = %d]\n', Ns(n));
            [resumen, resultados] = ejecutar_semillas(objetivo, param, semillas);
            save(archivo, 'resumen', 'resultados', 'param');
        end

        gens  = cellfun(@(r) r.generaciones_ejecutadas, resultados);
        evals = cellfun(@(r) r.n_llamadas, resultados);
        tabla(n, :) = [Ns(n), resumen.tasa_exito, mean(resumen.mejor_D), std(resumen.mejor_D), ...
                       mean(resumen.tiempo), mean(gens), mean(resumen.n_reinicios)];

        % Curva: mejor D (media de las semillas) frente a evaluaciones.
        % Cada ejecucion se interpola en una rejilla comun de evaluaciones;
        % si una ejecucion acaba antes (exito), se mantiene su ultimo valor.
        rejilla = linspace(0, presupuesto, 200);
        curvas = zeros(numel(resultados), numel(rejilla));
        for s = 1:numel(resultados)
            r = resultados{s};
            [ev, iu] = unique(r.hist_evals);
            curvas(s, :) = interp1(ev, r.hist_mejor(iu), rejilla, 'previous', r.hist_mejor(end));
            curvas(s, rejilla < ev(1)) = r.hist_mejor(1);
        end
        subplot(2, 3, 3 * (o - 1) + 1); hold on;
        plot(rejilla, mean(curvas, 1), '-', 'Color', colores(n, :), 'LineWidth', 2, ...
             'DisplayName', sprintf('N = %d', Ns(n)));
    end

    % ---- Tabla ----
    fprintf('\n%5s %8s %18s %10s %10s %10s\n', 'N', 'Exito', 'D final', 'Tiempo', 'Gens', 'Reinicios');
    for n = 1:numel(Ns)
        fprintf('%5d %7.0f%% %8.4f +- %.4f %8.1f s %10.0f %10.1f\n', tabla(n, :));
    end

    % ---- Graficas ----
    subplot(2, 3, 3 * (o - 1) + 1);
    grid on; box on; xlabel('Evaluaciones'); ylabel('Mejor D (media)');
    legend('Location', 'northeast'); title(['Convergencia - ' objetivos{o, 1}], 'Interpreter', 'none');

    subplot(2, 3, 3 * (o - 1) + 2);
    bar(categorical(Ns), tabla(:, 2), 'FaceColor', [0.1 0.6 0.2]);
    ylim([0 100]); grid on; xlabel('N'); ylabel('% de exito');
    title(['Tasa de exito - ' objetivos{o, 1}], 'Interpreter', 'none');

    subplot(2, 3, 3 * (o - 1) + 3);
    errorbar(Ns, tabla(:, 3), tabla(:, 4), 'o-', 'LineWidth', 1.5);
    grid on; xlabel('N'); ylabel('D final (media +- desv.)');
    title(['D final - ' objetivos{o, 1}], 'Interpreter', 'none');

    save(fullfile(carpeta, sprintf('tabla_%s.mat', objetivos{o, 1})), 'tabla', 'Ns');
end
sgtitle(sprintf('Tamano de poblacion con el mismo presupuesto (%d evaluaciones)', presupuesto));
saveas(gcf, fullfile(carpeta, 'tamano_poblacion.png'));
fprintf('\nResultados guardados en %s\n', carpeta);
