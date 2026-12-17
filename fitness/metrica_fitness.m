function [D, info] = metrica_fitness(celdas_dibujo, objetivo, param)
%METRICA_FITNESS Valor de la funcion objetivo (a minimizar) de un dibujo.
%
%   [D, info] = metrica_fitness(celdas_dibujo, objetivo, param)
%
%   Distancia de Chamfer bidireccional:
%       D = media(dist. de cada celda del DIBUJO a la mas cercana del OBJETIVO)
%         + media(dist. de cada celda del OBJETIVO a la mas cercana del DIBUJO)
%   D = 0 si el dibujo ocupa exactamente las mismas celdas que el objetivo.
%
%   METRICAS (param.metrica)
%     'chamfer'       : Chamfer (modelo final).
%     'chamfer_tinta' : Chamfer + lambda_tinta * |n_dibujo - n_objetivo| / n_objetivo
%     'chamfer_f1'    : Chamfer + lambda_f1 * (1 - F1), con F1 calculado con
%                       una tolerancia de param.f1_tolerancia celdas.
%
%   ENTRADAS
%     celdas_dibujo : K x 2, centros de las celdas del dibujo.
%     objetivo      : struct de forma_objetivo.
%     param         : struct con .metrica (y .lambda_tinta, .lambda_f1,
%                     .f1_tolerancia segun la metrica).
%
%   SALIDAS
%     D    : valor de la funcion objetivo.
%     info : terminos por separado (.d_dib_obj, .d_obj_dib, .chamfer, ...).

    G = objetivo.G;

    % Dibujo -> objetivo: consulta del mapa de distancias precalculado
    ix = round(celdas_dibujo(:, 1) * G + 0.5);
    iy = round(celdas_dibujo(:, 2) * G + 0.5);
    lin_dib = iy + (ix - 1) * G;
    d_dib = objetivo.mapa_dist(lin_dib);

    % Objetivo -> dibujo: solo se calcula para las celdas del objetivo que
    % el dibujo no cubre (las cubiertas tienen distancia 0)
    jx = round(objetivo.celdas(:, 1) * G + 0.5);
    jy = round(objetivo.celdas(:, 2) * G + 0.5);
    cubierta = false(G * G, 1);
    cubierta(lin_dib) = true;
    cubierta = cubierta(jy + (jx - 1) * G);
    d_obj = zeros(size(objetivo.celdas, 1), 1);
    if any(~cubierta)
        d_obj(~cubierta) = distancia_minima(objetivo.celdas(~cubierta, :), celdas_dibujo);
    end

    info.d_dib_obj = mean(d_dib);         % lo que sobra
    info.d_obj_dib = mean(d_obj);         % lo que falta
    info.chamfer   = info.d_dib_obj + info.d_obj_dib;
    info.n_dibujo   = size(celdas_dibujo, 1);
    info.n_objetivo = size(objetivo.celdas, 1);

    if ~isfield(param, 'metrica'); param.metrica = 'chamfer'; end

    switch param.metrica
        case 'chamfer'
            D = info.chamfer;

        case 'chamfer_tinta'
            info.tinta = abs(info.n_dibujo - info.n_objetivo) / info.n_objetivo;
            D = info.chamfer + param.lambda_tinta * info.tinta;

        case 'chamfer_f1'
            tol = param.f1_tolerancia / G;          % tolerancia en unidades [0,1]
            info.precision = mean(d_dib <= tol + 1e-12);
            info.recall    = mean(d_obj <= tol + 1e-12);
            if info.precision + info.recall > 0
                info.f1 = 2 * info.precision * info.recall / (info.precision + info.recall);
            else
                info.f1 = 0;
            end
            D = info.chamfer + param.lambda_f1 * (1 - info.f1);

        otherwise
            error('metrica_fitness:desconocida', 'Metrica desconocida: %s', param.metrica);
    end
end
