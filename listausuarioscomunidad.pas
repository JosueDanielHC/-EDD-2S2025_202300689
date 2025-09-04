unit ListaUsuariosComunidad;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs;

type
  // Estructura para almacenar datos del usuario de comunidad (igual al JSON)
  PUsuarioComunidad = ^TUsuarioComunidad;
  TUsuarioComunidad = record
    Id: Integer;
    Nombre: String;
    Usuario: String;
    Email: String;
    Telefono: String;
    Password: String;
    Siguiente: PUsuarioComunidad;
  end;

 // Clase para manejar la lista simple de usuarios de la comunidad
  TListaUsuariosComunidad = class
    private
      FPrimero: PUsuarioComunidad;
      FContador: Integer;
    public
      constructor Create;
      destructor Destroy; override;

      procedure AgregarUsuario(Id: Integer; Nombre, Usuario, Email, Telefono, Password: String);
      function BuscarUsuarioPorEmail(Email: String): PUsuarioComunidad;
      function BuscarUsuarioPorId(Id: Integer): PUsuarioComunidad;
      function ExisteUsuario(Email: String): Boolean;
      procedure MostrarUsuarios; // Para debugging
      function ObtenerPrimero: PUsuarioComunidad;

      property Contador: Integer read FContador;
      property Primero: PUsuarioComunidad read FPrimero;
  end;

implementation

constructor TListaUsuariosComunidad.Create;
begin
  inherited Create;
  FPrimero := nil;
  FContador := 0;
end;

destructor TListaUsuariosComunidad.Destroy;
var
  Actual, Temporal: PUsuarioComunidad;
begin
  // Si Self es nil no se debería ejecutar el destructor, pero por seguridad:
  if not Assigned(Self) then
    Exit;

  Actual := FPrimero;
  while Actual <> nil do
  begin
    Temporal := Actual;
    Actual := Actual^.Siguiente;
    Dispose(Temporal);
  end;
  inherited Destroy;
end;


procedure TListaUsuariosComunidad.AgregarUsuario(Id: Integer; Nombre, Usuario, Email, Telefono, Password: String);
var
  NuevoUsuario: PUsuarioComunidad;
begin
  // Protecciones: si Self es nil, salimos sin hacer nada
  if not Assigned(Self) then Exit;

  // Validación básica
  if Email = '' then Exit;

  if ExisteUsuario(Email) then Exit;

  New(NuevoUsuario);
  try
    NuevoUsuario^.Id := Id;
    NuevoUsuario^.Nombre := Nombre;
    NuevoUsuario^.Usuario := Usuario;
    NuevoUsuario^.Email := Email;
    NuevoUsuario^.Telefono := Telefono;
    NuevoUsuario^.Password := Password;
    NuevoUsuario^.Siguiente := FPrimero;
    FPrimero := NuevoUsuario;
    Inc(FContador);
  except
    // Si ocurre algo al asignar, liberar memoria para evitar fugas
    Dispose(NuevoUsuario);
    raise;
  end;
end;


function TListaUsuariosComunidad.BuscarUsuarioPorEmail(Email: String): PUsuarioComunidad;
var
  Actual: PUsuarioComunidad;
begin
  Result := nil;
  // Protección contra Self=nil
  if not Assigned(Self) then Exit;

  Actual := FPrimero;

  while Actual <> nil do
  begin
    if Actual^.Email = Email then
    begin
      Result := Actual;
      Exit;
    end;
    Actual := Actual^.Siguiente;
  end;
end;


function TListaUsuariosComunidad.BuscarUsuarioPorId(Id: Integer): PUsuarioComunidad;
var
  Actual: PUsuarioComunidad;
begin
  Result := nil;
  if not Assigned(Self) then Exit;

  Actual := FPrimero;
  while Actual <> nil do
  begin
    if Actual^.Id = Id then
    begin
      Result := Actual;
      Exit;
    end;
    Actual := Actual^.Siguiente;
  end;
end;


function TListaUsuariosComunidad.ExisteUsuario(Email: String): Boolean;
var
  Usuario: PUsuarioComunidad;
begin
  // Protección
  if not Assigned(Self) then
  begin
    Result := False;
    Exit;
  end;

  Usuario := BuscarUsuarioPorEmail(Email);
  Result := Usuario <> nil;
end;

procedure TListaUsuariosComunidad.MostrarUsuarios;
var
  Actual: PUsuarioComunidad;
begin
  if not Assigned(Self) then Exit;

  Actual := FPrimero;
  while Actual <> nil do
  begin
    WriteLn('ID: ', Actual^.Id, ' - Usuario: ', Actual^.Nombre, ' - Email: ', Actual^.Email);
    Actual := Actual^.Siguiente;
  end;
end;


function TListaUsuariosComunidad.ObtenerPrimero: PUsuarioComunidad;
begin
  if not Assigned(Self) then
  begin
    Result := nil;
    Exit;
  end;
  Result := FPrimero;
end;

end.

