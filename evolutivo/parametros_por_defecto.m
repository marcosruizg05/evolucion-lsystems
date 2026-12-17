function param = parametros_por_defecto()
%PARAMETROS_POR_DEFECTO Todos los parametros del algoritmo (modelo basico).
%
%   param = parametros_por_defecto()
%
%   Con estos valores el algoritmo es el modelo basico; las mejoras estan
%   desactivadas. El modelo final se obtiene con parametros_modelo_final.
%   Para cambiar un parametro basta con sobrescribirlo:
%       param = parametros_por_defecto();
%       param.N = 100;

    % ---------------- L-system ----------------
    param.axioma   = 'F+F+F';   % axioma fijo
    param.longitud = 10000;     % longitud de la cadena S
    param.angulo   = 90;        % angulo de giro en grados
    param.G        = 64;        % resolucion de la rejilla de la funcion objetivo

    % ---------------- Funcion objetivo ----------------
    param.metrica       = 'chamfer'; % 'chamfer' | 'chamfer_tinta' | 'chamfer_f1'
    param.lambda_tinta  = 0.1;       % peso del termino de tinta ('chamfer_tinta')
    param.lambda_f1     = 0.2;       % peso del termino (1 - F1) ('chamfer_f1')
    param.f1_tolerancia = 1.5;       % tolerancia del F1, en celdas

    % ---------------- Codificacion ----------------
    param.long_min = 3;         % longitud minima de la regla
    param.long_max = 15;        % longitud maxima de la regla

    % ---------------- Algoritmo evolutivo ----------------
    param.N            = 50;     % tamano de la poblacion
    param.generaciones = 150;    % numero maximo de generaciones
    param.k_torneo     = 3;      % tamano del torneo
    param.elitismo     = 2;      % mejores individuos que pasan sin cambios
    param.p_cruce      = 0.9;    % probabilidad de cruce
    param.p_mut_gen    = 1/15;   % probabilidad de mutacion puntual de cada gen
    param.p_mut_fin    = 0.2;    % probabilidad de desplazar el '&'
    param.tolerancia   = 1e-9;   % se para si el mejor D baja de este valor
    param.max_evaluaciones = 0;  % maximo de evaluaciones (0 = sin limite)
    param.usar_cache   = true;   % guardar el fitness de reglas ya evaluadas

    % ---------------- Busqueda local ----------------
    param.busqueda_local = false; % activar la busqueda local
    param.bl_cada        = 10;    % cada cuantas generaciones
    param.bl_num         = 2;     % sobre cuantos de los mejores individuos
    param.bl_max_pasos   = 20;    % maximo de pasos de mejora por llamada
    param.bl_simplificar = false; % incluir en el vecindario la regla simplificada

    % ---------------- Diversidad ----------------
    param.eliminar_duplicados = false; % sustituir individuos con la misma D por aleatorios
    param.p_mut_insercion   = 0;  % probabilidad de insertar un simbolo
    param.p_mut_borrado     = 0;  % probabilidad de borrar un simbolo
    param.p_mut_espejo      = 0;  % probabilidad de invertir + <-> - en un bloque
    param.p_mut_duplicacion = 0;  % probabilidad de duplicar un bloque de 2-4 simbolos

    % ---------------- Reinicios ----------------
    param.reinicio_estancamiento = 0; % reiniciar la poblacion tras X generaciones
                                      % sin mejora (0 = desactivado)

    % ---------------- Angulo evolutivo ----------------
    param.angulo_evolutivo = false; % true: cada individuo lleva su angulo 360/k
    param.k_min         = 3;     % angulo maximo = 360/3
    param.k_max         = 24;    % angulo minimo = 360/24
    param.sigma_inicial = 2;     % paso de mutacion inicial de k
    param.sigma_min     = 0.3;   % limites del paso de mutacion
    param.sigma_max     = 6;
    param.tau           = 0.5;   % tasa de aprendizaje de sigma
    param.p_mut_angulo  = 0.2;   % probabilidad de mutar el angulo

    % ---------------- Ejecucion ----------------
    param.semilla      = 1;      % semilla aleatoria
    param.mostrar_cada = 10;     % mostrar progreso cada X generaciones (0 = nunca)
end
