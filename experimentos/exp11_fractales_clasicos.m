%% EXPERIMENTO 11: FRACTALES CLASICOS
% Metodo completo sobre la isla de Minkowski y el copo de nieve de Koch,
% dibujados con su propio L-system. Resultados en resultados/fractales_clasicos/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

ejecutar_formas({'minkowski', 'copo_koch'}, struct(), ...
                fullfile(raiz, 'resultados', 'fractales_clasicos'), false);
