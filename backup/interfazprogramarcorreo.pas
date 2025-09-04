unit InterfazProgramarCorreo;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  estructuras, correosprogramados, usuarios;

type
  { TFormInterfazProgramarCorreo }
  TFormInterfazProgramarCorreo = class(TForm)
    btnProgramar: TButton;
    btnVolver: TButton;
    EditDestinatario: TEdit;
    EditAsunto: TEdit;
    EditFecha: TEdit;   // formato esperado: dd/mm/yyyy
    EditHora: TEdit;    // formato esperado: hh:mm
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Memo1: TMemo;
    procedure btnProgramarClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer;  // ID del remitente logueado
    FUsuarioForm: TForm;  // referencia al formulario de usuario
  public
    procedure SetUsuarioID(id: Integer);
    procedure SetUsuarioForm(aForm: TForm);
  end;

var
  FormInterfazProgramarCorreo: TFormInterfazProgramarCorreo;

implementation

{$R *.lfm}

procedure TFormInterfazProgramarCorreo.SetUsuarioID(id: Integer);
begin
  FUsuarioID := id;
end;

procedure TFormInterfazProgramarCorreo.SetUsuarioForm(aForm: TForm);
begin
  FUsuarioForm := aForm;
end;

procedure TFormInterfazProgramarCorreo.btnProgramarClick(Sender: TObject);
var
  destinatarioEmail, asunto, mensaje: string;
  fecha: TDateTime;
  hora: TDateTime;
  exito: Boolean;
begin
  destinatarioEmail := EditDestinatario.Text;
  asunto := EditAsunto.Text;
  mensaje := Memo1.Text;

  // Validaciones básicas
  if (destinatarioEmail = '') or (asunto = '') or (mensaje = '') or
     (EditFecha.Text = '') or (EditHora.Text = '') then
  begin
    ShowMessage('Por favor complete todos los campos.');
    Exit;
  end;

  // Intentar convertir la fecha y hora con formato requerido
  fecha := StrToDateDef(EditFecha.Text, 0);
  if fecha = 0 then
  begin
    ShowMessage('Formato de fecha incorrecto. Use dd/mm/yyyy');
    Exit;
  end;

  hora := StrToTimeDef(EditHora.Text, -1);
  if hora = -1 then
  begin
    ShowMessage('Formato de hora incorrecto. Use hh:mm');
    Exit;
  end;

  // Llamar a ProgramarCorreo
  exito := ProgramarCorreo(ListaCorreosProgramadosGlobal, ListaUsuariosGlobal,
                           FUsuarioID, destinatarioEmail, asunto, mensaje, fecha, hora);

  if exito then
    ShowMessage('Correo programado correctamente.')
  else
    ShowMessage('Error al programar el correo. Verifique que el destinatario exista en sus contactos.');
end;

// Botón Volver: muestra la interfaz de usuario original
procedure TFormInterfazProgramarCorreo.btnVolverClick(Sender: TObject);
begin
  if Assigned(FUsuarioForm) then
    FUsuarioForm.Show;
  Self.Hide;
end;

end.

