function sol = metodo_completo(objetivo, param, ks, semillas, criterio, parada_exacta)
%METODO_COMPLETO Metodo final: barrido de angulos + modelo final, con varias semillas.
%
%   sol = metodo_completo(objetivo, param, ks, semillas, criterio, parada_exacta)
%
%   Para cada semilla ejecuta barrido_angulos (el evolutivo con cada angulo
%   360/k) y elige el angulo segun el criterio:
%     'minima' : el angulo con la mejor ejecucion (menor D).
%     'media'  : el angulo con menor D media entre las semillas.
%   Devuelve la mejor regla obtenida con el angulo elegido.
%
%   ENTRADAS
%     objetivo : struct de forma_objetivo.
%     param    : parametros del modelo (parametros_modelo_final).
%     ks       : vector de k (angulos 360/k). Por defecto 3:12.
%     semillas : vector de semillas. Por defecto 1:3.
%     criterio : 'minima' (por defecto) o 'media'.
%     parada_exacta : true para parar en cuanto una ejecucion obtiene D = 0
%                (solo con 'minima'). Por defecto false.
%
%   EJEMPLO
%     param = parametros_modelo_final();
%     sol = metodo_completo(forma_objetivo('estrella'), param);
%
%   SALIDAS
%     sol : struct con
%        .angulo, .regla, .D : solucion elegida
%        .res      : resultado completo (algoritmo_evolutivo) de esa ejecucion
%        .angulos  : angulos probados
%        .Dmat     : matriz (semillas x angulos) con la mejor D de cada
%                    ejecucion (NaN = no ejecutado)
%        .reglas   : cell (semillas x angulos) con la mejor regla de cada ejecucion
%        .tiempo   : tiempo total en segundos
%        .criterio, .semillas

    if nargin < 3 || isempty(ks);       ks = 3:12;          end
    if nargin < 4 || isempty(semillas); semillas = 1:3;     end
    if nargin < 5 || isempty(criterio); criterio = 'minima'; end
    if nargin < 6 || isempty(parada_exacta); parada_exacta = false; end
    if ~strcmp(criterio, 'minima')
        parada_exacta = false;      % la media necesita todas las ejecuciones
    end

    t = tic;
    nS = numel(semillas);  nK = numel(ks);
    Dmat = nan(nS, nK);  reglas = cell(nS, nK);  resultados = cell(nS, nK);
    for s = 1:nS
        b = barrido_angulos(objetivo, param, ks, semillas(s), parada_exacta);
        Dmat(s, :) = b.D;
        reglas(s, :) = b.reglas;
        resultados(s, :) = b.resultados;
        fprintf('  Semilla %d terminada (%.0f s): mejor %s a %.4g grados, D = %.4f\n', ...
                semillas(s), b.tiempo, b.mejor_regla, b.mejor_angulo, b.mejor_D);
        if parada_exacta && b.exacta
            fprintf('  Solucion exacta encontrada (D = 0): se detiene el barrido.\n');
            break
        end
    end

    % ---- Eleccion del angulo ----
    % (min ignora los NaN de los angulos no ejecutados)
    switch criterio
        case 'minima'
            [~, ik] = min(min(Dmat, [], 1));
        case 'media'
            [~, ik] = min(mean(Dmat, 1));
        otherwise
            error('metodo_completo:criterio', 'Criterio desconocido: %s', criterio);
    end
    % Mejor ejecucion con el angulo elegido
    [~, is] = min(Dmat(:, ik));

    sol.angulos  = 360 ./ ks;
    sol.angulo   = sol.angulos(ik);
    sol.regla    = reglas{is, ik};
    sol.D        = Dmat(is, ik);
    sol.res      = resultados{is, ik};
    sol.Dmat     = Dmat;
    sol.reglas   = reglas;
    sol.tiempo   = toc(t);
    sol.criterio = criterio;
    sol.semillas = semillas;
end
