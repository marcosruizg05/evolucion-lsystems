function [S, n] = lsys_expandir(regla, axioma, longitud)
%LSYS_EXPANDIR Expande un L-system (F,+,-) hasta una longitud fija.
%
%   [S, n] = lsys_expandir(regla)
%   [S, n] = lsys_expandir(regla, axioma, longitud)
%
%   Sustituye repetidamente cada F por la regla, empezando por el axioma,
%   hasta tener al menos 'longitud' simbolos, y se queda con los primeros
%   'longitud'.
%
%   ENTRADAS
%     regla    : parte derecha de F -> regla (solo F, + y -; al menos una F).
%     axioma   : (opcional) cadena inicial. Por defecto 'F+F+F'.
%     longitud : (opcional) longitud de S. Por defecto 10000.
%
%   SALIDAS
%     S : cadena de 1 x longitud simbolos.
%     n : numero de iteraciones realizadas.
%
%   EJEMPLO
%     S = lsys_expandir('F+F-F-F+F');   % numel(S) = 10000

    if nargin < 2 || isempty(axioma)
        axioma = 'F+F+F';
    end
    if nargin < 3 || isempty(longitud)
        longitud = 10000;
    end

    % Comprobaciones de la regla
    regla = char(regla);
    if any(~ismember(regla, 'F+-'))
        error('lsys_expandir:simboloInvalido', ...
              'La regla "%s" contiene simbolos distintos de F, + y -.', regla);
    end
    numF_regla = sum(regla == 'F');
    if numF_regla == 0
        error('lsys_expandir:sinF', 'La regla debe contener al menos una F.');
    end

    % Regla con una sola F (a F b): tras n iteraciones cada F del axioma es
    % a...a F b...b (n copias), asi que se construye directamente
    if numF_regla == 1
        posF = find(regla == 'F');
        a = regla(1:posF-1);
        b = regla(posF+1:end);

        numF_axioma = sum(axioma == 'F');
        crecimiento = numF_axioma * (numel(regla) - 1);     % simbolos anadidos por iteracion
        n = max(0, ceil((longitud - numel(axioma)) / crecimiento));

        bloque = [repmat(a, 1, n), 'F', repmat(b, 1, n)];
        S = strrep(axioma, 'F', bloque);
        S = S(1:min(end, longitud));
        return
    end

    % Caso general: strrep sustituye todas las F a la vez (una iteracion)
    S = axioma;
    n = 0;
    while numel(S) < longitud
        S = strrep(S, 'F', regla);
        n = n + 1;
    end
    S = S(1:longitud);
end
