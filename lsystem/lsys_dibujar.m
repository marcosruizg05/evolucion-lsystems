function h = lsys_dibujar(x, y, titulo, color)
%LSYS_DIBUJAR Dibuja un fractal a partir de sus vertices.
%
%   h = lsys_dibujar(x, y)
%   h = lsys_dibujar(x, y, titulo, color)
%
%   ENTRADAS
%     x, y   : vertices (salida de lsys_coordenadas).
%     titulo : (opcional) titulo de la grafica.
%     color  : (opcional) color de la linea. Por defecto azul.
%
%   SALIDAS
%     h : handle de la linea.
%
%   EJEMPLO
%     [x, y] = lsys_coordenadas(lsys_expandir('F+F-F-F+F'), 90);
%     figure; lsys_dibujar(x, y, 'Koch cuadrada');

    if nargin < 3
        titulo = '';
    end
    if nargin < 4 || isempty(color)
        color = [0 0.3 0.8];
    end

    h = plot(x, y, '-', 'Color', color, 'LineWidth', 0.5);
    axis equal
    axis off
    if ~isempty(titulo)
        title(titulo, 'Interpreter', 'none');
    end
end
