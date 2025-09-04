unit papeleras;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, estructuras;

{ Apila un correo eliminado en la pila de papelera }
procedure AgregarCorreoAPapelera(var listaPapelera: TListaPapelera;
  asunto, remitenteEmail, mensaje, programado: string; fecha: TDateTime; hora: TTime);

{ Desapila el último correo agregado y libera memoria.
  Devuelve True si eliminó, False si estaba vacía. }
function EliminarCorreoDePapelera(var listaPapelera: TListaPapelera): Boolean;

{ Busca un correo en la pila por asunto y muestra datos básicos.
  Devuelve True si lo encontró, False si no. }
function BuscarCorreoDePapelera(var listaPapelera: TListaPapelera; asuntoBuscado: string): Boolean;

implementation

procedure AgregarCorreoAPapelera(var listaPapelera: TListaPapelera;
  asunto, remitenteEmail, mensaje, programado: string; fecha: TDateTime; hora: TTime);
var
  nuevoItem: PPapelera;
  nodo: PNodoPapelera;
begin
  New(nuevoItem);
  nuevoItem^.id := listaPapelera.contadorID; // ID autoincremental
  Inc(listaPapelera.contadorID);

  nuevoItem^.remitente := remitenteEmail;
  nuevoItem^.estado := 'Eliminado';
  nuevoItem^.programado := programado;
  nuevoItem^.asunto := asunto;
  nuevoItem^.fecha := fecha;
  nuevoItem^.hora := hora;
  nuevoItem^.mensaje := mensaje;

  // Push (apilar)
  New(nodo);
  nodo^.datos := nuevoItem;
  nodo^.siguiente := listaPapelera.tope;
  listaPapelera.tope := nodo;
end;

function EliminarCorreoDePapelera(var listaPapelera: TListaPapelera): Boolean;
var
  nodoAEliminar: PNodoPapelera;
begin
  if listaPapelera.tope = nil then
  begin
    Result := False;
    Exit;
  end;

  nodoAEliminar := listaPapelera.tope;
  listaPapelera.tope := nodoAEliminar^.siguiente;

  Dispose(nodoAEliminar^.datos);
  Dispose(nodoAEliminar);

  Result := True;
end;

function BuscarCorreoDePapelera(var listaPapelera: TListaPapelera; asuntoBuscado: string): Boolean;
var
  actual: PNodoPapelera;
begin
  Result := False;
  actual := listaPapelera.tope;
  while actual <> nil do
  begin
    if AnsiCompareText(actual^.datos^.asunto, asuntoBuscado) = 0 then
    begin
      WriteLn('--- Correo en papelera encontrado ---');
      WriteLn('ID: ', actual^.datos^.id);
      WriteLn('Asunto: ', actual^.datos^.asunto);
      WriteLn('Remitente: ', actual^.datos^.remitente);
      WriteLn('Mensaje: ', actual^.datos^.mensaje);
      Result := True;
      Exit;
    end;
    actual := actual^.siguiente;
  end;
end;

end.

