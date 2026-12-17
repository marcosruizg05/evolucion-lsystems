%% EXPERIMENTO 2: ESTUDIO DE ABLACION
% Configuraciones A..H (configuraciones_ablacion.m) sobre la Koch cuadrada
% con 10 semillas. Resultados en resultados/ablacion/.
% Con recalcular = false se cargan los resultados ya guardados.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

%% Configuracion del experimento
semillas    = 1:10;
recalcular  = false;     % true = volver a ejecutar aunque existan resultados
carpeta_abl = fullfile(raiz, 'resultados', 'ablacion');

configs = configuraciones_ablacion();     % tabla A..E (experimentos/configuraciones_ablacion.m)

base = parametros_por_defecto();
base.mostrar_cada = 0;
objetivo = forma_objetivo('regla', struct('regla', 'F+F-F-F+F', 'angulo', 90), base);

%% Ejecucion (o carga), tabla y figura comparativa
ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta_abl, recalcular);
