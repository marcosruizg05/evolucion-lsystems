%% EXPERIMENTO 3: GENERALIZACION
% Configuraciones A y E sobre la Koch triangular (F-F++F-F, 60 grados)
% con 10 semillas. Resultados en resultados/generalizacion_koch_triangular/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

%% Configuracion del experimento
semillas   = 1:10;
recalcular = false;
carpeta    = fullfile(raiz, 'resultados', 'generalizacion_koch_triangular');

todas   = configuraciones_ablacion();
configs = todas(ismember(todas(:, 1), {'A_basico', 'E_div_bl'}), :);   % solo A y E

base = parametros_por_defecto();
base.mostrar_cada = 0;
base.angulo = 60;                                  % angulo de la regla objetivo
objetivo = forma_objetivo('regla', struct('regla', 'F-F++F-F', 'angulo', 60), base);

fprintf('EXPERIMENTO 3 - Generalizacion: %s\n', objetivo.nombre);

%% Ejecucion (o carga), tabla y figura comparativa
ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta, recalcular);
