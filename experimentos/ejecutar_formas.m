function soluciones = ejecutar_formas(formas, opciones_objetivo, carpeta, recalcular)
%EJECUTAR_FORMAS Aplica el metodo completo a una lista de formas objetivo.
%
%   soluciones = ejecutar_formas(formas, opciones_objetivo, carpeta, recalcular)
%
%   Para cada forma ejecuta metodo_completo (k = 3..12, 3 semillas,
%   criterio 'minima') o carga el resultado guardado si recalcular = false.
%   Imprime las tablas de resultados y guarda galeria_formas.png y
%   D_vs_angulo_formas.png en 'carpeta'.

    ks = 3:12;  semillas = 1:3;  criterio = 'minima';
    if ~exist(carpeta, 'dir'); mkdir(carpeta); end
    param = parametros_modelo_final();
    param.mostrar_cada = 0;

    soluciones = cell(numel(formas), 1);
    objetivos  = cell(numel(formas), 1);
    for f = 1:numel(formas)
        objetivos{f} = forma_objetivo(formas{f}, opciones_objetivo, param);
        archivo = fullfile(carpeta, [formas{f} '.mat']);
        if exist(archivo, 'file') && ~recalcular
            load(archivo, 'sol');
            fprintf('[%s] cargado de disco.\n', formas{f});
        else
            fprintf('\n######## %s ########\n', objetivos{f}.nombre);
            sol = metodo_completo(objetivos{f}, param, ks, semillas, criterio);
            save(archivo, 'sol');
            p = param;  p.angulo = sol.angulo;
            dibujar_resultados(sol.res, objetivos{f}, p, fullfile(carpeta, formas{f}));
            close all;
        end
        soluciones{f} = sol;
    end

    % ---------- Tabla resumen ----------
    fprintf('\n%-10s %8s %18s %8s %8s %8s %8s\n', 'Forma', 'Angulo', 'Regla', 'D min', ...
            'D media', 'Consist.', 'Tiempo');
    for f = 1:numel(formas)
        s = soluciones{f};
        ik = find(abs(s.angulos - s.angulo) < 1e-9);
        [~, mejor_por_semilla] = min(s.Dmat, [], 2);       % angulo ganador de cada semilla
        consist = sum(mejor_por_semilla == ik);
        fprintf('%-10s %8.4g %18s %8.4f %8.4f %5d/%d %7.0f s\n', formas{f}, s.angulo, s.regla, ...
                s.D, mean(s.Dmat(:, ik)), consist, size(s.Dmat, 1), s.tiempo);
    end

    % ---------- Tabla angulo -> D minima ----------
    fprintf('\nD minima por angulo:\n%10s', 'Angulo');
    fprintf('%11s', formas{:});  fprintf('\n');
    angs = 360 ./ ks;
    for i = 1:numel(ks)
        fprintf('%10.2f', angs(i));
        for f = 1:numel(formas)
            fprintf('%11.4f', min(soluciones{f}.Dmat(:, i)));
        end
        fprintf('\n');
    end

    % ---------- Galeria ----------
    figure('Name', 'Galeria', 'Position', [40 80 max(500, 250 * numel(formas)) 560]);
    for f = 1:numel(formas)
        s = soluciones{f};  o = objetivos{f};
        [~, xb, yb] = fractal_a_celdas(s.regla, s.angulo, param);
        subplot(2, numel(formas), f);
        plot(o.x, o.y, '-', 'Color', [0.3 0.3 0.3], 'LineWidth', 1.2);
        axis equal; axis([0 1 0 1]); axis off; title(formas{f}, 'Interpreter', 'none');
        subplot(2, numel(formas), numel(formas) + f);
        plot(o.x, o.y, '-', 'Color', [0.8 0.8 0.8], 'LineWidth', 2); hold on;
        plot(xb, yb, '-', 'Color', [0 0.3 0.8], 'LineWidth', 0.6);
        axis equal; axis([0 1 0 1]); axis off;
        title(sprintf('%s  (%.4g°)\nD = %.4f', s.regla, s.angulo, s.D), ...
              'Interpreter', 'none', 'FontSize', 8);
    end
    sgtitle('Objetivo (arriba) y mejor fractal encontrado (abajo)');
    saveas(gcf, fullfile(carpeta, 'galeria_formas.png'));

    % ---------- D minima frente al angulo ----------
    figure('Name', 'D vs angulo', 'Position', [60 60 1000 500]);  hold on;
    for f = 1:numel(formas)
        plot(angs, min(soluciones{f}.Dmat, [], 1), 'o-', 'LineWidth', 1.5, ...
             'DisplayName', formas{f});
    end
    set(gca, 'XDir', 'reverse'); grid on; box on;
    xlabel('Angulo de giro (grados)'); ylabel('D minima (3 semillas)');
    legend('Location', 'northeastoutside', 'Interpreter', 'none');
    title('Barrido de angulos por forma');
    saveas(gcf, fullfile(carpeta, 'D_vs_angulo_formas.png'));
    fprintf('\nResultados guardados en %s\n', carpeta);
end
