%% EXPERIMENTO 5: ANGULO EVOLUTIVO
% Compara E (angulo fijo correcto) con G (angulo evolutivo, k = 3..24) en
% las dos curvas de Koch con 10 semillas. Muestra el angulo encontrado
% por G en cada semilla y la evolucion de sigma.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

semillas   = 1:10;
recalcular = false;

todas   = configuraciones_ablacion();
configs = todas(ismember(todas(:, 1), {'E_div_bl', 'G_angulo_evol'}), :);

objetivos = {
    'Koch cuadrada',   'F+F-F-F+F', 90, 'ablacion'
    'Koch triangular', 'F-F++F-F',  60, 'generalizacion_koch_triangular'
};

for o = 1:size(objetivos, 1)
    base = parametros_por_defecto();
    base.mostrar_cada = 0;
    base.angulo = objetivos{o, 3};     % E usa el angulo correcto; G lo ignora
    objetivo = forma_objetivo('regla', struct('regla', objetivos{o, 2}, ...
                              'angulo', objetivos{o, 3}), base);

    % Se reutiliza la carpeta del experimento anterior de cada objetivo
    % (E ya esta calculado alli y se carga de disco).
    carpeta = fullfile(raiz, 'resultados', objetivos{o, 4});
    fprintf('\n################ %s ################\n', objetivo.nombre);
    resumenes = ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta, recalcular);

    % ---- Analisis especifico del angulo (configuracion G) ----
    rG = resumenes{2};
    correcto = abs(rG.mejor_angulo - objetivos{o, 3}) < 1e-9;
    fprintf('\nG: mejor angulo encontrado por semilla: %s\n', mat2str(round(rG.mejor_angulo', 2)));
    fprintf('G: ejecuciones con el angulo correcto (%g grados): %d de %d (%.0f%%)\n', ...
            objetivos{o, 3}, sum(correcto), numel(correcto), 100 * mean(correcto));
    fprintf('G: sigma media inicial = %.2f, final = %.2f\n', ...
            mean(rG.curvas_sigma(:, 1)), mean(rG.curvas_sigma(:, end)));

    % Grafica de la evolucion de sigma (autoadaptacion)
    figure('Name', 'Sigma', 'Position', [100 100 600 380]);
    gen = 0:size(rG.curvas_sigma, 2) - 1;
    plot(gen, rG.curvas_sigma', '-', 'Color', [0.8 0.8 0.8]); hold on;
    plot(gen, mean(rG.curvas_sigma, 1), 'b-', 'LineWidth', 2);
    grid on; xlabel('Generacion'); ylabel('\sigma media de la poblacion');
    title(sprintf('Autoadaptacion del paso de mutacion del angulo - %s', objetivos{o, 1}));
    saveas(gcf, fullfile(carpeta, 'G_sigma.png'));
end
