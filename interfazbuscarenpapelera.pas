unit InterfazBuscarenPapelera;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  estructuras, papeleras;

type

  { TFormInterfazBuscarenPapelera }

  TFormInterfazBuscarenPapelera = class(TForm)
    btnVolver: TButton;
    EditAsunto: TEdit;
    Label1: TLabel;
    lblBuscar: TLabel;
    StringGrid1: TStringGrid;
    btnBuscar: TButton;
    procedure btnVolverClick(Sender: TObject);
    procedure btnBuscarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FPapeleraForm: TForm; // guardamos referencia al form de la papelera que nos abrió
    procedure SetupGridHeaders;
    procedure MostrarResultados; // helper para llenar el grid con la búsqueda actual
  public
    procedure SetPapeleraForm(aForm: TForm);
  end;

var
  FormInterfazBuscarenPapelera: TFormInterfazBuscarenPapelera;

implementation

{$R *.lfm}

uses
  InterfazPapelera; // en implementation para evitar circularidad en interface

{ TFormInterfazBuscarenPapelera }

procedure TFormInterfazBuscarenPapelera.SetupGridHeaders;
begin
  StringGrid1.ColCount := 3;
  StringGrid1.FixedRows := 1;
  StringGrid1.RowCount := 1;
  StringGrid1.Cells[0,0] := 'Asunto';
  StringGrid1.Cells[1,0] := 'Remitente';
  StringGrid1.Cells[2,0] := 'Mensaje';
end;

procedure TFormInterfazBuscarenPapelera.FormCreate(Sender: TObject);
begin
  SetupGridHeaders;
end;

procedure TFormInterfazBuscarenPapelera.SetPapeleraForm(aForm: TForm);
begin
  FPapeleraForm := aForm;
end;

procedure TFormInterfazBuscarenPapelera.btnVolverClick(Sender: TObject);
begin
  // Volver al formulario de la papelera que nos llamó
  if Assigned(FPapeleraForm) then
  begin
    FPapeleraForm.Show;
    Self.Hide;
  end
  else
  begin
    // fallback: si no tenemos referencia, intentar mostrar FormInterfazPapelera global
    if Assigned(FormInterfazPapelera) then
    begin
      FormInterfazPapelera.Show;
      Self.Hide;
    end;
  end;
end;

procedure TFormInterfazBuscarenPapelera.MostrarResultados;
var
  actual: PNodoPapelera;
  row: Integer;
  asuntoBuscado: string;
begin
  asuntoBuscado := Trim(EditAsunto.Text);
  SetupGridHeaders;

  if asuntoBuscado = '' then Exit;

  actual := ListaPapeleraGlobal.tope;
  row := 1;
  while actual <> nil do
  begin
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

procedure TFormInterfazBuscarenPapelera.btnBuscarClick(Sender: TObject);
begin
  if Trim(EditAsunto.Text) = '' then
  begin
    ShowMessage('Por favor ingrese un asunto para buscar.');
    Exit;
  end;

  MostrarResultados;
end;

end.

