unit reportesusuario;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, estructuras, Dialogs, Process;

procedure GenerarReporteCorreos(usuarioNombre: string; usuarioID: Integer);
procedure GenerarReportePapelera(usuarioNombre: string; usuarioID: Integer);
procedure GenerarReporteCorreosProgramados(usuarioNombre: string; usuarioID: Integer);
procedure GenerarReporteContactos(usuarioNombre: string; usuarioID: Integer);

implementation

// -------------------- Utilidades --------------------
procedure CrearCarpetaSiNoExiste(ruta: string);
begin
  if not DirectoryExists(ruta) then
    ForceDirectories(ruta);
end;

function SafeFileName(const s: string): string;
const
  Forbidden = '\/:*?"<>|';
var
  i: Integer;
begin
  Result := s;
  for i := 1 to Length(Forbidden) do
    Result := StringReplace(Result, Forbidden[i], '_', [rfReplaceAll]);
  Result := Trim(Result);
  if Result = '' then Result := 'Usuario';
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
  execResult: Integer;
begin
  dotPath := '/usr/bin/dot'; // ruta por defecto a Graphviz
  if not FileExists(dotPath) then
  begin
    ShowMessage('No se encontró Graphviz en ' + dotPath + '. PNG no generado.');
    Exit;
  end;

  execResult := ExecuteProcess(dotPath, ['-Tpng', dotFile, '-o', pngFile]);
  if execResult <> 0 then
    ShowMessage('Error al generar PNG con dot. Código: ' + IntToStr(execResult));
end;

// -------------------- Reporte Contactos (lista circular doble) --------------------
procedure GenerarReporteContactos(usuarioNombre: string; usuarioID: Integer);
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  actualUsuario: PUsuarioNodo;
  contacto: PContacto;
  idx, count: Integer;
  nodeName, labelText: string;
  contactoList: array of PContacto;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + SafeFileName(usuarioNombre) + ' - Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + PathDelim + 'contactos.dot';
  archivoPng := carpeta + PathDelim + 'contactos.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph Contactos {');
    sl.Add('rankdir=LR;');
    sl.Add('node [shape=record, fontsize=10];');

    // Buscar usuario
    actualUsuario := ListaUsuariosGlobal.primero;
    while (actualUsuario <> nil) and (actualUsuario^.datos^.id <> usuarioID) do
      actualUsuario := actualUsuario^.siguiente;

    if (actualUsuario = nil) or (actualUsuario^.datos^.listaContactos = nil) then
    begin
      sl.Add('// No hay contactos para este usuario');
    end
    else
    begin
      contacto := actualUsuario^.datos^.listaContactos^.primero;
      if contacto <> nil then
      begin
        count := 0;
        repeat
          SetLength(contactoList, count + 1);
          contactoList[count] := contacto;
          Inc(count);
          contacto := contacto^.siguiente;
        until contacto = actualUsuario^.datos^.listaContactos^.primero;

        for idx := 0 to count - 1 do
        begin
          nodeName := Format('C%d', [idx+1]);
          if contactoList[idx]^.usuarioRef <> nil then
          begin
            labelText := Format('ID: %d\nNombre: %s\nUsuario: %s\nEmail: %s\nTelefono: %d',
              [contactoList[idx]^.usuarioRef^.id,
               EscapeForDot(contactoList[idx]^.usuarioRef^.nombre),
               EscapeForDot(contactoList[idx]^.usuarioRef^.usuario),
               EscapeForDot(contactoList[idx]^.usuarioRef^.email),
               contactoList[idx]^.usuarioRef^.telefono]);
          end
          else
            labelText := 'sin referencia';

          sl.Add(Format('%s [label="%s"];', [nodeName, labelText]));
        end;

        for idx := 0 to count - 1 do
        begin
          sl.Add(Format('C%d -> C%d;', [idx+1, ((idx+1) mod count) + 1])); // siguiente
          sl.Add(Format('C%d -> C%d;', [idx+1, ((idx-1 + count) mod count) + 1])); // anterior
        end;
      end;
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

// -------------------- Reporte Correos (lista doblemente enlazada) --------------------
procedure GenerarReporteCorreos(usuarioNombre: string; usuarioID: Integer);
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  correo: PNodoCorreo;
  nodeIndex: Integer;
  labels: array of string;
  filtroEncontrado: Boolean;
  remitenteEmail, fechaHora: string;
  i: Integer;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + SafeFileName(usuarioNombre) + ' - Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + PathDelim + 'correos.dot';
  archivoPng := carpeta + PathDelim + 'correos.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph Correos {');
    sl.Add('rankdir=LR;');
    sl.Add('node [shape=box, fontsize=10];');

    // Recorremos la lista global y filtramos por correos "del usuario" (criterio: remitente.usuarioRef.id = usuarioID)
    nodeIndex := 0;
    correo := ListaCorreosGlobal.primero;
    filtroEncontrado := False;
    while correo <> nil do
    begin
      if (correo^.datos <> nil) and (correo^.datos^.remitente <> nil) and
         (correo^.datos^.remitente^.usuarioRef <> nil) and
         (correo^.datos^.remitente^.usuarioRef^.id = usuarioID) then
      begin
        if (correo^.datos^.remitente <> nil) and (correo^.datos^.remitente^.usuarioRef <> nil) then
          remitenteEmail := EscapeForDot(correo^.datos^.remitente^.usuarioRef^.email)
        else
          remitenteEmail := '';

        fechaHora := DateTimeToStr(correo^.datos^.fecha + correo^.datos^.hora);

        SetLength(labels, nodeIndex + 1);
        labels[nodeIndex] := Format('ID: %d\nRemitente: %s\nEstado: %s\nProgramado: %s\nAsunto: %s\nFecha: %s\nMensaje: %s',
          [correo^.datos^.id,
           remitenteEmail,
           EscapeForDot(correo^.datos^.estado),
           EscapeForDot(correo^.datos^.programado),
           EscapeForDot(correo^.datos^.asunto),
           EscapeForDot(fechaHora),
           EscapeForDot(correo^.datos^.mensaje)]);
        Inc(nodeIndex);
        filtroEncontrado := True;
      end;
      correo := correo^.siguiente;
    end;

    if not filtroEncontrado then
      sl.Add('// No se encontraron correos para este usuario')
    else
    begin
      for i := 0 to Length(labels) - 1 do
        sl.Add(Format('N%d [label="%s"];', [i+1, labels[i]]));

      if Length(labels) > 1 then
      begin
        for i := 0 to Length(labels) - 2 do
        begin
          sl.Add(Format('N%d -> N%d;', [i+1, i+2])); // siguiente
          sl.Add(Format('N%d -> N%d;', [i+2, i+1])); // anterior
        end;
      end;
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

// -------------------- Reporte Papelera (PILA por usuario) --------------------
procedure GenerarReportePapelera(usuarioNombre: string; usuarioID: Integer);
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  nodo: PNodoPapelera;
  idx: Integer;
  labels: array of string;
  i: Integer;
  actualUsuario: PUsuarioNodo;
  pilaUsuario: PListaPapelera;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + SafeFileName(usuarioNombre) + ' - Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + PathDelim + 'papelera.dot';
  archivoPng := carpeta + PathDelim + 'papelera.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph Papelera {');
    sl.Add('rankdir=TB;');
    sl.Add('node [shape=box, fontsize=10];');

    // Buscar el usuario y su pila; si no existe, usar la pila global como fallback
    actualUsuario := ListaUsuariosGlobal.primero;
    pilaUsuario := nil;
    while actualUsuario <> nil do
    begin
      if actualUsuario^.datos^.id = usuarioID then
      begin
        pilaUsuario := actualUsuario^.datos^.listaPapelera;
        Break;
      end;
      actualUsuario := actualUsuario^.siguiente;
    end;

    if pilaUsuario = nil then
    begin
      // fallback a la pila global
      pilaUsuario := @ListaPapeleraGlobal;
    end;

    // Recolectar desde el tope hacia abajo (LIFO)
    nodo := pilaUsuario^.tope;
    idx := 0;
    while nodo <> nil do
    begin
      SetLength(labels, idx + 1);
      labels[idx] := Format('ID: %d\nRemitente: %s\nEstado: %s\nProgramado: %s\nAsunto: %s\nFecha: %s\nMensaje: %s',
        [nodo^.datos^.id,
         EscapeForDot(nodo^.datos^.remitente),
         EscapeForDot(nodo^.datos^.estado),
         EscapeForDot(nodo^.datos^.programado),
         EscapeForDot(nodo^.datos^.asunto),
         EscapeForDot(DateTimeToStr(nodo^.datos^.fecha + nodo^.datos^.hora)),
         EscapeForDot(nodo^.datos^.mensaje)]);
      Inc(idx);
      nodo := nodo^.siguiente;
    end;

    if Length(labels) = 0 then
      sl.Add('// Papelera vacía para este usuario')
    else
    begin
      for i := 0 to Length(labels) - 1 do
        sl.Add(Format('P%d [label="%s"];', [i+1, labels[i]]));

      for i := 0 to Length(labels) - 2 do
        sl.Add(Format('P%d -> P%d;', [i+1, i+2]));
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

// -------------------- Reporte Correos Programados (COLA prioridad por fecha/hora) --------------------
procedure GenerarReporteCorreosProgramados(usuarioNombre: string; usuarioID: Integer);
var
  carpeta, archivoDot, archivoPng: string;
  sl: TStringList;
  nodo: PNodoCorreoProgramado;
  idx: Integer;
  labels: array of string;
  i: Integer;
begin
  carpeta := ExtractFilePath(ParamStr(0)) + SafeFileName(usuarioNombre) + ' - Reportes';
  CrearCarpetaSiNoExiste(carpeta);

  archivoDot := carpeta + PathDelim + 'correos_programados.dot';
  archivoPng := carpeta + PathDelim + 'correos_programados.png';

  sl := TStringList.Create;
  try
    sl.Add('digraph CorreosProgramados {');
    sl.Add('rankdir=LR;');
    sl.Add('node [shape=box, fontsize=10];');

    nodo := ListaCorreosProgramadosGlobal.primero;
    idx := 0;
    while nodo <> nil do
    begin
      if nodo^.datos <> nil then
      begin
        if nodo^.datos^.remitenteID = usuarioID then
        begin
          SetLength(labels, idx + 1);
          labels[idx] := Format('ID: %d\nRemitente: %s\nEstado: %s\nProgramado: %s\nAsunto: %s\nFecha: %s\nMensaje: %s',
            [nodo^.datos^.id,
             EscapeForDot(nodo^.datos^.remitente),
             EscapeForDot(nodo^.datos^.estado),
             EscapeForDot(nodo^.datos^.programado),
             EscapeForDot(nodo^.datos^.asunto),
             EscapeForDot(DateTimeToStr(nodo^.datos^.fecha + nodo^.datos^.hora)),
             EscapeForDot(nodo^.datos^.mensaje)]);
          Inc(idx);
        end;
      end;
      nodo := nodo^.siguiente;
    end;

    if Length(labels) = 0 then
      sl.Add('// No hay correos programados para este usuario')
    else
    begin
      for i := 0 to Length(labels) - 1 do
        sl.Add(Format('Q%d [label="%s"];', [i+1, labels[i]]));

      for i := 0 to Length(labels) - 2 do
        sl.Add(Format('Q%d -> Q%d;', [i+1, i+2]));
    end;

    sl.Add('}');
    sl.SaveToFile(archivoDot);
  finally
    sl.Free;
  end;

  DotToPng(archivoDot, archivoPng);
end;

end.

