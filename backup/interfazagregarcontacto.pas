unit InterfazAgregarContacto;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, contactos, estructuras, InterfazActualizarPerfil;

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
    FUsuarioForm: TFormInterfazUsuario;
  public
    procedure SetUsuarioID(id: Integer);
    procedure SetUsuarioForm(form: TFormInterfazUsuario);
  end;

var
  FormInterfazAgregarContacto: TFormInterfazAgregarContacto;

implementation

{$R *.lfm}

procedure TFormInterfazAgregarContacto.SetUsuarioID(id: Integer);
begin
  FUsuarioID := id;
end;

procedure TFormInterfazAgregarContacto.SetUsuarioForm(form: TFormInterfazUsuario);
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

