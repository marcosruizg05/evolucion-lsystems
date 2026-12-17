function configs = configuraciones_ablacion()
%CONFIGURACIONES_ABLACION Configuraciones A..H del estudio de ablacion.
%
%   configs = configuraciones_ablacion()
%
%   Cada fila: { nombre, descripcion, {parametro, valor, ...} }, con los
%   parametros que cambian respecto a parametros_por_defecto.

    % Parametros de cada mejora
    mejora1 = {'busqueda_local', true};                       % busqueda local
    simplif = {'bl_simplificar', true};                       % + simplificacion de giros
    mejora2 = {'eliminar_duplicados', true, ...               % diversidad
               'p_mut_insercion', 0.1, 'p_mut_borrado', 0.1, ...
               'p_mut_espejo', 0.1, 'p_mut_duplicacion', 0.1};

    configs = {
        'A_basico',      'Modelo basico (linea base)',      {}
        'B_busq_local',  'A + busqueda local',              mejora1
        'C_bl_simplif',  'B + simplificacion de giros',     [mejora1, simplif]
        'D_diversidad',  'A + diversidad',                  mejora2
        'E_div_bl',      'D + busq. local con simplif.',    [mejora2, mejora1, simplif]
        'G_angulo_evol', 'E + angulo evolutivo (EE)',       [mejora2, mejora1, simplif, ...
                                                             {'angulo_evolutivo', true}]
        'H_reinicios',   'E + reinicios por estancamiento', [mejora2, mejora1, simplif, ...
                                                             {'reinicio_estancamiento', 20}]
    };
end
