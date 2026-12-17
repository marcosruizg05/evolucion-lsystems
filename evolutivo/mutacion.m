function genes = mutacion(genes, param)
%MUTACION Aplica los operadores de mutacion a un individuo.
%
%   genes = mutacion(genes, param)
%
%   Cada operador se aplica con su propia probabilidad, uno detras de otro:
%     1) Puntual (p_mut_gen, por gen): cambia un simbolo por otro distinto.
%     2) Fin de regla (p_mut_fin): desplaza el '&' 1 o 2 posiciones.
%     3) Insercion (p_mut_insercion):  F+F-F+F  -> F+F-F-F+F
%     4) Borrado (p_mut_borrado):      F+F--F+F -> F+F-F+F
%     5) Espejo (p_mut_espejo): '+' <-> '-' en un bloque.
%                                      F+F-F-F+F -> F+F+F+F+F
%     6) Duplicacion (p_mut_duplicacion): copia un bloque de 2-4 simbolos
%        en otra posicion.             F+F-F    -> F+F-F+F
%   Al final se repara el individuo.
%
%   ENTRADAS
%     genes : individuo valido (vector 1 x 16).
%     param : struct con las probabilidades anteriores, .long_min y .long_max
%             (las probabilidades 3-6 que no existan se toman como 0).
%
%   SALIDAS
%     genes : individuo mutado y valido.

    posFin = find(genes == 4, 1);
    L = posFin - 1;

    % ---------- 1) Mutacion puntual ----------
    mutar = rand(1, L) < param.p_mut_gen;          % que genes de la regla mutan
    for j = find(mutar)
        % Simbolo distinto al actual: se suma 1 o 2 (modulo 3) al valor 1..3
        genes(j) = mod(genes(j) - 1 + randi(2), 3) + 1;
    end

    % ---------- 2) Mutacion del fin de regla ('&') ----------
    if rand < param.p_mut_fin
        desplazamientos = [-2 -1 1 2];
        nuevaPos = posFin + desplazamientos(randi(4));
        % Limitar a posiciones validas (longitud de regla entre 3 y 15)
        nuevaPos = min(max(nuevaPos, param.long_min + 1), param.long_max + 1);
        % Intercambio: el '&' pasa a nuevaPos y el gen de nuevaPos a posFin
        genes([posFin, nuevaPos]) = genes([nuevaPos, posFin]);
    end

    % ---------- 3-6) Operadores sobre el texto de la regla ----------
    p_ins = campo(param, 'p_mut_insercion');
    p_bor = campo(param, 'p_mut_borrado');
    p_esp = campo(param, 'p_mut_espejo');
    p_dup = campo(param, 'p_mut_duplicacion');

    if p_ins + p_bor + p_esp + p_dup > 0
        genes = reparar_individuo(genes, param);    % por si la puntual quito la F
        regla = individuo_a_regla(genes);
        regla_orig = regla;
        simbolos = 'F+-';

        % 3) Insercion
        if rand < p_ins && numel(regla) < param.long_max
            pos = randi(numel(regla) + 1);           % hueco 1..L+1
            regla = [regla(1:pos-1), simbolos(randi(3)), regla(pos:end)];
        end

        % 4) Borrado
        if rand < p_bor && numel(regla) > param.long_min
            pos = randi(numel(regla));
            regla(pos) = [];
        end

        % 5) Espejo (+ <-> -) en un bloque aleatorio
        if rand < p_esp
            ij = sort(randi(numel(regla), 1, 2));
            bloque = regla(ij(1):ij(2));
            esMas = bloque == '+';  esMenos = bloque == '-';
            bloque(esMas) = '-';  bloque(esMenos) = '+';
            regla(ij(1):ij(2)) = bloque;
        end

        % 6) Duplicacion de un motivo de 2 a 4 simbolos
        if rand < p_dup
            b = randi([2, 4]);
            if numel(regla) >= b && numel(regla) + b <= param.long_max
                ini = randi(numel(regla) - b + 1);
                motivo = regla(ini:ini + b - 1);
                pos = randi(numel(regla) + 1);       % donde se inserta la copia
                regla = [regla(1:pos-1), motivo, regla(pos:end)];
            end
        end

        if ~strcmp(regla, regla_orig)
            if ~any(regla == 'F')                    % garantizar una F
                regla(randi(numel(regla))) = 'F';
            end
            genes = regla_a_individuo(regla, genes, param);
        end
    end

    genes = reparar_individuo(genes, param);
end

function v = campo(param, nombre)
% Devuelve param.(nombre) o 0 si no existe
    if isfield(param, nombre)
        v = param.(nombre);
    else
        v = 0;
    end
end
