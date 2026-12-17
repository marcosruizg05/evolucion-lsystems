%% EXPERIMENTO 10: FORMAS GEOMETRICAS
% Metodo completo (barrido de angulos + modelo final) sobre triangulo,
% cuadrado, hexagono, estrella, circulo y corazon.
% Resultados en resultados/formas_contorno/.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), fullfile(raiz, 'experimentos'));

formas = {'triangulo', 'cuadrado', 'hexagono', 'estrella', 'circulo', 'corazon'};
ejecutar_formas(formas, struct(), ...
                fullfile(raiz, 'resultados', 'formas_contorno'), false);
