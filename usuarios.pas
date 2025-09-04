unit usuarios;

{$mode ObjFPC}{$H+}

interface

uses
  SysUtils, Classes, fpjson, jsonparser, estructuras, RegExpr;

procedure CargarJSON(var lista: TListaUsuarios; rutaArchivo: string);
function InsertarUsuario(var lista: TListaUsuarios; nombre, usuario, password, email: string; telefono: Integer): Boolean;
function ModificarUsuario(var lista: TListaUsuarios; id: Integer; usuarioNuevo: string; telefonoNuevo: Integer): Boolean;
function AgregarContacto(var lista: TListaUsuarios; usuarioID: Integer; emailContacto: string): Boolean;
function ValidarUsuario(var lista: TListaUsuarios; nombre, usuario, email, password: string; telefono: Integer): Boolean;

implementation

// ---------------- CARGAR JSON ----------------
procedure CargarJSON(var lista: TListaUsuarios; rutaArchivo: string);
var
  archivoJSON: TStringList;
  datosJSON: TJSONData;
  usuariosArray: TJSONArray;
  i: Integer;
  nodoUsuario, ultimoNodo: PUsuarioNodo;
  usuarioAux: PUsuario;
begin
  lista.primero := nil;
  archivoJSON := TStringList.Create;
  try
    archivoJSON.LoadFromFile(rutaArchivo);
    datosJSON := GetJSON(archivoJSON.Text);
    usuariosArray := datosJSON.GetPath('usuarios') as TJSONArray;
    ultimoNodo := nil;

    for i := 0 to usuariosArray.Count - 1 do
    begin
      New(usuarioAux);
      usuarioAux^.id := usuariosArray.Items[i].GetPath('id').AsInteger;
      usuarioAux^.nombre := usuariosArray.Items[i].GetPath('nombre').AsString;
      usuarioAux^.usuario := usuariosArray.Items[i].GetPath('usuario').AsString;
      usuarioAux^.password := usuariosArray.Items[i].GetPath('password').AsString;
      usuarioAux^.email := usuariosArray.Items[i].GetPath('email').AsString;
      usuarioAux^.telefono := StrToIntDef(usuariosArray.Items[i].GetPath('telefono').AsString, 0);
      usuarioAux^.listaContactos := nil;
      usuarioAux^.listaPapelera := nil; // inicializar pila por usuario

      New(nodoUsuario);
      nodoUsuario^.datos := usuarioAux;
      nodoUsuario^.siguiente := nil;

      if lista.primero = nil then
        lista.primero := nodoUsuario
      else
        ultimoNodo^.siguiente := nodoUsuario;

      ultimoNodo := nodoUsuario;
    end;
  finally
    archivoJSON.Free;
  end;
end;

// ---------------- VALIDAR USUARIO ----------------
function ValidarUsuario(var lista: TListaUsuarios; nombre, usuario, email, password: string; telefono: Integer): Boolean;
var
  actual: PUsuarioNodo;
  re: TRegExpr;
begin
  Result := False;

  if (nombre = '') or (usuario = '') or (email = '') or (password = '') or (telefono = 0) then Exit;

  re := TRegExpr.Create;
  try
    re.Expression := '^[^@]+@edd\.com$';
    if not re.Exec(email) then Exit;
  finally
    re.Free;
  end;

  actual := lista.primero;
  while actual <> nil do
  begin
    if (actual^.datos^.email = email) or (actual^.datos^.usuario = usuario) then Exit;
    actual := actual^.siguiente;
  end;

  Result := True;
end;

// ---------------- INSERTAR USUARIO ----------------
function InsertarUsuario(var lista: TListaUsuarios; nombre, usuario, password, email: string; telefono: Integer): Boolean;
var
  nodoUsuario, ultimo: PUsuarioNodo;
  usuarioAux: PUsuario;
  contador: Integer;
begin
  Result := False;
  if not ValidarUsuario(lista, nombre, usuario, email, password, telefono) then Exit;

  New(usuarioAux);
  usuarioAux^.nombre := nombre;
  usuarioAux^.usuario := usuario;
  usuarioAux^.password := password;
  usuarioAux^.email := email;
  usuarioAux^.telefono := telefono;
  usuarioAux^.listaContactos := nil;
  usuarioAux^.listaPapelera := nil; // inicializar pila por usuario

  contador := 0;
  ultimo := lista.primero;
  while ultimo <> nil do
  begin
    contador := contador + 1;
    if ultimo^.siguiente = nil then Break;
    ultimo := ultimo^.siguiente;
  end;
  usuarioAux^.id := contador + 1;

  New(nodoUsuario);
  nodoUsuario^.datos := usuarioAux;
  nodoUsuario^.siguiente := nil;

  if lista.primero = nil then
    lista.primero := nodoUsuario
  else
    ultimo^.siguiente := nodoUsuario;

  Result := True;
end;

// ---------------- MODIFICAR USUARIO ----------------
function ModificarUsuario(var lista: TListaUsuarios; id: Integer; usuarioNuevo: string; telefonoNuevo: Integer): Boolean;
var
  actual: PUsuarioNodo;
begin
  Result := False;
  actual := lista.primero;
  while actual <> nil do
  begin
    if actual^.datos^.id = id then
    begin
      actual^.datos^.usuario := usuarioNuevo;
      actual^.datos^.telefono := telefonoNuevo;
      Result := True;
      Exit;
    end;
    actual := actual^.siguiente;
  end;
end;

// ---------------- AGREGAR CONTACTO ----------------
function AgregarContacto(var lista: TListaUsuarios; usuarioID: Integer; emailContacto: string): Boolean;
var
  actual, usuarioBuscado: PUsuarioNodo;
  nuevoContacto, ultimoContacto: PContacto;
begin
  Result := False;

  actual := lista.primero;
  usuarioBuscado := nil;
  while actual <> nil do
  begin
    if actual^.datos^.id = usuarioID then
    begin
      usuarioBuscado := actual;
      Break;
    end;
    actual := actual^.siguiente;
  end;
  if usuarioBuscado = nil then Exit;

  actual := lista.primero;
  while actual <> nil do
  begin
    if actual^.datos^.email = emailContacto then Break;
    actual := actual^.siguiente;
  end;
  if actual = nil then Exit;

  New(nuevoContacto);
  nuevoContacto^.usuarioRef := actual^.datos;

  if usuarioBuscado^.datos^.listaContactos = nil then
  begin
    New(usuarioBuscado^.datos^.listaContactos);
    usuarioBuscado^.datos^.listaContactos^.primero := nuevoContacto;
    nuevoContacto^.siguiente := nuevoContacto;
    nuevoContacto^.anterior := nuevoContacto;
  end
  else
  begin
    ultimoContacto := usuarioBuscado^.datos^.listaContactos^.primero^.anterior;
    nuevoContacto^.siguiente := usuarioBuscado^.datos^.listaContactos^.primero;
    nuevoContacto^.anterior := ultimoContacto;
    ultimoContacto^.siguiente := nuevoContacto;
    usuarioBuscado^.datos^.listaContactos^.primero^.anterior := nuevoContacto;
  end;

  Result := True;
end;

end.

