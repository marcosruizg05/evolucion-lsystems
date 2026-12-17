function genes = regla_a_individuo(regla, genes_previos, param)
%REGLA_A_INDIVIDUO Traduce una regla (texto) al cromosoma de 16 genes.
%
%   genes = regla_a_individuo(regla, genes_previos, param)
%
%   Operacion inversa de individuo_a_regla. Los genes posteriores al '&'
%   se toman del cromosoma anterior.
%
%   ENTRADAS
%     regla         : regla (solo F, + y -), longitud 3..15.
%     genes_previos : cromosoma anterior (1 x 16).
%     param         : struct con .long_min y .long_max.
%
%   SALIDAS
%     genes : cromosoma 1 x 16 valido.

    nGenes = param.long_max + 1;
    L = numel(regla);

    % Genes posteriores al '&': los del cromosoma anterior (sin '&')
    genes = genes_previos;
    genes(genes == 4) = randi(3, 1, sum(genes == 4));

    [~, codigos] = ismember(regla, 'F+-');   % 'F'->1, '+'->2, '-'->3
    genes(1:L) = codigos;
    genes(L + 1) = 4;

    assert(numel(genes) == nGenes);
end
