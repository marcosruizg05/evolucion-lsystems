function variantes = simplificar_regla(regla, angulo)
%SIMPLIFICAR_REGLA Reescribe cada grupo de giros consecutivos en su forma minima.
%
%   variantes = simplificar_regla(regla, angulo)
%
%   Cada grupo de giros se sustituye por el menor numero de '+' o '-' con
%   el mismo giro total. Ejemplos a 90 grados:
%       '+---' -> '--' (o '++')     '-++' -> '+'     '+-' -> (nada)
%   - Si 360/angulo es entero (n), el giro total se reduce modulo n.
%   - Media vuelta exacta: se devuelven las dos variantes ('++' y '--').
%   - Si 360/angulo no es entero, solo se cancelan '+' con '-'.
%
%   ENTRADAS
%     regla  : char con la regla (F, + y -).
%     angulo : angulo de giro en grados.
%
%   SALIDAS
%     variantes : cell (columna) con las reglas simplificadas (1 o mas si
%                 hay grupos de media vuelta; como mucho 8).
%
%   EJEMPLO
%     simplificar_regla('F+F+---F+F', 90)   % -> {'F+F++F+F'; 'F+F--F+F'}

    n = 360 / angulo;
    modular = abs(n - round(n)) < 1e-9;      % ¿n giros = vuelta completa?
    n = round(n);
    max_variantes = 8;

    variantes = {''};
    i = 1;
    L = numel(regla);
    while i <= L
        if regla(i) == 'F'
            variantes = cellfun(@(v) [v 'F'], variantes, 'UniformOutput', false);
            i = i + 1;
            continue
        end

        % Grupo de giros consecutivos: regla(i:j)
        j = i;
        while j < L && regla(j + 1) ~= 'F'
            j = j + 1;
        end
        grupo = regla(i:j);
        k = sum(grupo == '+') - sum(grupo == '-');   % giro total en "pasos"

        if modular
            k = mod(k, n);                 % 0 .. n-1
            if k > n / 2
                k = k - n;                 % al intervalo (-n/2, n/2]
            end
        end

        % Formas minimas de este grupo (dos si es media vuelta exacta)
        if modular && mod(n, 2) == 0 && abs(k) == n / 2
            formas = {repmat('+', 1, n/2), repmat('-', 1, n/2)};
        elseif k > 0
            formas = {repmat('+', 1, k)};
        elseif k < 0
            formas = {repmat('-', 1, -k)};
        else
            formas = {''};                 % los giros se anulan
        end

        % Combinar con las variantes construidas hasta ahora
        nuevas = {};
        for a = 1:numel(variantes)
            for b = 1:numel(formas)
                nuevas{end+1, 1} = [variantes{a}, formas{b}]; %#ok<AGROW>
            end
        end
        variantes = nuevas(1:min(end, max_variantes));
        i = j + 1;
    end

    variantes = unique(variantes);
end
