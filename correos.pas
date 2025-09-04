unit correos;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DateUtils, estructuras, contactos, papeleras;

function ContarNL(var lista: TListaCorreos): Integer;
procedure OrdenarCorreosPorAsunto(var lista: TListaCorreos);

{ EnviarCorreo (automático, usa Date y hora=0) }
function EnviarCorreo(var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string): Boolean;

{ EnviarCorreo con fecha y hora manual (para correos programados) }
function EnviarCorreoConFechaHora(var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string; fecha: TDateTime; hora: TTime): Boolean;

function EliminarCorreo(var listaCorreos: TListaCorreos; var listaPapelera: TListaPapelera;
  idCorreo: Integer): Boolean;

{ Mostrar todos los correos de la lista }
procedure MostrarCorreos(var lista: TListaCorreos);

implementation

function BuscarUsuarioNodoPorID(usuarioID: Integer; var usuarios: TListaUsuarios): PUsuarioNodo;
var
  aux: PUsuarioNodo;
begin
  Result := nil;
  aux := usuarios.primero;
  while aux <> nil do
  begin
    if aux^.datos^.id = usuarioID then
    begin
      Result := aux;
      Exit;
    end;
    aux := aux^.siguiente;
  end;
end;

function ContarNL(var lista: TListaCorreos): Integer;
var
  actual: PNodoCorreo;
begin
  Result := 0;
  actual := lista.primero;
  while actual <> nil do
  begin
    if AnsiCompareText(actual^.datos^.estado, 'NL') = 0 then
      Inc(Result);
    actual := actual^.siguiente;
  end;
end;

procedure OrdenarCorreosPorAsunto(var lista: TListaCorreos);
var
  swapped: Boolean;
  p, q: PNodoCorreo;
  tempDatos: PCorreo;
  s1, s2: string;
begin
  if (lista.primero = nil) or (lista.primero = lista.ultimo) then Exit;

  repeat
    swapped := False;
    p := lista.primero;
    while (p <> nil) and (p^.siguiente <> nil) do
    begin
      q := p^.siguiente;
      s1 := Trim(p^.datos^.asunto);
      s2 := Trim(q^.datos^.asunto);

      if (s1 = '') and (s2 <> '') then
      begin
        tempDatos := p^.datos; p^.datos := q^.datos; q^.datos := tempDatos;
        swapped := True;
      end
      else if (s1 <> '') and (s2 <> '') then
      begin
        if UpCase(s1[1]) > UpCase(s2[1]) then
        begin
          tempDatos := p^.datos; p^.datos := q^.datos; q^.datos := tempDatos;
          swapped := True;
        end;
      end;
      p := p^.siguiente;
    end;
  until not swapped;
end;

function EnviarCorreo(var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string): Boolean;
begin
  Result := EnviarCorreoConFechaHora(listaCorreos, usuarios, remitenteID,
    destinatarioEmail, asunto, mensaje, Date, 0);
end;

function EnviarCorreoConFechaHora(var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string; fecha: TDateTime; hora: TTime): Boolean;
var
  remitenteNodo, destinatarioNodo: PUsuarioNodo;
  contacto: PContacto;
  nuevoCorreoNodo: PNodoCorreo;
  nuevoCorreo: PCorreo;
  newID: Integer;
begin
  Result := False;

  remitenteNodo := BuscarUsuarioNodoPorID(remitenteID, usuarios);
  if remitenteNodo = nil then Exit;

  // Buscar el contacto correcto que apunte al destinatario dentro del remitente
  contacto := BuscarContactoPorEmail(remitenteID, usuarios, destinatarioEmail);
  if contacto = nil then Exit;

  // Verificar que el destinatario exista
  destinatarioNodo := BuscarUsuarioNodoPorID(contacto^.usuarioRef^.id, usuarios);
  if destinatarioNodo = nil then Exit;

  // Crear nuevo correo
  New(nuevoCorreo);
  if listaCorreos.ultimo = nil then
    newID := 1
  else
    newID := listaCorreos.ultimo^.datos^.id + 1;

  nuevoCorreo^.id := newID;
  nuevoCorreo^.remitente := contacto; // compatibilidad con código antiguo
  nuevoCorreo^.remitenteUsuario := remitenteNodo^.datos;    // nuevo campo
  nuevoCorreo^.destinatarioUsuario := destinatarioNodo^.datos; // nuevo campo
  nuevoCorreo^.estado := 'NL';
  nuevoCorreo^.programado := 'No';
  nuevoCorreo^.asunto := asunto;
  nuevoCorreo^.fecha := fecha;
  nuevoCorreo^.hora := hora;
  nuevoCorreo^.mensaje := mensaje;

  // Crear nodo y añadir a la lista
  New(nuevoCorreoNodo);
  nuevoCorreoNodo^.datos := nuevoCorreo;
  nuevoCorreoNodo^.siguiente := nil;
  nuevoCorreoNodo^.anterior := listaCorreos.ultimo;

  if listaCorreos.ultimo = nil then
    listaCorreos.primero := nuevoCorreoNodo
  else
    listaCorreos.ultimo^.siguiente := nuevoCorreoNodo;

  listaCorreos.ultimo := nuevoCorreoNodo;

  Result := True;
end;


function EliminarCorreo(var listaCorreos: TListaCorreos; var listaPapelera: TListaPapelera;
  idCorreo: Integer): Boolean;
var
  actual, nodoAEliminar: PNodoCorreo;
  remitenteEmail, asunto, mensaje, programado: string;
  fecha: TDateTime;
  hora: TTime;
begin
  Result := False;
  actual := listaCorreos.primero;
  while actual <> nil do
  begin
    if actual^.datos^.id = idCorreo then
    begin
      asunto := actual^.datos^.asunto;
      mensaje := actual^.datos^.mensaje;
      programado := actual^.datos^.programado;
      fecha := actual^.datos^.fecha;
      hora := actual^.datos^.hora;

      // Priorizar remitenteUsuario (nuevo campo). Si no existe, fallback a remitente^.usuarioRef
      if (actual^.datos^.remitenteUsuario <> nil) then
        remitenteEmail := actual^.datos^.remitenteUsuario^.email
      else if (actual^.datos^.remitente <> nil) and (actual^.datos^.remitente^.usuarioRef <> nil) then
        remitenteEmail := actual^.datos^.remitente^.usuarioRef^.email
      else
        remitenteEmail := '';

      AgregarCorreoAPapelera(listaPapelera, asunto, remitenteEmail, mensaje, programado, fecha, hora);

      nodoAEliminar := actual;
      if nodoAEliminar^.anterior <> nil then
        nodoAEliminar^.anterior^.siguiente := nodoAEliminar^.siguiente
      else
        listaCorreos.primero := nodoAEliminar^.siguiente;

      if nodoAEliminar^.siguiente <> nil then
        nodoAEliminar^.siguiente^.anterior := nodoAEliminar^.anterior
      else
        listaCorreos.ultimo := nodoAEliminar^.anterior;

      Dispose(nodoAEliminar^.datos);
      Dispose(nodoAEliminar);

      Result := True;
      Exit;
    end;
    actual := actual^.siguiente;
  end;
end;

procedure MostrarCorreos(var lista: TListaCorreos);
var
  actual: PNodoCorreo;
  remitenteEmail: string;
begin
  actual := lista.primero;
  while actual <> nil do
  begin
    WriteLn('Estado: ', actual^.datos^.estado);
    WriteLn('Asunto: ', actual^.datos^.asunto);

    // Mostrar remitente priorizando nuevo campo remitenteUsuario
    if (actual^.datos^.remitenteUsuario <> nil) then
      WriteLn('Remitente: ', actual^.datos^.remitenteUsuario^.email)
    else if (actual^.datos^.remitente <> nil) and (actual^.datos^.remitente^.usuarioRef <> nil) then
      WriteLn('Remitente: ', actual^.datos^.remitente^.usuarioRef^.email)
    else
      WriteLn('Remitente: (desconocido)');

    WriteLn('Fecha: ', DateToStr(actual^.datos^.fecha));
    WriteLn('Hora: ', TimeToStr(actual^.datos^.hora));
    WriteLn('Mensaje: ', actual^.datos^.mensaje);
    WriteLn('-------------------------');
    actual := actual^.siguiente;
  end;
end;

end.

