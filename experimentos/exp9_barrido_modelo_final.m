%% EXPERIMENTO 9: METODO COMPLETO SOBRE LAS CURVAS DE KOCH
% Barrido de angulos (k = 3..12) con el modelo final y 5 semillas sobre
% las dos curvas de Koch. Muestra la tabla angulo -> D y con que
% frecuencia se elige el angulo correcto usando 1, 2, 3 o 5 semillas
% (criterios 'media' y 'minima'). Resultados en resultados/barrido_modelo_final/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

semillas   = 1:5;
ks         = 3:12;
recalcular = false;
carpeta    = fullfile(raiz, 'resultados', 'barrido_modelo_final');
if ~exist(carpeta, 'dir'); mkdir(carpeta); end

base = parametros_modelo_final();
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

    % ---------- Tabla por angulo ----------
    Dmat = cell2mat(cellfun(@(b) b.D, barridos, 'UniformOutput', false));   % semillas x angulos
    angs = 360 ./ ks;
    t_total = cellfun(@(b) b.tiempo, barridos);
    fprintf('\n=== %s (correcto: %g grados) ===\n', objetivo.nombre, ang_ok);
    fprintf('Tiempo por barrido (10 angulos): %.0f +- %.0f s\n', mean(t_total), std(t_total));
    fprintf('%8s %10s %10s %8s\n', 'Angulo', 'D media', 'D minima', 'Exitos');
    for i = 1:numel(ks)
        fprintf('%8.2f %10.4f %10.4f %5d/%d\n', angs(i), mean(Dmat(:, i)), min(Dmat(:, i)), ...
                sum(Dmat(:, i) <= base.tolerancia), size(Dmat, 1));
    end

    % ---------- ¿Con cuantas semillas se elige el angulo correcto? ----------
    fprintf('\n%10s %22s %22s\n', 'Semillas', 'Acierto (D media)', 'Acierto (D minima)');
    for ns = [1 2 3 5]
        P = nchoosek(1:numel(semillas), ns);
        ac_media = 0;  ac_min = 0;
        for p = 1:size(P, 1)
            sub = Dmat(P(p, :), :);
            [~, i1] = min(mean(sub, 1));
            [~, i2] = min(min(sub, [], 1));
            ac_media = ac_media + (abs(angs(i1) - ang_ok) < 1e-9);
            ac_min   = ac_min   + (abs(angs(i2) - ang_ok) < 1e-9);
        end
        fprintf('%10d %15d/%d (%3.0f%%) %15d/%d (%3.0f%%)\n', ns, ac_media, size(P, 1), ...
                100 * ac_media / size(P, 1), ac_min, size(P, 1), 100 * ac_min / size(P, 1));
    end

    % ---------- Grafica: D frente al angulo ----------
    figure('Name', nombre, 'Position', [100 100 750 420]);
    plot(angs, Dmat', 'o-', 'Color', [0.75 0.75 0.75]); hold on;
    plot(angs, mean(Dmat, 1), 's-', 'Color', [0 0.3 0.8], 'LineWidth', 2, 'MarkerFaceColor', [0 0.3 0.8]);
    xline(ang_ok, 'r--', sprintf('correcto: %g°', ang_ok), 'LineWidth', 1.2);
    set(gca, 'XDir', 'reverse');  grid on; box on;
    xlabel('Angulo de giro (grados)'); ylabel('Mejor D');
    title(sprintf('Barrido de angulos (modelo final) - %s', objetivo.nombre), 'Interpreter', 'none');
    saveas(gcf, fullfile(carpeta, [nombre '_D_vs_angulo.png']));
end
