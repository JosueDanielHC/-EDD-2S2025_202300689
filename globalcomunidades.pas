unit GlobalComunidades;

{$mode ObjFPC}{$H+}

interface

uses
  ListaUsuariosComunidad, ListaComunidades;

var
  // Variables globales para comunidades
  GlobalListaUsuariosComunidad: TListaUsuariosComunidad;
  GlobalListaComunidades: TListaComunidades;

// Variables para generación de IDs únicos
var
  ProximoIdComunidad: Integer = 1;

// Función para generar ID único de comunidad
function GenerarIdComunidad: Integer;
procedure InicializarSistemaComunidades;
procedure FinalizarSistemaComunidades;

implementation

function GenerarIdComunidad: Integer;
begin
  Result := ProximoIdComunidad;
  Inc(ProximoIdComunidad);
end;

procedure InicializarSistemaComunidades;
begin
  // Crear las listas globales solo si no existen
  if GlobalListaUsuariosComunidad = nil then
    GlobalListaUsuariosComunidad := TListaUsuariosComunidad.Create;

  if GlobalListaComunidades = nil then
    GlobalListaComunidades := TListaComunidades.Create;
end;

procedure FinalizarSistemaComunidades;
begin
  // Liberar las listas globales de forma segura
  if Assigned(GlobalListaUsuariosComunidad) then
  begin
    GlobalListaUsuariosComunidad.Free;
    GlobalListaUsuariosComunidad := nil;
  end;

  if Assigned(GlobalListaComunidades) then
  begin
    GlobalListaComunidades.Free;
    GlobalListaComunidades := nil;
  end;
end;

// Inicializar variables globales como nil
initialization
  GlobalListaUsuariosComunidad := nil;
  GlobalListaComunidades := nil;


end.

