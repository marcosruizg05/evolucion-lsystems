%% EXPERIMENTO 1: MODELO BASICO CON 10 SEMILLAS
% Modelo basico sobre la Koch cuadrada (F+F-F-F+F, 90 grados) con 10
% semillas: tasa de exito, D final y tiempo.
% Resultados en resultados/exp1_linea_base_10semillas/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'));

%% Configuracion
param = parametros_por_defecto();     % modelo basico, sin cambios
param.mostrar_cada = 0;               % sin mensajes por generacion
semillas = 1:10;

objetivo = forma_objetivo('regla', struct('regla', 'F+F-F-F+F', 'angulo', 90), param);
nombre   = 'exp1_linea_base_10semillas';
carpeta  = fullfile(raiz, 'resultados', nombre);

fprintf('EXPERIMENTO 1 - %s\n', objetivo.nombre);
fprintf('N = %d, generaciones = %d, torneo = %d, elitismo = %d, semillas = %d..%d\n\n', ...
        param.N, param.generaciones, param.k_torneo, param.elitismo, semillas(1), semillas(end));

%% Ejecucion
t_total = tic;
[resumen, resultados] = ejecutar_semillas(objetivo, param, semillas);
t_total = toc(t_total);

%% Resumen estadistico
fallos = ~resumen.exito;
fprintf('\n=============== RESUMEN (%d ejecuciones) ===============\n', numel(semillas));
fprintf('Tasa de exito                 : %.0f%% (%d de %d)\n', resumen.tasa_exito, ...
        sum(resumen.exito), numel(semillas));
if any(resumen.exito)
    fprintf('Generacion de exito (media)   : %.1f +- %.1f  [min %d, max %d]\n', ...
            mean(resumen.gen_exito(resumen.exito)), std(resumen.gen_exito(resumen.exito)), ...
            min(resumen.gen_exito), max(resumen.gen_exito));
end
if any(fallos)
    fprintf('Mejor D en los fallos (media) : %.4f +- %.4f\n', ...
            mean(resumen.mejor_D(fallos)), std(resumen.mejor_D(fallos)));
end
fprintf('Mejor D final (todas)         : %.4f +- %.4f\n', mean(resumen.mejor_D), std(resumen.mejor_D));
fprintf('Tiempo por ejecucion          : %.2f +- %.2f s\n', mean(resumen.tiempo), std(resumen.tiempo));
fprintf('Tiempo total del experimento  : %.1f s\n', t_total);

%% Graficas y guardado
dibujar_estadisticas(resumen, ['Exp. 1 (linea base): ' objetivo.nombre], carpeta);
save(fullfile(carpeta, 'resumen.mat'), 'resumen', 'resultados', 'param', 'objetivo');
fprintf('Resultados guardados en: %s\n', carpeta);
