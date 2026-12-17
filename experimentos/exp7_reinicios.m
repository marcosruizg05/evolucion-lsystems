%% EXPERIMENTO 7: REINICIOS
% Compara E con H (E + reinicios tras 20 generaciones sin mejora) en las
% dos curvas de Koch con 10 semillas.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

semillas   = 1:10;
recalcular = false;

todas   = configuraciones_ablacion();
configs = todas(ismember(todas(:, 1), {'E_div_bl', 'H_reinicios'}), :);

objetivos = {
    'Koch cuadrada',   'F+F-F-F+F', 90, 'ablacion'
    'Koch triangular', 'F-F++F-F',  60, 'generalizacion_koch_triangular'
};

for o = 1:size(objetivos, 1)
    base = parametros_por_defecto();
    base.mostrar_cada = 0;
    base.angulo = objetivos{o, 3};
    objetivo = forma_objetivo('regla', struct('regla', objetivos{o, 2}, ...
                              'angulo', objetivos{o, 3}), base);
    carpeta = fullfile(raiz, 'resultados', objetivos{o, 4});
    fprintf('\n################ %s ################\n', objetivo.nombre);
    resumenes = ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta, recalcular);
    fprintf('H: reinicios por ejecucion = %s\n', mat2str(resumenes{2}.n_reinicios'));
end
