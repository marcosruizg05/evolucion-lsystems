function [x, y] = lsys_coordenadas(S, angulo)
%LSYS_COORDENADAS Convierte una cadena del L-system en puntos del plano (tortuga).
%
%   [x, y] = lsys_coordenadas(S, angulo)
%
%   La tortuga parte de (0,0) mirando hacia +X:
%     'F' : avanza una linea de longitud 1
%     '+' : gira 'angulo' grados a la izquierda
%     '-' : gira 'angulo' grados a la derecha
%
%   ENTRADAS
%     S      : cadena del L-system (salida de lsys_expandir).
%     angulo : angulo de giro en grados.
%
%   SALIDAS
%     x, y : vertices del dibujo (numero de F + 1 puntos).
%
%   EJEMPLO
%     [x, y] = lsys_coordenadas(lsys_expandir('F+F-F-F+F'), 90);
%     plot(x, y); axis equal

    S = char(S);

    giro   = angulo * ((S == '+') - (S == '-'));   % giro de cada simbolo
    theta  = cumsum(giro);                         % orientacion en cada posicion
    thetaF = theta(S == 'F');                      % orientacion de cada F

    % Posiciones: suma acumulada de los pasos unitarios
    x = [0, cumsum(cosd(thetaF))];
    y = [0, cumsum(sind(thetaF))];
end
