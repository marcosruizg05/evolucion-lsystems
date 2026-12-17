function idx = seleccion_torneo(D, k)
%SELECCION_TORNEO Selecciona un individuo por torneo de tamano k.
%
%   idx = seleccion_torneo(D, k)
%
%   Elige k individuos al azar (sin repeticion) y devuelve el de menor D.
%
%   ENTRADAS
%     D : vector N x 1 con la distancia (fitness) de cada individuo.
%     k : tamano del torneo.
%
%   SALIDAS
%     idx : fila de la poblacion del individuo ganador.

    N = numel(D);
    participantes = randperm(N, k);
    [~, mejor] = min(D(participantes));
    idx = participantes(mejor);
end
