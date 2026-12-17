function [resumen, resultados] = ejecutar_semillas(objetivo, param, semillas)
%EJECUTAR_SEMILLAS Ejecuta el algoritmo evolutivo varias veces con semillas distintas.
%
%   [resumen, resultados] = ejecutar_semillas(objetivo, param, semillas)
%
%   Ejecuta algoritmo_evolutivo con cada semilla y resume los resultados.
%
%   ENTRADAS
%     objetivo : struct de forma_objetivo.
%     param    : struct de parametros (param.semilla se ignora).
%     semillas : vector con las semillas a usar, p.ej. 1:10.
%
%   SALIDAS
%     resumen : struct con
%        .semillas
%        .exito        : logico, true si la ejecucion llego a D <= tolerancia
%        .gen_exito    : generacion en que se encontro la solucion (NaN si no)
%        .mejor_D      : mejor D final de cada ejecucion
%        .mejor_regla  : mejor regla final de cada ejecucion
%        .tiempo       : segundos de cada ejecucion
%        .curvas_mejor : (semillas x generaciones+1) mejor D de cada generacion
%                        (si una ejecucion para antes, se repite su ultimo valor)
%        .curvas_media, .curvas_diversidad, .curvas_sigma : idem
%        .n_inmigrantes, .n_reinicios, .bl_llamadas, .bl_mejoras
%        .tasa_exito   : porcentaje de ejecuciones con exito
%     resultados : cell con el struct completo de cada ejecucion.

    nS = numel(semillas);
    nG = param.generaciones + 1;            % incluye la generacion 0

    resumen.semillas     = semillas(:);
    resumen.exito        = false(nS, 1);
    resumen.gen_exito    = nan(nS, 1);
    resumen.mejor_D      = zeros(nS, 1);
    resumen.mejor_regla  = cell(nS, 1);
    resumen.tiempo       = zeros(nS, 1);
    resumen.curvas_mejor = zeros(nS, nG);
    resumen.curvas_media = zeros(nS, nG);
    resultados = cell(nS, 1);

    for s = 1:nS
        rng(semillas(s));                   % semilla de esta ejecucion
        res = algoritmo_evolutivo(objetivo, param);
        resultados{s} = res;

        resumen.mejor_D(s)     = res.mejor_D;
        resumen.mejor_regla{s} = res.mejor_regla;
        resumen.mejor_angulo(s, 1) = res.mejor_angulo;
        resumen.tiempo(s)      = res.tiempo;
        resumen.exito(s)       = res.mejor_D <= param.tolerancia;
        resumen.bl_llamadas(s, 1) = res.bl_llamadas;   % busqueda local: veces aplicada
        resumen.bl_mejoras(s, 1)  = res.bl_mejoras;    % ... y veces que mejoro
        if resumen.exito(s)
            resumen.gen_exito(s) = res.generaciones_ejecutadas;
        end

        % Curvas rellenadas hasta la longitud completa
        n = numel(res.hist_mejor);
        resumen.curvas_mejor(s, :) = [res.hist_mejor', repmat(res.hist_mejor(end), 1, nG - n)];
        resumen.curvas_media(s, :) = [res.hist_media', repmat(res.hist_media(end), 1, nG - n)];
        resumen.curvas_diversidad(s, :) = [res.hist_diversidad', ...
                                           repmat(res.hist_diversidad(end), 1, nG - n)];
        resumen.n_inmigrantes(s, 1) = res.n_inmigrantes;
        resumen.n_reinicios(s, 1)   = res.n_reinicios;
        resumen.curvas_sigma(s, :) = [res.hist_sigma', repmat(res.hist_sigma(end), 1, nG - n)];

        fprintf('  Semilla %3d | exito = %d | gen = %4s | D = %.4f | %6.2f s | BL %d/%d | regla = %s (%.4g grados)\n', ...
                semillas(s), resumen.exito(s), num2str(resumen.gen_exito(s)), ...
                res.mejor_D, res.tiempo, res.bl_mejoras, res.bl_llamadas, res.mejor_regla, ...
                res.mejor_angulo);
    end

    resumen.tasa_exito = 100 * mean(resumen.exito);
end
