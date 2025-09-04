unit correosprogramados;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, DateUtils, estructuras, contactos, correos;

procedure RecorrerCorreosProgramados(var cola: TListaCorreoProgramado);

function ProgramarCorreo(var cola: TListaCorreoProgramado; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string;
  fecha: TDateTime; hora: TTime): Boolean;

function DesencolarCorreoProgramado(var cola: TListaCorreoProgramado;
  out correo: TCorreoProgramado): Boolean;

function EnviarCorreoProgramado(var cola: TListaCorreoProgramado;
  var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer): Boolean;

implementation

// -------------------- Recorrer la cola --------------------
procedure RecorrerCorreosProgramados(var cola: TListaCorreoProgramado);
var
  actual: PNodoCorreoProgramado;
begin
  actual := cola.primero;
  while actual <> nil do
  begin
    WriteLn('Asunto: ', actual^.datos^.asunto);
    WriteLn('Remitente: ', actual^.datos^.remitente);
    WriteLn('Fecha: ', DateTimeToStr(actual^.datos^.fecha + actual^.datos^.hora));
    WriteLn('Mensaje: ', actual^.datos^.mensaje);
    WriteLn('-------------------------');
    actual := actual^.siguiente;
  end;
end;

// -------------------- Programar correo --------------------
function ProgramarCorreo(var cola: TListaCorreoProgramado; var usuarios: TListaUsuarios;
  remitenteID: Integer; destinatarioEmail, asunto, mensaje: string;
  fecha: TDateTime; hora: TTime): Boolean;
var
  contacto: PContacto;
  nuevo: PCorreoProgramado;
  nuevoNodo, actual, previo: PNodoCorreoProgramado;
begin
  Result := False;

  // Validar que el destinatario exista en la lista de contactos del remitente
  contacto := BuscarContactoPorEmail(remitenteID, usuarios, destinatarioEmail);
  if contacto = nil then Exit;

  // Crear nuevo correo programado
  New(nuevo);
  nuevo^.id := cola.contadorID;
  Inc(cola.contadorID);
  nuevo^.remitenteID := remitenteID;
  nuevo^.remitente := destinatarioEmail;
  nuevo^.estado := 'Programado';
  nuevo^.programado := 'Si';
  nuevo^.asunto := asunto;
  nuevo^.fecha := fecha;
  nuevo^.hora := hora;
  nuevo^.mensaje := mensaje;

  // Crear nodo para la cola
  New(nuevoNodo);
  nuevoNodo^.datos := nuevo;
  nuevoNodo^.siguiente := nil;

  // Inserción ordenada por fecha y hora
  if cola.primero = nil then
  begin
    cola.primero := nuevoNodo;
    cola.ultimo := nuevoNodo;
  end
  else
  begin
    actual := cola.primero;
    previo := nil;
    while (actual <> nil) and
          ((actual^.datos^.fecha < fecha) or
           ((actual^.datos^.fecha = fecha) and (actual^.datos^.hora <= hora))) do
    begin
      previo := actual;
      actual := actual^.siguiente;
    end;

    if previo = nil then
    begin
      nuevoNodo^.siguiente := cola.primero;
      cola.primero := nuevoNodo;
    end
    else
    begin
      nuevoNodo^.siguiente := actual;
      previo^.siguiente := nuevoNodo;
      if actual = nil then
        cola.ultimo := nuevoNodo;
    end;
  end;

  Result := True;
end;

// -------------------- Desencolar correo --------------------
function DesencolarCorreoProgramado(var cola: TListaCorreoProgramado;
  out correo: TCorreoProgramado): Boolean;
var
  nodo: PNodoCorreoProgramado;
begin
  Result := False;
  if cola.primero = nil then Exit;

  nodo := cola.primero;
  cola.primero := nodo^.siguiente;
  if cola.primero = nil then
    cola.ultimo := nil;

  correo := nodo^.datos^;
  Dispose(nodo^.datos);
  Dispose(nodo);

  Result := True;
end;

// -------------------- Enviar correo programado --------------------
function EnviarCorreoProgramado(var cola: TListaCorreoProgramado;
  var listaCorreos: TListaCorreos; var usuarios: TListaUsuarios;
  remitenteID: Integer): Boolean;
var
  correoProg: TCorreoProgramado;
  contactoDest: PContacto;
  nuevoCorreo: PCorreo;
  remitenteNodo: PUsuarioNodo;
begin
  Result := False;

  if not DesencolarCorreoProgramado(cola, correoProg) then Exit;

  // Buscar contacto del destinatario dentro de los contactos del remitente
  contactoDest := BuscarContactoPorEmail(remitenteID, usuarios, correoProg.remitente);
  if contactoDest = nil then Exit; // destinatario no encontrado

  // Obtener nodo del remitente (usuario)
  remitenteNodo := BuscarUsuarioNodoPorID(remitenteID, usuarios);
  if remitenteNodo = nil then Exit;

  // Crear correo real
  New(nuevoCorreo);
  nuevoCorreo^.id := correoProg.id;
  nuevoCorreo^.remitente := contactoDest; // compatibilidad
  nuevoCorreo^.remitenteUsuario := remitenteNodo^.datos;
  nuevoCorreo^.destinatarioUsuario := contactoDest^.usuarioRef;
  nuevoCorreo^.estado := 'NL';
  nuevoCorreo^.programado := correoProg.programado;
  nuevoCorreo^.asunto := correoProg.asunto;
  nuevoCorreo^.fecha := correoProg.fecha;
  nuevoCorreo^.hora := correoProg.hora;
  nuevoCorreo^.mensaje := correoProg.mensaje;

  // Insertar en lista doble de correos
  if listaCorreos.primero = nil then
  begin
    listaCorreos.primero := New(PNodoCorreo);
    listaCorreos.primero^.datos := nuevoCorreo;
    listaCorreos.primero^.siguiente := nil;
    listaCorreos.primero^.anterior := nil;
    listaCorreos.ultimo := listaCorreos.primero;
  end
  else
  begin
    listaCorreos.ultimo^.siguiente := New(PNodoCorreo);
    listaCorreos.ultimo^.siguiente^.datos := nuevoCorreo;
    listaCorreos.ultimo^.siguiente^.anterior := listaCorreos.ultimo;
    listaCorreos.ultimo^.siguiente^.siguiente := nil;
    listaCorreos.ultimo := listaCorreos.ultimo^.siguiente;
  end;

  Result := True;
end;

end.

