unit InterfazBuscarenPapelera;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  estructuras, papeleras, InterfazPapelera;

type

  { TFormInterfazBuscarenPapelera }

  TFormInterfazBuscarenPapelera = class(TForm)
    btnVolver: TButton;
    EditAsunto: TEdit;
    Label1: TLabel;
    lblBuscar: TLabel;
    StringGrid1: TStringGrid;
    procedure btnVolverClick(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
  private
    FPapeleraForm: TForm;
  public
    procedure SetPapeleraForm(aForm: TForm);
  end;

var
  FormInterfazBuscarenPapelera: TFormInterfazBuscarenPapelera;

implementation

{$R *.lfm}

{ TFormInterfazBuscarenPapelera }

procedure TFormInterfazBuscarenPapelera.SetPapeleraForm(aForm: TForm);
begin
  FPapeleraForm := aForm;
end;

procedure TFormInterfazBuscarenPapelera.btnVolverClick(Sender: TObject);
begin
  if Assigned(FPapeleraForm) then
  begin
    FPapeleraForm.Show;
    Self.Hide;
  end;
end;

procedure TFormInterfazBuscarenPapelera.btnBuscarClick(Sender: TObject);
var
  actual: PNodoPapelera;
  row: Integer;
  asuntoBuscado: string;
begin
  asuntoBuscado := EditAsunto.Text;
  if asuntoBuscado = '' then
  begin
    ShowMessage('Por favor ingrese un asunto para buscar.');
    Exit;
  end;

  // Limpiar StringGrid
  StringGrid1.RowCount := 1;
  StringGrid1.Cells[0,0] := 'Asunto';
  StringGrid1.Cells[1,0] := 'Remitente';
  StringGrid1.Cells[2,0] := 'Mensaje';

  actual := ListaPapeleraGlobal.tope;
  row := 1;

  while actual <> nil do
  begin
    // Comparación insensible a mayúsculas/minúsculas
    if Pos(LowerCase(asuntoBuscado), LowerCase(actual^.datos^.asunto)) > 0 then
    begin
      StringGrid1.RowCount := row + 1;
      StringGrid1.Cells[0,row] := actual^.datos^.asunto;
      StringGrid1.Cells[1,row] := actual^.datos^.remitente;
      StringGrid1.Cells[2,row] := actual^.datos^.mensaje;
      Inc(row);
    end;
    actual := actual^.siguiente;
  end;

  if row = 1 then
    ShowMessage('No se encontraron correos con ese asunto en la papelera.');
end;

end.

