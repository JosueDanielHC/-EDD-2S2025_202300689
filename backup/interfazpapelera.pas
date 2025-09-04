unit InterfazPapelera;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  estructuras, papeleras; // NO incluir InterfazUsuario aquí para evitar circularidad

type
  { TFormInterfazPapelera }
  TFormInterfazPapelera = class(TForm)
    btnBuscar: TButton;
    btnEliminar: TButton;
    btnRefrescar: TButton;
    btnVolver: TButton;
    lblPapelera: TLabel;
    StringGrid1: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure btnEliminarClick(Sender: TObject);
    procedure btnRefrescarClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    procedure CargarCorreosEnGrid;
  public
  end;

var
  FormInterfazPapelera: TFormInterfazPapelera;

implementation

{$R *.lfm}

uses
  InterfazUsuario; // colocado aquí para que la unidad vea FormInterfazUsuario sin crear referencia circular

{ TFormInterfazPapelera }

procedure TFormInterfazPapelera.FormCreate(Sender: TObject);
begin
  // Configurar columnas del StringGrid
  StringGrid1.ColCount := 3;
  StringGrid1.RowCount := 1;
  StringGrid1.FixedRows := 1;
  StringGrid1.Cells[0,0] := 'Asunto';
  StringGrid1.Cells[1,0] := 'Remitente';
  StringGrid1.Cells[2,0] := 'Mensaje';
end;

procedure TFormInterfazPapelera.btnBuscarClick(Sender: TObject);
begin
  ShowMessage('Función de búsqueda aún no implementada.');
end;

procedure TFormInterfazPapelera.btnEliminarClick(Sender: TObject);
begin
  if EliminarCorreoDePapelera(ListaPapeleraGlobal) then
  begin
    ShowMessage('Correo más reciente eliminado de la papelera.');
    CargarCorreosEnGrid;
  end
  else
    ShowMessage('La papelera está vacía.');
end;

procedure TFormInterfazPapelera.btnRefrescarClick(Sender: TObject);
begin
  CargarCorreosEnGrid;
end;

procedure TFormInterfazPapelera.btnVolverClick(Sender: TObject);
begin
  // comprobar que el formulario exista antes de usarlo
  if Assigned(FormInterfazUsuario) then
  begin
    FormInterfazUsuario.Show;
    Self.Hide;
  end;
end;

procedure TFormInterfazPapelera.CargarCorreosEnGrid;
var
  actual: PNodoPapelera;
  row: Integer;
begin
  StringGrid1.RowCount := 1; // reset
  actual := ListaPapeleraGlobal.tope;
  row := 1;
  while actual <> nil do
  begin
    StringGrid1.RowCount := row + 1;
    StringGrid1.Cells[0, row] := actual^.datos^.asunto;
    StringGrid1.Cells[1, row] := actual^.datos^.remitente;
    StringGrid1.Cells[2, row] := actual^.datos^.mensaje;
    Inc(row);
    actual := actual^.siguiente;
  end;
end;

end.

