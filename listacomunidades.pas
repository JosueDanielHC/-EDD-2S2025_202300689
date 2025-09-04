unit ListaComunidades;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, ListaUsuariosComunidad;

type
  // Estructura para un miembro dentro de una comunidad (solo ID y Email)
  PMiembro = ^TMiembro;
  TMiembro = record
    Id: Integer;
    Email: String;
    Siguiente: PMiembro;
  end;

  // Estructura para la lista interna de miembros
  PListaMiembros = ^TListaMiembros;
  TListaMiembros = record
    Primero: PMiembro;
    Contador: Integer;
  end;

  // Estructura para una comunidad
  PComunidad = ^TComunidad;
  TComunidad = record
    Id: Integer;
    Nombre: String;
    ListaMiembros: PListaMiembros;
    Siguiente: PComunidad;
  end;

   // Clase principal para manejar la lista de comunidades
  TListaComunidades = class
  private
    FPrimera: PComunidad;
    FContador: Integer;
    FProximoId: Integer; // Para generar IDs automáticamente

    // Métodos auxiliares para listas internas de miembros
    function CrearListaMiembros: PListaMiembros;
    procedure LiberarListaMiembros(var Lista: PListaMiembros);
    procedure AgregarMiembroALista(Lista: PListaMiembros; Id: Integer; Email: String);
    function ExisteMiembroEnLista(Lista: PListaMiembros; Email: String): Boolean;

    public
    constructor Create;
    destructor Destroy; override;

    // Métodos para comunidades
    procedure CrearComunidad(Nombre: String);
    function BuscarComunidadPorNombre(Nombre: String): PComunidad;
    function ExisteComunidad(Nombre: String): Boolean;

    // Método principal para agregar usuarios (con validación)
    function AgregarUsuarioAComunidad(NombreComunidad, Email: String; ListaUsuariosComunidad: TListaUsuariosComunidad): Boolean;

    // Métodos de consulta
    function ObtenerCantidadMiembros(NombreComunidad: String): Integer;
    procedure MostrarComunidades;
    procedure MostrarMiembrosDeComunidad(NombreComunidad: String);

    // Propiedades
    property Contador: Integer read FContador;
    property Primera: PComunidad read FPrimera;
  end;

implementation

constructor TListaComunidades.Create;
begin
  inherited Create;
  FPrimera := nil;
  FContador := 0;
  FProximoId := 1; // Empezar desde 1
end;

destructor TListaComunidades.Destroy;
var
  Actual, Temporal: PComunidad;
begin
  Actual := FPrimera;
  while Actual <> nil do
  begin
    Temporal := Actual;
    Actual := Actual^.Siguiente;
    LiberarListaMiembros(Temporal^.ListaMiembros);
    Dispose(Temporal);
  end;
  inherited Destroy;
end;


// ===== MÉTODOS AUXILIARES PARA LISTAS INTERNAS =====

function TListaComunidades.CrearListaMiembros: PListaMiembros;
begin
  New(Result);
  Result^.Primero := nil;
  Result^.Contador := 0;
end;


procedure TListaComunidades.LiberarListaMiembros(var Lista: PListaMiembros);
var
  Actual, Temporal: PMiembro;
begin
  if Lista = nil then Exit;

  Actual := Lista^.Primero;
  while Actual <> nil do
  begin
    Temporal := Actual;
    Actual := Actual^.Siguiente;
    Dispose(Temporal);
  end;

  Dispose(Lista);
  Lista := nil;
end;


procedure TListaComunidades.AgregarMiembroALista(Lista: PListaMiembros; Id: Integer; Email: String);
var
  NuevoMiembro: PMiembro;
begin
  if Lista = nil then Exit;

  // Verificar si ya existe en esta lista
  if ExisteMiembroEnLista(Lista, Email) then Exit;

  New(NuevoMiembro);
  NuevoMiembro^.Id := Id;
  NuevoMiembro^.Email := Email;
  NuevoMiembro^.Siguiente := Lista^.Primero;
  Lista^.Primero := NuevoMiembro;
  Inc(Lista^.Contador);
end;


function TListaComunidades.ExisteMiembroEnLista(Lista: PListaMiembros; Email: String): Boolean;
var
  Actual: PMiembro;
begin
  Result := False;
  if Lista = nil then Exit;

  Actual := Lista^.Primero;
  while Actual <> nil do
  begin
    if Actual^.Email = Email then
    begin
      Result := True;
      Exit;
    end;
    Actual := Actual^.Siguiente;
  end;
end;


// ===== MÉTODOS PRINCIPALES =====

procedure TListaComunidades.CrearComunidad(Nombre: String);
var
  NuevaComunidad: PComunidad;
begin
   if ExisteComunidad(Nombre) then Exit;

  New(NuevaComunidad);
  NuevaComunidad^.Id := FProximoId;
  NuevaComunidad^.Nombre := Nombre;
  NuevaComunidad^.ListaMiembros := CrearListaMiembros;
  NuevaComunidad^.Siguiente := FPrimera;
  FPrimera := NuevaComunidad;
  Inc(FContador);
  Inc(FProximoId);
end;


function TListaComunidades.BuscarComunidadPorNombre(Nombre: String): PComunidad;
var
  Actual: PComunidad;
begin
  Result := nil;
  Actual := FPrimera;

  while Actual <> nil do
  begin
    if Actual^.Nombre = Nombre then
    begin
      Result := Actual;
      Exit;
    end;
    Actual := Actual^.Siguiente;
  end;
end;


function TListaComunidades.ExisteComunidad(Nombre: String): Boolean;
begin
  Result := BuscarComunidadPorNombre(Nombre) <> nil;
end;


function TListaComunidades.AgregarUsuarioAComunidad(NombreComunidad, Email: String; ListaUsuariosComunidad: TListaUsuariosComunidad): Boolean;
var
  Comunidad: PComunidad;
  Usuario: PUsuarioComunidad;
begin
  Result := False;

  // Paso 1: Verificar que existe la comunidad
  Comunidad := BuscarComunidadPorNombre(NombreComunidad);
  if Comunidad = nil then Exit;

  // Paso 2: Verificar que el usuario existe en ListaUsuariosComunidad
  Usuario := ListaUsuariosComunidad.BuscarUsuarioPorEmail(Email);
  if Usuario = nil then Exit; // El usuario no está en la carga masiva

  // Paso 3: Verificar que no esté ya en la comunidad
  if ExisteMiembroEnLista(Comunidad^.ListaMiembros, Email) then Exit;

  // Paso 4: Agregar el usuario (con su ID y Email) a la ListaMiembros
  AgregarMiembroALista(Comunidad^.ListaMiembros, Usuario^.Id, Usuario^.Email);
  Result := True;
end;



function TListaComunidades.ObtenerCantidadMiembros(NombreComunidad: String): Integer;
var
  Comunidad: PComunidad;
begin
  Result := 0;
  Comunidad := BuscarComunidadPorNombre(NombreComunidad);
  if (Comunidad <> nil) and (Comunidad^.ListaMiembros <> nil) then
    Result := Comunidad^.ListaMiembros^.Contador;
end;


procedure TListaComunidades.MostrarComunidades;
var
  Actual: PComunidad;
  i: Integer;
begin
  if FPrimera = nil then
  begin
    WriteLn('No hay comunidades registradas');
    Exit;
  end;

  WriteLn('=== Lista de Comunidades ===');
  Actual := FPrimera;
  i := 1;

  while Actual <> nil do
  begin
    WriteLn(i, '. ID: ', Actual^.Id, ' - Nombre: ', Actual^.Nombre,
            ' - Miembros: ', Actual^.ListaMiembros^.Contador);
    Actual := Actual^.Siguiente;
    Inc(i);
  end;
end;


procedure TListaComunidades.MostrarMiembrosDeComunidad(NombreComunidad: String);
var
  Comunidad: PComunidad;
  Miembro: PMiembro;
  i: Integer;
begin
  Comunidad := BuscarComunidadPorNombre(NombreComunidad);
  if Comunidad = nil then
  begin
    WriteLn('No existe la comunidad: ', NombreComunidad);
    Exit;
  end;

  if Comunidad^.ListaMiembros^.Contador = 0 then
  begin
    WriteLn('La comunidad "', NombreComunidad, '" no tiene miembros');
    Exit;
  end;

  WriteLn('=== Miembros de "', NombreComunidad, '" ===');
  Miembro := Comunidad^.ListaMiembros^.Primero;
  i := 1;

  while Miembro <> nil do
  begin
    WriteLn(i, '. ID: ', Miembro^.Id, ' - Email: ', Miembro^.Email);
    Miembro := Miembro^.Siguiente;
    Inc(i);
  end;
end;



end.
