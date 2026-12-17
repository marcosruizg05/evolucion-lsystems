function dibujar_resultados(res, objetivo, param, carpeta)
%DIBUJAR_RESULTADOS Figuras de una ejecucion del algoritmo evolutivo.
%
%   dibujar_resultados(res, objetivo, param, carpeta)
%
%   Crea y guarda en 'carpeta':
%     convergencia.png       : mejor D y D media por generacion.
%     mejor_vs_objetivo.png  : objetivo, mejor fractal y ambos superpuestos.
%     galeria_evolucion.png  : mejor individuo en varias generaciones.
%
%   ENTRADAS
%     res      : struct devuelto por algoritmo_evolutivo.
%     objetivo : struct de forma_objetivo.
%     param    : struct de parametros.
%     carpeta  : carpeta donde guardar las figuras ('' = no guardar).

    if nargin < 4; carpeta = ''; end
    guardar = ~isempty(carpeta);
    if guardar && ~exist(carpeta, 'dir'); mkdir(carpeta); end

    gens = 0:numel(res.hist_mejor) - 1;
    gris = [0.75 0.75 0.75];
    azul = [0 0.3 0.8];

    % ---------- 1) Curva de convergencia ----------
    f1 = figure('Name', 'Convergencia', 'Position', [50 400 700 420]);
    plot(gens, res.hist_mejor, '-', 'Color', azul, 'LineWidth', 2); hold on;
    plot(gens, res.hist_media, '--', 'Color', [0.85 0.4 0.1], 'LineWidth', 1.2);
    grid on; xlabel('Generacion'); ylabel('Distancia de Chamfer D');
    legend({'Mejor individuo', 'Media de la poblacion'}, 'Location', 'northeast');
    title(sprintf('Convergencia  |  mejor D = %.4f  |  %.1f s', res.mejor_D, res.tiempo));
    if guardar; saveas(f1, fullfile(carpeta, 'convergencia.png')); end

    % ---------- 2) Mejor individuo frente al objetivo ----------
    % Angulo de cada individuo (fijo o evolutivo, lo guarda el propio resultado)
    [~, xb, yb] = fractal_a_celdas(res.mejor_regla, res.mejor_angulo, param);
    f2 = figure('Name', 'Mejor vs objetivo', 'Position', [760 400 1100 380]);
    subplot(1, 3, 1);
    plot(objetivo.x, objetivo.y, '-', 'Color', [0.3 0.3 0.3]); ejes();
    title({'Objetivo', objetivo.nombre}, 'Interpreter', 'none');
    subplot(1, 3, 2);
    plot(xb, yb, '-', 'Color', azul); ejes();
    title({'Mejor encontrado', sprintf('%s (%.4g°)  D = %.4f', res.mejor_regla, res.mejor_angulo, res.mejor_D)}, ...
          'Interpreter', 'none');
    subplot(1, 3, 3);
    plot(objetivo.x, objetivo.y, '-', 'Color', gris, 'LineWidth', 2); hold on;
    plot(xb, yb, '-', 'Color', azul); ejes();
    title('Superpuestos (gris = objetivo)');
    if guardar; saveas(f2, fullfile(carpeta, 'mejor_vs_objetivo.png')); end

    % ---------- 3) Galeria: mejor individuo en varias generaciones ----------
    nPaneles = min(6, numel(gens));
    sel = unique(round(linspace(1, numel(gens), nPaneles)));
    f3 = figure('Name', 'Galeria', 'Position', [50 50 1400 300]);
    for p = 1:numel(sel)
        k = sel(p);
        [~, xg, yg] = fractal_a_celdas(res.hist_regla{k}, res.hist_angulo(k), param);
        subplot(1, numel(sel), p);
        plot(objetivo.x, objetivo.y, '-', 'Color', gris, 'LineWidth', 2); hold on;
        plot(xg, yg, '-', 'Color', azul); ejes();
        title({sprintf('Gen %d', gens(k)), sprintf('%s (%.4g°)', res.hist_regla{k}, res.hist_angulo(k)), ...
               sprintf('D = %.4f', res.hist_mejor(k))}, 'Interpreter', 'none', 'FontSize', 8);
    end
    if guardar; saveas(f3, fullfile(carpeta, 'galeria_evolucion.png')); end
end

function ejes()
% Formato comun de los ejes: cuadrado unidad, misma escala, sin marcas
    axis equal; axis([0 1 0 1]); box on;
    set(gca, 'XTick', [], 'YTick', []);
end
