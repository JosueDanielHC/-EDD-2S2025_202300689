unit InterfazEnviarCorreo;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  correos, estructuras;   // NO referenciar InterfazUsuario aquí (evita circularidad)

type
  { TFormInterfazEnviarCorreo }
  TFormInterfazEnviarCorreo = class(TForm)
    btnEnviar: TButton;
    btnVolver: TButton;
    EditAsunto: TEdit;
    EditDestinatario: TEdit;
    Label1: TLabel;
    lblMensaje: TLabel;
    lblAsunto: TLabel;
    lblDestinatario: TLabel;
    Memo1: TMemo;
    procedure btnEnviarClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FRemitenteID: Integer;  // ID del usuario logueado
  public
    procedure SetRemitenteID(id: Integer);
  end;

var
  FormInterfazEnviarCorreo: TFormInterfazEnviarCorreo;

implementation

{$R *.lfm}

uses
  InterfazActualizarPerfil, InterfazUsuario; // InterfazUsuario en implementation para evitar circularidad

{ TFormInterfazEnviarCorreo }

procedure TFormInterfazEnviarCorreo.SetRemitenteID(id: Integer);
begin
  FRemitenteID := id;
end;

procedure TFormInterfazEnviarCorreo.btnEnviarClick(Sender: TObject);
var
  destinatario, asunto, mensaje: string;
  enviado: Boolean;
begin
  destinatario := Trim(EditDestinatario.Text);
  asunto := Trim(EditAsunto.Text);
  mensaje := Trim(Memo1.Text);

  if (destinatario = '') or (asunto = '') or (mensaje = '') then
  begin
    ShowMessage('Por favor, complete todos los campos antes de enviar.');
    Exit;
  end;

  // Llamada a la lógica para enviar correo
  enviado := EnviarCorreo(ListaCorreosGlobal, ListaUsuariosGlobal,
              FRemitenteID, destinatario, asunto, mensaje);

  if enviado then
  begin
    ShowMessage('Correo enviado correctamente.');
    EditDestinatario.Clear;
    EditAsunto.Clear;
    Memo1.Clear;
  end
  else
    ShowMessage('No se pudo enviar el correo. Verifique el destinatario.');
end;

procedure TFormInterfazEnviarCorreo.btnVolverClick(Sender: TObject);
begin
  if Assigned(FormInterfazUsuario) then
    FormInterfazUsuario.Show;
  Self.Hide;
end;

end.

