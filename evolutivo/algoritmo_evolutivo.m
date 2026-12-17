function res = algoritmo_evolutivo(objetivo, param)
%ALGORITMO_EVOLUTIVO Evoluciona reglas de L-system para imitar una forma objetivo.
%
%   res = algoritmo_evolutivo(objetivo, param)
%
%     Poblacion inicial aleatoria y su fitness
%     Para cada generacion:
%         Elitismo  : los param.elitismo mejores pasan sin cambios
%         Seleccion : 2 padres por torneo
%         Cruce     : con probabilidad param.p_cruce
%         Mutacion  : de la regla y, si el angulo es evolutivo, del angulo
%         Evaluacion (funcion objetivo a minimizar)
%         Sustituir individuos duplicados por aleatorios  (eliminar_duplicados)
%         Busqueda local sobre los mejores                (busqueda_local)
%         Reiniciar si no hay mejora                      (reinicio_estancamiento)
%         Parar si D = 0 o se agota el presupuesto
%
%   Si param.angulo_evolutivo es true, cada individuo lleva ademas k
%   (angulo = 360/k) y sigma, guardados en los vectores K y SIG.
%
%   ENTRADAS
%     objetivo : struct creado con forma_objetivo.
%     param    : struct con todos los parametros (ver parametros_por_defecto).
%
%   SALIDAS
%     res : struct con
%        .mejor_genes, .mejor_regla, .mejor_D, .mejor_angulo : mejor individuo
%        .hist_mejor  : mejor D de cada generacion (1 = poblacion inicial)
%        .hist_media  : D media de cada generacion
%        .hist_regla  : regla del mejor individuo de cada generacion
%        .hist_angulo : angulo del mejor individuo de cada generacion
%        .hist_sigma  : sigma media de la poblacion (si el angulo es evolutivo)
%        .hist_diversidad : fraccion de fenotipos distintos en cada generacion
%        .generaciones_ejecutadas, .tiempo (s), .n_llamadas, .n_calculos
%        .bl_llamadas, .bl_mejoras, .bl_pasos, .n_inmigrantes
%        .poblacion_final, .D_final

    t_inicio = tic;
    N = param.N;
    evol_ang = isfield(param, 'angulo_evolutivo') && param.angulo_evolutivo;

    % ---------- Cache de fitness (reglas ya evaluadas) ----------
    if param.usar_cache
        cache = containers.Map('KeyType', 'char', 'ValueType', 'double');
    else
        cache = [];
    end
    n_llamadas = 0;

    % Estadisticas de la busqueda local
    bl_llamadas = 0;    % veces que se ha aplicado
    bl_mejoras  = 0;    % veces que ha mejorado al individuo
    bl_pasos    = 0;    % pasos de mejora totales

    % Individuos aleatorios que sustituyen a los duplicados
    n_inmigrantes = 0;
    param_inmigrante = param;
    param_inmigrante.N = 1;

    % Diversidad: fraccion de valores de D distintos en la poblacion
    diversidad = @(Dv) numel(unique(round(Dv * 1e10))) / numel(Dv);

    % Angulo (en grados) de cada individuo
    function a = angulos(Kv)
        if evol_ang
            a = 360 ./ Kv;
        else
            a = repmat(param.angulo, size(Kv));
        end
    end

    % Funcion auxiliar: evalua todas las filas de una poblacion
    function D = evaluar_poblacion(pob, Kv)
        D = zeros(size(pob, 1), 1);
        ang = angulos(Kv);
        for ii = 1:size(pob, 1)
            regla_ii = individuo_a_regla(pob(ii, :));
            D(ii) = evaluar_fitness(regla_ii, ang(ii), objetivo, param, cache);
        end
        n_llamadas = n_llamadas + size(pob, 1);
    end

    % Genes de angulo de un individuo nuevo aleatorio
    function [k, s] = angulo_aleatorio()
        if evol_ang
            k = randi([param.k_min, param.k_max]);
            s = param.sigma_inicial;
        else
            k = NaN;  s = NaN;          % no se usan (y no se consume azar)
        end
    end

    % ---------- Generacion 0: poblacion inicial aleatoria ----------
    poblacion = inicializar_poblacion(param);
    K = nan(N, 1);  SIG = nan(N, 1);
    for ii = 1:N
        [K(ii), SIG(ii)] = angulo_aleatorio();
    end
    D = evaluar_poblacion(poblacion, K);

    % ---------- Mejor individuo de toda la ejecucion (se guarda aparte) ----------
    mejor_D = inf;  mejor_genes = [];  mejor_K = NaN;
    gens_sin_mejora = 0;               % para detectar el estancamiento
    n_reinicios = 0;
    reinicio = isfield(param, 'reinicio_estancamiento') && param.reinicio_estancamiento > 0;
    actualizar_mejor();

    nG = param.generaciones;
    hist_mejor  = nan(nG + 1, 1);       % +1 porque se incluye la generacion 0
    hist_media  = nan(nG + 1, 1);
    hist_regla  = cell(nG + 1, 1);
    hist_angulo = nan(nG + 1, 1);
    hist_sigma  = nan(nG + 1, 1);
    hist_div    = nan(nG + 1, 1);
    hist_evals  = nan(nG + 1, 1);
    guardar_estadisticas(1);
    mostrar(0);

    % ---------- Bucle de generaciones ----------
    g = 0;
    for g = 1:nG
        nueva  = zeros(size(poblacion));
        nuevaK = nan(N, 1);  nuevaS = nan(N, 1);

        % --- Elitismo: copiar los E mejores ---
        [~, orden] = sort(D);
        E = param.elitismo;
        nueva(1:E, :) = poblacion(orden(1:E), :);
        nuevaK(1:E) = K(orden(1:E));
        nuevaS(1:E) = SIG(orden(1:E));

        % --- Generar el resto de hijos ---
        i = E + 1;
        while i <= N
            % Seleccion de dos padres por torneo
            i1 = seleccion_torneo(D, param.k_torneo);
            i2 = seleccion_torneo(D, param.k_torneo);
            p1 = poblacion(i1, :);  p2 = poblacion(i2, :);

            % Genes de angulo: cada hijo hereda el k de "su" padre
            k1 = K(i1);  k2 = K(i2);  s1 = SIG(i1);  s2 = SIG(i2);

            % Cruce (con probabilidad p_cruce; si no, los hijos son copias)
            if rand < param.p_cruce
                [h1, h2] = cruce_un_punto(p1, p2, param);
                s1 = (SIG(i1) + SIG(i2)) / 2;          % recombinacion intermedia
                s2 = s1;
            else
                h1 = p1;  h2 = p2;
            end

            % Mutacion de la regla
            h1 = mutacion(h1, param);
            h2 = mutacion(h2, param);

            % Mutacion del angulo (solo si es evolutivo)
            if evol_ang
                [k1, s1] = mutacion_angulo(k1, s1, param);
                [k2, s2] = mutacion_angulo(k2, s2, param);
            end

            % Anadir los hijos (el segundo solo si cabe)
            nueva(i, :) = h1;  nuevaK(i) = k1;  nuevaS(i) = s1;
            if i + 1 <= N
                nueva(i + 1, :) = h2;  nuevaK(i + 1) = k2;  nuevaS(i + 1) = s2;
            end
            i = i + 2;
        end

        % --- Evaluacion de la nueva generacion ---
        poblacion = nueva;  K = nuevaK;  SIG = nuevaS;
        D = evaluar_poblacion(poblacion, K);

        % --- Sustituir duplicados (misma D) por individuos aleatorios ---
        % Se conserva el primero, empezando por los mejores; la elite no se toca.
        if param.eliminar_duplicados
            claves = round(D * 1e10);
            vistas = claves(1:E);
            [~, orden_nueva] = sort(D);
            for idx = orden_nueva(:)'
                if idx <= E; continue; end           % la elite no se toca
                if ismember(claves(idx), vistas)
                    poblacion(idx, :) = inicializar_poblacion(param_inmigrante);
                    [K(idx), SIG(idx)] = angulo_aleatorio();
                    D(idx) = evaluar_poblacion(poblacion(idx, :), K(idx));
                    claves(idx) = round(D(idx) * 1e10);
                    n_inmigrantes = n_inmigrantes + 1;
                end
                vistas(end+1) = claves(idx); %#ok<AGROW>
            end
        end

        % --- Busqueda local sobre los mejores individuos distintos ---
        if param.busqueda_local && mod(g, param.bl_cada) == 0
            [~, orden] = sort(D);
            procesadas = {};                 % individuos ya mejorados en esta generacion
            for b = orden(:)'
                if numel(procesadas) >= param.bl_num; break; end
                clave_b = sprintf('%s|%g', individuo_a_regla(poblacion(b, :)), K(b));
                if any(strcmp(procesadas, clave_b)); continue; end   % evitar duplicados
                procesadas{end+1} = clave_b; %#ok<AGROW>

                [poblacion(b, :), D(b), ne, np, kb] = busqueda_local( ...
                    poblacion(b, :), D(b), objetivo, param, cache, K(b));
                if evol_ang; K(b) = kb; end
                n_llamadas  = n_llamadas + ne;
                bl_llamadas = bl_llamadas + 1;
                bl_mejoras  = bl_mejoras + (np > 0);
                bl_pasos    = bl_pasos + np;
            end
        end

        % --- Estadisticas de la generacion ---
        if actualizar_mejor()
            gens_sin_mejora = 0;
        else
            gens_sin_mejora = gens_sin_mejora + 1;
        end
        guardar_estadisticas(g + 1);
        mostrar(g);

        % --- Criterio de parada: solucion perfecta encontrada ---
        if hist_mejor(g + 1) <= param.tolerancia
            if param.mostrar_cada > 0
                fprintf('  Solucion perfecta encontrada en la generacion %d.\n', g);
            end
            break
        end

        % --- Criterio de parada: presupuesto de evaluaciones agotado ---
        if isfield(param, 'max_evaluaciones') && param.max_evaluaciones > 0 ...
                && n_llamadas >= param.max_evaluaciones
            break
        end

        % --- Reinicio: poblacion aleatoria nueva si no hay mejora ---
        % (el mejor encontrado se conserva en mejor_*)
        if reinicio && gens_sin_mejora >= param.reinicio_estancamiento && g < nG
            poblacion = inicializar_poblacion(param);
            for ii = 1:N
                [K(ii), SIG(ii)] = angulo_aleatorio();
            end
            D = evaluar_poblacion(poblacion, K);
            actualizar_mejor();
            gens_sin_mejora = 0;
            n_reinicios = n_reinicios + 1;
            if param.mostrar_cada > 0
                fprintf('  Reinicio %d en la generacion %d (sin mejora en %d generaciones).\n', ...
                        n_reinicios, g, param.reinicio_estancamiento);
            end
        end
    end

    % ---------- Resultados ----------
    res.mejor_genes  = mejor_genes;
    res.mejor_regla  = individuo_a_regla(mejor_genes);
    res.mejor_D      = mejor_D;
    res.mejor_angulo = angulos(mejor_K);
    res.n_reinicios  = n_reinicios;
    res.hist_mejor   = hist_mejor(1:g + 1);
    res.hist_media   = hist_media(1:g + 1);
    res.hist_regla   = hist_regla(1:g + 1);
    res.hist_angulo  = hist_angulo(1:g + 1);
    res.hist_sigma   = hist_sigma(1:g + 1);
    res.hist_diversidad = hist_div(1:g + 1);
    res.hist_evals      = hist_evals(1:g + 1);
    res.n_inmigrantes   = n_inmigrantes;
    res.generaciones_ejecutadas = g;
    res.tiempo      = toc(t_inicio);
    res.n_llamadas  = n_llamadas;
    if param.usar_cache
        % (Count es uint64: se convierte para poder dividir)
        res.n_calculos = double(cache.Count);
    else
        res.n_calculos = n_llamadas;
    end
    res.bl_llamadas = bl_llamadas;
    res.bl_mejoras  = bl_mejoras;
    res.bl_pasos    = bl_pasos;
    res.poblacion_final = poblacion;
    res.K_final = K;
    res.D_final = D;

    % Funcion auxiliar: actualiza el mejor individuo de toda la ejecucion.
    % Devuelve true si la poblacion actual lo ha mejorado.
    function mejora = actualizar_mejor()
        [Dmin, im] = min(D);
        mejora = Dmin < mejor_D - 1e-12;
        if mejora
            mejor_D = Dmin;
            mejor_genes = poblacion(im, :);
            mejor_K = K(im);
        end
    end

    % Funcion auxiliar: guarda las estadisticas de la generacion en la fila f
    function guardar_estadisticas(f)
        hist_mejor(f)  = mejor_D;
        hist_media(f)  = mean(D);
        hist_regla{f}  = individuo_a_regla(mejor_genes);
        hist_angulo(f) = angulos(mejor_K);
        hist_sigma(f)  = mean(SIG);
        hist_div(f)    = diversidad(D);
        hist_evals(f)  = n_llamadas;   % evaluaciones acumuladas hasta esta generacion
    end

    % Funcion auxiliar: mensaje por pantalla cada 'mostrar_cada' generaciones
    function mostrar(gen)
        if param.mostrar_cada > 0 && (mod(gen, param.mostrar_cada) == 0)
            fprintf('  Gen %4d | mejor D = %.4f | D media = %.4f | mejor = %s (%.4g grados)\n', ...
                    gen, hist_mejor(gen + 1), hist_media(gen + 1), hist_regla{gen + 1}, ...
                    hist_angulo(gen + 1));
        end
    end
end
