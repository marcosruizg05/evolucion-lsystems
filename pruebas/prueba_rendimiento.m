%% PRUEBA DE RENDIMIENTO
% Ejecuta la configuracion E con 3 semillas sobre la Koch cuadrada.
% La primera vez guarda el resultado como referencia; las siguientes
% comprueba que el resultado es identico y compara el tiempo.

clear; close all; clc;
raiz = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz, 'lsystem'), fullfile(raiz, 'fitness'), ...
        fullfile(raiz, 'evolutivo'), fullfile(raiz, 'experimentos'));
archivo_ref = fullfile(raiz, 'resultados', 'pruebas', 'rendimiento_referencia.mat');

todas = configuraciones_ablacion();
cambios = todas{strcmp(todas(:, 1), 'E_div_bl'), 3};
param = parametros_por_defecto();
for c = 1:2:numel(cambios); param.(cambios{c}) = cambios{c + 1}; end
param.mostrar_cada = 0;
objetivo = forma_objetivo('regla', struct('regla', 'F+F-F-F+F', 'angulo', 90), param);

semillas = [1 2 4];          % dos fallos y un caso intermedio (ejecuciones completas)
actual = struct('regla', {}, 'D', {}, 'gens', {}, 'tiempo', {});
for s = 1:numel(semillas)
    rng(semillas(s));
    r = algoritmo_evolutivo(objetivo, param);
    actual(s).regla = r.mejor_regla;  actual(s).D = r.mejor_D;
    actual(s).gens = r.generaciones_ejecutadas;  actual(s).tiempo = r.tiempo;
    fprintf('Semilla %d: %6.2f s | %s | D = %.10f | gens = %d\n', semillas(s), ...
            r.tiempo, r.mejor_regla, r.mejor_D, r.generaciones_ejecutadas);
end

if ~exist(archivo_ref, 'file')
    referencia = actual; %#ok<NASGU>
    save(archivo_ref, 'referencia', 'semillas');
    fprintf('\nReferencia guardada (tiempo total %.1f s).\n', sum([actual.tiempo]));
else
    load(archivo_ref, 'referencia');
    iguales = arrayfun(@(i) strcmp(actual(i).regla, referencia(i).regla) && ...
              abs(actual(i).D - referencia(i).D) < 1e-12 && actual(i).gens == referencia(i).gens, ...
              1:numel(semillas));
    fprintf('\nResultados identicos a la referencia: %d de %d\n', sum(iguales), numel(iguales));
    fprintf('Tiempo total: referencia %.1f s -> ahora %.1f s (%.0f%% menos)\n', ...
            sum([referencia.tiempo]), sum([actual.tiempo]), ...
            100 * (1 - sum([actual.tiempo]) / sum([referencia.tiempo])));
end
