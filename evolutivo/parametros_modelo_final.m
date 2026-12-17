function param = parametros_modelo_final()
%PARAMETROS_MODELO_FINAL Parametros del modelo final del algoritmo.
%
%   param = parametros_modelo_final()
%
%   Modelo basico (parametros_por_defecto) con todas las mejoras activadas
%   (configuracion H de configuraciones_ablacion): diversidad, busqueda
%   local con simplificacion de giros y reinicios. N = 50.
%   El angulo no se fija aqui: lo elige el barrido (metodo_completo) o se
%   indica en param.angulo.

    param = parametros_por_defecto();

    todas = configuraciones_ablacion();
    cambios = todas{strcmp(todas(:, 1), 'H_reinicios'), 3};
    for c = 1:2:numel(cambios)
        param.(cambios{c}) = cambios{c + 1};
    end

    param.N = 50;
end
