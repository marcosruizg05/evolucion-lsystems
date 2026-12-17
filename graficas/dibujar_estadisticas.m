function dibujar_estadisticas(resumen, titulo, carpeta)
%DIBUJAR_ESTADISTICAS Graficas de un experimento con varias semillas.
%
%   dibujar_estadisticas(resumen, titulo, carpeta)
%
%   Figura con dos graficas (guardada como estadisticas.png): convergencia
%   de cada semilla con su media y desviacion, y tasa de exito acumulada.
%
%   ENTRADAS
%     resumen : struct devuelto por ejecutar_semillas.
%     titulo  : titulo de la figura.
%     carpeta : carpeta donde guardarla ('' = no guardar).

    C   = resumen.curvas_mejor;
    nG  = size(C, 2);
    gen = 0:nG - 1;
    mu  = mean(C, 1);
    sd  = std(C, 0, 1);
    azul = [0 0.3 0.8];

    f = figure('Name', 'Estadisticas', 'Position', [80 120 1250 430]);

    % ---------- Convergencia media +- desviacion ----------
    subplot(1, 2, 1); hold on;
    for s = 1:size(C, 1)
        plot(gen, C(s, :), '-', 'Color', [0.8 0.8 0.8]);
    end
    inf_banda = max(mu - sd, 0);
    fill([gen, fliplr(gen)], [mu + sd, fliplr(inf_banda)], azul, ...
         'FaceAlpha', 0.2, 'EdgeColor', 'none');
    h = plot(gen, mu, '-', 'Color', azul, 'LineWidth', 2);
    grid on; box on;
    xlabel('Generacion'); ylabel('Mejor D');
    legend(h, sprintf('Media de %d ejecuciones (+- 1 desv.)', size(C, 1)), 'Location', 'northeast');
    title('Convergencia del mejor individuo');

    % ---------- Tasa de exito acumulada ----------
    subplot(1, 2, 2);
    acumulada = zeros(1, nG);
    for g = 1:nG
        acumulada(g) = 100 * mean(resumen.gen_exito <= gen(g));   % NaN cuenta como no
    end
    plot(gen, acumulada, '-', 'Color', [0.1 0.6 0.2], 'LineWidth', 2);
    grid on; box on; ylim([0 100]);
    xlabel('Generacion'); ylabel('% de ejecuciones con D = 0');
    title(sprintf('Tasa de exito acumulada (final: %.0f%%)', resumen.tasa_exito));

    sgtitle(titulo, 'Interpreter', 'none');
    if nargin >= 3 && ~isempty(carpeta)
        if ~exist(carpeta, 'dir'); mkdir(carpeta); end
        saveas(f, fullfile(carpeta, 'estadisticas.png'));
    end
end
