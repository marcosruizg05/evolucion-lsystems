%% EXPERIMENTO 6: BARRIDO DE ANGULOS CON LA CONFIGURACION E
% Para cada semilla (1..5) ejecuta la configuracion E con cada angulo
% 360/k (k = 3..12) sobre las dos curvas de Koch y elige el de menor D.
% Resultados en resultados/barrido_angulos/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

semillas   = 1:5;
ks         = 3:12;
recalcular = false;
carpeta    = fullfile(raiz, 'resultados', 'barrido_angulos');
if ~exist(carpeta, 'dir'); mkdir(carpeta); end

% Configuracion E (la mejor con angulo fijo)
todas = configuraciones_ablacion();
cambiosE = todas{strcmp(todas(:, 1), 'E_div_bl'), 3};
base = parametros_por_defecto();
for c = 1:2:numel(cambiosE); base.(cambiosE{c}) = cambiosE{c + 1}; end
base.mostrar_cada = 0;

objetivos = {
    'koch_cuadrada',   'F+F-F-F+F', 90
    'koch_triangular', 'F-F++F-F',  60
};

for o = 1:size(objetivos, 1)
    nombre = objetivos{o, 1};  ang_ok = objetivos{o, 3};
    objetivo = forma_objetivo('regla', struct('regla', objetivos{o, 2}, 'angulo', ang_ok), base);
    archivo = fullfile(carpeta, [nombre '.mat']);

    if exist(archivo, 'file') && ~recalcular
        load(archivo, 'barridos');
        fprintf('[%s] cargado de disco.\n', nombre);
    else
        fprintf('\n######## %s ########\n', objetivo.nombre);
        barridos = cell(numel(semillas), 1);
        for s = 1:numel(semillas)
            barridos{s} = barrido_angulos(objetivo, base, ks, semillas(s));
            b = barridos{s};
            fprintf('  Semilla %d | elegido %6.2f grados | D = %.4f | regla = %s | %.0f s\n', ...
                    semillas(s), b.mejor_angulo, b.mejor_D, b.mejor_regla, b.tiempo);
        end
        save(archivo, 'barridos', 'ks', 'semillas');
    end

    % ---------- Resumen ----------
    Dmat = cell2mat(cellfun(@(b) b.D, barridos, 'UniformOutput', false));   % semillas x angulos
    angs = 360 ./ ks;
    elegido  = cellfun(@(b) b.mejor_angulo, barridos);
    correcto = abs(elegido - ang_ok) < 1e-9;
    exito    = cellfun(@(b) b.mejor_D, barridos) <= base.tolerancia;
    t_total  = cellfun(@(b) b.tiempo, barridos);

    fprintf('\n=== %s ===\n', objetivo.nombre);
    fprintf('Angulo elegido por semilla: %s\n', mat2str(round(elegido', 2)));
    fprintf('Angulo correcto (%g) elegido: %d de %d (%.0f%%)\n', ang_ok, sum(correcto), ...
            numel(correcto), 100 * mean(correcto));
    fprintf('Exito (D = 0): %d de %d\n', sum(exito), numel(exito));
    fprintf('Tiempo por barrido: %.0f +- %.0f s\n', mean(t_total), std(t_total));
    fprintf('\n%8s %10s %10s %10s\n', 'Angulo', 'D media', 'D minima', 'n. veces mejor');
    [~, imin] = min(Dmat, [], 2);
    for i = 1:numel(ks)
        fprintf('%8.2f %10.4f %10.4f %10d\n', angs(i), mean(Dmat(:, i)), min(Dmat(:, i)), sum(imin == i));
    end

    % ---------- Grafica: D frente al angulo ----------
    figure('Name', nombre, 'Position', [100 100 750 420]);
    plot(angs, Dmat', 'o-', 'Color', [0.75 0.75 0.75]); hold on;
    plot(angs, mean(Dmat, 1), 's-', 'Color', [0 0.3 0.8], 'LineWidth', 2, 'MarkerFaceColor', [0 0.3 0.8]);
    xline(ang_ok, 'r--', sprintf('correcto: %g°', ang_ok), 'LineWidth', 1.2);
    set(gca, 'XDir', 'reverse');  grid on; box on;
    xlabel('Angulo de giro (grados)'); ylabel('Mejor D');
    title(sprintf('Barrido de angulos - %s', objetivo.nombre), 'Interpreter', 'none');
    legend({'cada semilla'}, 'Location', 'northwest');
    saveas(gcf, fullfile(carpeta, [nombre '_D_vs_angulo.png']));
end
