%% =====================================================================
%  PRACTICA 1 - COMPUTACION EVOLUTIVA: EVOLUCION DE L-SYSTEMS
%  ---------------------------------------------------------------------
%  Dada una forma objetivo, el algoritmo evolutivo busca la regla del
%  L-system (F,+,-) y el angulo de giro cuyo fractal (axioma F+F+F,
%  10000 simbolos) mejor la dibuja. Funcion objetivo: distancia de
%  Chamfer (0 = dibujo identico a la forma).
%
%  COMO USARLO
%    1) Elegir el modo (seccion 1) y la forma objetivo (seccion 2).
%    2) Cambiar nombre_ejecucion (seccion 3) para no sobrescribir resultados.
%    3) Pulsar Run (F5). Los resultados y las figuras se guardan en
%       resultados/<nombre_ejecucion>/.
%
%  No necesita ninguna toolbox. Los experimentos estan en experimentos/.
%  =====================================================================

clear; close all; clc;

% Anadir las carpetas del proyecto al path
raiz = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'graficas'), ...
        fullfile(raiz, 'experimentos'));

% Parametros del modelo final
param = parametros_modelo_final();

%% ===================== 1) MODO DEL ANGULO ==============================
% 'barrido': el metodo prueba todos los angulos y elige el mejor (varios minutos).
% 'fijo'   : una sola ejecucion con el angulo indicado (unos 10 s, para pruebas).
modo_angulo = 'barrido';

% --- Modo 'barrido' ---
ks                  = 3:12;      % angulos probados: 360/k grados
semillas_por_angulo = 3;         % ejecuciones por angulo
criterio            = 'minima';  % 'minima' (mejor ejecucion) | 'media'
parada_exacta       = true;      % parar al encontrar una solucion exacta (D = 0)

% --- Modo 'fijo' ---
param.angulo = 90;               % angulo de giro en grados

%% ===================== 2) FORMA OBJETIVO ===============================
% Formas disponibles:
%   Validacion (solucion exacta conocida): 'koch_cuadrada', 'koch_triangular'
%   Formas geometricas: 'triangulo', 'cuadrado', 'hexagono', 'estrella',
%                       'circulo', 'corazon'
%   Fractales clasicos: 'minkowski', 'copo_koch'
% Para usar otra regla cualquiera como objetivo:
%   tipo_objetivo = 'regla';
%   opciones_objetivo = struct('regla', 'F+F-F-F+F', 'angulo', 90);
tipo_objetivo     = 'koch_cuadrada';
opciones_objetivo = struct();

%% ===================== 3) PARAMETROS PRINCIPALES ======================
% (el resto de parametros esta en evolutivo/parametros_por_defecto.m)
param.N            = 50;      % tamano de la poblacion (minimo 20)
param.generaciones = 150;     % maximo de generaciones por ejecucion
param.semilla      = 1;       % semilla aleatoria del modo 'fijo'
param.mostrar_cada = 10;      % progreso cada X generaciones en modo 'fijo' (0 = nunca)

nombre_ejecucion = 'main_koch_cuadrada';   % carpeta de resultados

%% ===================== 4) EJECUCION ===================================
objetivo = forma_objetivo(tipo_objetivo, opciones_objetivo, param);
carpeta  = fullfile(raiz, 'resultados', nombre_ejecucion);
if ~exist(carpeta, 'dir'); mkdir(carpeta); end
fprintf('Forma objetivo: %s\n', objetivo.nombre);

switch modo_angulo
    case 'barrido'
        fprintf('Modo BARRIDO: %d angulos x %d semillas (N = %d, %d generaciones)\n\n', ...
                numel(ks), semillas_por_angulo, param.N, param.generaciones);
        param.mostrar_cada = 0;
        sol = metodo_completo(objetivo, param, ks, 1:semillas_por_angulo, criterio, parada_exacta);
        res = sol.res;

        % Tabla angulo -> D
        fprintf('\n%8s %10s %10s  %s\n', 'Angulo', 'D minima', 'D media', 'mejor regla');
        for i = 1:numel(ks)
            [dmin, is] = min(sol.Dmat(:, i));
            if isnan(dmin)
                fprintf('%8.2f %21s\n', sol.angulos(i), '(no ejecutado)');
            else
                fprintf('%8.2f %10.4f %10.4f  %s\n', sol.angulos(i), dmin, ...
                        mean(sol.Dmat(:, i), 'omitnan'), sol.reglas{is, i});
            end
        end
        fprintf('\nAngulo elegido (criterio ''%s''): %.4g grados\n', criterio, sol.angulo);
        fprintf('Tiempo total del barrido: %.1f s\n', sol.tiempo);

        % Grafica D frente al angulo
        figure('Name', 'Barrido de angulos', 'Position', [100 100 700 400]);
        plot(sol.angulos, sol.Dmat', 'o-', 'Color', [0.75 0.75 0.75]); hold on;
        plot(sol.angulos, min(sol.Dmat, [], 1), 's-', 'Color', [0 0.3 0.8], 'LineWidth', 2);
        xline(sol.angulo, 'r--', 'elegido');
        set(gca, 'XDir', 'reverse'); grid on;
        xlabel('Angulo de giro (grados)'); ylabel('Mejor D');
        title('Barrido de angulos (azul: mejor de las semillas)');
        saveas(gcf, fullfile(carpeta, 'barrido_angulos.png'));
        save(fullfile(carpeta, 'barrido.mat'), 'sol');

    case 'fijo'
        fprintf('Modo FIJO: angulo = %g grados, N = %d, %d generaciones\n\n', ...
                param.angulo, param.N, param.generaciones);
        rng(param.semilla);
        res = algoritmo_evolutivo(objetivo, param);

    otherwise
        error('modo_angulo debe ser ''barrido'' o ''fijo''.');
end

%% ===================== 5) RESULTADOS ==================================
fprintf('\n================ RESULTADO ================\n');
fprintf('Mejor regla      : F -> %s\n', res.mejor_regla);
fprintf('Angulo           : %.4g grados\n', res.mejor_angulo);
fprintf('Distancia D      : %.6f\n', res.mejor_D);
fprintf('Generaciones     : %d (reinicios: %d)\n', res.generaciones_ejecutadas, res.n_reinicios);
fprintf('Tiempo (esta ejecucion): %.2f s\n', res.tiempo);

param.angulo = res.mejor_angulo;     % dibujar con el angulo de la solucion
dibujar_resultados(res, objetivo, param, carpeta);
save(fullfile(carpeta, 'resultado.mat'), 'res', 'param', 'objetivo');
fprintf('Figuras y resultados guardados en: %s\n', carpeta);
