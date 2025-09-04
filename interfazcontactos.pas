unit InterfazContactos;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  estructuras;

type

  { TFormInterfazContactos }

  TFormInterfazContactos = class(TForm)
    btnAnterior: TButton;
    btnSiguiente: TButton;
    btnVolver: TButton;
    Label1: TLabel;
    StringGrid1: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure btnAnteriorClick(Sender: TObject);
    procedure btnSiguienteClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer;
    FContactoActual: PContacto;
    procedure MostrarContacto;
  public
    procedure SetUsuarioID(id: Integer);
  end;

var
  FormInterfazContactos: TFormInterfazContactos;

implementation

{$R *.lfm}

uses
  InterfazActualizarPerfil, InterfazUsuario; // en implementation para evitar referencias circulares

{ ------------------- PUBLIC ------------------- }

procedure TFormInterfazContactos.SetUsuarioID(id: Integer);
var
  actualUsuario: PUsuarioNodo;
begin
  FUsuarioID := id;
  FContactoActual := nil;

  // Buscar el nodo de usuario correspondiente recorriendo la lista global
  actualUsuario := ListaUsuariosGlobal.primero;
  while (actualUsuario <> nil) do
  begin
    if actualUsuario^.datos^.id = FUsuarioID then
      Break;
    actualUsuario := actualUsuario^.siguiente;
  end;

  if (actualUsuario <> nil) and (actualUsuario^.datos^.listaContactos <> nil) then
    FContactoActual := actualUsuario^.datos^.listaContactos^.primero;

  MostrarContacto;
end;

{ ------------------- PRIVATE ------------------- }

procedure TFormInterfazContactos.MostrarContacto;
begin
  // Configurar encabezados (si no están ya)
  StringGrid1.RowCount := 2; // encabezado + un contacto
  StringGrid1.ColCount := 4; // Nombre, Usuario, Correo, Telefono
  StringGrid1.Cells[0,0] := 'Nombre';
  StringGrid1.Cells[1,0] := 'Usuario';
  StringGrid1.Cells[2,0] := 'Correo';
  StringGrid1.Cells[3,0] := 'Telefono';

  if FContactoActual <> nil then
  begin
    if FContactoActual^.usuarioRef <> nil then
    begin
      StringGrid1.Cells[0,1] := FContactoActual^.usuarioRef^.nombre;
      StringGrid1.Cells[1,1] := FContactoActual^.usuarioRef^.usuario;
      StringGrid1.Cells[2,1] := FContactoActual^.usuarioRef^.email;
      StringGrid1.Cells[3,1] := IntToStr(FContactoActual^.usuarioRef^.telefono);
    end
    else
    begin
      StringGrid1.Cells[0,1] := '<sin referencia>';
      StringGrid1.Cells[1,1] := '';
      StringGrid1.Cells[2,1] := '';
      StringGrid1.Cells[3,1] := '';
    end;
  end
  else
  begin
    StringGrid1.Cells[0,1] := '';
    StringGrid1.Cells[1,1] := '';
    StringGrid1.Cells[2,1] := '';
    StringGrid1.Cells[3,1] := '';
  end;
end;

procedure TFormInterfazContactos.btnAnteriorClick(Sender: TObject);
begin
  if FContactoActual <> nil then
  begin
    // lista circular: anterior apunta al último si estamos en el primero
    FContactoActual := FContactoActual^.anterior;
    MostrarContacto;
  end;
end;

procedure TFormInterfazContactos.btnSiguienteClick(Sender: TObject);
begin
  if FContactoActual <> nil then
  begin
    FContactoActual := FContactoActual^.siguiente;
    MostrarContacto;
  end;
end;

procedure TFormInterfazContactos.btnVolverClick(Sender: TObject);
begin
  // Mostrar la interfaz de usuario y ocultar esta
  if Assigned(FormInterfazUsuario) then
    FormInterfazUsuario.Show;
  Self.Hide;
end;

procedure TFormInterfazContactos.FormCreate(Sender: TObject);
begin
  StringGrid1.FixedCols := 0;
  StringGrid1.FixedRows := 1;
  // establecer columnas por defecto
  StringGrid1.ColCount := 4;
  StringGrid1.RowCount := 2;
  StringGrid1.Cells[0,0] := 'Nombre';
  StringGrid1.Cells[1,0] := 'Usuario';
  StringGrid1.Cells[2,0] := 'Correo';
  StringGrid1.Cells[3,0] := 'Telefono';
end;

end.

