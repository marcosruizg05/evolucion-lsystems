function [xn, yn, escala] = normalizar_puntos(x, y)
%NORMALIZAR_PUNTOS Centra y escala un dibujo dentro del cuadrado [0,1]^2.
%
%   [xn, yn, escala] = normalizar_puntos(x, y)
%
%   Escala el dibujo con el mismo factor en X e Y (sin deformarlo) para que
%   el lado mas largo de su caja mida 1, y centra el lado mas corto.
%
%   ENTRADAS
%     x, y : coordenadas de los puntos.
%
%   SALIDAS
%     xn, yn : coordenadas normalizadas, dentro de [0,1].
%     escala : factor de escala aplicado.
%
%   EJEMPLO
%     [xn, yn] = normalizar_puntos([0 2 2 0], [0 0 1 1]);
%     % xn = [0 1 1 0], yn = [0.25 0.25 0.75 0.75]

    xmin = min(x);  xmax = max(x);
    ymin = min(y);  ymax = max(y);
    ancho = xmax - xmin;
    alto  = ymax - ymin;

    lado = max(ancho, alto);
    if lado < eps
        lado = 1;                   % evita dividir por cero
    end
    escala = 1 / lado;

    xn = (x - xmin) * escala + (1 - ancho * escala) / 2;
    yn = (y - ymin) * escala + (1 - alto  * escala) / 2;
end
