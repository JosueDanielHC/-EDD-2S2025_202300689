unit contactos;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, estructuras;

{ Recorre la lista circular de contactos del usuario identificado por usuarioID.
  Añade a 'salida' una línea por cada contacto con el formato:
    Nombre, Usuario, Correo, Telefono
  Devuelve True si se listaron contactos, False si usuario no existe o no tiene contactos. }
function RecorrerContactos(usuarioID: Integer; var usuarios: TListaUsuarios; salida: TStrings): Boolean;

{ Busca un contacto dentro de la lista de contactos del usuario (por email).
  Devuelve el PContacto o nil si no se encuentra. }
function BuscarContactoPorEmail(usuarioID: Integer; var usuarios: TListaUsuarios; email: string): PContacto;

{ Vincula (agrega) un contacto al usuario con id = usuarioID buscando el usuario
  que tenga email = emailContacto. Al encontrarlo, guarda en el nuevo nodo
  'usuarioRef' la dirección del PUsuario correspondiente.
  Devuelve True si el contacto fue agregado correctamente. }
function VincularContacto(usuarioID: Integer; var usuarios: TListaUsuarios; emailContacto: string): Boolean;

{ Elimina un contacto (por emailContacto) de la lista de contactos del usuario
  usuarioID. Devuelve True si se eliminó correctamente. }
function EliminarContacto(usuarioID: Integer; var usuarios: TListaUsuarios; emailContacto: string): Boolean;

{ Funciones helper que deben ser públicas si otros units las usan }
function BuscarUsuarioNodoPorID(usuarioID: Integer; var usuarios: TListaUsuarios): PUsuarioNodo;
function BuscarUsuarioNodoPorEmail(email: string; var usuarios: TListaUsuarios): PUsuarioNodo;

implementation

{ ---------- Helpers privados ---------- }

function BuscarUsuarioNodoPorID(usuarioID: Integer; var usuarios: TListaUsuarios): PUsuarioNodo;
var
  actual: PUsuarioNodo;
begin
  Result := nil;
  actual := usuarios.primero;
  while actual <> nil do
  begin
    if actual^.datos^.id = usuarioID then
    begin
      Result := actual;
      Exit;
    end;
    actual := actual^.siguiente;
  end;
end;

function BuscarUsuarioNodoPorEmail(email: string; var usuarios: TListaUsuarios): PUsuarioNodo;
var
  actual: PUsuarioNodo;
begin
  Result := nil;
  actual := usuarios.primero;
  while actual <> nil do
  begin
    if AnsiCompareText(actual^.datos^.email, email) = 0 then
    begin
      Result := actual;
      Exit;
    end;
    actual := actual^.siguiente;
  end;
end;

{ ---------- Implementaciones públicas ---------- }

function RecorrerContactos(usuarioID: Integer; var usuarios: TListaUsuarios; salida: TStrings): Boolean;
var
  usuarioNodo: PUsuarioNodo;
  contacto, primero: PContacto;
  linea: string;
begin
  Result := False;
  if salida <> nil then salida.Clear;

  usuarioNodo := BuscarUsuarioNodoPorID(usuarioID, usuarios);
  if usuarioNodo = nil then Exit; // usuario no existe

  if (usuarioNodo^.datos^.listaContactos = nil) then Exit; // no tiene lista

  contacto := usuarioNodo^.datos^.listaContactos^.primero;
  if contacto = nil then Exit;

  primero := contacto;
  repeat
    if (contacto^.usuarioRef <> nil) then
    begin
      // Formato: Nombre, Usuario, Correo, Telefono
      linea := Format('%s, %s, %s, %d',
                      [contacto^.usuarioRef^.nombre,
                       contacto^.usuarioRef^.usuario,
                       contacto^.usuarioRef^.email,
                       contacto^.usuarioRef^.telefono]);
    end
    else
      linea := '<sin referencia al usuario>';

    if salida <> nil then salida.Add(linea);
    contacto := contacto^.siguiente;
  until contacto = primero;

  Result := (salida <> nil) and (salida.Count > 0);
end;

function BuscarContactoPorEmail(usuarioID: Integer; var usuarios: TListaUsuarios; email: string): PContacto;
var
  usuarioNodo: PUsuarioNodo;
  contacto, primero: PContacto;
begin
  Result := nil;
  usuarioNodo := BuscarUsuarioNodoPorID(usuarioID, usuarios);
  if usuarioNodo = nil then Exit;
  if usuarioNodo^.datos^.listaContactos = nil then Exit;

  contacto := usuarioNodo^.datos^.listaContactos^.primero;
  if contacto = nil then Exit;

  primero := contacto;
  repeat
    if (contacto^.usuarioRef <> nil) and (AnsiCompareText(contacto^.usuarioRef^.email, email) = 0) then
    begin
      Result := contacto;
      Exit;
    end;
    contacto := contacto^.siguiente;
  until contacto = primero;
end;

function VincularContacto(usuarioID: Integer; var usuarios: TListaUsuarios; emailContacto: string): Boolean;
var
  usuarioNodo, contactoNodoBuscado: PUsuarioNodo;
  nuevoContacto, ultimoContacto: PContacto;
begin
  Result := False;

  // 1) Buscar el usuario dueño de la lista de contactos
  usuarioNodo := BuscarUsuarioNodoPorID(usuarioID, usuarios);
  if usuarioNodo = nil then Exit; // usuario destino no existe

  // 2) Buscar el usuario real que será el contacto (por email)
  contactoNodoBuscado := BuscarUsuarioNodoPorEmail(emailContacto, usuarios);
  if contactoNodoBuscado = nil then Exit; // el email no corresponde a ningún usuario

  // 2.1) Evitar que se agregue a sí mismo como contacto
  if contactoNodoBuscado = usuarioNodo then Exit; // no permitido

  // 3) Evitar duplicados
  if BuscarContactoPorEmail(usuarioID, usuarios, emailContacto) <> nil then
  begin
    // ya existe ese contacto en la lista: no agregamos duplicados
    Exit;
  end;

  // 4) Crear nodo contacto y apuntarlo al usuario real
  New(nuevoContacto);
  nuevoContacto^.usuarioRef := contactoNodoBuscado^.datos;
  nuevoContacto^.siguiente := nil;
  nuevoContacto^.anterior := nil;

  // 5) Insertar en la lista circular del usuario destino
  if usuarioNodo^.datos^.listaContactos = nil then
  begin
    New(usuarioNodo^.datos^.listaContactos);
    usuarioNodo^.datos^.listaContactos^.primero := nuevoContacto;
    nuevoContacto^.siguiente := nuevoContacto;
    nuevoContacto^.anterior := nuevoContacto;
  end
  else
  begin
    ultimoContacto := usuarioNodo^.datos^.listaContactos^.primero^.anterior;
    nuevoContacto^.siguiente := usuarioNodo^.datos^.listaContactos^.primero;
    nuevoContacto^.anterior := ultimoContacto;
    ultimoContacto^.siguiente := nuevoContacto;
    usuarioNodo^.datos^.listaContactos^.primero^.anterior := nuevoContacto;
  end;

  Result := True;
end;

function EliminarContacto(usuarioID: Integer; var usuarios: TListaUsuarios; emailContacto: string): Boolean;
var
  usuarioNodo: PUsuarioNodo;
  eliminado: PContacto;
  siguiente, anterior: PContacto;
begin
  Result := False;
  usuarioNodo := BuscarUsuarioNodoPorID(usuarioID, usuarios);
  if usuarioNodo = nil then Exit;
  if usuarioNodo^.datos^.listaContactos = nil then Exit;

  eliminado := BuscarContactoPorEmail(usuarioID, usuarios, emailContacto);
  if eliminado = nil then Exit; // no encontrado

  // Si es el único contacto en la lista
  if eliminado^.siguiente = eliminado then
  begin
    Dispose(eliminado);
    Dispose(usuarioNodo^.datos^.listaContactos);
    usuarioNodo^.datos^.listaContactos := nil;
    Result := True;
    Exit;
  end;

  // más de un elemento: ajustar enlaces
  siguiente := eliminado^.siguiente;
  anterior := eliminado^.anterior;
  anterior^.siguiente := siguiente;
  siguiente^.anterior := anterior;

  // si eliminado era el primero, mover el primero hacia adelante
  if usuarioNodo^.datos^.listaContactos^.primero = eliminado then
    usuarioNodo^.datos^.listaContactos^.primero := siguiente;

  Dispose(eliminado);
  Result := True;
end;

end.

