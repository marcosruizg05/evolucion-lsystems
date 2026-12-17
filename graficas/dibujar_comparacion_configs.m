function dibujar_comparacion_configs(resumenes, nombres, titulo, carpeta)
%DIBUJAR_COMPARACION_CONFIGS Compara varias configuraciones del evolutivo.
%
%   dibujar_comparacion_configs(resumenes, nombres, titulo, carpeta)
%
%   Figura con cuatro graficas (guardada como comparacion.png):
%   convergencia media (+- 1 desviacion), tasa de exito acumulada,
%   diversidad media y tiempo medio por ejecucion.
%
%   ENTRADAS
%     resumenes : cell con los structs devueltos por ejecutar_semillas.
%     nombres   : cell con el nombre de cada configuracion.
%     titulo    : titulo de la figura.
%     carpeta   : carpeta donde guardarla ('' = no guardar).

    nC = numel(resumenes);
    colores = lines(nC);
    f = figure('Name', 'Comparacion', 'Position', [60 60 1300 820]);

    % ---------- (1) Convergencia media ----------
    subplot(2, 2, 1); hold on;
    h = gobjects(nC, 1);
    for c = 1:nC
        C = resumenes{c}.curvas_mejor;
        gen = 0:size(C, 2) - 1;
        mu = mean(C, 1);  sd = std(C, 0, 1);
        fill([gen, fliplr(gen)], [mu + sd, fliplr(max(mu - sd, 0))], colores(c, :), ...
             'FaceAlpha', 0.10, 'EdgeColor', 'none');
        h(c) = plot(gen, mu, '-', 'Color', colores(c, :), 'LineWidth', 2);
    end
    grid on; box on; xlabel('Generacion'); ylabel('Mejor D (media)');
    legend(h, nombres, 'Location', 'northeast', 'Interpreter', 'none');
    title('Convergencia media (+- 1 desv.)');

    % ---------- (2) Tasa de exito acumulada ----------
    subplot(2, 2, 2); hold on;
    for c = 1:nC
        r = resumenes{c};
        gen = 0:size(r.curvas_mejor, 2) - 1;
        acum = arrayfun(@(g) 100 * mean(r.gen_exito <= g), gen);
        plot(gen, acum, '-', 'Color', colores(c, :), 'LineWidth', 2);
    end
    grid on; box on; ylim([0 100]);
    xlabel('Generacion'); ylabel('% ejecuciones con D = 0');
    legend(nombres, 'Location', 'northwest', 'Interpreter', 'none');
    title('Tasa de exito acumulada');

    % ---------- (3) Diversidad ----------
    subplot(2, 2, 3); hold on;
    for c = 1:nC
        r = resumenes{c};
        if isfield(r, 'curvas_diversidad')
            gen = 0:size(r.curvas_diversidad, 2) - 1;
            plot(gen, 100 * mean(r.curvas_diversidad, 1), '-', ...
                 'Color', colores(c, :), 'LineWidth', 2);
        end
    end
    grid on; box on; ylim([0 100]);
    xlabel('Generacion'); ylabel('% fenotipos distintos');
    legend(nombres, 'Location', 'southwest', 'Interpreter', 'none');
    title('Diversidad de la poblacion (media)');

    % ---------- (4) Tiempo medio ----------
    subplot(2, 2, 4); hold on;
    t_mu = cellfun(@(r) mean(r.tiempo), resumenes);
    t_sd = cellfun(@(r) std(r.tiempo), resumenes);
    for c = 1:nC
        bar(c, t_mu(c), 'FaceColor', colores(c, :));
    end
    errorbar(1:nC, t_mu, t_sd, 'k.', 'LineWidth', 1.2);
    set(gca, 'XTick', 1:nC, 'XTickLabel', nombres, 'TickLabelInterpreter', 'none');
    grid on; box on; ylabel('Segundos por ejecucion');
    title('Coste computacional');

    sgtitle(titulo, 'Interpreter', 'none');
    if nargin >= 4 && ~isempty(carpeta)
        if ~exist(carpeta, 'dir'); mkdir(carpeta); end
        saveas(f, fullfile(carpeta, 'comparacion.png'));
    end
end
