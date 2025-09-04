unit reportesroot;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, estructuras, Dialogs, Process;

procedure GenerarReporteUsuarios();
procedure GenerarReporteRelaciones();

implementation

// -------------------- Utilidades --------------------
procedure CrearCarpetaSiNoExiste(ruta: string);
begin
  if not DirectoryExists(ruta) then
    ForceDirectories(ruta);
end;

function EscapeForDot(const s: string): string;
begin
  Result := s;
  Result := StringReplace(Result, '\', '\\', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '\"', [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #10, '\n', [rfReplaceAll]);
  Result := StringReplace(Result, #13, '\n', [rfReplaceAll]);
end;

procedure DotToPng(dotFile, pngFile: string);
var
  dotPath: string;
begin
  dotPath := '/usr/bin/dot'; // ruta absoluta de dot
  if not FileExists(dotPath) then
  begin
    ShowMessage('No se encontró Graphviz en ' + dotPath);
    Exit;
  end;

  if ExecuteProcess(dotPath, ['-Tpng', dotFile, '-o', pngFile]) <> 0 then
    ShowMessage('Error al generar PNG con dot.');
end;

// -------------------- Reporte Usuarios --------------------
procedure GenerarReporteUsuarios();
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  actual: PUsuarioNodo;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + 'Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + '/usuarios.dot';
  archivoPng := carpeta + '/usuarios.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph Usuarios {');
    sl.Add('node [shape=box, style=filled, color=lightblue, fontsize=10];');

    actual := ListaUsuariosGlobal.primero;
    while actual <> nil do
    begin
      sl.Add(Format('U%d [label="ID: %d\nNombre: %s\nUsuario: %s\nEmail: %s\nTel: %d"];',
        [actual^.datos^.id,
         actual^.datos^.id,
         EscapeForDot(actual^.datos^.nombre),
         EscapeForDot(actual^.datos^.usuario),
         EscapeForDot(actual^.datos^.email),
         actual^.datos^.telefono]));
      if actual^.siguiente <> nil then
        sl.Add(Format('U%d -> U%d;', [actual^.datos^.id, actual^.siguiente^.datos^.id]));
      actual := actual^.siguiente;
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

// -------------------- Reporte Relaciones --------------------
procedure GenerarReporteRelaciones();
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  actual, destino: PUsuarioNodo;
  contacto: PContacto;
  contador: Integer;
  correoNodo: PNodoCorreo;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + 'Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + '/relaciones.dot';
  archivoPng := carpeta + '/relaciones.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph Relaciones {');
    sl.Add('node [shape=ellipse, style=filled, color=lightyellow, fontsize=10];');

    // Primero generamos todos los nodos con el email
    actual := ListaUsuariosGlobal.primero;
    while actual <> nil do
    begin
      sl.Add(Format('U%d [label="%s"];', [actual^.datos^.id, EscapeForDot(actual^.datos^.email)]));
      actual := actual^.siguiente;
    end;

    // Conectamos nodos según contactos y cantidad de correos
    actual := ListaUsuariosGlobal.primero;
    while actual <> nil do
    begin
      if actual^.datos^.listaContactos <> nil then
      begin
        contacto := actual^.datos^.listaContactos^.primero;
        if contacto <> nil then
        begin
          repeat
            // Buscar nodo destino en la lista global
            destino := ListaUsuariosGlobal.primero;
            while (destino <> nil) and (destino^.datos <> contacto^.usuarioRef) do
              destino := destino^.siguiente;

            if destino <> nil then
            begin
              // Contamos la cantidad de correos entre actual y destino
              contador := 0;
              correoNodo := ListaCorreosGlobal.primero;
              while correoNodo <> nil do
              begin
                // Si existen los campos remitenteUsuario y destinatarioUsuario, úsalos
                if (correoNodo^.datos <> nil) then
                begin
                  if (correoNodo^.datos^.remitenteUsuario = actual^.datos) and
                     (correoNodo^.datos^.destinatarioUsuario = destino^.datos) then
                    Inc(contador)
                  else
                  begin
                    // fallback: mantener comprobación antigua si se usa la estructura previa
                    if (correoNodo^.datos^.remitente <> nil) and
                       (correoNodo^.datos^.remitente^.usuarioRef = actual^.datos) then
                    begin
                      // No podemos detectar destinatario directo con la estructura antigua;
                      // dejamos la lógica en 0 en ese caso o podríamos intentar heurística.
                    end;
                  end;
                end;
                correoNodo := correoNodo^.siguiente;
              end;

              sl.Add(Format('U%d -> U%d [label="%d"];',
                [actual^.datos^.id, destino^.datos^.id, contador]));
            end;

            contacto := contacto^.siguiente;
          until contacto = actual^.datos^.listaContactos^.primero;
        end;
      end;
      actual := actual^.siguiente;
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

end.

