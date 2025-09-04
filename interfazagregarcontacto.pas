unit InterfazAgregarContacto;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  contactos, estructuras;  // removida referencia a otros forms en interface

type
  { TFormInterfazAgregarContacto }
  TFormInterfazAgregarContacto = class(TForm)
    btnAgregarContacto: TButton;
    btnVolver: TButton;
    EditCorreo: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    procedure btnAgregarContactoClick(Sender: TObject);
    procedure btnVolverClick(Sender: TObject);
  private
    FUsuarioID: Integer;
    FUsuarioForm: TForm; // referencia genérica al form de usuario
  public
    procedure SetUsuarioID(id: Integer);
    procedure SetUsuarioForm(form: TForm);
  end;

var
  FormInterfazAgregarContacto: TFormInterfazAgregarContacto;

implementation

{$R *.lfm}

uses
  InterfazUsuario; // colocado en implementation para evitar circularidad

procedure TFormInterfazAgregarContacto.SetUsuarioID(id: Integer);
begin
  FUsuarioID := id;
end;

procedure TFormInterfazAgregarContacto.SetUsuarioForm(form: TForm);
begin
  FUsuarioForm := form;
end;

procedure TFormInterfazAgregarContacto.btnVolverClick(Sender: TObject);
begin
  if Assigned(FUsuarioForm) then
  begin
    FUsuarioForm.Show;
    Self.Hide;
  end;
end;

procedure TFormInterfazAgregarContacto.btnAgregarContactoClick(Sender: TObject);
var
  email: string;
  exito: Boolean;
begin
  email := Trim(EditCorreo.Text);
  if email = '' then
  begin
    ShowMessage('Debe ingresar un correo.');
    Exit;
  end;

  exito := VincularContacto(FUsuarioID, ListaUsuariosGlobal, email);

  if exito then
    ShowMessage('Contacto agregado correctamente.')
  else
    ShowMessage('No se pudo agregar el contacto. Verifique que el correo exista, no sea duplicado, ni sea el suyo.');

  EditCorreo.Text := '';
end;

end.

