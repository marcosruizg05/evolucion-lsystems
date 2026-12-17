function resumenes = ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta, recalcular)
%EJECUTAR_CONFIGURACIONES Ejecuta (o carga) varias configuraciones y las compara.
%
%   resumenes = ejecutar_configuraciones(configs, objetivo, base, semillas, carpeta, recalcular)
%
%   Para cada configuracion aplica sus cambios sobre 'base', ejecuta todas
%   las semillas (o carga los resultados guardados) y guarda resumen.mat y
%   estadisticas.png en carpeta/<nombre>/. Al final imprime una tabla y
%   guarda comparacion.png en 'carpeta'.
%
%   ENTRADAS
%     configs    : cell de nC x 3 con filas
%                  { nombre corto, descripcion, {param, valor, param, valor, ...} }
%     objetivo   : struct de forma_objetivo.
%     base       : struct de parametros base (p.ej. parametros_por_defecto).
%     semillas   : vector de semillas, p.ej. 1:10.
%     carpeta    : carpeta de resultados del experimento.
%     recalcular : true = ejecutar aunque existan resultados guardados.
%
%   SALIDAS
%     resumenes : cell con el resumen (ejecutar_semillas) de cada configuracion.

    nC = size(configs, 1);
    resumenes = cell(nC, 1);

    for c = 1:nC
        nombre  = configs{c, 1};
        archivo = fullfile(carpeta, nombre, 'resumen.mat');

        if exist(archivo, 'file') && ~recalcular
            datos = load(archivo, 'resumen');
            resumenes{c} = datos.resumen;
            fprintf('[%s] cargado de disco.\n', nombre);
            continue
        end

        % Aplicar los cambios de esta configuracion sobre la base
        param = base;
        cambios = configs{c, 3};
        for k = 1:2:numel(cambios)
            param.(cambios{k}) = cambios{k + 1};
        end

        fprintf('\n[%s] %s\n', nombre, configs{c, 2});
        [resumen, resultados] = ejecutar_semillas(objetivo, param, semillas);
        resumenes{c} = resumen;

        if ~exist(fullfile(carpeta, nombre), 'dir'); mkdir(fullfile(carpeta, nombre)); end
        save(archivo, 'resumen', 'resultados', 'param');
        dibujar_estadisticas(resumen, [nombre ': ' configs{c, 2}], fullfile(carpeta, nombre));
        close(gcf);
    end

    % ---------- Tabla resumen ----------
    fprintf('\n%-14s %-34s %7s %14s %18s %14s\n', 'Config', 'Descripcion', 'Exito', ...
            'Gen. exito', 'D final', 'Tiempo (s)');
    for c = 1:nC
        r = resumenes{c};
        if any(r.exito)
            gtxt = sprintf('%.0f +- %.0f', mean(r.gen_exito(r.exito)), std(r.gen_exito(r.exito)));
        else
            gtxt = '-';
        end
        fprintf('%-14s %-34s %6.0f%% %14s %8.4f +- %.4f %6.1f +- %.1f\n', configs{c, 1}, ...
                configs{c, 2}, r.tasa_exito, gtxt, mean(r.mejor_D), std(r.mejor_D), ...
                mean(r.tiempo), std(r.tiempo));
    end

    % ---------- Figura comparativa ----------
    dibujar_comparacion_configs(resumenes, configs(:, 1)', objetivo.nombre, carpeta);
    fprintf('\nFigura comparativa guardada en %s\n', carpeta);
end
