function [celdas, mascara] = rasterizar_dibujo(xn, yn, G)
%RASTERIZAR_DIBUJO Celdas de una rejilla GxG que ocupa un dibujo normalizado.
%
%   [celdas, mascara] = rasterizar_dibujo(xn, yn, G)
%
%   Cada segmento se subdivide en puntos separados como mucho media celda
%   (para que no queden huecos) y se marcan las celdas que tocan. Cada
%   celda cuenta una sola vez.
%
%   ENTRADAS
%     xn, yn : vertices del dibujo normalizados a [0,1] (normalizar_puntos).
%     G      : resolucion de la rejilla (G x G celdas).
%
%   SALIDAS
%     celdas  : K x 2 con los centros (x,y) de las K celdas ocupadas.
%     mascara : matriz logica G x G (fila = y, columna = x).

    xn = xn(:);  yn = yn(:);

    % 1) Subdividir los segmentos
    dx = diff(xn);  dy = diff(yn);
    long_seg = sqrt(dx.^2 + dy.^2);
    m = max(1, ceil(max(long_seg) * G * 2));     % subdivisiones por segmento

    if m == 1
        px = xn;  py = yn;
    else
        t = (0:m-1) / m;
        px = xn(1:end-1) + dx .* t;              % numSeg x m
        py = yn(1:end-1) + dy .* t;
        px = [px(:); xn(end)];
        py = [py(:); yn(end)];
    end

    % 2) Coordenadas -> indice de celda (el punto 1.0 va a la celda G)
    ix = min(G, floor(px * G) + 1);
    iy = min(G, floor(py * G) + 1);

    % 3) Celdas unicas (mascara logica + find)
    lineal_pts = iy + (ix - 1) * G;
    marcada = false(G * G, 1);
    marcada(lineal_pts) = true;
    lineal = find(marcada);
    fila = mod(lineal - 1, G) + 1;
    col  = floor((lineal - 1) / G) + 1;
    celdas = [(col - 0.5) / G, (fila - 0.5) / G];

    if nargout > 1
        mascara = reshape(marcada, G, G);
    end
end
