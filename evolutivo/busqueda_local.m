function [genes, D, n_eval, n_pasos, k] = busqueda_local(genes, D, objetivo, param, cache, k)
%BUSQUEDA_LOCAL Mejora un individuo por ascenso de colinas (hill climbing).
%
%   [genes, D, n_eval, n_pasos, k] = busqueda_local(genes, D, objetivo, param, cache, k)
%
%     Repetir (como mucho param.bl_max_pasos veces):
%         Evaluar todos los vecinos del individuo actual
%         Si el mejor vecino tiene menor D -> moverse a el
%         Si no -> parar (optimo local)
%
%   Vecindario:
%   - vecinos_regla (sustituir, insertar o borrar un simbolo).
%   - Si param.bl_simplificar: las reglas simplificadas (simplificar_regla)
%     y sus vecinos.
%   - Si el angulo es evolutivo: la misma regla con k-1 y k+1.
%
%   ENTRADAS
%     genes    : cromosoma (1 x 16) del individuo a mejorar.
%     D        : su fitness actual.
%     objetivo : struct de forma_objetivo.
%     param    : struct de parametros (.angulo, .bl_max_pasos, ...).
%     cache    : cache de fitness (containers.Map) o [].
%     k        : (opcional) gen de angulo del individuo (angulo = 360/k);
%                solo se usa si param.angulo_evolutivo es true.
%
%   SALIDAS
%     genes   : cromosoma mejorado (igual que el de entrada si no mejora).
%     D       : su fitness.
%     n_eval  : numero de evaluaciones de la funcion objetivo realizadas.
%     n_pasos : numero de pasos de mejora dados (0 = ya era optimo local).
%     k       : gen de angulo (posiblemente modificado).

    if nargin < 6; k = NaN; end
    evol_ang = isfield(param, 'angulo_evolutivo') && param.angulo_evolutivo;

    regla   = individuo_a_regla(genes);
    n_eval  = 0;
    n_pasos = 0;

    for paso = 1:param.bl_max_pasos
        if evol_ang
            angulo = 360 / k;
        else
            angulo = param.angulo;
        end

        % ---- Vecinos de la regla (mismo angulo) ----
        vecinos = vecinos_regla(regla, param);

        % ---- Reglas simplificadas y sus vecinos ----
        if param.bl_simplificar
            simples = simplificar_regla(regla, angulo);
            for s = 1:numel(simples)
                rs = simples{s};
                if numel(rs) >= param.long_min && ~strcmp(rs, regla)
                    vecinos = [vecinos; {rs}; vecinos_regla(rs, param)]; %#ok<AGROW>
                end
            end
            vecinos = unique(vecinos);
            vecinos = vecinos(~strcmp(vecinos, regla));
        end
        ks = repmat(k, numel(vecinos), 1);      % todos con el angulo actual

        % ---- Vecinos de angulo: misma regla con k-1 y k+1 ----
        if evol_ang
            for dk = [-1, 1]
                if k + dk >= param.k_min && k + dk <= param.k_max
                    vecinos{end+1, 1} = regla; %#ok<AGROW>
                    ks(end+1, 1) = k + dk; %#ok<AGROW>
                end
            end
        end

        % ---- Evaluar todos los vecinos ----
        Dv = zeros(numel(vecinos), 1);
        for i = 1:numel(vecinos)
            if evol_ang
                ang_i = 360 / ks(i);
            else
                ang_i = param.angulo;
            end
            Dv(i) = evaluar_fitness(vecinos{i}, ang_i, objetivo, param, cache);
        end
        n_eval = n_eval + numel(vecinos);

        % ---- Moverse al mejor vecino si mejora ----
        [Dmin, imin] = min(Dv);
        if Dmin < D - 1e-12
            regla = vecinos{imin};
            k = ks(imin);
            D = Dmin;
            n_pasos = n_pasos + 1;
            if D <= param.tolerancia    % solucion perfecta: no hace falta seguir
                break
            end
        else
            break                       % ningun vecino mejora: optimo local
        end
    end

    if n_pasos > 0
        genes = regla_a_individuo(regla, genes, param);
    end
end
