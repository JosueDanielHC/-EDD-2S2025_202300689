unit InterfazCorreosProgramados;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  estructuras, correosprogramados, correos;

type
  { TFormInterfazCorreosProgramados }
  TFormInterfazCorreosProgramados = class(TForm)
    btnCargar: TButton;
    btnEnviar: TButton;
    btnRefrescar: TButton;
    btnVolver: TButton;
    Label1: TLabel;
    MemoCorreos: TMemo;
    StringGrid1: TStringGrid;
    procedure btnCargarClick(Sender: TObject);
    procedure btnEnviarClick(Sender: TObject);
    procedure btnRefrescarClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer; // ID del usuario logueado
    FUsuarioForm: TForm; // Referencia al formulario del usuario
    procedure CargarStringGrid;
  public
    procedure SetUsuarioID(ID: Integer);
    procedure SetUsuarioForm(aForm: TForm);
  end;

var
  FormInterfazCorreosProgramados: TFormInterfazCorreosProgramados;

implementation

{$R *.lfm}

// -------------------- Asignar ID del usuario --------------------
procedure TFormInterfazCorreosProgramados.SetUsuarioID(ID: Integer);
begin
  FUsuarioID := ID;
end;

// -------------------- Asignar formulario de usuario --------------------
procedure TFormInterfazCorreosProgramados.SetUsuarioForm(aForm: TForm);
begin
  FUsuarioForm := aForm;
end;

// -------------------- Cargar correos en Memo --------------------
procedure TFormInterfazCorreosProgramados.btnCargarClick(Sender: TObject);
var
  actual: PNodoCorreoProgramado;
begin
  MemoCorreos.Clear;
  actual := ListaCorreosProgramadosGlobal.primero;

  while actual <> nil do
  begin
    if actual^.datos^.remitenteID = FUsuarioID then
    begin
      MemoCorreos.Lines.Add('Asunto: ' + actual^.datos^.asunto);
      MemoCorreos.Lines.Add('Fecha: ' + DateToStr(actual^.datos^.fecha));
      MemoCorreos.Lines.Add('Hora: ' + TimeToStr(actual^.datos^.hora));
      MemoCorreos.Lines.Add('Mensaje: ' + actual^.datos^.mensaje);
      MemoCorreos.Lines.Add('--------------------------');
    end;
    actual := actual^.siguiente;
  end;

  // También cargamos el StringGrid
  CargarStringGrid;
end;

// -------------------- Refrescar StringGrid --------------------
procedure TFormInterfazCorreosProgramados.btnRefrescarClick(Sender: TObject);
begin
  CargarStringGrid;
end;

// -------------------- Enviar correo seleccionado --------------------
procedure TFormInterfazCorreosProgramados.btnEnviarClick(Sender: TObject);
var
  fila: Integer;
  correoProg: TCorreoProgramado;
begin
  fila := StringGrid1.Row;
  if (fila < 1) or (fila >= StringGrid1.RowCount) then
  begin
    ShowMessage('Seleccione un correo para enviar.');
    Exit;
  end;

  // Buscar el correo programado correspondiente
  if not DesencolarCorreoProgramado(ListaCorreosProgramadosGlobal, correoProg) then
  begin
    ShowMessage('No se pudo enviar el correo. La cola está vacía.');
    Exit;
  end;

  // Solo enviar si el correo pertenece al usuario logueado
  if correoProg.remitenteID <> FUsuarioID then
  begin
    ShowMessage('El correo seleccionado no pertenece al usuario.');
    Exit;
  end;

  // Enviar a la lista de correos reales
  if EnviarCorreo(ListaCorreosGlobal, ListaUsuariosGlobal, FUsuarioID,
                  correoProg.remitente, correoProg.asunto,
                  correoProg.mensaje) then
    ShowMessage('Correo enviado correctamente.')
  else
    ShowMessage('Error al enviar el correo.');

  // Refrescar la tabla
  CargarStringGrid;
end;

// -------------------- Cargar datos al StringGrid --------------------
procedure TFormInterfazCorreosProgramados.CargarStringGrid;
var
  actual: PNodoCorreoProgramado;
  i: Integer;
begin
  // Preparar el StringGrid
  StringGrid1.RowCount := 1;
  StringGrid1.ColCount := 5;
  StringGrid1.Cells[0, 0] := 'ID';
  StringGrid1.Cells[1, 0] := 'Asunto';
  StringGrid1.Cells[2, 0] := 'Destinatario';
  StringGrid1.Cells[3, 0] := 'Fecha';
  StringGrid1.Cells[4, 0] := 'Hora';

  actual := ListaCorreosProgramadosGlobal.primero;
  i := 1;
  while actual <> nil do
  begin
    if actual^.datos^.remitenteID = FUsuarioID then
    begin
      StringGrid1.RowCount := i + 1;
      StringGrid1.Cells[0, i] := IntToStr(actual^.datos^.id);
      StringGrid1.Cells[1, i] := actual^.datos^.asunto;
      StringGrid1.Cells[2, i] := actual^.datos^.remitente;
      StringGrid1.Cells[3, i] := DateToStr(actual^.datos^.fecha);
      StringGrid1.Cells[4, i] := TimeToStr(actual^.datos^.hora);
      Inc(i);
    end;
    actual := actual^.siguiente;
  end;
end;

// -------------------- Volver al formulario del usuario --------------------
procedure TFormInterfazCorreosProgramados.btnVolverClick(Sender: TObject);
begin
  if Assigned(FUsuarioForm) then
  begin
    FUsuarioForm.Show;
    Self.Hide;
  end
  else
    ShowMessage('No se encontró la interfaz de usuario.');
end;

end.

